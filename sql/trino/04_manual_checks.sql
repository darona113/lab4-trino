-- Top-10 products by sold quantity
SELECT product_name, product_category, total_quantity_sold, total_revenue
FROM clickhouse.marts.report_sales_by_products
WHERE top10_by_quantity_rank <= 10
ORDER BY total_quantity_sold DESC, total_revenue DESC;

-- Top-10 customers by spend
SELECT customer_first_name, customer_last_name, customer_email, total_spent, avg_check
FROM clickhouse.marts.report_sales_by_customers
WHERE top10_customer_rank <= 10
ORDER BY total_spent DESC;

-- Monthly sales trend
SELECT year_num, month_num, month_revenue, prev_month_revenue, revenue_delta_to_prev_month, avg_order_size
FROM clickhouse.marts.report_sales_by_time
ORDER BY year_num, month_num;

-- Top-5 stores by revenue
SELECT store_name, store_city, store_country, total_revenue, avg_check
FROM clickhouse.marts.report_sales_by_stores
WHERE top5_store_rank <= 5
ORDER BY total_revenue DESC;

-- Top-5 suppliers by revenue
SELECT supplier_name, supplier_country, total_revenue, avg_product_price
FROM clickhouse.marts.report_sales_by_suppliers
WHERE top5_supplier_rank <= 5
ORDER BY total_revenue DESC;

-- Quality analytics
SELECT product_name, product_category, product_rating, total_quantity_sold, product_reviews, rating_sales_corr
FROM clickhouse.marts.report_product_quality
ORDER BY product_rating DESC, product_reviews DESC
LIMIT 20;
