#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 2 ]; then
    echo "Использование: $0 <каталог> <файл_ключей>" >&2
    echo "Пример: $0 data config/keys.conf" >&2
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
report="reports/duplicates_report.csv"
echo "file,type,key_columns,key,count,lines" > "$report"

while IFS= read -r -d '' path; do
    name=$(basename "$path" .csv)
    table="${name%_old}"
    keys=$(grep "^$table=" "$config" | cut -d'=' -f2 || true)
    [ -n "$keys" ] || continue

    awk -F',' -v file="$path" -v keys="$keys" '
    NR == 1 {
        for (i = 1; i <= NF; i++) if (!($i in idx)) idx[$i] = i
        n = split(keys, k, ",")
        next
    }
    {
        key = ""
        for (j = 1; j <= n; j++) key = key (j > 1 ? "|" : "") $idx[k[j]]

        rows[$0]++
        row_lines[$0] = row_lines[$0] (rows[$0] > 1 ? ";" : "") NR
        row_key[$0] = key

        keys_count[key]++
        key_lines[key] = key_lines[key] (keys_count[key] > 1 ? ";" : "") NR
        if (!((key, $0) in seen)) {
            seen[key, $0] = 1
            variants[key]++
        }
    }
    END {
        cols = keys
        gsub(",", "|", cols)
        for (r in rows)
            if (rows[r] > 1) print file ",полный дубликат," cols "," row_key[r] "," rows[r] "," row_lines[r]
        for (key in keys_count)
            if (variants[key] > 1) print file ",повтор ключа," cols "," key "," keys_count[key] "," key_lines[key]
    }' "$path" >> "$report"
done < <(find "$dir" -type f -name "*.csv" ! -empty -print0 | sort -z)

echo "Найдено дубликатов: $(( $(wc -l < "$report") - 1 )), отчет: $report"
