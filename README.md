# E-Commerce Revenue Quality, Customer Retention & Fulfillment SLA Analytics

An end-to-end commercial analytics project diagnosing revenue concentration, customer retention leakage, and logistics SLA bottlenecks across **~100,000 real marketplace orders** from the Olist Brazilian E-Commerce dataset.

**Tech Stack:** DuckDB (SQL) | Python (`pandas`, `numpy`, `matplotlib`, `seaborn`) | Power BI Desktop (Multi-Fact Star Schema & DAX) | VS Code

---

## 1. Business Problem

Marketplace Gross Merchandise Value (GMV) expanded rapidly throughout 2017 before flattening in 2018, while shipping costs crept upward and repeat customer rates remained critically low. Leadership required a diagnostic answering:

> **Which product categories, customer segments, and fulfillment bottlenecks are driving revenue concentration and eroding customer retention?**

Full project scope and standardized metric definitions are documented in [`docs/business_brief.md`](docs/business_brief.md) and [`docs/kpi_dictionary.md`](docs/kpi_dictionary.md).

---

## 2. Executive KPI Scorecard & Key Findings

| Metric | Verified Value | Diagnostic Takeaway |
|---|---|---|
| **Delivered Gross Revenue (GMV)** | **R$ 15.42M** (`R$ 15,418,394.83`) | Strong 2017 scaling followed by an H1 2018 order plateau |
| **Delivered Orders / AOV** | **~96K Orders** \| **R$ 159.83** | Stable AOV; growth depends heavily on order volume |
| **Unique Customers / Repeat Rate** | **93,350** \| **3.00%** (`2,801` repeat) | Severe retention leak; 97% of buyers never return |
| **Avg Customer LTV** | **R$ 165** (`R$ 372` for Champions) | Champions spend **2.25x** the marketplace average |
| **Freight-to-Price Ratio** | **14.0% → 18.4%** (Jan 2017–Jul 2018) | Rising shipping burden creating checkout drag |
| **Late Delivery Rate / Avg Days** | **6.77%** \| **12 Days** | Concentrated in BA, RJ, ES and delinquent high-volume sellers |
| **Avg Review Score / 1-Star Rate** | **4.16 / 5.0** \| **9.73%** | Ratings collapse once delays cross 4 days |

* **Growth Plateau & Shipping Creep:** Monthly orders surged through November 2017 (Black Friday peak) before flattening in 2018, while `Freight-to-Price %` climbed over 400 bps from `14.0%` to `18.4%`.
* **Post-Purchase Churn Signal:** `At-Risk High-Spenders` (`13,893` buyers, `R$ 4.09M` GMV, `R$ 294` avg LTV) record the **lowest average review score (`3.97`)** of all six RFM segments—compared to `4.30` for `Champions`.
* **The 4-Day Delivery Satisfaction Cliff:** On-time orders hold `>4.2` stars, while orders delayed `4–7 days` plunge to `~2.1` stars (`>55%` 1-star rate) and `8+ day` delays sink to `~1.7` stars (`>70%` 1-star rate).
* **Regional & Vendor Bottlenecks:** High-volume states **BA (~12.2%)**, **RJ (~12.1%)**, and **ES (~10.7%)** suffer more than **2.5x** the delay rate of **SP (~4.5%)** and **PR (~4.0%)**. Among active vendors (`>= 50` orders), top outliers reach `18%–30%` late delivery rates.

---

## 3. Interactive Power BI Dashboard

### Page 1 — Executive Overview
![Executive Overview](dashboard/screenshots/ecommerce_sales_dashboard_page-0001.jpg)

### Page 2 — Customer Segmentation (RFM) & Retention
![Customer & Retention](dashboard/screenshots/ecommerce_sales_dashboard_page-0002.jpg)

### Page 3 — Fulfillment & Seller Operations SLA
![Fulfillment & Operations SLA](dashboard/screenshots/ecommerce_sales_dashboard_page-0003.jpg)

---

## 4. Python Diagnostic & Statistical Deep Dives

Generated in [`notebooks/02_cohort_and_sla_analysis.ipynb`](notebooks/02_cohort_and_sla_analysis.ipynb) to validate retention cohorts and SLA thresholds before building the Power BI semantic layer.

### Monthly Customer Cohort Retention (Months 1–12)
![Cohort Retention Heatmap](docs/charts/03_cohort_retention_heatmap.png)

### Customer Satisfaction Cliff by Delivery Delay Bucket
![Delivery SLA Review Cliff](docs/charts/02_sla_review_cliff.png)

### Top 10 States by Order Volume — Late Delivery Bottlenecks
![State Logistics Bottlenecks](docs/charts/04_state_logistics_bottlenecks.png)

---

## 5. Data Architecture, Star Schema & Quality Rigor

    Raw Olist CSVs (9 relational tables, ~100k orders)
       |
       v
    DuckDB Analytical Warehouse (sql/00_load_and_audit.py)
       |-- 01_monthly_kpis.sql          (MoM growth, AOV, freight drag)
       |-- 02_category_pareto.sql       (80/20 category revenue concentration)
       |-- 03_customer_rfm.sql          (Deterministic RFM on customer_unique_id)
       +-- 04_delivery_sla_reviews.sql  (Deduplicated reviews vs. delay buckets)
       |
       v
    Python Cleaning, Cohort Matrix & Star Schema Export (notebooks/)
       |-- Automated reconciliation: Order GMV == Line-Item GMV to R$ 0.01
       |-- 6 Star Schema CSVs exported to data/processed/star_schema/
       +-- Diagnostic plots exported to docs/charts/
       |
       v
    Power BI Semantic Model & Executive Report (dashboard/ecommerce_sales_dashboard.pbix)
       +-- 22 DAX measures (DATEADD time intelligence & TREATAS Seller SLA scoring)

