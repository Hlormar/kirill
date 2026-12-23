# Практическое занятие №16. Администрирование PostgreSQL

Работа выполнена в PostgreSQL 18.7 на отдельной копии базы магазина. Исходный дамп взят из [ПЗ №11–12](https://github.com/Hlormar/kirill/blob/96e80ec19affd51445688fbf95fe496393f18f1f/%D0%9F%D0%97_11_12/database.sql), где используется база из ПЗ №7–8.

## Запуск

Скачайте исходный `database.sql` по ссылке выше. Выполните команды из корня репозитория в PowerShell. Для `psql`, `createdb` и `pg_restore` нужен каталог `bin` PostgreSQL в `PATH`. Для аутентификации используйте файл `pgpass.conf` или переменную `PGPASSWORD`.

```powershell
$env:PGHOST = '127.0.0.1'
$env:PGPORT = '55416' # Укажите порт своего PostgreSQL
$env:PGUSER = 'postgres'

createdb trbd16_shop
psql -X -v ON_ERROR_STOP=1 -d trbd16_shop -f database.sql
psql -X -d trbd16_shop -f sql/01_roles_and_schema.sql
psql -X -d trbd16_shop -f sql/02_verify_roles.sql
psql -X -d trbd16_shop -f sql/03_statistics_settings.sql
psql -X -d trbd16_shop -f sql/04_statistics.sql

$pgBin = Split-Path (Get-Command pg_dump.exe).Source
$backup = .\scripts\backup.ps1 -PgBin $pgBin -Port $env:PGPORT
createdb trbd16_restore_check
pg_restore --single-transaction --exit-on-error -d trbd16_restore_check (Join-Path $backup 'database.dump')
psql -X -d trbd16_restore_check -f sql/05_restore_check.sql
```

Скрипт создания ролей рассчитан на первый запуск в учебном кластере. SQL-проверка меняет текущую роль через `SET SESSION AUTHORIZATION`, а тестовые изменения откатываются. Статистика после настройки собирается в новом подключении. Для проверки `VACUUM` используется временная копия таблицы `product`.

## Резервное копирование

- PowerShell-скрипт сохраняет схему, полный custom-архив, SQL-дамп таблицы `product` и directory-архив с отдельным файлом данных для каждой таблицы. Для регулярного запуска можно вызывать тот же скрипт из Планировщика заданий Windows.
- При выполнении по SSH команда `pg_dump` отработала на локальном тестовом SSH-сервере. Полный архив получен по SSH-каналу. На обычном SSH-сервере с PostgreSQL можно использовать `ssh backup@server "pg_dump -Fc -d trbd16_shop -f trbd16_shop.dump"`.
- В pgAdmin 4 выберите `trbd16_shop` → **Backup...** → **Custom**, задайте имя архива и запустите резервирование.

Файлы дампов сохраняются локально в `backups/`. Каталог `evidence/` содержит журналы проверок и снимок успешного резервного копирования в pgAdmin.
