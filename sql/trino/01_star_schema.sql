CREATE SCHEMA IF NOT EXISTS clickhouse.lab4;

DROP TABLE IF EXISTS clickhouse.lab4.stg_all;
CREATE TABLE clickhouse.lab4.stg_all AS
WITH pg_src AS (
    SELECT
        CAST(id AS INTEGER) AS id,
        CAST(customer_first_name AS VARCHAR) AS customer_first_name,
        CAST(customer_last_name AS VARCHAR) AS customer_last_name,
        CAST(customer_age AS INTEGER) AS customer_age,
        CAST(customer_email AS VARCHAR) AS customer_email,
        CAST(customer_country AS VARCHAR) AS customer_country,
        CAST(customer_postal_code AS VARCHAR) AS customer_postal_code,
        CAST(customer_pet_type AS VARCHAR) AS customer_pet_type,
        CAST(customer_pet_name AS VARCHAR) AS customer_pet_name,
        CAST(customer_pet_breed AS VARCHAR) AS customer_pet_breed,
        CAST(seller_first_name AS VARCHAR) AS seller_first_name,
        CAST(seller_last_name AS VARCHAR) AS seller_last_name,
        CAST(seller_email AS VARCHAR) AS seller_email,
        CAST(seller_country AS VARCHAR) AS seller_country,
        CAST(seller_postal_code AS VARCHAR) AS seller_postal_code,
        CAST(product_name AS VARCHAR) AS product_name,
        CAST(product_category AS VARCHAR) AS product_category,
        CAST(product_price AS DOUBLE) AS product_price,
        CAST(product_quantity AS INTEGER) AS product_quantity,
        CAST(sale_date AS VARCHAR) AS sale_date,
        CAST(sale_customer_id AS INTEGER) AS sale_customer_id,
        CAST(sale_seller_id AS INTEGER) AS sale_seller_id,
        CAST(sale_product_id AS INTEGER) AS sale_product_id,
        CAST(sale_quantity AS INTEGER) AS sale_quantity,
        CAST(sale_total_price AS DOUBLE) AS sale_total_price,
        CAST(store_name AS VARCHAR) AS store_name,
        CAST(store_location AS VARCHAR) AS store_location,
        CAST(store_city AS VARCHAR) AS store_city,
        CAST(store_state AS VARCHAR) AS store_state,
        CAST(store_country AS VARCHAR) AS store_country,
        CAST(store_phone AS VARCHAR) AS store_phone,
        CAST(store_email AS VARCHAR) AS store_email,
        CAST(pet_category AS VARCHAR) AS pet_category,
        CAST(product_weight AS DOUBLE) AS product_weight,
        CAST(product_color AS VARCHAR) AS product_color,
        CAST(product_size AS VARCHAR) AS product_size,
        CAST(product_brand AS VARCHAR) AS product_brand,
        CAST(product_material AS VARCHAR) AS product_material,
        CAST(product_description AS VARCHAR) AS product_description,
        CAST(product_rating AS DOUBLE) AS product_rating,
        CAST(product_reviews AS INTEGER) AS product_reviews,
        CAST(product_release_date AS VARCHAR) AS product_release_date,
        CAST(product_expiry_date AS VARCHAR) AS product_expiry_date,
        CAST(supplier_name AS VARCHAR) AS supplier_name,
        CAST(supplier_contact AS VARCHAR) AS supplier_contact,
        CAST(supplier_email AS VARCHAR) AS supplier_email,
        CAST(supplier_phone AS VARCHAR) AS supplier_phone,
        CAST(supplier_address AS VARCHAR) AS supplier_address,
        CAST(supplier_city AS VARCHAR) AS supplier_city,
        CAST(supplier_country AS VARCHAR) AS supplier_country
    FROM postgresql.public.mock_data
), ch_src AS (
    SELECT
        CAST(id AS INTEGER) AS id,
        CAST(customer_first_name AS VARCHAR) AS customer_first_name,
        CAST(customer_last_name AS VARCHAR) AS customer_last_name,
        CAST(customer_age AS INTEGER) AS customer_age,
        CAST(customer_email AS VARCHAR) AS customer_email,
        CAST(customer_country AS VARCHAR) AS customer_country,
        CAST(customer_postal_code AS VARCHAR) AS customer_postal_code,
        CAST(customer_pet_type AS VARCHAR) AS customer_pet_type,
        CAST(customer_pet_name AS VARCHAR) AS customer_pet_name,
        CAST(customer_pet_breed AS VARCHAR) AS customer_pet_breed,
        CAST(seller_first_name AS VARCHAR) AS seller_first_name,
        CAST(seller_last_name AS VARCHAR) AS seller_last_name,
        CAST(seller_email AS VARCHAR) AS seller_email,
        CAST(seller_country AS VARCHAR) AS seller_country,
        CAST(seller_postal_code AS VARCHAR) AS seller_postal_code,
        CAST(product_name AS VARCHAR) AS product_name,
        CAST(product_category AS VARCHAR) AS product_category,
        CAST(product_price AS DOUBLE) AS product_price,
        CAST(product_quantity AS INTEGER) AS product_quantity,
        CAST(sale_date AS VARCHAR) AS sale_date,
        CAST(sale_customer_id AS INTEGER) AS sale_customer_id,
        CAST(sale_seller_id AS INTEGER) AS sale_seller_id,
        CAST(sale_product_id AS INTEGER) AS sale_product_id,
        CAST(sale_quantity AS INTEGER) AS sale_quantity,
        CAST(sale_total_price AS DOUBLE) AS sale_total_price,
        CAST(store_name AS VARCHAR) AS store_name,
        CAST(store_location AS VARCHAR) AS store_location,
        CAST(store_city AS VARCHAR) AS store_city,
        CAST(store_state AS VARCHAR) AS store_state,
        CAST(store_country AS VARCHAR) AS store_country,
        CAST(store_phone AS VARCHAR) AS store_phone,
        CAST(store_email AS VARCHAR) AS store_email,
        CAST(pet_category AS VARCHAR) AS pet_category,
        CAST(product_weight AS DOUBLE) AS product_weight,
        CAST(product_color AS VARCHAR) AS product_color,
        CAST(product_size AS VARCHAR) AS product_size,
        CAST(product_brand AS VARCHAR) AS product_brand,
        CAST(product_material AS VARCHAR) AS product_material,
        CAST(product_description AS VARCHAR) AS product_description,
        CAST(product_rating AS DOUBLE) AS product_rating,
        CAST(product_reviews AS INTEGER) AS product_reviews,
        CAST(product_release_date AS VARCHAR) AS product_release_date,
        CAST(product_expiry_date AS VARCHAR) AS product_expiry_date,
        CAST(supplier_name AS VARCHAR) AS supplier_name,
        CAST(supplier_contact AS VARCHAR) AS supplier_contact,
        CAST(supplier_email AS VARCHAR) AS supplier_email,
        CAST(supplier_phone AS VARCHAR) AS supplier_phone,
        CAST(supplier_address AS VARCHAR) AS supplier_address,
        CAST(supplier_city AS VARCHAR) AS supplier_city,
        CAST(supplier_country AS VARCHAR) AS supplier_country
    FROM clickhouse.raw.mock_data
)
SELECT * FROM pg_src
UNION ALL
SELECT * FROM ch_src;

