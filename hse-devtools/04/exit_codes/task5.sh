#!/usr/bin/env bash

cd "$(dirname "$0")/../data"

cp missing.txt reports/ 2> /dev/null || echo "Ошибка: не удалось скопировать missing.txt"
