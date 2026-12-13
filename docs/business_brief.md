# Business Brief: E-Commerce Revenue Quality, Retention & Fulfillment Diagnostic

**Prepared by:** Data Analytics Intern  
**Stakeholders:** VP of Commercial Operations, Head of Logistics, CRM Lead  
**Dataset:** Olist Brazilian E-Commerce Marketplace (~100,000 orders, 2016–2018)  
**Status:** Phase 1 — Scoping & Data Architecture  

---

## 1. Executive Context
Marketplace Gross Merchandise Value (GMV) expanded rapidly over the past two years, yet leadership faces two operational warning signs: customer acquisition costs are rising while repeat purchase rates remain flat, and customer satisfaction scores drop sharply across specific shipping corridors. Before allocating next quarter's marketing and logistics budget, leadership requires an end-to-end diagnostic separating healthy revenue growth from operational leakage.

## 2. Primary Business Question
**Which product categories, customer segments, and fulfillment bottlenecks are driving revenue concentration and eroding customer retention?**

## 3. Diagnostic Sub-Questions
1. **Revenue & Growth Quality:** Is monthly revenue growth driven by order volume or Average Order Value (AOV), and how heavily do shipping freight costs weigh on low-ticket categories?
2. **Product & Seller Concentration (80/20 Rule):** Which top categories and geographic seller hubs account for 80% of total revenue?
3. **Customer Retention & Value (RFM & Cohorts):** What share of buyers return for a second purchase, and which acquisition cohorts show the highest Lifetime Value (LTV)?
4. **Delivery SLA & Customer Experience:** At what exact delivery delay threshold do customer review scores collapse, and which states experience the worst shipping delays?

## 4. Scope & Inclusion Rules
* **In Scope:** Delivered orders (`order_status = 'delivered'`) for revenue, AOV, delivery SLA, and cohort retention analysis. Cancelled and unavailable orders are isolated separately to measure fulfillment loss.
* **Core Tables (8 of 9):** `orders`, `order_items`, `customers`, `products`, `order_payments`, `order_reviews`, `sellers`, and `product_category_name_translation`. Geolocation coordinates are excluded unless required for zip-level mapping.
* **Key Grain Rule:** All order-level financials must reconcile to the exact sum of item `price` plus `freight_value` in `order_items` to prevent join fan-out.

## 5. Final Deliverables
1. Modular SQL query suite (`sql/`) for KPIs, Pareto ranking, and RFM segmentation.
2. Reproducible Python cleaning, quality-audit, and cohort analysis notebooks (`notebooks/`).
3. Three-page interactive Power BI Executive Dashboard (`dashboard/`).
4. Quantified Executive Summary & Action Plan (`docs/executive_summary.md`) structured by Finding, Business Impact, Recommended Action, and Owner.