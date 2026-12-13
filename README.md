# Quick Commerce Delivery & Promotional Impact Analysis

---

## 1. Executive Summary

### Business Problem Solved
Indian quick commerce platforms (**Zepto, Blinkit, Swiggy Instamart, Big Basket, Flipkart Minutes, Amazon Now, Dunzo, and Jio Mart**) compete aggressively on **promotional discounts** and **ultra-fast delivery**. Analyzing **947,752 orders** worth **₹54.11 Crore (₹541,082,997)** across **12 Indian cities**, this project solves four operational and margin challenges:
1. **Promotional ROI:** Proves whether discounts increase basket item counts or simply shift buyers toward higher-ticket orders.
2. **Speed vs. Satisfaction:** Identifies whether sub-10-minute delivery actually improves customer ratings or hits diminishing returns.
3. **Competitor Benchmarking:** Compares all 8 platforms on gross revenue, Average Order Value (AOV), discount reliance, and distance-controlled delivery speed.
4. **Regional Bottlenecks:** Pinpoints Tier-2 cities suffering severe delivery delays despite handling metro-level order volumes.

### Methodology
1. **Data Audit & Cleaning:** Audited the Kaggle dataset (`947,752` rows, `13` columns) and verified **0 nulls** and **0 duplicate `Order_ID`s**.
2. **Star Schema Modeling:** Normalized the flat CSV into **1 Fact Table (`fact_orders`)** and **5 Dimension Tables** (`dim_company`, `dim_location`, `dim_customer`, `dim_product_category`, `dim_payment`) inside **DB Browser for SQLite**.
3. **SQL Analysis (`DA.sql`):** Executed 16 analytical SQL queries across 4 stages (*The Discount Hook*, *The Delivery Rush*, *Company Performance*, and *The Strategic Decision*).

### Skills & Tools
* **Database & Modeling:** SQLite, DB Browser for SQLite, Dimensional Modeling (Star Schema)
* **SQL Querying:** Multi-table `JOIN`s, `CASE WHEN` segmentation, Subqueries, `GROUP BY` aggregations, Composite KPI scoring

### Key Results & Business Recommendations
* **Discounts Lift AOV by +49.49% Without Increasing Basket Size:** **40.08% of orders (379,846)** used a discount, generating **₹27.05 Crore (50.0% of total revenue)**. Discounted AOV jumped from **₹476.42 to ₹712.19 (+49.49%)**, while average items per basket stayed flat at **~10 items**—showing discounts drive higher-value item selection rather than larger cart quantities.
  * *Recommendation:* Replace blanket discounts with **tiered minimum-cart thresholds (₹650+)** to protect unit margins while preserving AOV lift.
* **Delivery Speed Shows Diminishing Returns on Ratings:** Customer ratings stay flat at **3.04–3.05** across all distance tiers (`0–2 km` at **12.84 min** to `>12 km` at **19.89 min**), and rider ratings stay constant at **3.80** for both `<15 min` and `30+ min` deliveries. However, among delayed orders above average turnaround, 1-star ratings averaged **21.91 min** vs. **21.14 min** for 5-star ratings.
  * *Recommendation:* Focus operations on **eliminating >21-minute SLA breaches** rather than shaving 1–2 minutes off already fast deliveries.
* **Zepto Leads Speed (2.39× Faster Than Jio Mart); Swiggy Instamart Leads Revenue:** **Zepto** is fastest across every distance tier (**9.64 min** overall; **6.59 min** in `0–2 km`) and holds the top efficiency score (**0.332 rating/min**), while **Swiggy Instamart** leads gross revenue (**₹7.64 Cr**, **14.12% share**) and AOV (**₹644.93**) with the lowest discount reliance (**39.66%**).
  * *Recommendation:* Slower players (**Jio Mart** at **23.01 min** avg delivery and **₹482.91** AOV) must improve dark-store density before scaling promo spend.
* **Severe Tier-2 Bottlenecks in Haridwar & Jaipur:** **Haridwar (27.55 min)** and **Jaipur (20.55 min)** are **+285.9% and +187.8% slower** than **Delhi (7.14 min)** despite handling nearly identical order volumes (~78.9K–79.2K orders each).
  * *Recommendation:* Expand dark-store and rider capacity in high-volume Tier-2 cities like Haridwar and Jaipur.

### Next Steps
* Add SKU-level COGS and delivery fee data to compute net contribution margin per order.
* Incorporate hourly timestamps to model peak-hour rider supply bottlenecks.

---

