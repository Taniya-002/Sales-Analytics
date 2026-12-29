USE superstore_db;

-- 1. Which products generate the highest revenue?
SELECT 
    product_name,
    ROUND(SUM(sales), 2) AS total_revenue
FROM orders
GROUP BY product_name
ORDER BY total_revenue DESC
LIMIT 10;

-- 2. Which region generates the highest profit?
SELECT 
    region,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY region
ORDER BY total_profit DESC;

-- 3. Which category generates the highest profit?
SELECT 
    category,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY category
ORDER BY total_profit DESC;

-- 4. Which months have the highest sales?
SELECT 
    YEAR(order_date) AS yr,
    MONTHNAME(order_date) AS month_name,
    MONTH(order_date) AS month_no,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY yr, month_no, month_name
ORDER BY yr, total_sales DESC; 

-- 5. Which products are performing poorly?
SELECT 
    product_name,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY product_name
HAVING SUM(profit) < 0
ORDER BY total_profit ASC
LIMIT 10;

-- 6. Are sales increasing or decreasing?
SELECT 
    YEAR(order_date) AS yr,
    MONTH(order_date) AS month,
    MONTHNAME(order_date) AS month_name,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY 
    yr, month, month_name
ORDER BY yr, month;

-- 6.5. Calculate the month-over-month sales growth percentage
WITH month_sales AS (
    SELECT 
        YEAR(order_date) AS yr,
        MONTH(order_date) AS month,
        ROUND(SUM(sales), 2) AS total_sales
    FROM orders
    GROUP BY yr, month
),
sales_comp AS (
    SELECT 
        yr,
        month,
        total_sales,
        LAG(total_sales) OVER (
            ORDER BY yr, month
        ) AS prev_month_sales
    FROM month_sales
)
SELECT 
    yr,
    month,
    total_sales,
    prev_month_sales,
    ROUND(
        (total_sales - prev_month_sales)
        / NULLIF(prev_month_sales, 0) * 100,
        2
    ) AS sales_growth_percentage
FROM sales_comp
ORDER BY yr, month;

-- 7. What should management do to improve sales?

-- 7.1 Identify the least profitable product categories
SELECT 
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY category
ORDER BY total_profit ASC;

-- 7.2 Identify the most profitable customer segments
SELECT 
    segment,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY segment
ORDER BY total_profit DESC;

-- 7.3 Identify regions with high sales but low profit
SELECT 
    region, 
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2) AS profit_margin_percent
FROM orders
GROUP BY region
ORDER BY profit_margin_percent ASC;

-- 7.4 Identify the impact of discounts on profitability
SELECT 
    discount,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY discount
ORDER BY discount;

-- 7.5 Identify the average discount and total sales by category
SELECT 
    category,
    ROUND(AVG(discount) * 100, 2) AS avg_discount_percent,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY category
ORDER BY total_sales DESC;

-- 7.6 Which furniture sub-category generates the highest profit?
SELECT 
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
WHERE category = 'Furniture'
GROUP BY sub_category
ORDER BY total_profit DESC;

-- 8. Which sub-categories generate the highest and lowest profit?
SELECT 
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY category, sub_category
ORDER BY category, total_profit ASC;

-- 9. Which states are generating losses?
SELECT
    region,
    state,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY region, state
HAVING SUM(profit) < 0
ORDER BY region, total_profit ASC;

-- 10. Who are the top 10 customers by revenue?
SELECT 
    customer_id,
    customer_name,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY customer_id, customer_name
ORDER BY total_revenue DESC
LIMIT 10;

-- 11. Who are the top 10 most profitable customers?
SELECT 
    customer_id,
    customer_name,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY customer_id, customer_name
ORDER BY total_profit DESC
LIMIT 10;

-- 12. Which shipping mode generates the highest profit?
SELECT 
    ship_mode,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(AVG(profit), 2) AS avg_profit
FROM orders
GROUP BY ship_mode
ORDER BY total_profit DESC;

-- 13. Does shipping time affect profitability?
SELECT 
    ship_mode,
    ROUND(AVG(DATEDIFF(ship_date, order_date)), 2) AS avg_shipping_days,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY ship_mode
ORDER BY avg_shipping_days;

-- 14. Which products have high sales but negative profit?
SELECT 
    product_name,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY product_name
HAVING SUM(profit) < 0
ORDER BY total_sales DESC
LIMIT 10;

-- 15. What is the monthly profit trend?
SELECT 
    YEAR(order_date) AS yr,
    MONTH(order_date) AS month_no,
    MONTHNAME(order_date) AS month_name,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY yr, month_no, month_name
