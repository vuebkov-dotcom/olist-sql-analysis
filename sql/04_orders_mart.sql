CREATE VIEW core.orders_mart  AS
WITH sum_tovar_dostavk AS (
	SELECT order_id , SUM(price) + SUM(freight_value) AS sum_all,
		COUNT(*) AS item_counts,
		SUM(price) AS items_amount,
		SUM(freight_value) AS freight_amount
	FROM core.order_items
	GROUP BY order_id
	),

sum_pay AS (
	SELECT order_id , SUM(payment_value) AS sum_payment
	FROM core.payments
	GROUP BY order_id
),

ranked_review AS ( SELECT ROW_NUMBER() OVER(PARTITION BY order_id ORDER BY review_answer_timestamp DESC NULLS LAST, review_row_id DESC) AS rn  ,
	order_id, review_score, review_answer_timestamp
	FROM core.reviews
),

latest_reviews AS (
		SELECT *
		FROM ranked_review
		WHERE rn = 1
		),

order_base AS (SELECT oi.order_id , oi.order_status , smd.sum_all , sp.sum_payment  , sp.sum_payment - smd.sum_all AS difference ,
oi.customer_id , oi.order_purchase_timestamp , smd.item_counts , smd.items_amount , smd.freight_amount , lr.review_score , lr.review_answer_timestamp,
oi.order_approved_at, oi.order_delivered_carrier_date, oi.order_delivered_customer_date, oi.order_estimated_delivery_date, c.customer_unique_id ,
c.customer_city , c.customer_state
FROM core.orders AS oi
LEFT JOIN sum_tovar_dostavk  AS smd ON oi.order_id = smd.order_id
LEFT JOIN sum_pay AS sp ON sp.order_id = oi.order_id
LEFT JOIN latest_reviews AS lr ON oi.order_id = lr.order_id
LEFT JOIN core.customers AS c ON oi.customer_id =  c.customer_id

)

SELECT *
FROM order_base;

SELECT *
FROM core.orders_mart
LIMIT 20;
