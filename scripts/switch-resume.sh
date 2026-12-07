#!/bin/bash
# 本番切り替えの続き(旧 WordPress の old/ への移動・バックアップ・パスワードが済んだあと)
set -euo pipefail
D=~/kit-sugahara-lab.net
W=$D/public_html
say() { echo "--- $*"; }

[ -f "$W/old/wp-config.php" ] && [ ! -f "$W/wp-config.php" ] || { echo "old/ への移動が済んでいません"; exit 1; }
C="$W/old/wp-config.php"
cfg() { sed -n "s/.*define( *['\"]$1['\"] *, *['\"]\(.*\)['\"] *).*/\1/p" "$C" | head -1; }
DB_NAME=$(cfg DB_NAME); DB_USER=$(cfg DB_USER); DB_PASSWORD=$(cfg DB_PASSWORD); DB_HOST=$(cfg DB_HOST)
PREFIX=$(sed -n "s/^\$table_prefix *= *['\"]\(.*\)['\"].*/\1/p" "$C" | head -1)
q() { mysql -h "$DB_HOST" -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" -N -e "$1"; }

say "WordPress のアドレス"
q "UPDATE ${PREFIX}options SET option_value='https://kit-sugahara-lab.net/old' WHERE option_name IN ('siteurl','home');"
q "SELECT option_name, option_value FROM ${PREFIX}options WHERE option_name IN ('siteurl','home');"
echo "本文中の旧アドレスの残り: $(q "SELECT COUNT(*) FROM ${PREFIX}posts WHERE post_content LIKE '%kit-sugahara-lab.net/wp-content%';") 件"

say "バックアップ"
ls -la "$D"/backup-*/

say "/old/ の設定"
head -5 "$W/old/.htaccess"; ls -la "$D/htpasswd/old/"

say "テスト公開の /new/ を片付け"
rm -rf "$W/new"
ls -A "$W"

echo "/old/ : $(curl -s -o /dev/null -w '%{http_code}' https://kit-sugahara-lab.net/old/) (401 ならパスワード付きで OK)"
echo "RESULT: 切り替え(続き)完了"
