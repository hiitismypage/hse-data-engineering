#!/usr/bin/env bash

cd "$(dirname "$0")/data"

awk '{print $1}' employees.txt
awk '{print $1, $3}' employees.txt
awk '$3 > 100000' employees.txt
awk -F',' '{print $1, $2}' employees.csv
awk '{print NR, $0}' employees.txt
awk '$2 == "IT" {count++} END {print count}' employees.txt
awk '{sum += $3} END {print sum}' employees.txt
awk '{sum += $3} END {print sum / NR}' employees.txt
awk '$3 > max {max = $3; name = $1} END {print name, max}' employees.txt
awk '{count[$2]++} END {for (dep in count) print dep, count[dep]}' employees.txt
