-- Sales are item prices in BRL, grouped by purchase month for delivered orders.
SELECT
    DATE_TRUNC('month', order_purchase_timestamp)::date AS purchase_month,
    COUNT(*) AS order_count,
    ROUND(SUM(items_amount), 2) AS items_total_brl,
    ROUND(AVG(items_amount), 2) AS avg_order_value_brl
FROM core.orders_mart
WHERE order_status = 'delivered'
GROUP BY purchase_month
ORDER BY purchase_month;

-- Compare consecutive months. December's row contains the November baseline
-- and all three changes reported in the README.
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_purchase_timestamp)::date AS purchase_month,
        COUNT(*) AS order_count,
        SUM(items_amount) AS items_total,
        AVG(items_amount) AS avg_order_value
    FROM core.orders_mart
    WHERE order_status = 'delivered'
    GROUP BY purchase_month
),
with_previous_month AS (
    SELECT
        *,
        LAG(purchase_month) OVER monthly AS previous_month,
        LAG(order_count) OVER monthly AS previous_order_count,
        LAG(items_total) OVER monthly AS previous_items_total,
        LAG(avg_order_value) OVER monthly AS previous_avg_order_value
    FROM monthly_sales
    WINDOW monthly AS (ORDER BY purchase_month)
)
SELECT
    purchase_month,
    previous_month,
    previous_order_count,
    order_count,
    ROUND(previous_items_total, 2) AS previous_items_total_brl,
    ROUND(items_total, 2) AS items_total_brl,
    ROUND(previous_avg_order_value, 2) AS previous_avg_order_value_brl,
    ROUND(avg_order_value, 2) AS avg_order_value_brl,
    CASE WHEN previous_month + INTERVAL '1 month' = purchase_month THEN
        ROUND(100.0 * (order_count - previous_order_count) / NULLIF(previous_order_count, 0), 2)
    END AS order_count_change_pct,
    CASE WHEN previous_month + INTERVAL '1 month' = purchase_month THEN
        ROUND(100.0 * (items_total - previous_items_total) / NULLIF(previous_items_total, 0), 2)
    END AS items_total_change_pct,
    CASE WHEN previous_month + INTERVAL '1 month' = purchase_month THEN
        ROUND(100.0 * (avg_order_value - previous_avg_order_value) / NULLIF(previous_avg_order_value, 0), 2)
    END AS avg_order_value_change_pct
FROM with_previous_month
WHERE purchase_month >= DATE '2017-02-01'
  AND purchase_month < DATE '2018-01-01'
ORDER BY items_total_change_pct, purchase_month;

-- Check order coverage by day in January 2017.
SELECT
    DATE_TRUNC('day', order_purchase_timestamp)::date AS purchase_day,
    COUNT(*) AS order_count
FROM core.orders
WHERE order_purchase_timestamp >= DATE '2017-01-01'
  AND order_purchase_timestamp < DATE '2017-02-01'
GROUP BY purchase_day
ORDER BY purchase_day;
