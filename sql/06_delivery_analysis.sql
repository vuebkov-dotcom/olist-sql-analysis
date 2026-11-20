SELECT  CASE WHEN DATE_TRUNC('day' , order_delivered_customer_date) IS NULL OR DATE_TRUNC('day', order_estimated_delivery_date) IS NULL THEN 'Неизвестно'
		WHEN DATE_TRUNC('day' , order_delivered_customer_date) > DATE_TRUNC('day',order_estimated_delivery_date) THEN 'Опоздание'
		WHEN DATE_TRUNC('day', order_delivered_customer_date) <= DATE_TRUNC('day' ,order_estimated_delivery_date) THEN 'Вовремя или раньше'
		ELSE 'Нет категории'
		END AS category_delivered ,
		count(*) AS all_order,
		COUNT(review_score) AS all_order_with_score,
		ROUND(AVG(review_score) , 2) AS avg_score,
		ROUND(SUM(CASE WHEN review_score <= 2 AND  review_score >= 1 THEN 1 ELSE 0 END) * 100.0 /  NULLIF(COUNT(review_score), 0) , 2) AS low_score
FROM core.orders_mart
WHERE order_status = 'delivered'
GROUP BY category_delivered;

WITH order_delivery AS (SELECT order_id,
	order_delivered_customer_date,
	order_estimated_delivery_date,
	DATE_TRUNC('day', order_delivered_customer_date) - DATE_TRUNC('day',order_estimated_delivery_date) AS interval_delivery,
	review_score
FROM core.orders_mart
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL AND order_estimated_delivery_date IS NOT NULL
)
SELECT CASE WHEN interval_delivery <= INTERVAL '0 days' THEN 'Вовремя или раньше'
		WHEN interval_delivery BETWEEN INTERVAL '1 days' AND INTERVAL '3 days' THEN 'Опоздание 1–3 дня'
		WHEN interval_delivery BETWEEN INTERVAL '4 days' AND INTERVAL '7 days' THEN 'Опоздание 4-7 дней'
		WHEN interval_delivery BETWEEN INTERVAL '8 days' AND INTERVAL '14 days' THEN 'Опоздание 8-14 дней'
		WHEN interval_delivery > INTERVAL '14 days' THEN 'Опоздание больше 14 дней'
		ELSE 'Нет категории'
		END AS category_late ,
		COUNT(order_id) AS count_order,
		COUNT(review_score) AS count_order_with_score,
		ROUND(AVG(review_score) , 2) AS avg_score,
		ROUND(SUM(CASE WHEN review_score <= 2 AND  review_score >= 1 THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(review_score), 0)  , 2) AS low_score
FROM order_delivery
GROUP BY category_late;


SELECT customer_state ,
		COUNT(order_id) AS count_order,
		SUM(CASE WHEN order_delivered_customer_date::date > order_estimated_delivery_date::date THEN 1 ELSE 0 END) AS opozdanuya,
		ROUND(SUM(CASE WHEN order_delivered_customer_date::date > order_estimated_delivery_date::date THEN 1 ELSE 0 END) * 100.0 / COUNT(order_id) , 2)  AS procent_opozd,
		AVG(review_score) AS avg_score
FROM core.orders_mart
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL AND order_estimated_delivery_date IS NOT NULL
GROUP BY customer_state
HAVING COUNT(order_id) >= 100
ORDER BY opozdanuya DESC;
