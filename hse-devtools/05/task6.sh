#!/usr/bin/env bash
set -euo pipefail

if [ $# -ne 2 ]; then
    echo "Использование: $0 <каталог> <каталог_справочников>" >&2
    echo "Пример: $0 data config/dict" >&2
    exit 1
fi

dir="$1"
dict="$2"

if [ ! -d "$dir" ]; then
    echo "Ошибка: каталог '$dir' не найден" >&2
    exit 1
fi
for f in countries.conf statuses.conf; do
    if [ ! -f "$dict/$f" ]; then
        echo "Ошибка: справочник '$dict/$f' не найден" >&2
        exit 1
    fi
done

while IFS= read -r -d '' path; do
    out="clean/${path#"$dir"/}"
    mkdir -p "$(dirname "$out")"

    awk -F',' -v OFS=',' -v countries="$dict/countries.conf" -v statuses="$dict/statuses.conf" '
    BEGIN {
        while ((getline line < countries) > 0) { split(line, p, "="); country[p[1]] = p[2] }
        while ((getline line < statuses) > 0) { split(line, p, "="); status[p[1]] = p[2] }
    }
    {
        for (i = 1; i <= NF; i++) {
            v = $i
            gsub(/^[ \t]+|[ \t]+$/, "", v)
            if (NR == 1) { col[i] = v; $i = v; continue }
            if (col[i] ~ /_id$/) continue
            gsub(/[ \t]+/, " ", v)
            if (col[i] == "email") v = tolower(v)
            else if (col[i] == "country" && (tolower(v) in country)) v = country[tolower(v)]
            else if (col[i] == "status" && (tolower(v) in status)) v = status[tolower(v)]
            $i = v
        }
        print
    }' "$path" > "$out"

    echo "$path -> $out"
done < <(find "$dir" -type f -name "*.csv" ! -empty -print0 | sort -z)
