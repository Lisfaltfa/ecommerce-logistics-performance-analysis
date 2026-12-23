-- E-Commerce Logistics Performance Analysis (2026)
-- SQL dialect: SQLite (window functions required; SQLite 3.25+).
-- Source: original queries from the project notebook, organized for review.
-- Prerequisite: run data cleaning and SQLite import cells in the notebook.
-- Database: ecommerce_logistics.db; table: orders (42 cleaned fields).
-- Dataset: https://www.kaggle.com/datasets/datascikhan/e-commerce-delivery-and-shipping-data-2026
-- Dataset is synthetic. Findings are descriptive, not causal.
-- On-time and late rate queries filter delivered orders unless otherwise noted.
-- Cost ratios are expressed as percentages, not fractions.
-- Run each query separately to inspect its result set.


-- 01. Overall order and customer KPIs
SELECT
    COUNT(*) AS total_orders,

    COUNT(DISTINCT customer_id) AS total_customers,

    SUM(order_value_usd) AS total_order_value,

    SUM(shipping_cost_usd) AS total_shipping_cost,

    ROUND(AVG(shipping_cost_usd), 2)
        AS avg_shipping_cost,

    ROUND(AVG(customer_rating), 2)
        AS avg_customer_rating

FROM orders;

-- 02. Completed-order delivery KPIs
SELECT
    COUNT(*) AS total_delivered_orders,

    SUM(is_late) AS late_orders,

    COUNT(*) - SUM(is_late) AS on_time_orders,

    ROUND(
        AVG(is_late) * 100, 2
    ) AS late_delivery_rate,

    ROUND(
        (1 - AVG(is_late)) * 100, 2
    ) AS on_time_delivery_rate

FROM orders
WHERE delivery_status = 'Delivered';

-- 03. Carrier performance
SELECT
    carrier,

    COUNT(*) AS delivered_orders,

    SUM(is_late) AS late_orders,

    ROUND(
        (1 - AVG(is_late)) * 100, 2
    ) AS on_time_rate,

    ROUND(AVG(actual_delivery_days), 2)
        AS avg_delivery_days,

    ROUND(AVG(delivery_delay_days), 2)
        AS avg_delay_all_delivered,

    ROUND(AVG(shipping_cost_usd), 2)
        AS avg_shipping_cost

FROM orders

WHERE delivery_status = 'Delivered'

GROUP BY carrier

ORDER BY on_time_rate DESC;

-- 04. Monthly trends by order placement date
SELECT
    year_month,

    COUNT(*) AS total_delivered_orders,

    SUM(is_late) AS late_orders,

    ROUND(
        (1 - AVG(is_late)) * 100, 2
    ) AS on_time_rate,

    ROUND(AVG(actual_delivery_days), 2)
        AS avg_delivery_days,

    ROUND(AVG(shipping_cost_usd), 2)
        AS avg_shipping_cost

FROM orders

WHERE delivery_status = 'Delivered'

GROUP BY year_month

ORDER BY year_month;

-- 05. Shipping method performance
SELECT
    shipping_method,

    COUNT(*) AS delivered_orders,

    ROUND(AVG(actual_delivery_days), 2)
        AS avg_delivery_days,

    ROUND(AVG(promised_delivery_days), 2)
        AS avg_promised_days,

    ROUND(
        (1 - AVG(is_late)) * 100, 2
    ) AS on_time_rate,

    ROUND(AVG(shipping_cost_usd), 2)
        AS avg_shipping_cost,

    ROUND(AVG(distance_km), 2)
        AS avg_distance_km

FROM orders

WHERE delivery_status = 'Delivered'

GROUP BY shipping_method

ORDER BY on_time_rate DESC;

-- 06. Distance band performance
SELECT
    CASE
        WHEN distance_km < 500
            THEN 'Short Distance'

        WHEN distance_km < 2000
            THEN 'Medium Distance'

        WHEN distance_km < 5000
            THEN 'Long Distance'

        ELSE 'Very Long Distance'
    END AS distance_category,

    COUNT(*) AS delivered_orders,

    ROUND(AVG(distance_km), 2)
        AS avg_distance_km,

    ROUND(AVG(actual_delivery_days), 2)
        AS avg_delivery_days,

    ROUND(AVG(is_late) * 100, 2)
        AS late_delivery_rate,

    ROUND(AVG(shipping_cost_usd), 2)
        AS avg_shipping_cost

FROM orders

WHERE delivery_status = 'Delivered'

GROUP BY distance_category

ORDER BY avg_distance_km;

-- 07. Carrier performance by shipping method
SELECT
    carrier,
    shipping_method,

    COUNT(*) AS delivered_orders,

    ROUND(
        (1 - AVG(is_late)) * 100, 2
    ) AS on_time_rate,

    ROUND(AVG(shipping_cost_usd), 2)
        AS avg_shipping_cost,

    ROUND(AVG(distance_km), 2)
        AS avg_distance_km

FROM orders

WHERE delivery_status = 'Delivered'

GROUP BY carrier, shipping_method

ORDER BY shipping_method, on_time_rate DESC;

