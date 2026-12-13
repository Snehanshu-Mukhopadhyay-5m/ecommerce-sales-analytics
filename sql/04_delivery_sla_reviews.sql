WITH dedup_reviews AS (
    SELECT
        order_id,
        review_score
    FROM (
        SELECT
            review_id,
            order_id,
            review_score,
            ROW_NUMBER() OVER (
                PARTITION BY review_id
                ORDER BY review_answer_timestamp DESC
            ) AS rn
        FROM order_reviews
    )
    WHERE rn = 1
),
order_review_agg AS (
    SELECT
        order_id,
        AVG(review_score) AS avg_review_score,
        MAX(CASE WHEN review_score = 1 THEN 1 ELSE 0 END) AS has_one_star
    FROM dedup_reviews
    GROUP BY 1
),
delivered_sla AS (
    SELECT
        o.order_id,
        DATE_DIFF(
            'day',
            CAST(o.order_purchase_timestamp AS TIMESTAMP),
            CAST(o.order_delivered_customer_date AS TIMESTAMP)
        ) AS delivery_days,
        DATE_DIFF(
            'day',
            CAST(o.order_estimated_delivery_date AS TIMESTAMP),
            CAST(o.order_delivered_customer_date AS TIMESTAMP)
        ) AS delay_days,
        r.avg_review_score,
        r.has_one_star
    FROM orders o
    LEFT JOIN order_review_agg r
        ON o.order_id = r.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND CAST(o.order_delivered_customer_date AS TIMESTAMP) >= CAST(o.order_purchase_timestamp AS TIMESTAMP)
)
SELECT
    CASE
        WHEN delay_days <= 0 THEN '1. On-Time / Early'
        WHEN delay_days BETWEEN 1 AND 3 THEN '2. Late (1-3 Days)'
        WHEN delay_days BETWEEN 4 AND 7 THEN '3. Late (4-7 Days)'
        WHEN delay_days BETWEEN 8 AND 14 THEN '4. Late (8-14 Days)'
        ELSE '5. Severe Delay (15+ Days)'
    END AS delivery_bucket,
    COUNT(*) AS order_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS order_share_pct,
    ROUND(AVG(delivery_days), 1) AS avg_delivery_days,
    ROUND(AVG(avg_review_score), 2) AS avg_review_score,
    ROUND(100.0 * AVG(has_one_star), 2) AS one_star_rate_pct
FROM delivered_sla
GROUP BY 1
ORDER BY 1;