### Power BI Multi-Fact Star Schema

![Power BI Star Schema Model](dashboard/screenshots/6-star-schema.png)

| Table | Type | Grain / Primary Key | Relationships |
|---|---|---|---|
| `fact_orders` | Fact | 1 row per delivered `order_id` | Linked to `dim_date`, `dim_customers` |
| `fact_order_items` | Fact | 1 row per delivered line item | Linked to `dim_date`, `dim_customers`, `dim_products`, `dim_sellers` |
| `dim_customers` | Dimension | 1 row per `customer_unique_id` | `1:*` single-direction to both facts |
| `dim_date` | Dimension | Continuous daily calendar (`order_date`) | Marked as Date Table; `1:*` to both facts |
| `dim_products` | Dimension | 1 row per `product_id` (English category) | `1:*` single-direction to `fact_order_items` |
| `dim_sellers` | Dimension | 1 row per `seller_id` | `1:*` single-direction to `fact_order_items` |

### Data Engineering Traps Resolved
* **Fan-Out Join Prevention:** Pre-aggregated `order_items` and `order_payments` to order grain before joining, ensuring GMV reconciles identically across SQL, Python, and Power BI (`R$ 15,418,394.83`).
* **Customer Identity Resolution:** Modeled repeat rate, LTV, and RFM on `customer_unique_id` rather than per-order `customer_id`.
* **Duplicate Reviews & Boundary Noise:** Deduplicated `order_reviews` on `review_id` (keeping the latest answer timestamp) and applied `dim_date[is_clean_trend_window]` to isolate Jan 2017–Aug 2018 trendlines from partial 2016 launch months.
* **No Bi-Directional Filters:** Kept all Star Schema relationships strictly single-direction (`1:*`) and used `TREATAS` in DAX to propagate `order_id` virtually for Seller SLA scoring.

---

## 6. Business Recommendations Summary

| Focus Area | Recommended Action | Target KPI |
|---|---|---|
| **Logistics & Seller SLA** | Enforce `<15%` late-delivery SLA for active sellers (`>=50` orders), add `+2–3 day` ETA buffers for `BA/RJ/ES`, and automate pre-breach alerts | Cut Late Delivery Rate from `6.77%` to `<4.5%` |
| **CRM & Retention** | Target `28.3K` high-value one-time buyers (`R$ 8.44M` historical GMV) with 30-day post-delivery free-shipping vouchers across replenishable categories | Lift Repeat Rate from `3.00%` to `5.00%` (`~R$ 226K` incremental GMV) |
| **Pricing & Freight** | Pilot Free Shipping over `R$ 199` (`+25%` above AOV) with multi-item cart bundles in core metro states (`SP`, `MG`, `PR`) | Raise AOV from `R$ 159.83` to `R$ 180+`; pull Freight-to-Price `<16%` |

Read the complete stakeholder report in [`docs/executive_summary.md`](docs/executive_summary.md).

---

## 7. Repository Structure

    ecommerce-sales-analytics/
    |-- README.md
    |-- requirements.txt
    |-- .gitignore
    |-- data/
    |   +-- README.md
    |-- sql/
    |   |-- 00_load_and_audit.py
    |   |-- run_query.py
    |   |-- 01_monthly_kpis.sql
    |   |-- 02_category_pareto.sql
    |   |-- 03_customer_rfm.sql
    |   +-- 04_delivery_sla_reviews.sql
    |-- notebooks/
    |   |-- 01_cleaning_eda.ipynb
    |   +-- 02_cohort_and_sla_analysis.ipynb
    |-- dashboard/
    |   |-- ecommerce_sales_dashboard.pbix
    |   |-- theme_executive.json
    |   +-- screenshots/
    |       |-- ecommerce_sales_dashboard_page-0001.jpg
    |       |-- ecommerce_sales_dashboard_page-0002.jpg
    |       |-- ecommerce_sales_dashboard_page-0003.jpg
    |       +-- 6-star-schema.png
    +-- docs/
        |-- business_brief.md
        |-- kpi_dictionary.md
        |-- executive_summary.md
        +-- charts/
            |-- 01_monthly_revenue_trend.png
            |-- 02_sla_review_cliff.png
            |-- 03_cohort_retention_heatmap.png
            +-- 04_state_logistics_bottlenecks.png

---

## 8. How to Reproduce Locally

    git clone https://github.com/<your-username>/ecommerce-sales-analytics.git
    cd ecommerce-sales-analytics

    python -m venv .venv
    .\.venv\Scripts\Activate.ps1
    pip install -r requirements.txt

    # 1. Download raw Olist CSVs into data/raw/ (see data/README.md)
    # 2. Load DuckDB warehouse and run audit
    python sql/00_load_and_audit.py

    # 3. Execute analytical SQL suite
    python sql/run_query.py sql/01_monthly_kpis.sql
    python sql/run_query.py sql/02_category_pareto.sql
    python sql/run_query.py sql/03_customer_rfm.sql
    python sql/run_query.py sql/04_delivery_sla_reviews.sql

    # 4. Run notebooks/01_cleaning_eda.ipynb and notebooks/02_cohort_and_sla_analysis.ipynb
    # 5. Open dashboard/ecommerce_sales_dashboard.pbix in Power BI Desktop

---

## 9. Dataset Attribution & Contact

* **Dataset:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle, CC BY-NC-SA 4.0).
* **Author:** Snehanshu Mukhopadhyaya — [LinkedIn](https://www.linkedin.com/in/snehanshu-mukhopadhyay/) | [GitHub](https://github.com/Snehanshu-Mukhopadhyay-5m)