## 2. Data Storytelling (`DA.sql` Flow)
1. **Part 1 — The Discount Hook:** Measures promo adoption (`40.08%`), AOV lift (`+49.49%`), flat basket size (`~10 items`), and top discounted categories (**Dairy**, **Groceries**, **Beverages**).
2. **Part 2 — The Delivery Rush:** Tracks distance-to-time scaling, rating elasticity across SLA tiers, and city-level bottlenecks (**Haridwar** and **Jaipur**).
3. **Part 3 — Company Performance:** Benchmarks all 8 competitors on volume (**Flipkart Minutes** #1), revenue (**Swiggy Instamart** #1), discount reliance (`~40%`), and distance-controlled speed (**Zepto** #1).
4. **Part 4 — The Strategic Decision:** Ranks city-platform combinations using a composite **Efficiency Score (`Rating / Delivery Minutes`)**, led by **Delhi + Zepto (`0.6636`)**.

---

## 3. Data Cleaning & Normalization (Before vs. After)
* **Source Dataset:** [Quick Commerce Dataset (`quick_commerce_data_modified_cleaned.csv`)](https://www.kaggle.com/datasets/rohitgrewal/quick-commerce-dataset?select=quick_commerce_data_modified_cleaned.csv) on Kaggle.
* **Data Quality Check:** Verified `947,752` rows and `13` columns with **0 null values** and **0 duplicate `Order_ID` records**.

| Stage | Structure | Scale |
| :--- | :--- | :--- |
| **Before (Raw Flat CSV)** | Single denormalized table (`quick_commerce_data_modified_cleaned.csv`) | `947,752 rows × 13 columns` with repeated text strings |
| **After (Star Schema in SQLite)** | `1` Fact Table (`fact_orders`) + `5` Dimension Tables (`74` total dimension rows) | Normalized integer foreign keys (`1` $\rightarrow$ `*` relationships) |

---

## 4. Data Model Diagram (Star Schema)

![Star Schema ER Diagram](ER_diagram.png)

---

## 5. Data Dictionary

### `fact_orders` (Central Fact Table — 947,752 Rows)
| Column | Type | Key | Description |
| :--- | :--- | :--- | :--- |
| `order_id` | `INTEGER` | PK | Unique order identifier |
| `company_id` | `INTEGER` | FK | References `dim_company(company_id)` |
| `location_id` | `INTEGER` | FK | References `dim_location(location_id)` |
| `customer_id` | `INTEGER` | FK | References `dim_customer(customer_id)` |
| `product_category_id` | `INTEGER` | FK | References `dim_product_category(product_category_id)` |
| `payment_method_id` | `INTEGER` | FK | References `dim_payment(payment_method_id)` |
| `order_value` | `INTEGER` | Measure | Order value in INR (`₹`) |
| `delivery_time_min` | `INTEGER` | Measure | Total delivery turnaround time (minutes) |
| `distance_km` | `REAL` | Measure | Store-to-customer distance (km) |
| `items_count` | `INTEGER` | Measure | Number of items in the basket |
| `discount_applied` | `INTEGER` | Flag | `1` = Discount applied, `0` = No discount |
| `customer_rating` | `INTEGER` | Measure | Customer rating (`1–5` scale) |
| `delivery_partner_rating` | `INTEGER` | Measure | Delivery rider rating (`1–5` scale) |

### Dimension Tables (5 Lookup Tables)
| Table | Rows | Primary Key (`PK`) | Attribute Column | Description |
| :--- | :--- | :--- | :--- | :--- |
| `dim_company` | 8 | `company_id` | `company_name` | Platform name (Zepto, Blinkit, Swiggy Instamart, etc.) |
| `dim_location` | 12 | `location_id` | `city_name` | Delivery city (Delhi, Haridwar, Jaipur, Mumbai, etc.) |
| `dim_customer` | 42 | `customer_id` | `Customer_Age` | Customer age cohorts |
| `dim_product_category` | 7 | `product_category_id` | `category_name` | Product category (Dairy, Groceries, Household, etc.) |
| `dim_payment` | 5 | `payment_method_id` | `payment_method_name` | Payment mode (UPI, Card, Wallet, Cash on Delivery, etc.) |

---

## 6. Sample SQL Queries & Results (`DA.sql`)

### Query 1: Discount Impact on AOV & Revenue (`Part 1`)
```sql
SELECT 
   discount_applied,
   COUNT(order_id) AS total_orders,
   SUM(order_value) AS total_revenue,
   ROUND(AVG(order_value), 2) AS AOV
FROM fact_orders
GROUP BY discount_applied;
