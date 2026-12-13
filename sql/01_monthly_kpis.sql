WITH delivered_order_totals AS (
    SELECT
        o.order_id,
        c.customer_unique_id,
        DATE_TRUNC('month', CAST(o.order_purchase_timestamp AS TIMESTAMP)) AS order_month,
        SUM(oi.price) AS net_item_revenue,
        SUM(oi.freight_value) AS freight_revenue,
        SUM(oi.price + oi.freight_value) AS gross_order_value
    FROM orders o
    INNER JOIN customers c
        ON o.customer_id = c.customer_id
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1, 2, 3
),
monthly_metrics AS (
    SELECT
        order_month,
        COUNT(DISTINCT order_id) AS total_orders,
        COUNT(DISTINCT customer_unique_id) AS active_unique_customers,
        ROUND(SUM(net_item_revenue), 2) AS net_item_revenue,
        ROUND(SUM(freight_revenue), 2) AS freight_revenue,
        ROUND(SUM(gross_order_value), 2) AS gross_revenue,
        ROUND(AVG(gross_order_value), 2) AS aov,
        ROUND(100.0 * SUM(freight_revenue) / NULLIF(SUM(net_item_revenue), 0), 2) AS freight_to_price_pct
    FROM delivered_order_totals
    GROUP BY 1
)
SELECT
    STRFTIME(order_month, '%Y-%m') AS month,
    total_orders,
    active_unique_customers,
    net_item_revenue,
    freight_revenue,
    gross_revenue,
    aov,
    freight_to_price_pct,
    ROUND(
        100.0 * (gross_revenue - LAG(gross_revenue) OVER (ORDER BY order_month))
        / NULLIF(LAG(gross_revenue) OVER (ORDER BY order_month), 0),
        2
    ) AS mom_revenue_growth_pct
FROM monthly_metrics
ORDER BY order_month;