# KPI & Metric Dictionary

Every metric below is standardized across SQL scripts, Python notebooks, and Power BI DAX measures so all teams report identical numbers.

| KPI Name | Business Definition | Formula / Logic | Grain | Primary Table(s) |
|---|---|---|---|---|
| **Gross Revenue (GMV)** | Total paid value of delivered orders including freight | `SUM(price + freight_value)` where `order_status = 'delivered'` | Order Item | `orders`, `order_items` |
| **Net Item Revenue** | Merchandise sales excluding shipping charges | `SUM(price)` where `order_status = 'delivered'` | Order Item | `orders`, `order_items` |
| **Total Orders** | Count of unique completed orders | `COUNT(DISTINCT order_id)` where `order_status = 'delivered'` | Order | `orders` |
| **Average Order Value (AOV)** | Average total spend per completed order | `Gross Revenue / Total Orders` | Order | `orders`, `order_items` |
| **MoM Revenue Growth (%)** | Month-over-month percentage change in Gross Revenue | `(Current Month Rev - Prior Month Rev) / Prior Month Rev * 100` | Month | `orders`, `order_items` |
| **Freight-to-Price Ratio (%)** | Shipping cost burden relative to item value | `SUM(freight_value) / SUM(price) * 100` | Order / Category | `order_items`, `products` |
| **Repeat Customer Rate (%)** | Share of unique buyers placing 2 or more delivered orders | `COUNT(unique customers with orders >= 2) / COUNT(DISTINCT customer_unique_id) * 100` | Customer | `orders`, `customers` |
| **Delivery Lead Time (Days)** | Actual calendar days from purchase to customer delivery | `order_delivered_customer_date - order_purchase_timestamp` | Order | `orders` |
| **Late Delivery Rate (%)** | Percentage of delivered orders arriving after estimated date | `COUNT(orders where delivered_date > estimated_date) / Total Delivered Orders * 100` | Order | `orders` |
| **Average Review Score** | Mean 1-to-5 star rating after deduplicating `review_id` | `AVG(review_score)` on deduplicated reviews | Order | `order_reviews` |
| **RFM Segment** | Customer value tier based on Recency, Frequency, and Monetary quintiles | Score 1–5 per dimension; group into Champions, Loyal, At-Risk, Hibernating | Customer | `orders`, `customers`, `order_items` |