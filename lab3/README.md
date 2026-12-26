# Лабораторная работа №3. Пакеты, системные сервисы и настройка сети

## Цель работы

Научиться управлять пакетами и системными сервисами в Debian, настраивать сеть и диагностировать сетевые проблемы.

## 1. Управление пакетами

В `/etc/apt/sources.list` добавлены официальные репозитории и зеркало Яндекса:

```
# Официальные репозитории
deb http://deb.debian.org/debian trixie main contrib non-free-firmware
deb http://deb.debian.org/debian trixie-updates main contrib non-free-firmware
deb http://security.debian.org/debian-security trixie-security main contrib non-free-firmware

# Зеркало
deb http://mirror.yandex.ru/debian trixie main contrib non-free-firmware
deb http://mirror.yandex.ru/debian trixie-updates main contrib non-free-firmware
```

![sources.list](images/12-sources-list.png)

![apt-get update](images/01-apt-update.png)

Скрипт [`install_packages.sh`](install_packages.sh) устанавливает `vim`, `curl`, `net-tools` и `apache2`.

![Скрипт установки](images/02-script.png)

![Установленные пакеты](images/03-dpkg.png)

## 2. Системные сервисы

```bash
systemctl enable --now apache2 ssh
```

Веб-сервер Apache доступен с основного компьютера (проверка выполнена до назначения статического адреса).

![Страница Apache](images/04-apache-page.png)

Обе службы запущены (`active`) и добавлены в автозагрузку (`enabled`).

![Статус Apache и SSH](images/13-status.png)

| Команда | Назначение |
|---|---|
| `systemctl start` / `stop` | запустить или остановить службу сейчас |
| `systemctl enable` / `disable` | включить или отключить автозапуск |
| `systemctl status` | подробное состояние службы |
| `systemctl is-active` / `is-enabled` | краткая проверка запуска и автозапуска |

Ежедневный перезапуск Apache в 03:00 настроен в `crontab` пользователя root:

```
0 3 * * * /usr/bin/systemctl restart apache2
```

![systemctl и cron](images/05-systemctl-cron.png)

## 3. Конфигурация сети

Интерфейсу `enp0s3` назначен статический адрес `192.168.0.200/24`, шлюз `192.168.0.1`.

![Файл interfaces и ip a](images/06-interfaces.png)

![ifconfig](images/07-ifconfig.png)

Проверены адрес интерфейса, доступ в интернет и работа DNS.

![ping](images/08-ping.png)

## 4. Диагностика сети

| Команда | Что показывает | Пример |
|---|---|---|
| `traceroute` | маршрутизаторы на пути до узла и задержку до каждого | `traceroute -I deb.debian.org` |
| `netstat` | соединения, порты и маршруты (утилита из `net-tools`) | `netstat -tulpn` |
| `ss` | соединения и порты, современная замена `netstat` | `ss -tulpn`, `ss -tn` |

Ключ `-I` заставляет `traceroute` использовать ICMP. Без него ответы от узла назначения не приходили. Строки `* * *` означают, что промежуточный узел не ответил. Один из адресов провайдера на скриншоте скрыт.

![traceroute](images/09-traceroute.png)

Порт 22 слушает `sshd`, порт 80 — `apache2`.

![netstat и ss](images/10-netstat-ss.png)

Состояние `ESTAB` показывает установленное SSH-соединение.

![Установленное соединение](images/11-ss-estab.png)

## Вывод

Настроены репозитории, установлены пакеты и написан скрипт установки. Настроены автозапуск сервисов и ежедневный перезапуск Apache. Назначен статический IP-адрес, сеть проверена средствами диагностики.
