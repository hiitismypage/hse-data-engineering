#!/bin/bash

cd "$(dirname "$0")/data"

uniq users.txt
sort users.txt | uniq
sort users.txt | uniq -c
sort users.txt | uniq -d
sort users.txt | uniq -u
sort -f users.txt | uniq -i
sort users.txt | uniq -c | sort -nr
sort users.txt | uniq -c | sort -nr | head -5
awk '{print $1}' access.log | sort | uniq -c
grep "ERROR" access.log | awk '{print $1}' | sort | uniq -c | sort -nr | head -5
