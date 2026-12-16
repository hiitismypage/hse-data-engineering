#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 2 ]; then
    echo "Использование: $0 <csv-файл> <каталог_отчета>" >&2
    exit 1
fi

input="$1"
out_dir="$2"

if [ ! -f "$input" ]; then
    echo "Ошибка: файл '$input' не найден" >&2
    exit 1
fi

mkdir -p "$out_dir"

lines=$(wc -l < "$input" | tr -d ' ')
columns=$(head -1 "$input" | awk -F',' '{print NF}')
report="$out_dir/$(basename "$input" .csv)_report.txt"

echo "файл: $input" > "$report"
echo "строк: $lines" >> "$report"
echo "столбцов: $columns" >> "$report"

echo "отчет сохранен в $report"
cat "$report"
