SELECT DATE_TRUNC('month', order_purchase_timestamp) AS months, COUNT(*) AS order_count , ROUND(SUM(items_amount), 2) AS сумма_товаров  , ROUND(AVG(items_amount) , 2) AS avg_order_value
FROM core.orders_mart
WHERE order_status = 'delivered'
GROUP BY months
ORDER BY months;


WITH month_itogi AS (SELECT DATE_TRUNC('month', order_purchase_timestamp) AS months, COUNT(*) AS order_count , ROUND(SUM(items_amount), 2) AS сумма_товаров  ,
	ROUND(AVG(items_amount) , 2) AS avg_order_value
FROM core.orders_mart
WHERE order_status = 'delivered'
GROUP BY months
ORDER BY months
),

lag_month_sum AS (SELECT months , LAG(months) OVER(ORDER BY months) AS previous_month , сумма_товаров, LAG(сумма_товаров) OVER(ORDER BY months) AS previous_turnover
FROM month_itogi
),

procent_month AS (SELECT months , previous_month , сумма_товаров , previous_turnover ,
	CASE WHEN previous_month + INTERVAL '1 month' = months  AND  previous_turnover > 0  THEN ROUND((сумма_товаров - previous_turnover) / previous_turnover * 100 , 2) ELSE NULL END AS procent_izm
FROM lag_month_sum
ORDER BY months
)
 SELECT months , сумма_товаров , previous_turnover , procent_izm
FROM procent_month
WHERE months BETWEEN '2017-02-01' AND '2017-12-01'
ORDER BY procent_izm;


/*SELECT months , order_count , сумма_товаров, avg_order_value
FROM month_itogi
WHERE months = '2017-11-01' OR months = '2017-12-01'
Сравнение ноября и декабря 2017: снижение оборота преимущественно за счёт уменьшения количества заказов
*/
/* SELECT months, order_count, сумма_товаров, avg_order_value
FROM month_itogi
WHERE months = '2017-02-01' OR months = '2017-01-01'
Сравнение января и февраля 2017:в январе в два раза меньше суммы_товаров
*/
SELECT COUNT(*), DATE_TRUNC('day' , order_purchase_timestamp) AS day
FROM core.orders
WHERE  order_purchase_timestamp >= '2017-01-01'
  AND order_purchase_timestamp < '2017-02-01'
GROUP BY day
ORDER BY DAY;
