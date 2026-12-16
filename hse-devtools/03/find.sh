#!/bin/bash

cd "$(dirname "$0")/data"

find . -type f
find . -type f -name "*.log"
find . -type f -iname "*.log"
find . -type f -size +10M
find . -type f -name "*.log" -mtime -7
find . -type f \( -name "*.csv" -o -name "*.json" \)
find . -type f -name "*.log" ! -name "debug*"
find . -type f -name "*.log" -size +5M -mtime -3
find . -type f -name "*.tmp" -mtime +30 -delete
find . -type f -name "*.log" -size +10M -exec du -h {} +
