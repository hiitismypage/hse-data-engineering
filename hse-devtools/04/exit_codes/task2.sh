#!/usr/bin/env bash

cd "$(dirname "$0")/../data"

if ls missing.txt 2> /dev/null; then
    echo "файл найден"
else
    echo "Ошибка: файла missing.txt нет"
fi
