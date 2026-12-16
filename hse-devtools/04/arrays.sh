#!/usr/bin/env bash

cd "$(dirname "$0")/data"

servers=(web db cache)
echo "${servers[0]}"

echo "${servers[@]}"

echo "${#servers[@]}"

servers+=(backup)
echo "${servers[@]}"

for server in "${servers[@]}"; do
    echo "Server: $server"
done

for server in "${servers[@]}"; do
    if [[ "$server" == "db" ]]; then
        echo "db есть в массиве"
    fi
done

numbers=(12 75 30 98 51 4)
for n in "${numbers[@]}"; do
    if [ "$n" -gt 50 ]; then
        echo "$n"
    fi
done

sum=0
for n in "${numbers[@]}"; do
    (( sum += n ))
done
echo "$sum"

mapfile -d '' logs < <(find . -type f -name "*.log" -print0)
printf '%s\n' "${logs[@]}"

mapfile -t users < <(sort -u users.txt)
echo "${users[@]}"
