-- TODO: 
-- This query will return a table with the revenue by month and year. 
-- It will have different columns: 
--      month_no, with the month numbers going from 01 to 12; 
--      month, with the 3 first letters of each month (e.g. Jan, Feb); 
--      Year2016, with the revenue per month of 2016 (0.00 if it doesn't exist); 
--      Year2017, with the revenue per month of 2017 (0.00 if it doesn't exist) and 
--      Year2018, with the revenue per month of 2018 (0.00 if it doesn't exist).

-- HINTS:
-- 1. olist_order_payments has multiple entries for some order_id values. 
-- For this query, make sure to retain only the entry with minimal payment_value for each order_id.
-- 2. order_status == 'delivered' AND order_delivered_customer_date IS NOT NULL

WITH order_payments_clean AS (
    -- Retenemos solo el pago mínimo por cada orden según las instrucciones
    SELECT 
        order_id, 
        MIN(payment_value) AS total_payment
    FROM olist_order_payments
    GROUP BY order_id
)
SELECT 
    STRFTIME('%m', o.order_delivered_customer_date) AS month_no,
    CASE STRFTIME('%m', o.order_delivered_customer_date)
        WHEN '01' THEN 'Jan' WHEN '02' THEN 'Feb' WHEN '03' THEN 'Mar'
        WHEN '04' THEN 'Apr' WHEN '05' THEN 'May' WHEN '06' THEN 'Jun'
        WHEN '07' THEN 'Jul' WHEN '08' THEN 'Aug' WHEN '09' THEN 'Sep'
        WHEN '10' THEN 'Oct' WHEN '11' THEN 'Nov' WHEN '12' THEN 'Dec'
    END AS month,
    -- AgregaciÃ³n pivotada por aÃ±o
    SUM(CASE WHEN STRFTIME('%Y', o.order_delivered_customer_date) = '2016' THEN p.total_payment ELSE 0.0 END) AS Year2016,
    SUM(CASE WHEN STRFTIME('%Y', o.order_delivered_customer_date) = '2017' THEN p.total_payment ELSE 0.0 END) AS Year2017,
    SUM(CASE WHEN STRFTIME('%Y', o.order_delivered_customer_date) = '2018' THEN p.total_payment ELSE 0.0 END) AS Year2018
FROM olist_orders o
JOIN order_payments_clean p ON o.order_id = p.order_id
WHERE o.order_status = 'delivered' 
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY month_no
ORDER BY month_no;