# Data Vault: Trino → PostgreSQL

Все задания выполнены в DBeaver.

## Структура репозитория

- `docker-compose.yml` — запуск Trino и PostgreSQL.
- `postgres/`, `trino/` — настройки и инициализация сервисов.
- `ddl_data_vault.sql` — создание схемы и таблиц Data Vault.
- `from_trino_to_PG.sql` — полная загрузка данных.
- `from_trino_to_PG_with_date.sql` — загрузка за день.
- `Модель_данных.png` — схема данных.

## Схема данных (без hashdiff - их добавил в скриптах)

![Модель данных](Модель_данных.png)

## Порядок выполнения

Запустите сервисы командой `docker compose up -d` и подключитесь к PostgreSQL и Trino в DBeaver.

1. **DDL Data Vault:** в подключении PostgreSQL к базе `tpch` выполните [ddl_data_vault.sql](ddl_data_vault.sql).
2. **Перенос данных:** в подключении Trino выполните [from_trino_to_PG.sql](from_trino_to_PG.sql) по порядку: хабы → линки → сателлиты (в файле соблюдается порядок, можно сразу запустить весь скрипт).
3. **Загрузка за день:** в подключении Trino выполните [from_trino_to_PG_with_date.sql](from_trino_to_PG_with_date.sql), указав `${load_date}` в формате `YYYY-MM-DD`. Данные загрузятся за указанный orderdate.
