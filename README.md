# Quick Commerce Delivery & Promotional Impact Analysis

---

## 1. Executive Summary

### Business Problem Solved
Quick commerce platforms (**Zepto, Blinkit, Swiggy Instamart, Big Basket, Flipkart Minutes, Amazon Now, Dunzo, Jio Mart**) burn heavy capital on **promotional discounts** and **10-minute delivery speeds**. Analyzing **947,752 orders** worth **₹54.11 Crore (₹541,082,997)** across **12 Indian cities**, this project answers four critical operational questions:
1. **Promo ROI:** Do discounts expand basket size (item count), or only shift buyers to higher-priced items?
2. **Speed vs. Ratings:** Does faster delivery linearly boost customer ratings, or do diminishing returns set in?
3. **Platform Benchmarking:** Which platform wins on revenue, AOV, and distance-controlled fulfillment speed?
4. **Regional Bottlenecks:** Which cities suffer severe SLA delays despite high order demand?

### Methodology & Skills
* **Data Audit & Modeling:** Verified `0` nulls and `0` duplicates in the [Kaggle Quick Commerce Dataset](https://www.kaggle.com/datasets/rohitgrewal/quick-commerce-dataset?select=quick_commerce_data_modified_cleaned.csv), then normalized the flat CSV into a **Star Schema** (`1` Fact + `5` Dimension tables) in **DB Browser for SQLite**.
* **SQL Skills (`DA.sql`):** Multi-table `JOIN`s, `CASE WHEN` segmentation, subqueries, conditional aggregations, and composite KPI modeling across **16 analytical queries**.

### Key Results & Business Recommendations
* **Discounts Boost AOV by +49.49% Without Increasing Basket Size:** **40.08%** of orders used a discount and generated **₹27.05 Cr**—matching the **59.92%** non-discounted orders (**₹27.06 Cr**). Discounted AOV jumped from **₹476.42 $\rightarrow$ ₹712.19**, while basket size stayed flat at **10.3 items**.
  * *Recommendation:* Replace blanket discounts with **minimum-cart thresholds (₹650+)** to capture AOV lift while protecting margins.
* **Speed Shows Diminishing Returns Beyond SLA Thresholds:** Delivery time scales from **12.84 min** (`0–2 km`) to **19.89 min** (`>12 km`), yet customer ratings stay flat at **3.04–3.05** across all distance tiers. However, among delayed orders exceeding the platform average, 1-star ratings averaged **21.91 min** vs. **21.14 min** for 5-star ratings.
  * *Recommendation:* Focus operations on **eliminating tail-end SLA breaches (>21 min)** rather than shaving 1–2 minutes off fast orders.
* **Zepto Leads Speed (2.39× Faster Than Jio Mart); Swiggy Instamart Leads Revenue:** **Zepto** averages **9.64 min** overall (**6.59 min** in `0–2 km`) vs. **Jio Mart's 23.01 min**, while **Swiggy Instamart** leads gross revenue at **₹7.64 Cr (14.12% share)** and **₹644.93 AOV** with the lowest discount reliance (**39.66%**).
  * *Recommendation:* Slower players (**Jio Mart**, **Amazon Now**) should optimize dark-store radius allocation before increasing promo spend.
* **Tier-2 Infrastructure Bottlenecks:** **Haridwar (27.55 min)** and **Jaipur (20.55 min)** are **+285.9% and +187.8% slower** than **Delhi (7.14 min)** despite identical order volumes (~79K orders each).
  * *Recommendation:* Expand dark-store density and rider supply in Haridwar and Jaipur.

### Next Steps
* Integrate SKU-level COGS and delivery fees to calculate net contribution margin per order.
* Add order timestamps to model peak-hour rider surge bottlenecks.

---

## 2. Data Storytelling (`DA.sql` Structure)
1. **The Discount Hook:** Measures promo adoption (`40.08%`), AOV lift (`+49.49%`), and top discounted categories (**Dairy**, **Groceries**, **Beverages**).
2. **The Delivery Rush:** Evaluates distance-to-time scaling, rating elasticity, and city-level delivery bottlenecks.
3. **Company Performance:** Benchmarks all 8 platforms on volume, revenue, discount dependency, and distance-controlled speed.
4. **The Strategic Decision:** Ranks city-platform pairs using a composite **Efficiency Score (`avg_customer_rating / avg_delivery_time_min`)**.

---

## 3. Data Cleaning & Star Schema Model (Before vs. After)

| Stage | Structure | Details |
| :--- | :--- | :--- |
| **Before (Raw Flat CSV)** | 1 Denormalized Table (`947,752 × 13`) | Audited for `0` nulls and `0` duplicate `Order_ID`s; contained repeated text labels (`Company`, `City`, `Category`, `Payment`) |
| **After (SQLite Star Schema)** | `1` Fact + `5` Dimension Tables (`1` $\rightarrow$ `*`) | Replaced repeated strings with integer foreign keys across `fact_orders` (`947,752` rows) and `74` dimension records |

![Star Schema ER Diagram](ER_diagram.png)

### Data Dictionary Summary
* **`fact_orders` (947,752 rows):** `order_id` (PK), `company_id` (FK), `location_id` (FK), `customer_id` (FK), `product_category_id` (FK), `payment_method_id` (FK), `order_value` (₹), `delivery_time_min`, `distance_km`, `items_count`, `discount_applied` (`0/1`), `customer_rating` (`1–5`), `delivery_partner_rating` (`1–5`).
* **Dimensions (74 total rows):** `dim_company` (8 platforms), `dim_location` (12 cities), `dim_customer` (42 age cohorts), `dim_product_category` (7 categories), `dim_payment` (5 payment modes).

---

## 4. Sample SQL Queries & Results (`DA.sql`)

### Query 1: Discount Impact on AOV & Basket Size
```sql
SELECT 
   discount_applied,
   COUNT(order_id) AS total_orders,
   SUM(order_value) AS total_revenue,
   ROUND(AVG(order_value), 2) AS AOV,
   ROUND(AVG(items_count * 1.0), 2) AS avg_items_per_basket
FROM fact_orders
GROUP BY discount_applied;
