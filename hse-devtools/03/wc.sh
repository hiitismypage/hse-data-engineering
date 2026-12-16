#!/bin/bash

cd "$(dirname "$0")/data"

wc -l app.log
wc -w article.txt
wc -c data.txt
wc -m text.txt
wc -l app.log error.log access.log
grep "ERROR" app.log | wc -l
sort users.txt | uniq | wc -l
find . -type f | wc -l
find logs -type f -name "*.log" | wc -l
grep -r --include="*.log" "ERROR" logs | wc -l
