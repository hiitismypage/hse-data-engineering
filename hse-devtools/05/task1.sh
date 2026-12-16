#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
    echo "Использование: $0 <каталог>" >&2
    echo "Пример: $0 data" >&2
    exit 1
fi

dir="$1"

if [ ! -d "$dir" ]; then
    echo "Ошибка: каталог '$dir' не найден" >&2
    exit 1
fi

mkdir -p reports
report="reports/files_report.csv"
echo "file_name,path,size_bytes,lines,modified" > "$report"

gfind "$dir" -type f -name "*.csv" ! -empty -printf '%f\t%p\t%s\t%TY-%Tm-%Td %TH:%TM\n' | sort -t$'\t' -k2 |
while IFS=$'\t' read -r name path size modified; do
    lines=$(wc -l < "$path" | tr -d ' ')
    echo "$name,$path,$size,$lines,$modified" >> "$report"
done

echo "Найдено файлов: $(( $(wc -l < "$report") - 1 )), отчет: $report"
