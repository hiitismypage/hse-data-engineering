#!/usr/bin/env bash

if [ $# -ne 1 ]; then
    echo "Использование: $0 <файл>" >&2
    exit 1
fi

if [ ! -f "$1" ]; then
    echo "Ошибка: файл '$1' не найден" >&2
    exit 1
fi

echo "файл '$1' найден"
