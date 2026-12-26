# Лабораторная работа №2. Управление системой и пользователями

## Цель работы

Научиться управлять пользователями, группами и правами доступа в Debian и автоматизировать создание учётных записей.

## 1. Создание пользователей и групп

```bash
useradd -m -s /bin/bash admin
useradd -m -s /bin/bash user1
useradd -m -s /bin/bash user2
passwd admin
passwd user1
passwd user2
groupadd developers
groupadd testers
usermod -aG developers user1
usermod -aG testers user2
```

`user1` добавлен в группу `developers`, `user2` — в группу `testers`.

![Пользователи и группы](images/01-users-groups.png)

## 2. Настройка прав доступа

```bash
mkdir /home/admin/data /home/admin/logs
chown admin:admin /home/admin/data
chmod 755 /home/admin/data
chown admin:developers /home/admin/logs
chmod 2770 /home/admin/logs
chmod 711 /home/admin
```

| Каталог | Владелец и группа | Права | Кто имеет доступ |
|---|---|---|---|
| `data` | `admin:admin` | `755` | изменяет только `admin`, остальные читают |
| `logs` | `admin:developers` | `2770` | читают и пишут `admin` и `developers` |

Бит setgid (`2`) передаёт новым файлам группу каталога. Права `711` на `/home/admin` позволяют пройти во вложенные каталоги, не видя списка файлов. Пользователь `root` имеет доступ независимо от этих прав.

![Проверка прав доступа](images/02-permissions.png)

## 3. Команды для работы с пользователями

| Команда | Назначение |
|---|---|
| `useradd` | создать пользователя |
| `usermod` | изменить пользователя |
| `groupadd` | создать группу |
| `passwd` | задать пароль, заблокировать учётную запись |
| `chown` | сменить владельца и группу файла |
| `chmod` | сменить права доступа |

Смена пароля `user1` и блокировка `user2`:

```bash
passwd user1
usermod -L -e 1 user2
passwd -S user2
chage -l user2
```

Ключ `-L` блокирует пароль, `-e 1` делает учётную запись просроченной.

![Смена пароля и блокировка](images/03-passwd-lock.png)

## 4. Мониторинг активности пользователей

| Команда | Что показывает | Примеры |
|---|---|---|
| `who` | кто сейчас в системе, с какого терминала и откуда | `who`, `who -b` |
| `w` | то же, плюс нагрузку, время простоя и текущую команду | `w`, `w user1` |
| `last` | историю входов и перезагрузок | `last -n 10`, `last user1`, `last reboot` |

В Debian 13 команда `last` поставляется пакетом `wtmpdb`:

```bash
apt-get install wtmpdb libpam-wtmpdb
```

Проверка выполнена из двух SSH-сессий: `vmuser` и `user1`.

![Вывод who, w и last](images/04-monitoring.png)

## 5. Автоматизация управления пользователями

Скрипт [`create_users.sh`](create_users.sh) читает файл [`users.txt`](users.txt), где в каждой строке указаны пользователь и группа. Отсутствующие группы и пользователи создаются, существующие пользователи повторно не создаются. Пароли скрипт не задаёт.

```
dev1 developers
dev2 developers
tester1 testers
```

![Код скрипта](images/05-script.png)

```bash
chmod +x create_users.sh
./create_users.sh users.txt
```

![Запуск и проверка](images/06-script-run.png)

При повторном запуске пользователи не создаются заново.

![Повторный запуск](images/07-script-rerun.png)

## Вывод

Созданы пользователи и группы, настроены и проверены права доступа к каталогам. Изменён пароль `user1`, заблокирована учётная запись `user2`. Изучены команды мониторинга и написан скрипт для создания пользователей из файла.
