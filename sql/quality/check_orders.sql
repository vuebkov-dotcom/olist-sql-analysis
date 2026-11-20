SELECT *
FROM core.orders
WHERE order_status = 'canceled';

SELECT COUNT(order_delivered_customer_date)
FROM core.orders
WHERE order_delivered_customer_date IS NOT NULL; -- потом посмотреть по поводу пропусков


SELECT COUNT(order_id) all_orders , MIN(order_purchase_timestamp) AS min_purch , MAX(order_purchase_timestamp) AS max_purch
FROM core.orders;

SELECT order_id , order_purchase_timestamp
FROM core.orders
WHERE order_purchase_timestamp BETWEEN '2016-09-04' AND '2018-10-17'
ORDER BY order_purchase_timestamp DESC;

WITH per_order_status AS (
SELECT COUNT(order_id) AS all_order_per_status , order_status
FROM core.orders
GROUP BY order_status
)

SELECT por.order_status , por.all_order_per_status , ROUND(por.all_order_per_status * 100.0 / (SELECT COUNT(order_id) FROM core.orders), 2) AS procent_ot_orders
FROM per_order_status AS por -- рассчет доли и число по статусу
ORDER BY procent_ot_orders;



SELECT order_status , COUNT(order_id) , COUNT(*) - COUNT(order_approved_at) AS null_approved, -- проверка пропусков в таблице order
	COUNT(*) - COUNT(order_delivered_carrier_date) AS null_carrier_date,
	COUNT(*) - COUNT(order_delivered_customer_date) AS null_customer_date
FROM core.orders
GROUP BY order_status;


SELECT SUM(CASE WHEN order_approved_at < order_purchase_timestamp THEN 1 ELSE 0 END) AS oplata_ranwe_oform,
	SUM(CASE WHEN order_delivered_carrier_date < order_approved_at THEN 1 ELSE 0 END) AS perevodjik_ranwe_oplaty,
	SUM(CASE WHEN order_delivered_customer_date < order_delivered_carrier_date THEN 1 ELSE 0 END) AS customer_ranwe_carrier
FROM core.orders
WHERE order_status = 'delivered';
