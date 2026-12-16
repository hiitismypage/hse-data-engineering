#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 2 ]; then
    echo "Использование: $0 <каталог> <файл_обязательных_полей>" >&2
    echo "Пример: $0 clean config/required_fields.conf" >&2
    exit 1
fi

dir="$1"
config="$2"

if [ ! -d "$dir" ]; then
    echo "Ошибка: каталог '$dir' не найден" >&2
    exit 1
fi
if [ ! -f "$config" ]; then
    echo "Ошибка: файл '$config' не найден" >&2
    exit 1
fi

mkdir -p reports
report="reports/null_report.csv"
echo "file,column,missing,required" > "$report"

while IFS= read -r -d '' path; do
    name=$(basename "$path" .csv)
    table="${name%_old}"
    fields=$(grep "^$table=" "$config" | cut -d'=' -f2 || true)
    out="clean/${path#"$dir"/}"
    mkdir -p "$(dirname "$out")"
    tmp=$(mktemp)

    awk -F',' -v OFS=',' -v file="$path" -v fields="$fields" -v report="$report" '
    BEGIN {
        n = split(fields, req, ",")
        for (j = 1; j <= n; j++) is_required[req[j]] = 1
    }
    NR == 1 {
        for (i = 1; i <= NF; i++) { col[i] = $i; missing[i] = 0 }
        cols = NF
        print
        next
    }
    {
        for (i = 1; i <= NF; i++) {
            v = $i
            gsub(/^[ \t]+|[ \t]+$/, "", v)
            u = toupper(v)
            if (v == "" || u == "NULL" || u == "N/A" || u == "NA") {
                missing[i]++
                $i = (col[i] in is_required) ? "NULL" : ""
            }
        }
        print
    }
    END {
        for (i = 1; i <= cols; i++)
            print file "," col[i] "," missing[i] "," ((col[i] in is_required) ? "да" : "нет") >> report
    }' "$path" > "$tmp"

    mv "$tmp" "$out"
done < <(find "$dir" -type f -name "*.csv" ! -empty -print0 | sort -z)

echo "Очищенные файлы: clean/, отчет: $report"
