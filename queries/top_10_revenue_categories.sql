-- TODO: 
-- This query will return a table with the top 10 revenue categories
-- in English, the number of orders and their total revenue. 
-- It will have different columns:
--      Category, that will contain the top 10 revenue categories;
--      Num_order, with the total amount of orders of each category;
--      Revenue, with the total revenue of each category.

-- HINT: 
-- All orders should have a delivered status and the Category and actual delivery date should be not null.
-- For simplicity, if there are orders with multiple product categories, consider the full order's payment_value in the summation of revenue of each category

SELECT 
    t.product_category_name_english AS Category,
    COUNT(DISTINCT o.order_id) AS Num_order,
    SUM(p.payment_value) AS Revenue
FROM olist_orders AS o
-- HINT: Subconsulta para consolidar el pago y evitar duplicados
JOIN (
    SELECT order_id, SUM(payment_value) AS payment_value
    FROM olist_order_payments
    GROUP BY order_id
) AS p ON o.order_id = p.order_id
JOIN olist_order_items AS i ON o.order_id = i.order_id
JOIN olist_products AS pr ON i.product_id = pr.product_id
JOIN product_category_name_translation AS t ON pr.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered' 
  AND o.order_delivered_customer_date IS NOT NULL
  AND t.product_category_name_english IS NOT NULL
GROUP BY Category
ORDER BY Revenue DESC
LIMIT 10;