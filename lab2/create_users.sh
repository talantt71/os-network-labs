#!/bin/bash
# Создаёт пользователей и группы из файла формата: пользователь группа

file="${1:-users.txt}"

if [[ $EUID -ne 0 ]]; then
    echo "Запустите скрипт под root"
    exit 1
fi

if [[ ! -f $file ]]; then
    echo "Файл $file не найден"
    exit 1
fi

while read -r user group || [[ -n $user ]]; do
    # пропускаем пустые строки и комментарии
    [[ -z $user || $user == \#* ]] && continue

    if [[ -n $group ]] && ! getent group "$group" > /dev/null; then
        groupadd "$group" && echo "Создана группа $group"
    fi

    if id "$user" &> /dev/null; then
        echo "Пользователь $user уже существует"
    else
        useradd -m -s /bin/bash "$user" || continue
        echo "Создан пользователь $user"
    fi

    if [[ -n $group ]]; then
        usermod -aG "$group" "$user" && echo "$user добавлен в группу $group"
    fi
done < <(tr -d '\r' < "$file")
