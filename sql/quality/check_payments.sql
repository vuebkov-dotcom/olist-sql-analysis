SELECT MIN(payment_value) AS минимальная_сумма , MAX(payment_value) AS максимальная_сумма,
		COUNT(*) - COUNT(payment_value) AS количество_null , SUM(CASE WHEN payment_value = 0 THEN 1 ELSE 0 END) AS количество_нулевых_значений,
		SUM(CASE WHEN payment_value < 0 THEN 1 ELSE 0 END) AS количество_отрицательных_значений
FROM core.payments;


SELECT order_id , COUNT(*) AS количество_записей_об_оплате , SUM(payment_value) AS общая_сумма_оплаты , COUNT(DISTINCT payment_type) AS  число_методов_оплаты
FROM core.payments
GROUP BY order_id;

WITH sum_tovar_dostavk AS (
	SELECT order_id , SUM(price) + SUM(freight_value) AS sum_all
	FROM core.order_items
	GROUP BY order_id
	),

sum_pay AS (
	SELECT order_id , SUM(payment_value) AS sum_payment
	FROM core.payments
	GROUP BY order_id
),

reconciliation AS (SELECT oi.order_id , oi.order_status , smd.sum_all , sp.sum_payment  , sp.sum_payment - smd.sum_all AS difference
FROM core.orders AS oi
LEFT JOIN sum_tovar_dostavk  AS smd ON oi.order_id = smd.order_id
LEFT JOIN sum_pay AS sp ON sp.order_id = oi.order_id
)
SELECT order_status , COUNT(*) AS все_строки , SUM(CASE WHEN sum_all IS NULL THEN 1 ELSE 0 END) AS количество_заказов_без_суммы_товаров ,
	SUM(CASE WHEN sum_payment IS NULL THEN 1 ELSE 0 END) AS количество_заказов_без_суммы_оплаты,
	SUM(CASE WHEN difference <> 0 THEN 1 ELSE 0 END) AS разная_оплата_сумма
FROM reconciliation   -- Сверка по статусам
GROUP BY order_status;


WITH sum_tovar_dostavk AS (
	SELECT order_id , SUM(price) + SUM(freight_value) AS sum_all
	FROM core.order_items
	GROUP BY order_id
	),

sum_pay AS (
	SELECT order_id , SUM(payment_value) AS sum_payment
	FROM core.payments
	GROUP BY order_id
),

reconciliation AS (SELECT oi.order_id , oi.order_status , smd.sum_all , sp.sum_payment  , sp.sum_payment - smd.sum_all AS difference
FROM core.orders AS oi
LEFT JOIN sum_tovar_dostavk  AS smd ON oi.order_id = smd.order_id
LEFT JOIN sum_pay AS sp ON sp.order_id = oi.order_id
)

SELECT order_id , sum_all , sum_payment , difference -- 20 доставленных заказов с наибольшими расхождениями сумм
FROM reconciliation
WHERE order_status = 'delivered' AND difference <> 0
ORDER BY ABS(difference) DESC
LIMIT 20;

WITH sum_tovar_dostavk AS (
	SELECT order_id , SUM(price) + SUM(freight_value) AS sum_all
	FROM core.order_items
	GROUP BY order_id
	),

sum_pay AS (
	SELECT order_id , SUM(payment_value) AS sum_payment
	FROM core.payments
	GROUP BY order_id
),

reconciliation AS (SELECT oi.order_id , oi.order_status , smd.sum_all , sp.sum_payment  , sp.sum_payment - smd.sum_all AS difference
FROM core.orders AS oi
LEFT JOIN sum_tovar_dostavk  AS smd ON oi.order_id = smd.order_id
LEFT JOIN sum_pay AS sp ON sp.order_id = oi.order_id
)

SELECT CASE WHEN ABS(difference) <= 0.01 THEN 'До 0.01 BRL включительно'
	WHEN ABS(difference) > 0.01 AND ABS(difference) <= 1 THEN 'Свыше 0.01 до 1 BRL'
	WHEN  ABS(difference) > 1 AND ABS(difference) <= 10 THEN 'Свыше 1 до 10 BRL'
	WHEN ABS(difference) > 10 THEN 'Свыше 10 BRL'
	ELSE 'Без категории'
	END AS difference_group ,
	COUNT(*) ,
	SUM(ABS(difference)) AS total_abs_difference
FROM reconciliation
WHERE order_status = 'delivered' AND difference <> 0
GROUP BY difference_group;
