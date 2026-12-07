#!/bin/bash
# 本番切り替え(サーバー側で実行)。switch-production.yml から呼ばれる。
set -euo pipefail
D=~/kit-sugahara-lab.net
W=$D/public_html
STAMP=$(date +%Y%m%d-%H%M)
B=$D/backup-$STAMP
say() { echo "--- $*"; }

say "事前チェック"
[ -f "$W/wp-config.php" ] || { echo "public_html に WordPress がありません(切り替え済み?)"; exit 1; }
[ ! -e "$W/old" ] || { echo "public_html/old が既にあります"; exit 1; }
cfg() { sed -n "s/.*define( *['\"]$1['\"] *, *['\"]\(.*\)['\"] *).*/\1/p" "$W/wp-config.php" | head -1; }
DB_NAME=$(cfg DB_NAME); DB_USER=$(cfg DB_USER); DB_PASSWORD=$(cfg DB_PASSWORD); DB_HOST=$(cfg DB_HOST)
PREFIX=$(sed -n "s/^\$table_prefix *= *['\"]\(.*\)['\"].*/\1/p" "$W/wp-config.php" | head -1)
echo "DB: $DB_NAME @ $DB_HOST / prefix: $PREFIX"
[ -n "$DB_NAME" ] && [ -n "$PREFIX" ] || { echo "wp-config.php を読めません"; exit 1; }
PHP=""
for p in /opt/php-8.4*/bin/php /opt/php-8.3*/bin/php /opt/php-8.2*/bin/php /opt/php-8.1*/bin/php /usr/bin/php8.4 /usr/bin/php8.3 /usr/bin/php8.2 /usr/bin/php8.1; do [ -x "$p" ] && { PHP=$p; break; }; done
echo "PHP for wp-cli: ${PHP:-なし}"
echo "移動するもの:"; ls -A "$W" | grep -v -x -e old -e new -e xmailinglist -e .well-known | tr '\n' ' '; echo
echo "残すもの: xmailinglist .well-known(あれば)"
echo "今の .htaccess:"; sed 's/^/  | /' "$W/.htaccess"

if [ "${DRY:-true}" != "false" ]; then echo "RESULT: 確認のみ(何も変更していません)"; exit 0; fi
[ -n "${HTP:-}" ] || { echo "パスワード行(htpasswd)がありません"; exit 1; }

say "1. バックアップ -> $B"
mkdir -p "$B" && chmod 700 "$B"
mysqldump --single-transaction --default-character-set=utf8mb4 -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" | gzip > "$B/db.sql.gz"
[ "$(stat -c %s "$B/db.sql.gz")" -gt 10000 ] || { echo "バックアップが小さすぎます。中止します"; exit 1; }
cp -p "$W/wp-config.php" "$W/.htaccess" "$B/"
ls -la "$B"

say "2. 旧 WordPress を old/ に移動"
mkdir "$W/old"
cd "$W"
for f in $(ls -A | grep -v -x -e old -e new -e xmailinglist -e .well-known); do mv -- "$f" old/; done
printf '<!doctype html><meta charset="utf-8"><title>メンテナンス中</title><p style="font-family:sans-serif;padding:3em">サイトを更新しています。数分後にもう一度開いてください。</p>\n' > "$W/index.html"

say "3. /old/ の設定とパスワード"
mkdir -p "$D/htpasswd/old"
printf '%s\n' "$HTP" > "$D/htpasswd/old/.htpasswd"; chmod 644 "$D/htpasswd/old/.htpasswd"
{
  echo "AuthType Basic"
  echo "AuthName \"Sugahara Lab (old site)\""
  echo "AuthUserFile $D/htpasswd/old/.htpasswd"
  echo "Require valid-user"
  echo
  sed -e 's#RewriteBase /$#RewriteBase /old/#' -e 's#RewriteRule \. /index\.php#RewriteRule . /old/index.php#' "$B/.htaccess"
} > "$W/old/.htaccess"
sed 's/^/  | /' "$W/old/.htaccess"

say "4. WordPress のアドレスを /old に"
if [ -n "$PHP" ]; then
  "$PHP" /usr/bin/wp --path="$W/old" search-replace 'https://kit-sugahara-lab.net' 'https://kit-sugahara-lab.net/old' --skip-columns=guid --all-tables-with-prefix --report-changed-only
  "$PHP" /usr/bin/wp --path="$W/old" search-replace 'http://kit-sugahara-lab.net' 'https://kit-sugahara-lab.net/old' --skip-columns=guid --all-tables-with-prefix --report-changed-only
  "$PHP" /usr/bin/wp --path="$W/old" cache flush || true
else
  mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" -e "UPDATE ${PREFIX}options SET option_value='https://kit-sugahara-lab.net/old' WHERE option_name IN ('siteurl','home');"
fi
mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" -N -e "SELECT option_name, option_value FROM ${PREFIX}options WHERE option_name IN ('siteurl','home');"

say "5. テスト公開の /new/ を片付け"
rm -rf "$W/new"

say "6. 確認"
echo "/old/ : $(curl -s -o /dev/null -w '%{http_code}' https://kit-sugahara-lab.net/old/) (401 ならパスワード付きで OK)"
echo "RESULT: 切り替え完了。バックアップ: $B"
