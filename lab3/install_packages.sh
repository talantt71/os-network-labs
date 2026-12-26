#!/bin/bash
if [[ $EUID -ne 0 ]]; then
    echo "Запустите скрипт под root"
    exit 1
fi

apt-get update && apt-get install -y vim curl net-tools apache2