DROP TABLE IF EXISTS clickhouse.lab4.dim_customer;
CREATE TABLE clickhouse.lab4.dim_customer AS
WITH dedup AS (
    SELECT DISTINCT
        customer_email,
        customer_first_name,
        customer_last_name,
        customer_age,
        customer_country,
        customer_postal_code,
        customer_pet_type,
        customer_pet_name,
        customer_pet_breed
    FROM clickhouse.lab4.stg_all
)
SELECT
    row_number() OVER (ORDER BY customer_email, customer_first_name, customer_last_name) AS customer_key,
    customer_email,
    customer_first_name,
    customer_last_name,
    customer_age,
    customer_country,
    customer_postal_code,
    customer_pet_type,
    customer_pet_name,
    customer_pet_breed
FROM dedup;

DROP TABLE IF EXISTS clickhouse.lab4.dim_seller;
CREATE TABLE clickhouse.lab4.dim_seller AS
WITH dedup AS (
    SELECT DISTINCT
        seller_email,
        seller_first_name,
        seller_last_name,
        seller_country,
        seller_postal_code
    FROM clickhouse.lab4.stg_all
)
SELECT
    row_number() OVER (ORDER BY seller_email, seller_first_name, seller_last_name) AS seller_key,
    seller_email,
    seller_first_name,
    seller_last_name,
    seller_country,
    seller_postal_code
FROM dedup;

DROP TABLE IF EXISTS clickhouse.lab4.dim_supplier;
CREATE TABLE clickhouse.lab4.dim_supplier AS
WITH dedup AS (
    SELECT DISTINCT
        supplier_email,
        supplier_name,
        supplier_contact,
        supplier_phone,
        supplier_address,
        supplier_city,
        supplier_country
    FROM clickhouse.lab4.stg_all
)
SELECT
    row_number() OVER (ORDER BY supplier_email, supplier_name) AS supplier_key,
    supplier_email,
    supplier_name,
    supplier_contact,
    supplier_phone,
    supplier_address,
    supplier_city,
    supplier_country
FROM dedup;

