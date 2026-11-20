SELECT  MIN(price) AS минимальная_цена_товара , MAX(price) AS максимальная_цена_товара,
		MIN(freight_value) AS минимальная_цена_доставки , MAX(freight_value) AS максисальная_цена_доставки,
		COUNT(*) - COUNT(price) AS количество_null_price , COUNT(*) - COUNT(freight_value) AS количество_null_freight,
		SUM(CASE WHEN freight_value = 0 THEN 1 ELSE 0 END) AS число_нулевых_доставок
FROM core.order_items;

SELECT order_id , COUNT(DISTINCT seller_id) AS уникальные_продавцы , SUM(price) AS сумма_стоимости_товаров,
		SUM(freight_value) AS сумма_стоимости_доставки, SUM(price) + SUM(freight_value) AS сумма_доставки_товара,
		COUNT(*) AS количество_позиций
FROM core.order_items
GROUP BY order_id;
