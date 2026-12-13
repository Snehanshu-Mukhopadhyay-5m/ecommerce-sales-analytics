# Executive Summary: E-Commerce Revenue Quality, Retention & Fulfillment Diagnostic

**Prepared by:** Data Analytics Intern  
**Audience:** VP of Commercial Operations, Head of Logistics, CRM Lead  
**Scope:** Olist Brazilian E-Commerce Marketplace (`R$ 15.42M` Delivered GMV | `~96K` Delivered Orders | `93,350` Unique Customers)  

---

## 1. Headline Scorecard

| Metric | Verified Result | Operational Diagnosis |
|---|---|---|
| **Delivered Gross Revenue (GMV)** | `R$ 15,418,394.83` (`R$ 15.42M`) | Rapid 2017 expansion followed by a flat order plateau in H1 2018 |
| **Average Order Value (AOV)** | `R$ 159.83` | Stable across months; top-line growth depends almost entirely on order volume |
| **Unique Repeat Customer Rate** | `3.00%` (`2,801` of `93,350` buyers) | Critical retention leak; `97%` of buyers never place a second order |
| **Freight-to-Price Ratio** | `14.0%` (Jan 2017) → `18.4%` (Jul 2018) | Rising shipping burden eroding net conversion on mid- and low-ticket baskets |
| **Late Delivery Rate** | `6.77%` (`12.09` avg delivery days) | Concentrated in specific states (`BA`, `RJ`, `ES`) and repeat-offender sellers |
| **Average Review Score / 1-Star Rate** | `4.16 / 5.0` (`9.73%` 1-star) | Review scores collapse below `2.1` stars once delays cross 4 days |

---

## 2. Quantified Diagnostic Findings

1. **Growth Plateau & Rising Shipping Drag:** Monthly order volume surged through November 2017 (Black Friday peak at `7,289` delivered orders, `+53.6%` MoM) before stalling between `6,099` and `7,069` orders per month across 2018. Simultaneously, `Freight-to-Price %` climbed from `14.0%` in January 2017 to `18.2%–18.4%` in June–July 2018, creating direct checkout friction.
2. **Severe Retention Deficit & Uncaptured LTV:** Repeat buyers (`Champions` + `Loyal Repeat Buyers`) account for just `3.00%` of unique customers (`2,801` buyers) yet generate `R$ 864,187.46` (`5.6%` of GMV), with `Champions` averaging `R$ 372` LTV—more than **2.2x** the marketplace average (`R$ 165`). Meanwhile, `At-Risk High-Spenders` (`13,893` customers representing `R$ 4.09M` in revenue, `R$ 294` avg LTV) record the **lowest average review score (`3.97`)** of all six RFM segments, signaling that poor post-purchase experience is actively preventing second orders.
3. **The 4-Day Delivery Satisfaction Cliff:** On-time and early deliveries maintain an average rating above `4.2` stars with a sub-`10%` 1-star rate. Once a shipment slips `4–7 days` late, average ratings plunge to `~2.1` stars and 1-star reviews jump past `55%`. Orders delayed `8+ days` drop to `~1.7` stars with `~70%+` 1-star reviews.
4. **Concentrated Regional & Seller SLA Bottlenecks:** Among the top 10 states by order volume, **Bahia (`BA`, ~12.2%)**, **Rio de Janeiro (`RJ`, ~12.1%)**, and **Espírito Santo (`ES`, ~10.7%)** experience more than double the late delivery rate of **São Paulo (`SP`, ~4.5%)** and **Paraná (`PR`, ~4.0%)**. At the vendor level (filtering to active sellers with `>= 50` orders), severe outliers drive disproportionate SLA failures—including `PR` seller `54965bbe...` (`30.14%` late, `3.14` rating), `SP` seller `a49928bc...` (`21.88%` late, `3.01` rating), `SC` seller `712e6ed8...` (`20.78%` late on `R$ 46.1K` GMV), and high-volume `MA` seller `06a2c3af...` (`389` orders, `19.02%` late).

---

## 3. Prioritized Business Recommendations

### Recommendation 1: Enforce Seller SLA Thresholds & Rebalance High-Delay Corridors
* **Finding:** Late deliveries above 4 days trigger a `>55%` 1-star review rate; `BA`, `RJ`, and `ES` exceed `10%` late delivery rates, and top-volume delinquent sellers breach `18%–30%` late rates.
* **Business Impact:** Eliminating chronic seller delays and recalibrating checkout ETAs across `BA`, `RJ`, and `ES` directly protects marketplace ratings and cuts support ticket volume.
* **Recommended Action:** Place sellers exceeding `15%` late delivery (with `>= 50` orders) on a 30-day corrective SLA plan or suspend search-rank boosting; add a dynamic `+2 to +3 day` checkout ETA buffer for `BA`, `RJ`, and `ES` lanes until secondary regional carriers are onboarded; trigger automated WhatsApp/email alerts whenever an order is still in transit 48 hours before its promised date.
* **Owner & Target KPI:** Head of Logistics & Marketplace Ops — reduce overall Late Delivery Rate from `6.77%` to `< 4.5%` and bring `RJ/BA/ES` below `8%` within two quarters.

### Recommendation 2: Launch a Targeted Second-Order CRM Campaign for High-Value One-Time Buyers
* **Finding:** `14,411` `High-Value Recent One-Time` buyers (`R$ 4.35M` GMV, `R$ 302` avg LTV) and `13,893` `At-Risk High-Spenders` (`R$ 4.09M` GMV, `R$ 294` avg LTV) represent `54.7%` of total revenue (`R$ 8.44M`) yet have never returned for a second order.
* **Business Impact:** Converting just `5%` of these `28,304` high-value one-time buyers (`~1,415` customers) into a second purchase at `R$ 160` AOV unlocks **~`R$ 226K` in incremental revenue** without spending additional acquisition budget.
* **Recommended Action:** Deploy a 30-day post-delivery win-back flow offering a free-shipping voucher (thresholded above `R$ 150`) to `High-Value Recent One-Time` buyers across top replenishment categories (`health_beauty`, `bed_bath_table`, `perfumery`, `housewares`). Pair `At-Risk High-Spenders` who experienced a late delivery with an apology credit before retargeting.
* **Owner & Target KPI:** CRM & Lifecycle Marketing Lead — lift Repeat Customer Rate from `3.00%` to `5.00%` within two quarters.

### Recommendation 3: Cap Freight Drag With Free-Shipping Basket Thresholds
* **Finding:** `Freight-to-Price %` climbed by over `400 bps` from `14.0%` (Jan 2017) to `18.4%` (Jul 2018), while credit card payments drive the overwhelming majority of GMV (`~R$ 12M+`) alongside Boleto (`~R$ 2.7M`).
* **Business Impact:** High visible shipping fees depress repeat conversion on everyday categories, while subsidizing shipping conditionally on larger carts raises AOV to absorb fulfillment costs.
* **Recommended Action:** Pilot a **Free Shipping over `R$ 199`** threshold (roughly `25%` above current `R$ 159.83` AOV) in core metro states (`SP`, `MG`, `PR`), co-funded with high-margin sellers in `health_beauty`, `watches_gifts`, and `bed_bath_table`, and introduce multi-item cart bundles to spread fixed freight cost across multiple units.
* **Owner & Target KPI:** VP of Commercial Operations & Pricing — lift AOV from `R$ 159.83` to `R$ 180+` while pulling `Freight-to-Price %` below `16.0%`.