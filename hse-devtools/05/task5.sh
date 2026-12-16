#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 1 ]; then
    echo "Использование: $0 <каталог>" >&2
    echo "Пример: $0 data" >&2
    exit 1
fi

dir="$1"
required="reports/required_fields_report.csv"
duplicates="reports/duplicates_report.csv"

if [ ! -d "$dir" ]; then
    echo "Ошибка: каталог '$dir' не найден" >&2
    exit 1
fi
if [ ! -f "$required" ] || [ ! -f "$duplicates" ]; then
    echo "Ошибка: нет отчетов $required и $duplicates, сначала запустите task3.sh и task4.sh" >&2
    exit 1
fi

report="reports/quality_report.csv"
echo "file,total_records,problem_rows,valid_records,empty_or_null,missing_columns,duplicates,quality_pct" > "$report"

while IFS= read -r -d '' path; do
    total=$(( $(wc -l < "$path") - 1 ))

    empty_or_null=$(awk -F',' -v f="$path" '$1 == f && $4 != "нет столбца"' "$required" | wc -l | tr -d ' ')
    missing_columns=$(awk -F',' -v f="$path" '$1 == f && $4 == "нет столбца"' "$required" | wc -l | tr -d ' ')
    dups=$(awk -F',' -v f="$path" '$1 == f' "$duplicates" | wc -l | tr -d ' ')

    if [ "$missing_columns" -gt 0 ]; then
        problem_rows=$total
    else
        problem_rows=$( {
            awk -F',' -v f="$path" '$1 == f {print $2}' "$required"
            awk -F',' -v f="$path" '$1 == f {n = split($6, l, ";"); for (i = 2; i <= n; i++) print l[i]}' "$duplicates"
        } | sort -u | wc -l | tr -d ' ')
    fi

    valid=$(( total - problem_rows ))
    quality=$(awk -v v="$valid" -v t="$total" 'BEGIN {printf "%.1f", t ? v * 100 / t : 0}')

    echo "$path,$total,$problem_rows,$valid,$empty_or_null,$missing_columns,$dups,$quality" >> "$report"
done < <(find "$dir" -type f -name "*.csv" ! -empty -print0 | sort -z)

column -t -s',' "$report"