ORDER BY yr, month_no;

-- 16. Which customer segment receives the highest average discount?
SELECT 
    segment,
    ROUND(AVG(discount) * 100, 2) AS avg_discount_percent,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM orders
GROUP BY segment
ORDER BY avg_discount_percent DESC;

-- 17. What is the average order value (AOV)?
SELECT 
    ROUND(
        SUM(sales) / COUNT(DISTINCT order_id), 2
    ) AS average_order_value
FROM orders;

-- 18. Which products are frequently purchased together?
SELECT 
    a.product_name AS product_1,
    b.product_name AS product_2,
    COUNT(DISTINCT a.order_id) AS orders_together
FROM orders a
JOIN orders b
    ON a.order_id = b.order_id
    AND a.product_name < b.product_name
GROUP BY a.product_name, b.product_name
ORDER BY orders_together DESC
LIMIT 10;

-- 19. Find the 3 highest revenue products within each category
WITH product_sales AS (
    SELECT 
        category, 
        product_name,
        ROUND(SUM(sales), 2) AS total_sales
    FROM orders
    GROUP BY category, product_name
),
product_rank AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY total_sales DESC
        ) AS sales_rank 
    FROM product_sales
)
SELECT *
FROM product_rank
WHERE sales_rank <= 3
ORDER BY category, sales_rank;

-- 20. How do sales accumulate over time?
WITH monthly_sales AS (
    SELECT 
        YEAR(order_date) AS yr,
        MONTH(order_date) AS month_no,
        ROUND(SUM(sales), 2) AS total_sales
    FROM orders
    GROUP BY yr, month_no
)
SELECT 
    yr,
    month_no,
    ROUND(total_sales, 2) AS monthly_sales,
    ROUND(
        SUM(total_sales) OVER (
            ORDER BY yr, month_no
        ), 2
    ) AS cumulative_sales
FROM monthly_sales
ORDER BY yr, month_no;

-- 21. Calculate the 3-month moving average of sales
WITH monthly_sales AS (
    SELECT 
        YEAR(order_date) AS yr,
        MONTH(order_date) AS month_no,
        SUM(sales) AS total_sales
    FROM orders
    GROUP BY yr, month_no
)
SELECT 
    yr,
    month_no,
    ROUND(total_sales, 2) AS monthly_sales,
    ROUND(
        AVG(total_sales) OVER (
            ORDER BY yr, month_no
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 2
    ) AS moving_avg
FROM monthly_sales
ORDER BY yr, month_no;

-- 22. Classify customers according to their total spending
WITH customer_sales AS (
    SELECT 
        customer_id, 
        customer_name,
        ROUND(SUM(sales), 2) AS total_sales
    FROM orders
    GROUP BY customer_id, customer_name
)
SELECT 
    customer_id,
    customer_name,
    total_sales,
    CASE 
        WHEN total_sales >= 10000 THEN 'High Value'
        WHEN total_sales >= 5000 THEN 'Medium Value'        
        ELSE 'Low Value'
    END AS customer_segment
FROM customer_sales
ORDER BY total_sales DESC;

-- 23. Compare current month sales with next month sales
WITH monthly_sales AS (
    SELECT 
        YEAR(order_date) AS yr, 
        MONTH(order_date) AS month_no,
        ROUND(SUM(sales), 2) AS total_sales
    FROM orders
    GROUP BY yr, month_no
)
SELECT 
    yr,
    month_no,
    total_sales,
    ROUND(
        LEAD(total_sales) OVER (
            ORDER BY yr, month_no
        ), 2
    ) AS next_month_sales
FROM monthly_sales
ORDER BY yr, month_no;

-- 24. Divide customers into 4 spending quartiles
WITH customer_sales AS (
    SELECT 
        customer_id,
        customer_name,
        ROUND(SUM(sales), 2) AS total_sales
    FROM orders
    GROUP BY customer_id, customer_name
)
SELECT 
    customer_id, 
    customer_name,
    total_sales,
    NTILE(4) OVER (
        ORDER BY total_sales DESC
    ) AS customer_quart
FROM customer_sales;

-- 25. Find customers who have purchased furniture
SELECT DISTINCT 
    customer_id,
    customer_name
FROM orders o
WHERE EXISTS (
    SELECT 1
    FROM orders o2
    WHERE o2.customer_id = o.customer_id
        AND o2.category = 'Furniture'
);

-- 26. Category and Sub-category sales summary
SELECT 
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales
FROM orders
GROUP BY category, sub_category WITH ROLLUP;
