#!/usr/bin/env bash

cd "$(dirname "$0")/data"

hello() {
    echo "Hello Bash"
}
hello

greet() {
    echo "Привет, $1!"
}
greet "Анна"

add() {
    echo $(( $1 + $2 ))
}
add 3 5

square() {
    local result=$(( $1 * $1 ))
    echo "$result"
}
square 4

file_exists() {
    if [[ -f "$1" ]]; then
        return 0
    fi
    return 1
}
file_exists app.log && echo "app.log найден"
file_exists missing.txt || echo "missing.txt не найден"

check_dir() {
    if [ -d "$1" ]; then
        echo "$1: каталог существует"
    else
        echo "$1: каталога нет"
    fi
}
check_dir logs
check_dir backup

count_lines() {
    wc -l < "$1" | tr -d ' '
}
count_lines app.log

find_files() {
    find "$1" -type f -name "*.$2"
}
find_files logs log

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> script.log
}
log "скрипт запущен"
tail -1 script.log

count_level() {
    grep -c "$2" "$1"
}
count_level app.log ERROR
count_level app.log WARN
