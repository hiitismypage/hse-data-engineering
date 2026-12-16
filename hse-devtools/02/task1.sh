#!/bin/bash

if [ $# -ne 3 ]; then
    echo "Использование: $0 <каталог> <расширение> <мин_размер>" >&2
    echo "Пример: $0 data_archives/01/files txt 0c" >&2
    exit 1
fi

dir="$1"
ext="$2"
min_size="$3"

if [ ! -d "$dir" ]; then
    echo "Ошибка: каталог '$dir' не найден" >&2
    exit 1
fi

gfind "$dir" -type f -name "*.$ext" -size +"$min_size" \
    -printf '%s\t%TY-%Tm-%Td %TH:%TM\t%p\n' | sort -n -r