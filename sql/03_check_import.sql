SELECT 'customers' AS table_name , COUNT(*) rows_count
FROM core.customers

UNION ALL

SELECT 'products' , COUNT(*)
FROM core.products

UNION ALL

SELECT 'orders' , COUNT(*)
FROM core.orders

UNION ALL

SELECT 'payments' , COUNT(*)
FROM core.payments

UNION ALL

SELECT 'sellers' , COUNT(*)
FROM core.sellers

UNION ALL

SELECT 'order_items' , COUNT(*)
FROM core.order_items

UNION ALL

SELECT 'reviews' , COUNT(*)
FROM core.reviews;
