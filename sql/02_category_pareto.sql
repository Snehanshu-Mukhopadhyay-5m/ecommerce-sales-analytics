WITH category_sales AS (
    SELECT
        COALESCE(ct.product_category_name_english, p.product_category_name, 'uncategorized') AS category,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COUNT(*) AS items_sold,
        ROUND(SUM(oi.price), 2) AS net_item_revenue,
        ROUND(SUM(oi.freight_value), 2) AS freight_revenue,
        ROUND(SUM(oi.price + oi.freight_value), 2) AS gross_revenue
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    LEFT JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY 1
),
ranked_categories AS (
    SELECT
        category,
        total_orders,
        items_sold,
        net_item_revenue,
        freight_revenue,
        gross_revenue,
        ROUND(100.0 * freight_revenue / NULLIF(net_item_revenue, 0), 2) AS freight_to_price_pct,
        ROUND(100.0 * gross_revenue / SUM(gross_revenue) OVER (), 2) AS revenue_share_pct,
        ROUND(
            100.0 * SUM(gross_revenue) OVER (
                ORDER BY gross_revenue DESC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) / SUM(gross_revenue) OVER (),
            2
        ) AS cumulative_revenue_pct
    FROM category_sales
)
SELECT
    category,
    total_orders,
    items_sold,
    gross_revenue,
    freight_to_price_pct,
    revenue_share_pct,
    cumulative_revenue_pct,
    CASE
        WHEN cumulative_revenue_pct <= 80.0 THEN 'Top 80% Core'
        ELSE 'Long Tail 20%'
    END AS pareto_tier
FROM ranked_categories
ORDER BY gross_revenue DESC;