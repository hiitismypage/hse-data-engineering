#!/bin/bash

cd "$(dirname "$0")/data"

grep "ERROR" app.log
grep -i "error" app.log
grep -n "ERROR" app.log
grep -c "ERROR" app.log
grep -v "DEBUG" app.log
grep -E "ERROR|WARN" app.log
grep -iw "error" app.log
grep -rn "ERROR" logs
grep -rn --include="*.log" "ERROR" logs
grep -oE "([0-9]{1,3}\.){3}[0-9]{1,3}" access.log
