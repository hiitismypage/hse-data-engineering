#!/bin/bash

cd "$(dirname "$0")/data"

sort users.txt
sort -r users.txt
sort -n numbers.txt
sort -nr numbers.txt
sort -u users.txt
sort -k3,3n employees.txt
sort -t',' -k3,3n employees.csv
sort -h files.txt
grep "ERROR" app.log | awk '{print $4}' | tr -d ':' | sort | uniq -c | sort -nr
awk '{print $1}' access.log | sort | uniq -c | sort -nr | head -5