DROP TABLE IF EXISTS clickhouse.lab4.dim_store;
CREATE TABLE clickhouse.lab4.dim_store AS
WITH dedup AS (
    SELECT DISTINCT
        store_name,
        store_location,
        store_city,
        store_state,
        store_country,
        store_phone,
        store_email
    FROM clickhouse.lab4.stg_all
)
SELECT
    row_number() OVER (ORDER BY store_name, store_location, store_email) AS store_key,
    store_name,
    store_location,
    store_city,
    store_state,
    store_country,
    store_phone,
    store_email
FROM dedup;

DROP TABLE IF EXISTS clickhouse.lab4.dim_product;
CREATE TABLE clickhouse.lab4.dim_product AS
WITH dedup AS (
    SELECT DISTINCT
        product_name,
        product_category,
        pet_category,
        product_price,
        product_quantity,
        product_weight,
        product_color,
        product_size,
        product_brand,
        product_material,
        product_description,
        product_rating,
        product_reviews,
        TRY(CAST(date_parse(CAST(product_release_date AS VARCHAR), '%c/%e/%Y') AS DATE)) AS product_release_date,
        TRY(CAST(date_parse(CAST(product_expiry_date AS VARCHAR), '%c/%e/%Y') AS DATE)) AS product_expiry_date
    FROM clickhouse.lab4.stg_all
)
SELECT
    row_number() OVER (ORDER BY product_name, product_category, product_brand, product_color, product_size) AS product_key,
    *
FROM dedup;

DROP TABLE IF EXISTS clickhouse.lab4.dim_date;
CREATE TABLE clickhouse.lab4.dim_date AS
WITH dedup AS (
    SELECT DISTINCT TRY(CAST(date_parse(CAST(sale_date AS VARCHAR), '%c/%e/%Y') AS DATE)) AS full_date FROM clickhouse.lab4.stg_all
)
SELECT
    row_number() OVER (ORDER BY full_date) AS date_key,
    full_date,
    year(full_date) AS year_num,
    month(full_date) AS month_num,
    day(full_date) AS day_num,
    quarter(full_date) AS quarter_num
FROM dedup
WHERE full_date IS NOT NULL;

DROP TABLE IF EXISTS clickhouse.lab4.fact_sales;
CREATE TABLE clickhouse.lab4.fact_sales AS
WITH normalized AS (
    SELECT
        id AS source_row_id,
        customer_email,
        seller_email,
        supplier_email,
        store_name,
        store_location,
        store_email,
        product_name,
        product_category,
        pet_category,
        product_price,
        product_quantity,
        product_weight,
        product_color,
        product_size,
        product_brand,
        product_material,
        product_description,
        product_rating,
        product_reviews,
        TRY(CAST(date_parse(CAST(product_release_date AS VARCHAR), '%c/%e/%Y') AS DATE)) AS product_release_date,
        TRY(CAST(date_parse(CAST(product_expiry_date AS VARCHAR), '%c/%e/%Y') AS DATE)) AS product_expiry_date,
        TRY(CAST(date_parse(CAST(sale_date AS VARCHAR), '%c/%e/%Y') AS DATE)) AS sale_dt,
        sale_customer_id,
        sale_seller_id,
        sale_product_id,
        sale_quantity,
        sale_total_price
    FROM clickhouse.lab4.stg_all
)
SELECT
    row_number() OVER (ORDER BY n.sale_dt, n.source_row_id, n.customer_email) AS sale_key,
    dc.customer_key,
    ds.seller_key,
    dsp.supplier_key,
    dst.store_key,
    dp.product_key,
    dd.date_key,
    n.source_row_id,
    n.sale_customer_id,
    n.sale_seller_id,
    n.sale_product_id,
    n.sale_quantity,
    n.product_price,
    n.sale_total_price
FROM normalized n
JOIN clickhouse.lab4.dim_customer dc
  ON dc.customer_email = n.customer_email
JOIN clickhouse.lab4.dim_seller ds
  ON ds.seller_email = n.seller_email
JOIN clickhouse.lab4.dim_supplier dsp
  ON dsp.supplier_email = n.supplier_email
JOIN clickhouse.lab4.dim_store dst
  ON dst.store_name = n.store_name
 AND COALESCE(dst.store_location, '') = COALESCE(n.store_location, '')
 AND COALESCE(dst.store_email, '') = COALESCE(n.store_email, '')
JOIN clickhouse.lab4.dim_product dp
  ON dp.product_name = n.product_name
 AND COALESCE(dp.product_category, '') = COALESCE(n.product_category, '')
 AND COALESCE(dp.pet_category, '') = COALESCE(n.pet_category, '')
 AND COALESCE(dp.product_brand, '') = COALESCE(n.product_brand, '')
 AND COALESCE(dp.product_color, '') = COALESCE(n.product_color, '')
 AND COALESCE(dp.product_size, '') = COALESCE(n.product_size, '')
JOIN clickhouse.lab4.dim_date dd
  ON dd.full_date = n.sale_dt;