-- 08. Top three carriers per shipping method (including ties)
WITH carrier_performance AS (
    SELECT
        carrier,
        shipping_method,
        COUNT(*) AS delivered_orders,
        (1 - AVG(is_late)) * 100 AS on_time_rate,
        AVG(shipping_cost_usd) AS avg_shipping_cost
    FROM orders
    WHERE delivery_status = 'Delivered'
    GROUP BY carrier, shipping_method
),

ranked_carriers AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY shipping_method
            ORDER BY on_time_rate DESC
        ) AS performance_rank
    FROM carrier_performance
)

SELECT
    shipping_method,
    carrier,
    delivered_orders,
    ROUND(on_time_rate, 2) AS on_time_rate,
    ROUND(avg_shipping_cost, 2) AS avg_shipping_cost,
    performance_rank
FROM ranked_carriers
WHERE performance_rank <= 3
ORDER BY shipping_method, performance_rank;

-- 09. Warehouse performance
SELECT
    warehouse_id,
    warehouse_city,
    COUNT(*) AS delivered_orders,

    ROUND(AVG(warehouse_processing_hours), 2)
        AS avg_processing_hours,

    ROUND(AVG(actual_delivery_days), 2)
        AS avg_delivery_days,

    ROUND(AVG(is_late) * 100, 2)
        AS late_delivery_rate,

    ROUND(AVG(shipping_cost_usd), 2)
        AS avg_shipping_cost

FROM orders

WHERE delivery_status = 'Delivered'

GROUP BY warehouse_id, warehouse_city

ORDER BY avg_processing_hours ASC;

-- 10. Weather and delivery delays
SELECT
    weather_condition,

    COUNT(*) AS delivered_orders,

    ROUND(AVG(actual_delivery_days), 2)
        AS avg_delivery_days,

    ROUND(AVG(is_late) * 100, 2)
        AS late_delivery_rate,

    ROUND(
        AVG(
            CASE WHEN is_late = 1
            THEN delivery_delay_days
            END
        ), 2
    ) AS avg_delay_when_late

FROM orders

WHERE delivery_status = 'Delivered'

GROUP BY weather_condition

ORDER BY late_delivery_rate DESC;

-- 11. Customer satisfaction and return requests
SELECT
    late_delivery,

    COUNT(*) AS delivered_orders,

    ROUND(AVG(customer_rating), 2)
        AS avg_customer_rating,

    SUM(is_return_requested)
        AS return_requests,

    ROUND(AVG(is_return_requested) * 100, 2)
        AS return_request_rate

FROM orders

WHERE delivery_status = 'Delivered'

GROUP BY late_delivery;

-- 12. Distribution of return reasons
SELECT
    return_reason,

    COUNT(*) AS total_return_requests,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*)
         FROM orders
         WHERE return_requested = 'Yes'),
        2
    ) AS percentage

FROM orders

WHERE return_requested = 'Yes'

GROUP BY return_reason

ORDER BY total_return_requests DESC;

-- 13. Shipping cost sensitivity excluding $500 orders
SELECT
    'All Orders' AS scenario,

    COUNT(*) AS total_orders,

    ROUND(AVG(shipping_cost_usd), 2)
        AS avg_shipping_cost,

    ROUND(AVG(shipping_cost_ratio), 2)
        AS mean_cost_ratio,

    ROUND(
        SUM(shipping_cost_usd) * 100.0 /
        SUM(order_value_usd), 2
    ) AS overall_cost_ratio

FROM orders

UNION ALL

SELECT
    'Excluding $500 Orders' AS scenario,

    COUNT(*) AS total_orders,

    ROUND(AVG(shipping_cost_usd), 2)
        AS avg_shipping_cost,

    ROUND(AVG(shipping_cost_ratio), 2)
        AS mean_cost_ratio,

    ROUND(
        SUM(shipping_cost_usd) * 100.0 /
        SUM(order_value_usd), 2
    ) AS overall_cost_ratio

FROM orders

WHERE shipping_cost_usd < 500;

-- 14. Carrier performance against shipping method benchmark
WITH method_benchmark AS (
    SELECT
        shipping_method,
        (1 - AVG(is_late)) * 100 AS benchmark_rate

    FROM orders

    WHERE delivery_status = 'Delivered'

    GROUP BY shipping_method
),

carrier_performance AS (
    SELECT
        carrier,
        shipping_method,
        COUNT(*) AS delivered_orders,
        (1 - AVG(is_late)) * 100 AS carrier_rate

    FROM orders

    WHERE delivery_status = 'Delivered'

    GROUP BY carrier, shipping_method
)

SELECT
    c.carrier,
    c.shipping_method,
    c.delivered_orders,

    ROUND(c.carrier_rate, 2) AS on_time_rate,

    ROUND(m.benchmark_rate, 2) AS benchmark_rate,

    ROUND(c.carrier_rate - m.benchmark_rate, 2)
        AS performance_gap

FROM carrier_performance AS c

INNER JOIN method_benchmark AS m
    ON c.shipping_method = m.shipping_method

ORDER BY c.shipping_method, performance_gap DESC;
