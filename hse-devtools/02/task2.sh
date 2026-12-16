#!/bin/bash
set -euo pipefail

# Организатор Downloads
# Использование: ./task2.sh <каталог>
# Пример:        ./task2.sh data_archives/02/files

# 1. Проверяем аргумент
dir="${1:-}"
if [ -z "$dir" ]; then
    echo "Использование: $0 <каталог>" >&2
    exit 1
fi
if [ ! -d "$dir" ]; then
    echo "Ошибка: каталог '$dir' не найден" >&2
    exit 1
fi

# 2. Перебираем всё, что лежит в каталоге (без вложенных папок)
for path in "$dir"/*; do
    # пропускаем всё, что не обычный файл (папки, пустой glob)
    [ -f "$path" ] || continue

    name=$(basename "$path")

    # 3. Достаём расширение и приводим к нижнему регистру
    if [[ "$name" == *.* ]]; then
        ext="${name##*.}"
        ext=$(echo "$ext" | tr '[:upper:]' '[:lower:]')
    else
        ext=""
    fi

    # 4. Выбираем папку по расширению
    case "$ext" in
        jpg|jpeg|png|gif|bmp|svg|webp|heic)
            target="images" ;;
        zip|tar|gz|tgz|bz2|xz|rar|7z)
            target="archives" ;;
        pdf|doc|docx|txt|odt|rtf|xls|xlsx|csv|ppt|pptx|md)
            target="documents" ;;
        *)
            target="other" ;;
    esac

    mkdir -p "$dir/$target"
    dest="$dir/$target/$name"

    # 5. Если файл с таким именем уже есть - подбираем свободное имя: name_1.ext, name_2.ext ...
    if [ -e "$dest" ]; then
        if [[ "$name" == *.* ]]; then
            base="${name%.*}"
            suffix=".${name##*.}"
        else
            base="$name"
            suffix=""
        fi
        i=1
        while [ -e "$dir/$target/${base}_${i}${suffix}" ]; do
            i=$((i + 1))
        done
        dest="$dir/$target/${base}_${i}${suffix}"
    fi

    # 6. Перемещаем (-n - дополнительная страховка: никогда не перезаписывать)
    mv -n "$path" "$dest"
    echo "$name -> $target/$(basename "$dest")"
done