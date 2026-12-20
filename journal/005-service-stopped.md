# Диагностика служб в Linux: служба остановилась (`cron`)

## Симптом
Типичное обращение: «фоновая служба перестала работать, задачи по расписанию не запускаются».

## Что я делал
Я проверил, как выглядит работающая служба `cron` в норме, затем вручную остановил её, посмотрел, что показывают статус и журнал логов при остановке, и снова запустил службу.

## Диагностика

### 1. Как выглядит служба в норме
* **Команды:** `systemctl status cron`, `systemctl is-active cron`, `systemctl is-enabled cron`
* **Вывод терминала:**
```text
$ systemctl status cron
● cron.service - Regular background program processing daemon
     Loaded: loaded (/usr/lib/systemd/system/cron.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-12-20 07:56:40 EET; 8h ago
   Main PID: 1424 (cron)

$ systemctl is-active cron
active

$ systemctl is-enabled cron
enabled
```
* **Что увидел и что это значит:**
  * `active (running)` и `active` — служба прямо сейчас запущена и работает в фоне (у неё есть свой процесс `PID 1424`).
  * `enabled` — служба добавлена в автозагрузку и запустится сама после перезагрузки компьютера.

### 2. Остановка службы (имитация сбоя)
* **Команда:** `sudo systemctl stop cron`
* **Что сделал:** Остановил планировщик задач `cron`.

### 3. Проверка состояния и логов после остановки
* **Команды:** `systemctl status cron`, `systemctl is-active cron`, `journalctl -u cron -n 20`
* **Вывод терминала:**
```text
$ systemctl status cron
○ cron.service - Regular background program processing daemon
     Loaded: loaded (/usr/lib/systemd/system/cron.service; enabled; preset: enabled)
     Active: inactive (dead) since Sun 2026-12-20 16:20:59 EET; 17s ago
    Process: 1424 ExecStart=/usr/sbin/cron -f -P $EXTRA_OPTS (code=killed, signal=TERM)
   Main PID: 1424 (code=killed, signal=TERM)

$ systemctl is-active cron
inactive

$ journalctl -u cron -n 20
...
Dec 20 16:20:59 sysad-All-Series systemd[1]: Stopping cron.service - Regular background program processing daemon...
Dec 20 16:20:59 sysad-All-Series systemd[1]: cron.service: Deactivated successfully.
Dec 20 16:20:59 sysad-All-Series systemd[1]: Stopped cron.service - Regular background program processing daemon.
```
* **Что увидел:**
  * В статусе кружок стал пустым (`○`), а вместо `active (running)` появилось `Active: inactive (dead)` (`is-active` выдал `inactive`).
  * В строчке `Main PID` видно `code=killed, signal=TERM` — процессу отправили стандартный сигнал завершения.
  * В логе `journalctl -u cron -n 20` в `16:20:59` записано `Stopping cron.service...` и `Stopped cron.service` (службу аккуратно остановили, а не она сама упала с критической ошибкой).

## Причина и решение
* **Причина:** Служба `cron` была остановлена (`inactive (dead)`), поэтому фоновые задачи не выполнялись.
* **Как решил:** Запустил службу заново командой `sudo systemctl start cron` и проверил статус:
```text
$ sudo systemctl start cron
$ systemctl status cron
● cron.service - Regular background program processing daemon
     Loaded: loaded (/usr/lib/systemd/system/cron.service; enabled; preset: enabled)
     Active: active (running) since Sun 2026-12-20 16:21:46 EET; 14ms ago
   Main PID: 26288 (cron)
```
* **Результат:** Служба снова в состоянии `active (running)`, появился новый номер процесса (`PID 26288`).

## Что я понял
Если пользователь или мониторинг жалуется, что «сервис не отвечает», в Linux первым делом проверяем его через `systemctl status <имя_службы>` и смотрим последние строки логов через `journalctl -u <имя_службы> -n 20`. По логу сразу видно, остановил ли службу кто-то вручную (`Deactivated successfully`) или она упала сама из-за ошибки.
