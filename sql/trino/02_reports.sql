CREATE SCHEMA IF NOT EXISTS clickhouse.marts;

DROP TABLE IF EXISTS clickhouse.marts.report_sales_by_products;
CREATE TABLE clickhouse.marts.report_sales_by_products AS
WITH base AS (
    SELECT
        p.product_key,
        p.product_name,
        p.product_category,
        p.pet_category,
        p.product_brand,
        p.product_rating,
        p.product_reviews,
        SUM(f.sale_total_price) AS total_revenue,
        SUM(f.sale_quantity) AS total_quantity_sold,
        COUNT(*) AS sales_count
    FROM clickhouse.lab4.fact_sales f
    JOIN clickhouse.lab4.dim_product p ON p.product_key = f.product_key
    GROUP BY 1,2,3,4,5,6,7
)
SELECT
    *,
    dense_rank() OVER (ORDER BY total_quantity_sold DESC) AS top10_by_quantity_rank,
    dense_rank() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM base;

DROP TABLE IF EXISTS clickhouse.marts.report_sales_by_customers;
CREATE TABLE clickhouse.marts.report_sales_by_customers AS
WITH base AS (
    SELECT
        c.customer_key,
        c.customer_first_name,
        c.customer_last_name,
        c.customer_email,
        c.customer_country,
        COUNT(*) AS orders_count,
        SUM(f.sale_total_price) AS total_spent,
        AVG(f.sale_total_price) AS avg_check,
        SUM(f.sale_quantity) AS total_items
    FROM clickhouse.lab4.fact_sales f
    JOIN clickhouse.lab4.dim_customer c ON c.customer_key = f.customer_key
    GROUP BY 1,2,3,4,5
)
SELECT
    *,
    dense_rank() OVER (ORDER BY total_spent DESC) AS top10_customer_rank,
    COUNT(*) OVER (PARTITION BY customer_country) AS customers_in_country
FROM base;

DROP TABLE IF EXISTS clickhouse.marts.report_sales_by_time;
CREATE TABLE clickhouse.marts.report_sales_by_time AS
WITH monthly AS (
    SELECT
        d.year_num,
        d.month_num,
        COUNT(*) AS orders_count,
        SUM(f.sale_total_price) AS month_revenue,
        AVG(f.sale_total_price) AS avg_order_size,
        SUM(f.sale_quantity) AS total_items
    FROM clickhouse.lab4.fact_sales f
    JOIN clickhouse.lab4.dim_date d ON d.date_key = f.date_key
    GROUP BY 1,2
)
SELECT
    year_num,
    month_num,
    orders_count,
    month_revenue,
    avg_order_size,
    total_items,
    LAG(month_revenue) OVER (ORDER BY year_num, month_num) AS prev_month_revenue,
    month_revenue - COALESCE(LAG(month_revenue) OVER (ORDER BY year_num, month_num), 0) AS revenue_delta_to_prev_month,
    SUM(month_revenue) OVER (PARTITION BY year_num) AS year_revenue
FROM monthly;

DROP TABLE IF EXISTS clickhouse.marts.report_sales_by_stores;
CREATE TABLE clickhouse.marts.report_sales_by_stores AS
WITH base AS (
    SELECT
        s.store_key,
        s.store_name,
        s.store_city,
        s.store_state,
        s.store_country,
        COUNT(*) AS orders_count,
        SUM(f.sale_total_price) AS total_revenue,
        AVG(f.sale_total_price) AS avg_check,
        SUM(f.sale_quantity) AS total_items
    FROM clickhouse.lab4.fact_sales f
    JOIN clickhouse.lab4.dim_store s ON s.store_key = f.store_key
    GROUP BY 1,2,3,4,5
)
SELECT
    *,
    dense_rank() OVER (ORDER BY total_revenue DESC) AS top5_store_rank,
    SUM(total_revenue) OVER (PARTITION BY store_country, store_city) AS city_country_revenue
FROM base;

DROP TABLE IF EXISTS clickhouse.marts.report_sales_by_suppliers;
CREATE TABLE clickhouse.marts.report_sales_by_suppliers AS
WITH base AS (
    SELECT
        sp.supplier_key,
        sp.supplier_name,
        sp.supplier_country,
        sp.supplier_city,
        COUNT(*) AS orders_count,
        SUM(f.sale_total_price) AS total_revenue,
        AVG(p.product_price) AS avg_product_price,
        SUM(f.sale_quantity) AS total_items
    FROM clickhouse.lab4.fact_sales f
    JOIN clickhouse.lab4.dim_supplier sp ON sp.supplier_key = f.supplier_key
    JOIN clickhouse.lab4.dim_product p ON p.product_key = f.product_key
    GROUP BY 1,2,3,4
)
SELECT
    *,
    dense_rank() OVER (ORDER BY total_revenue DESC) AS top5_supplier_rank,
    SUM(total_revenue) OVER (PARTITION BY supplier_country) AS country_revenue
FROM base;

DROP TABLE IF EXISTS clickhouse.marts.report_product_quality;
CREATE TABLE clickhouse.marts.report_product_quality AS
WITH sales_per_product AS (
    SELECT
        p.product_key,
        p.product_name,
        p.product_category,
        p.product_rating,
        p.product_reviews,
        SUM(f.sale_quantity) AS total_quantity_sold,
        SUM(f.sale_total_price) AS total_revenue,
        COUNT(*) AS sales_count
    FROM clickhouse.lab4.fact_sales f
    JOIN clickhouse.lab4.dim_product p ON p.product_key = f.product_key
    GROUP BY 1,2,3,4,5
), corr_value AS (
    SELECT corr(product_rating, total_quantity_sold) AS rating_sales_corr
    FROM sales_per_product
)
SELECT
    s.*,
    dense_rank() OVER (ORDER BY s.product_rating DESC) AS rating_desc_rank,
    dense_rank() OVER (ORDER BY s.product_rating ASC) AS rating_asc_rank,
    dense_rank() OVER (ORDER BY s.product_reviews DESC) AS reviews_rank,
    c.rating_sales_corr
FROM sales_per_product s
CROSS JOIN corr_value c;
