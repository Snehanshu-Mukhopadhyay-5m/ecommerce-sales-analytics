from pathlib import Path
import duckdb

RAW_DIR = Path("data/raw")
DB_PATH = Path("data/olist.duckdb")

TABLE_MAP = {
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "customers": "olist_customers_dataset.csv",
    "products": "olist_products_dataset.csv",
    "order_payments": "olist_order_payments_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "geolocation": "olist_geolocation_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
}


def load_tables(con: duckdb.DuckDBPyConnection) -> None:
    missing = [f for f in TABLE_MAP.values() if not (RAW_DIR / f).exists()]
    if missing:
        raise FileNotFoundError(f"Missing CSV files in {RAW_DIR}: {missing}")

    for table_name, filename in TABLE_MAP.items():
        csv_path = (RAW_DIR / filename).as_posix()
        con.execute(
            f"""
            CREATE OR REPLACE TABLE {table_name} AS
            SELECT * FROM read_csv('{csv_path}', header = true, auto_detect = true)
            """
        )


def run_audit(con: duckdb.DuckDBPyConnection) -> None:
    print("\n=== 1. TABLE INVENTORY ===")
    for table_name in TABLE_MAP:
        row_count = con.execute(f"SELECT COUNT(*) FROM {table_name}").fetchall()[0][0]
        col_count = con.execute(f"SELECT COUNT(*) FROM (DESCRIBE {table_name})").fetchall()[0][0]
        print(f"{table_name:<22} | rows: {row_count:>10,} | cols: {col_count:>2}")

    print("\n=== 2. ORDER STATUS BREAKDOWN ===")
    con.sql(
        """
        SELECT
            order_status,
            COUNT(*) AS order_count,
            ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS pct_share
        FROM orders
        GROUP BY 1
        ORDER BY 2 DESC
        """
    ).show()

    print("\n=== 3. KEY & GRANULARITY TRAPS ===")
    con.sql(
        """
        SELECT
            'customers_id_vs_unique' AS check_name,
            COUNT(DISTINCT customer_id) AS metric_a,
            COUNT(DISTINCT customer_unique_id) AS metric_b,
            COUNT(DISTINCT customer_id) - COUNT(DISTINCT customer_unique_id) AS difference
        FROM customers
        UNION ALL
        SELECT
            'duplicate_review_ids' AS check_name,
            COUNT(*) AS metric_a,
            COUNT(DISTINCT review_id) AS metric_b,
            COUNT(*) - COUNT(DISTINCT review_id) AS difference
        FROM order_reviews
        UNION ALL
        SELECT
            'multi_item_order_rows' AS check_name,
            COUNT(*) AS metric_a,
            COUNT(DISTINCT order_id) AS metric_b,
            COUNT(*) - COUNT(DISTINCT order_id) AS difference
        FROM order_items
        """
    ).show()

    print("\n=== 4. DATA QUALITY ANOMALIES ===")
    con.sql(
        """
        SELECT
            COUNT(*) FILTER (
                WHERE order_status = 'delivered'
                  AND order_delivered_customer_date IS NULL
            ) AS delivered_missing_date,
            COUNT(*) FILTER (
                WHERE order_delivered_customer_date < order_purchase_timestamp
            ) AS negative_delivery_days,
            MIN(order_purchase_timestamp) AS first_order_date,
            MAX(order_purchase_timestamp) AS last_order_date
        FROM orders
        """
    ).show()

    print("\n=== 5. DELIVERED REVENUE RECONCILIATION BASELINE ===")
    con.sql(
        """
        SELECT
            COUNT(DISTINCT o.order_id) AS delivered_orders,
            COUNT(*) AS delivered_line_items,
            ROUND(SUM(oi.price), 2) AS net_item_revenue,
            ROUND(SUM(oi.freight_value), 2) AS total_freight_revenue,
            ROUND(SUM(oi.price + oi.freight_value), 2) AS gross_revenue
        FROM orders o
        INNER JOIN order_items oi
            ON o.order_id = oi.order_id
        WHERE o.order_status = 'delivered'
        """
    ).show()


def main() -> None:
    con = duckdb.connect(str(DB_PATH))
    try:
        load_tables(con)
        run_audit(con)
    finally:
        con.close()


if __name__ == "__main__":
    main()