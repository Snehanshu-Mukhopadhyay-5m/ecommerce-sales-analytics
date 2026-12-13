WITH snapshot AS (
    SELECT MAX(CAST(order_purchase_timestamp AS TIMESTAMP)) AS max_order_ts
    FROM orders
    WHERE order_status = 'delivered'
),
customer_metrics AS (
    SELECT
        c.customer_unique_id,
        DATE_DIFF('day', MAX(CAST(o.order_purchase_timestamp AS TIMESTAMP)), s.max_order_ts) AS recency_days,
        COUNT(DISTINCT o.order_id) AS frequency,
        ROUND(SUM(oi.price + oi.freight_value), 2) AS monetary
    FROM orders o
    INNER JOIN customers c
        ON o.customer_id = c.customer_id
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    CROSS JOIN snapshot s
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id, s.max_order_ts
),
rfm_scored AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        CASE
            WHEN frequency >= 3 THEN 5
            WHEN frequency = 2 THEN 3
            ELSE 1
        END AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
    FROM customer_metrics
),
rfm_segmented AS (
    SELECT
        *,
        CASE
            WHEN frequency >= 2 AND r_score >= 4 AND m_score >= 4 THEN 'Champions (Repeat High-Value)'
            WHEN frequency >= 2 THEN 'Loyal Repeat Buyers'
            WHEN r_score >= 4 AND m_score >= 4 THEN 'High-Value Recent One-Time'
            WHEN r_score >= 4 THEN 'Recent One-Time Buyers'
            WHEN r_score IN (2, 3) AND m_score >= 4 THEN 'At-Risk High-Spenders'
            ELSE 'Hibernating / Low-Value'
        END AS rfm_segment
    FROM rfm_scored
)
SELECT
    rfm_segment,
    COUNT(*) AS customer_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS customer_share_pct,
    ROUND(SUM(monetary), 2) AS total_revenue,
    ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 2) AS revenue_share_pct,
    ROUND(AVG(recency_days), 1) AS avg_recency_days,
    ROUND(AVG(frequency), 2) AS avg_orders,
    ROUND(AVG(monetary), 2) AS avg_ltv
FROM rfm_segmented
GROUP BY 1
ORDER BY total_revenue DESC;