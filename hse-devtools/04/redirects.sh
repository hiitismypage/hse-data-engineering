#!/usr/bin/env bash

cd "$(dirname "$0")/data"

echo "Hello Bash" > output.txt
echo "Second line" >> output.txt
wc -l < output.txt
find missing.txt 2> errors.log
grep "ERROR" app.log | wc -l
ls output.txt missing.txt 1> stdout.txt 2> stderr.txt
ls output.txt missing.txt > all.txt 2>&1
ls | tee files.txt
date | tee -a events.log
awk '{print $1}' access.log | sort | uniq -c | sort -nr | head -5 | tee top_ip.txt
