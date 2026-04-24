# Лабораторная работа №4 — ETL с помощью Trino

Готовый проект для сдачи по теме: перенос данных из PostgreSQL и ClickHouse через Trino в модель звезда в ClickHouse и построение 6 витрин.

## Что внутри

- `docker-compose.yml` — поднимает PostgreSQL, ClickHouse, Trino и контейнер-раннер Trino.
- `data/clickhouse/*.csv` — первые 5 CSV-файлов, которые загружаются в ClickHouse.
- `data/postgres/*.csv` — следующие 5 CSV-файлов, которые загружаются в PostgreSQL.
- `sql/postgres/01_init_postgres.sql` — создание таблицы `public.mock_data` и загрузка 5000 строк в PostgreSQL.
- `sql/clickhouse/01_init_clickhouse.sh` — создание таблицы `raw.mock_data` и загрузка 5000 строк в ClickHouse.
- `sql/trino/01_star_schema.sql` — построение модели звезда в ClickHouse.
- `sql/trino/02_reports.sql` — создание 6 отчетных витрин в ClickHouse.
- `sql/trino/03_verification.sql` — проверки количества строк.
- `sql/trino/04_manual_checks.sql` — выборки для демонстрации результатов.
- `trino/etc/catalog/*.properties` — каталоги Trino для PostgreSQL и ClickHouse.
- `scripts/run_all.sh` — автоматический запуск ETL и построения витрин.

## Архитектура

Источники:
- PostgreSQL: `postgresql.public.mock_data` — 5000 строк
- ClickHouse: `clickhouse.raw.mock_data` — 5000 строк

Целевое хранилище в ClickHouse:
- схема `lab4`
  - `dim_customer`
  - `dim_seller`
  - `dim_supplier`
  - `dim_store`
  - `dim_product`
  - `dim_date`
  - `fact_sales`
- схема `marts`
  - `report_sales_by_products`
  - `report_sales_by_customers`
  - `report_sales_by_time`
  - `report_sales_by_stores`
  - `report_sales_by_suppliers`
  - `report_product_quality`

## Как запустить

### 1. Распаковать архив и перейти в папку проекта

```bash
cd lab4_trino_project
```

### 2. Поднять все сервисы

```bash
docker compose up -d
```

После этого:
- PostgreSQL сам создаст таблицу и загрузит 5000 строк.
- ClickHouse сам создаст таблицу и загрузит 5000 строк.
- Trino поднимется на порту `8080`.
- Контейнер `trino-runner` автоматически выполнит:
  - `01_star_schema.sql`
  - `02_reports.sql`
  - `03_verification.sql`

### 3. Проверить, что всё завершилось

```bash
docker logs lab4_trino_runner
```

В конце должно быть сообщение `Done.`

### 4. Проверить количество строк в источниках

```bash
docker exec -it lab4_postgres psql -U postgres -d labdb -c "SELECT COUNT(*) FROM public.mock_data;"
```

Ожидается: `5000`

```bash
docker exec -it lab4_clickhouse clickhouse-client --user default --password clickhouse --query "SELECT count() FROM raw.mock_data"
```

Ожидается: `5000`

### 5. Проверить факт-таблицу и витрины через Trino

```bash
docker exec -it lab4_trino trino --server http://localhost:8080 --execute "SELECT COUNT(*) FROM clickhouse.lab4.fact_sales"
```

```bash
docker exec -it lab4_trino trino --server http://localhost:8080 --execute "SHOW TABLES FROM clickhouse.marts"
```

### 6. Посмотреть топовые выборки

```bash
docker exec -it lab4_trino trino --server http://localhost:8080 --file /opt/trino/sql/04_manual_checks.sql
```

## Как перезапустить только Trino-ETL

Если источники уже загружены и нужно просто заново собрать звезду и витрины:

```bash
docker exec -it lab4_trino /bin/sh /opt/trino/scripts/rerun_trino.sh
```

## Подключение из DBeaver

### PostgreSQL
- Host: `localhost`
- Port: `5432`
- Database: `labdb`
- User: `postgres`
- Password: `postgres`

### ClickHouse
- Host: `localhost`
- Port: `8123` или `9000`
- Database: `default`
- User: `default`
- Password: `clickhouse`

### Trino
- Host: `localhost`
- Port: `8080`
- Catalogs: `postgresql`, `clickhouse`

## Что показать при сдаче

1. `docker-compose.yml`
2. 10 CSV-файлов в репозитории
3. Загрузку 5000 строк в PostgreSQL и 5000 строк в ClickHouse
4. SQL Trino для построения `lab4.*`
5. SQL Trino для построения `marts.*`
6. Проверки и итоговые выборки

## Быстрые команды для проверки

```bash
docker exec -it lab4_trino trino --server http://localhost:8080 --execute "SELECT COUNT(*) AS cnt FROM postgresql.public.mock_data"
docker exec -it lab4_trino trino --server http://localhost:8080 --execute "SELECT COUNT(*) AS cnt FROM clickhouse.raw.mock_data"
docker exec -it lab4_trino trino --server http://localhost:8080 --execute "SELECT COUNT(*) AS cnt FROM clickhouse.lab4.fact_sales"
docker exec -it lab4_trino trino --server http://localhost:8080 --execute "SELECT * FROM clickhouse.marts.report_sales_by_products ORDER BY total_quantity_sold DESC LIMIT 10"
```

## Примечание

В одном из присланных файлов имя было нестандартным (`MOCK_DATA (13).csv`). В проекте он включён как десятый CSV-файл источника PostgreSQL (`mock_data_10.csv`), чтобы вся лабораторная корректно поднималась и содержала 10 файлов по 1000 строк.
