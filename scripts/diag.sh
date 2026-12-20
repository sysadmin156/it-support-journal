#!/bin/bash
# diag.sh — быстрая диагностика компьютера (версия 2)

echo "=== Дата и пользователь ==="
date
whoami

echo "=== Сеть: IP-адрес ==="
ip -brief a

echo "=== Сеть: шлюз ==="
GATEWAY=$(ip route | awk '/default/ {print $3}')
echo "Найден шлюз: $GATEWAY"

echo "=== Сеть: связь с роутером ==="
ping -c 2 -W 2 "$GATEWAY"

echo "=== Сеть: выход в интернет (8.8.8.8) ==="
ping -c 2 -W 2 8.8.8.8

echo "=== Сеть: проверка DNS ==="
nslookup google.com

echo "=== Диск: свободное место на / ==="
df -h /

echo "=== Оперативная память ==="
free -h

echo "=== Служба cron ==="
systemctl is-active cron

echo ""
echo "================ ИТОГ ПРОВЕРКИ ================"

if [ -n "$GATEWAY" ] && ping -c 1 -W 2 "$GATEWAY" > /dev/null 2>&1; then
    echo "Связь с роутером ($GATEWAY): OK"
else
    echo "Связь с роутером: НЕТ СВЯЗИ"
fi

if ping -c 1 -W 2 8.8.8.8 > /dev/null 2>&1; then
    echo "Интернет по IP (8.8.8.8): OK"
else
    echo "Интернет по IP (8.8.8.8): НЕТ СВЯЗИ"
fi

if nslookup google.com > /dev/null 2>&1; then
    echo "DNS (google.com): OK"
else
    echo "DNS (google.com): ОШИБКА"
fi

