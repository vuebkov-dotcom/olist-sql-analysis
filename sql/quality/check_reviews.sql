SELECT COUNT(*) AS общее_число_строк , COUNT(DISTINCT review_id) AS число_уникальных_review_id , COUNT(DISTINCT order_id) AS число_уникальных_заказов
FROM core.reviews;


SELECT order_id AS id_заказа , COUNT(*) AS число_отзывов
FROM core.reviews
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY число_отзывов DESC;


WITH ranked_review AS ( SELECT ROW_NUMBER() OVER(PARTITION BY order_id ORDER BY review_answer_timestamp DESC NULLS LAST, review_row_id DESC) AS rn  ,
	*
	FROM core.reviews
)
SELECT COUNT(*) , COUNT(DISTINCT order_id)
FROM ranked_review
WHERE rn = 1;


SELECT review_score , COUNT(*)
FROM core.reviews
GROUP BY review_score
ORDER BY review_score;
