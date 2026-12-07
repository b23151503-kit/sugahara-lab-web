#!/bin/bash
# /old/ の修正: 親(新サイト)の DirectoryIndex index.html を引き継いで index.php が開かれないのを直す
set -euo pipefail
W=~/kit-sugahara-lab.net/public_html
F=$W/old/.htaccess
grep -q '^DirectoryIndex' "$F" || sed -i '1i DirectoryIndex index.php index.html' "$F"
head -8 "$F"
echo "/old/ (パスワードなし): $(curl -s -o /dev/null -w '%{http_code}' https://kit-sugahara-lab.net/old/)"
echo "RESULT: /old/ を修正"
