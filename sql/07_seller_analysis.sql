WITH  unique_order AS (
SELECT DISTINCT order_id , seller_id
FROM core.order_items
)


SELECT COUNT(uo.order_id) AS count_order_id , uo.seller_id ,
	SUM(CASE WHEN os.order_delivered_customer_date::date > os.order_estimated_delivery_date::date THEN 1
	ELSE 0
	END) AS count_opozdanuy,
	ROUND(SUM(CASE WHEN os.order_delivered_customer_date::date > os.order_estimated_delivery_date::date THEN 1
	ELSE 0
	END) * 100.0 / COUNT(uo.order_id)  , 2)AS procent_opozdanuy,
	ROUND(AVG(os.review_score), 2) AS avg_score,
	COUNT(os.review_score) AS order_with_score,
	ROUND(SUM(CASE WHEN review_score IN (1,2) THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(review_score), 0) , 2) AS procent_nizkix
FROM unique_order AS uo
JOIN core.orders_mart AS os ON uo.order_id = os.order_id
WHERE os.order_status = 'delivered' AND os.order_delivered_customer_date IS NOT NULL AND os.order_estimated_delivery_date IS NOT NULL
GROUP BY uo.seller_id
HAVING COUNT(seller_id) >= 100
ORDER BY procent_nizkix DESC;

WITH unique_order AS (
    SELECT DISTINCT order_id, seller_id
    FROM core.order_items
),
seller_orders AS (
    SELECT
        uo.seller_id,
        uo.order_id,
        os.review_score,
        CASE
            WHEN os.order_delivered_customer_date::date
                 > os.order_estimated_delivery_date::date
            THEN 'опоздал'
            ELSE 'вовремя или раньше'
        END AS delivery_status
    FROM unique_order AS uo
    JOIN core.orders_mart AS os
        ON uo.order_id = os.order_id
    WHERE uo.seller_id = '1ca7077d890b907f89be8c954a02686a'
      AND os.order_status = 'delivered'
      AND os.order_delivered_customer_date IS NOT NULL
      AND os.order_estimated_delivery_date IS NOT NULL
)
SELECT delivery_status , COUNT(order_id) AS count_orders , COUNT(review_score) count_orders_with_score ,
ROUND(SUM(CASE WHEN review_score IN (1,2) THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(review_score), 0) , 2) AS procent_nizkix
FROM seller_orders
GROUP BY delivery_status;
-- У выбранного продавца доля низких оценок составляет 88,89%
-- среди опоздавших заказов и 53,93% среди доставленных в срок.
-- Низкие оценки встречаются и без нарушения обещанного срока.
-- Оценка относится ко всему заказу, а не отдельно к продавцу.
