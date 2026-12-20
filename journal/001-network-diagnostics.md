# Диагностика сети: проверка, что всё работает

## Что я делал
Я решил пошагово проверить сеть на своём домашнем компьютере с Linux, чтобы на практике разобраться, как идут данные от ПК в интернет, и увидеть, как выглядит нормальная работа сети, когда всё исправно.

## Диагностика

### 1. IP-адрес и сетевая карта
* **Команда:** `ip a`
* **Вывод терминала:**
```text
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536 qdisc noqueue state UNKNOWN group default qlen 1000
    link/loopback 00:00:00:00:00:00 brd 00:00:00:00:00:00
    inet 127.0.0.1/8 scope host lo
       valid_lft forever preferred_lft forever
    inet6 ::1/128 scope host noprefixroute 
       valid_lft forever preferred_lft forever
2: enp3s0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc fq_codel state UP group default qlen 1000
    link/ether xx:xx:xx:xx:xx:xx  brd ff:ff:ff:ff:ff:ff
    altname enxac9e17b46af8
    inet 192.168.31.247/24 brd 192.168.31.255 scope global dynamic noprefixroute enp3s0
       valid_lft 28550sec preferred_lft 28550sec
```
* **Что увидел:** Сетевая карта `enp3s0` включена (`state UP`). У неё есть внутренний адрес `192.168.31.247/24`.
* **Что это значит:** Кабель подключен, сетевая карта работает, и домашний роутер автоматически выдал моему компьютеру локальный адрес (подсеть `192.168.31.x` — это как раз сеть моего роутера).

### 2. Адрес роутера (шлюз)
* **Команда:** `ip route`
* **Вывод терминала:**
```text
default via 192.168.31.1 dev enp3s0 proto dhcp src 192.168.31.247 metric 100 
192.168.31.0/24 dev enp3s0 proto kernel scope link src 192.168.31.247 metric 100
```
* **Что увидел:** Строку `default via 192.168.31.1 dev enp3s0`.
* **Что это значит:** Если компьютер обращается к устройству не из домашней сети 192.168.31.0/24 (то есть к любому внешнему IP-адресу в интернете), он отправляет эти пакеты через роутер 192.168.31.1.

### 3. Связь с роутером
* **Команда:** `ping -c 4 192.168.31.1`
* **Вывод терминала:**
```text
PING 192.168.31.1 (192.168.31.1) 56(84) bytes of data.
64 bytes from 192.168.31.1: icmp_seq=1 ttl=64 time=0.400 ms
64 bytes from 192.168.31.1: icmp_seq=2 ttl=64 time=0.392 ms
64 bytes from 192.168.31.1: icmp_seq=3 ttl=64 time=0.903 ms
64 bytes from 192.168.31.1: icmp_seq=4 ttl=64 time=0.383 ms

--- 192.168.31.1 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3109ms
rtt min/avg/max/mdev = 0.383/0.519/0.903/0.221 ms
```
* **Что увидел:** Отправил 4 тестовых пакета на роутер — все 4 вернулись обратно (`0% packet loss`), ответ пришёл очень быстро (меньше чем за 1 миллисекунду, в среднем `0.519 ms`).
* **Что это значит:** Провод и связь между компьютером и роутером в полном порядке, сигнал не пропадает.

### 4. Выход в интернет по IP-адресу
* **Команда:** `ping -c 4 8.8.8.8`
* **Вывод терминала:**
```text
PING 8.8.8.8 (8.8.8.8) 56(84) bytes of data.
64 bytes from 8.8.8.8: icmp_seq=1 ttl=118 time=23.3 ms
64 bytes from 8.8.8.8: icmp_seq=2 ttl=118 time=23.5 ms
64 bytes from 8.8.8.8: icmp_seq=3 ttl=118 time=23.5 ms
64 bytes from 8.8.8.8: icmp_seq=4 ttl=118 time=23.5 ms

--- 8.8.8.8 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3005ms
rtt min/avg/max/mdev = 23.333/23.439/23.487/0.061 ms
```
* **Что увидел:** Все 4 пакета дошли до внешнего сервера Google (`8.8.8.8`) без потерь, задержка около `23.4 ms`.
* **Что это значит:** Мой роутер выпускает компьютер в большой интернет, и у провайдера связь тоже работает.

### 5. Проверка DNS (находится ли IP-адрес по имени)
* **Команды:** `ping -c 4 google.com` и `nslookup google.com`
* **Вывод терминала:**
```text
PING google.com (142.250.109.138) 56(84) bytes of data.
64 bytes from zr-in-f138.1e100.net (142.250.109.138): icmp_seq=1 ttl=108 time=39.6 ms
64 bytes from zr-in-f138.1e100.net (142.250.109.138): icmp_seq=2 ttl=108 time=39.4 ms
64 bytes from zr-in-f138.1e100.net (142.250.109.138): icmp_seq=3 ttl=108 time=39.5 ms
64 bytes from zr-in-f138.1e100.net (142.250.109.138): icmp_seq=4 ttl=108 time=39.5 ms

--- google.com ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3005ms
rtt min/avg/max/mdev = 39.439/39.487/39.565/0.049 ms
```
```text
Server:		127.0.0.53
Address:	127.0.0.53#53

Non-authoritative answer:
Name:	google.com
Address: 142.250.109.138
Name:	google.com
Address: 142.250.109.139
Name:	google.com
Address: 142.250.109.113
Name:	google.com
Address: 142.250.109.102
Name:	google.com
Address: 142.250.109.100
Name:	google.com
Address: 142.250.109.101
Name:	google.com
Address: 2a00:1450:4025:800::8b
Name:	google.com
Address: 2a00:1450:4025:800::71
Name:	google.com
Address: 2a00:1450:4025:800::64
Name:	google.com
Address: 2a00:1450:4025:800::65
```
* **Что увидел:** Команда `nslookup` показала реальные IP-адреса сайта `google.com` (например, `142.250.109.138`), а `ping google.com` прошёл без потерь.
* **Что это значит:** Система DNS работает нормально — компьютер сам находит IP-адрес нужного сайта по его обычному названию.

## Что я понял
Я понял, что проверять сеть удобно по шагам — от ближнего к дальнему: сначала смотрим свой компьютер и кабель (`ip a`), потом проверяем роутер (`ip route` и `ping` роутера), затем выход в интернет по цифрам (`ping 8.8.8.8`) и в конце — работу названий сайтов (`nslookup` и `ping google.com`). Если где-то на этом пути пакеты перестанут доходить, я сразу пойму, на каком именно участке случилась поломка.
