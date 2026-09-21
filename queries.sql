queries.sql
-- =========================================================
-- E-Commerce Analytics Queries
-- Focus: CTEs, Window Functions, LTV, and Cohort Retention
-- =========================================================

USE ecommerce_analytics;

-- ---------------------------------------------------------
-- 1. Customer Lifetime Value (LTV) & Spend Segmentation
-- Techniques: CTEs, Window Functions (DENSE_RANK)
-- ---------------------------------------------------------
WITH CustomerRevenue AS (
    SELECT 
        c.customer_id,
        CONCAT(c.first_name, ' ', c.last_name) AS full_name,
        c.city,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.quantity * oi.item_price) AS total_spent
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY c.customer_id, c.first_name, c.last_name, c.city
)
SELECT 
    customer_id,
    full_name,
    city,
    total_orders,
    ROUND(total_spent, 2) AS lifetime_value,
    DENSE_RANK() OVER (ORDER BY total_spent DESC) AS spend_rank,
    CASE 
        WHEN total_spent >= 250 THEN 'High-LTV Tier'
        WHEN total_spent >= 100 THEN 'Mid-LTV Tier'
        ELSE 'Standard Tier'
    END AS customer_tier
FROM CustomerRevenue
ORDER BY spend_rank;

-- ---------------------------------------------------------
-- 2. Order Sequence & Purchase Frequency Tracking
-- Techniques: ROW_NUMBER(), LAG() window function
-- ---------------------------------------------------------
WITH OrderSequence AS (
    SELECT 
        o.order_id,
        o.customer_id,
        o.order_date,
        ROW_NUMBER() OVER (
            PARTITION BY o.customer_id 
            ORDER BY o.order_date ASC
        ) AS order_sequence_num,
        LAG(o.order_date) OVER (
            PARTITION BY o.customer_id 
            ORDER BY o.order_date ASC
        ) AS previous_order_date
    FROM orders o
)
SELECT 
    os.customer_id,
    os.order_id,
    os.order_sequence_num,
    os.order_date,
    os.previous_order_date,
    DATEDIFF(os.order_date, os.previous_order_date) AS days_between_orders
FROM OrderSequence os;

-- ---------------------------------------------------------
-- 3. 45-Day Repeat Purchase Retention Analysis
-- Identifies if repeat orders occur within or past the 45-day window
-- ---------------------------------------------------------
WITH RepeatIntervals AS (
    SELECT 
        o.customer_id,
        o.order_id,
        o.order_date,
        ROW_NUMBER() OVER (PARTITION BY o.customer_id ORDER BY o.order_date) AS purchase_number,
        DATEDIFF(
            o.order_date, 
            LAG(o.order_date) OVER (PARTITION BY o.customer_id ORDER BY o.order_date)
        ) AS days_since_last_order
    FROM orders o
)
SELECT 
    customer_id,
    order_id,
    days_since_last_order,
    CASE 
        WHEN days_since_last_order IS NULL THEN 'First Purchase'
        WHEN days_since_last_order <= 45 THEN 'Retained (< 45 Days)'
        ELSE 'Churn Risk / Delayed (> 45 Days)'
    END AS retention_window_status
FROM RepeatIntervals
WHERE purchase_number > 1;

-- ---------------------------------------------------------
-- 4. Category Performance & Margin Contribution
-- Isolates margins and volume by category
-- ---------------------------------------------------------
SELECT 
    p.category,
    COUNT(DISTINCT o.order_id) AS orders_count,
    SUM(oi.quantity) AS units_sold,
    ROUND(SUM(oi.quantity * oi.item_price), 2) AS total_revenue,
    ROUND(SUM(oi.quantity * (oi.item_price - p.cost_price)), 2) AS gross_profit,
    ROUND((SUM(oi.quantity * (oi.item_price - p.cost_price)) / SUM(oi.quantity * oi.item_price)) * 100, 2) AS margin_percentage
FROM products p
JOIN order_items oi ON p.product_id = oi.product_id
JOIN orders o ON oi.order_id = o.order_id
GROUP BY p.category
ORDER BY gross_profit DESC;
