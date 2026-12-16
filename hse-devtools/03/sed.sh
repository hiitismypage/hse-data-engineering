#!/bin/bash

cd "$(dirname "$0")/data"

sed 's/localhost/127.0.0.1/' config.txt
sed 's/ERROR/CRITICAL/g' config.txt
sed '/DEBUG/d' app.log
sed -n '/ERROR/p' app.log
sed -n '10,20p' app.log
sed '/^$/d' data.txt
sed '/^#/d' data.txt
sed -i '' 's/^PORT=8080$/PORT=9090/' config.conf && grep PORT config.conf
sed 's/^[[:space:]]*//' data.txt
sed -e '/^[[:space:]]*#/d' -e '/^[[:space:]]*$/d' config.conf > clean.conf && cat clean.conf
