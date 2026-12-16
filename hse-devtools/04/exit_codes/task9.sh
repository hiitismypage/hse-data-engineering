#!/usr/bin/env bash

tmp_file=$(mktemp)
trap 'rm -f "$tmp_file"; echo "временный файл удален"' EXIT

echo "промежуточные данные" > "$tmp_file"
echo "создан $tmp_file"
cat "$tmp_file"
