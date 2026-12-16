#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 2 ]; then
    echo "Использование: $0 <каталог> <файл_обязательных_полей>" >&2
    echo "Пример: $0 data config/required_fields.conf" >&2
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
report="reports/required_fields_report.csv"
echo "file,line,field,problem" > "$report"

while IFS= read -r -d '' path; do
    name=$(basename "$path" .csv)
    table="${name%_old}"
    fields=$(grep "^$table=" "$config" | cut -d'=' -f2 || true)
    [ -n "$fields" ] || continue

    awk -F',' -v file="$path" -v fields="$fields" '
    NR == 1 {
        for (i = 1; i <= NF; i++) if (!($i in idx)) idx[$i] = i
        n = split(fields, req, ",")
        for (j = 1; j <= n; j++)
            if (!(req[j] in idx)) print file ",1," req[j] ",нет столбца"
        next
    }
    {
        for (j = 1; j <= n; j++) {
            if (!(req[j] in idx)) continue
            v = $idx[req[j]]
            gsub(/^[ \t]+|[ \t]+$/, "", v)
            if (v == "") print file "," NR "," req[j] ",пустое значение"
            else if (toupper(v) == "NULL") print file "," NR "," req[j] ",NULL"
        }
    }' "$path" >> "$report"
done < <(find "$dir" -type f -name "*.csv" ! -empty -print0 | sort -z)

echo "Нарушений: $(( $(wc -l < "$report") - 1 )), отчет: $report"
