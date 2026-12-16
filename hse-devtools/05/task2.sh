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

declare -A header_of table_of headers_in_table
files=()

while IFS= read -r -d '' path; do
    name=$(basename "$path" .csv)
    table="${name%_old}"
    header=$(head -1 "$path" | tr -d '\r')
    files+=("$path")
    header_of["$path"]="$header"
    table_of["$path"]="$table"
    headers_in_table["$table"]+="$header"$'\n'
done < <(find "$dir" -type f -name "*.csv" ! -empty -print0 | sort -z)

mkdir -p reports
report="reports/schema_report.csv"
echo "file,table,columns_count,columns,problems" > "$report"

for path in "${files[@]}"; do
    header="${header_of[$path]}"
    table="${table_of[$path]}"

    count=$(echo "$header" | awk -F',' '{print NF}')
    problems=$(echo "$header" | awk -F',' '{
        for (i = 1; i <= NF; i++) {
            col = $i
            gsub(/^[ \t]+|[ \t]+$/, "", col)
            if (col == "") p = p "пустое имя столбца " i "; "
            else if (seen[col]++ == 1) p = p "повторяется столбец " col "; "
        }
        print p
    }')

    variants=$(printf '%s' "${headers_in_table[$table]}" | sort -u | wc -l | tr -d ' ')
    if [ "$variants" -gt 1 ]; then
        for other in "${files[@]}"; do
            if [ "$other" != "$path" ] && [ "${table_of[$other]}" = "$table" ] && [ "${header_of[$other]}" != "$header" ]; then
                problems+="схема отличается от $other; "
            fi
        done
    fi

    problems="${problems%; }"
    echo "$path,$table,$count,${header//,/;},${problems:-нет}" >> "$report"
done

echo "Проверено файлов: ${#files[@]}, отчет: $report"
