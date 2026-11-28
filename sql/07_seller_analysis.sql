-- Rank sellers with at least 100 delivered orders that have both delivery dates.
-- An order with several sellers contributes once to each seller in the order.
WITH order_sellers AS (
    SELECT DISTINCT order_id, seller_id
    FROM core.order_items
),
seller_metrics AS (
    SELECT
        os.seller_id,
        COUNT(*) AS delivered_orders,
        COUNT(*) FILTER (
            WHERE m.order_delivered_customer_date::date > m.order_estimated_delivery_date::date
        ) AS late_orders,
        AVG(m.review_score) AS avg_score,
        COUNT(m.review_score) AS rated_orders,
        COUNT(*) FILTER (WHERE m.review_score IN (1, 2)) AS low_score_orders
    FROM order_sellers AS os
    JOIN core.orders_mart AS m USING (order_id)
    WHERE m.order_status = 'delivered'
      AND m.order_delivered_customer_date IS NOT NULL
      AND m.order_estimated_delivery_date IS NOT NULL
    GROUP BY os.seller_id
    HAVING COUNT(*) >= 100
)
SELECT
    seller_id,
    delivered_orders,
    late_orders,
    ROUND(100.0 * late_orders / delivered_orders, 2) AS late_pct,
    ROUND(avg_score, 2) AS avg_score,
    rated_orders,
    low_score_orders,
    ROUND(100.0 * low_score_orders / NULLIF(rated_orders, 0), 2) AS low_score_pct
FROM seller_metrics
ORDER BY 1.0 * low_score_orders / NULLIF(rated_orders, 0) DESC NULLS LAST, seller_id;

-- This seller ranked first in the dataset under the rule above. Use its ID
-- to reproduce the case study. The review and delivery dates describe the order.
WITH order_sellers AS (
    SELECT DISTINCT order_id, seller_id
    FROM core.order_items
),
seller_counts AS (
    SELECT order_id, COUNT(*) AS seller_count
    FROM order_sellers
    GROUP BY order_id
),
seller_orders AS (
    SELECT
        sc.seller_count,
        m.review_score,
        m.order_delivered_customer_date::date > m.order_estimated_delivery_date::date AS is_late
    FROM order_sellers AS os
    JOIN core.orders_mart AS m USING (order_id)
    JOIN seller_counts AS sc USING (order_id)
    WHERE os.seller_id = '1ca7077d890b907f89be8c954a02686a'
      AND m.order_status = 'delivered'
      AND m.order_delivered_customer_date IS NOT NULL
      AND m.order_estimated_delivery_date IS NOT NULL
),
comparison AS (
    SELECT 'all_orders' AS order_scope, review_score, is_late
    FROM seller_orders
    UNION ALL
    SELECT 'single_seller' AS order_scope, review_score, is_late
    FROM seller_orders
    WHERE seller_count = 1
)
SELECT
    order_scope,
    is_late,
    COUNT(*) AS delivered_orders,
    COUNT(review_score) AS rated_orders,
    COUNT(*) FILTER (WHERE review_score IN (1, 2)) AS low_score_orders,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE review_score IN (1, 2))
        / NULLIF(COUNT(review_score), 0),
        2
    ) AS low_score_pct
FROM comparison
GROUP BY order_scope, is_late
ORDER BY order_scope, is_late;
