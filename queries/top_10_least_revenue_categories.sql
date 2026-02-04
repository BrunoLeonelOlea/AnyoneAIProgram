-- TODO: 
-- This query will return a table with the top 10 least revenue categories 
-- in English, the number of orders and their total revenue. 
-- It will have different columns: 
--      Category, that will contain the top 10 least revenue categories; 
--      Num_order, with the total amount of orders of each category; 
--      Revenue, with the total revenue of each category.

-- HINT: 
-- All orders should have a delivered status and the Category and actual delivery date should be not null.
-- For simplicity, if there are orders with multiple product categories, consider the full order's payment_value in the summation of revenue of each category

WITH order_payments_total AS (
    SELECT order_id, SUM(payment_value) AS total_payment
    FROM olist_order_payments
    GROUP BY order_id
)
SELECT 
    t.product_category_name_english AS Category,
    COUNT(DISTINCT o.order_id) AS Num_order,
    SUM(p.total_payment) AS Revenue
FROM olist_orders o
JOIN order_payments_total p ON o.order_id = p.order_id
JOIN olist_order_items i ON o.order_id = i.order_id
JOIN olist_products pr ON i.product_id = pr.product_id
JOIN product_category_name_translation t ON pr.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered' 
  AND o.order_delivered_customer_date IS NOT NULL
  AND t.product_category_name_english IS NOT NULL
GROUP BY Category
ORDER BY Revenue ASC
LIMIT 10;