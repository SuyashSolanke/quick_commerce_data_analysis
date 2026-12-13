# Quick Commerce Delivery & Promotional Impact Analysis

## Executive Summary

### Business Problem
Quick commerce platforms in India (Zepto, Blinkit, Swiggy Instamart, Big Basket, Flipkart Minutes, Amazon Now, Dunzo, and Jio Mart) compete aggressively on two costly levers: **heavy promotional discounting** and **ultra-fast delivery turnaround**. Analyzing **947,752 orders** worth **₹54.11 Crore (₹541,082,997)** reveals whether promotional discounts genuinely expand customer basket sizes or merely erode margins, and how delivery distance and city-level bottlenecks impact customer satisfaction across platforms.

### Methodology
1. **Data Sourcing & Audit:** Acquired the cleaned 13-column flat transactional dataset (`947,752` rows, `0` nulls, `0` duplicate orders) from Kaggle.
2. **Dimensional Modeling (Star Schema Normalization):** Decomposed the flat table into **1 central Fact Table (`fact_orders`)** and **5 Dimension Tables** (`dim_company`, `dim_location`, `dim_customer`, `dim_product_category`, `dim_payment`) to eliminate text redundancy and optimize analytical join performance.
3. **Database Setup:** Imported the normalized relational tables into **DB Browser for SQLite** (`q_commerce.db`) via GUI.
4. **SQL Exploratory & Strategic Analysis (`DA.sql`):** Executed 16 structured business queries across 4 analytical phases (*The Discount Hook*, *The Delivery Rush*, *Company Performance*, and *The Strategic Decision*) using multi-table joins, conditional aggregations, subqueries, and composite efficiency scoring.

### Skills & Tools Demonstrated
* **Database & GUI:** SQLite, DB Browser for SQLite
* **Data Modeling:** Relational Normalization, Star Schema Design (Fact & Dimension Modeling)
* **SQL Querying:** Multi-table `INNER`/`LEFT JOIN`s, `CASE WHEN` segmentation, Subqueries, `GROUP BY` / `ORDER BY` aggregations, KPI & composite metric formulation

### Key Results & Business Recommendations
* **Discounts Drive High-Value Baskets, Not Item Volume:** Roughly **40% of orders (379,846)** used a discount, generating **₹27.05 Crore**—nearly identical to the 60% non-discounted orders (**567,906 orders**, **₹27.06 Crore**). Average Order Value (AOV) jumped **+49.5%** on discounted orders (**₹712.19 vs. ₹476.42**), even though average basket size stayed flat at **10 items**—proving discounts shift customers toward higher-ticket items rather than larger item counts.
  * *Recommendation:* Transition from blanket site-wide discounts to tiered minimum-cart-value thresholds (e.g., ₹650+) to preserve AOV lift while protecting unit margins.
* **Speed Does Not Linearly Guarantee Higher Ratings:** Delivery time scales predictably with distance (**12.84 min** for `0–2 km` up to **19.89 min** for `>12 km`), yet average customer ratings stay flat at **3.04–3.05** across all distance bands, and delivery partner ratings remain **3.80** for both `<15 min` and `30+ min` deliveries. However, among delayed orders exceeding the platform average, 1-star ratings averaged **21.91 min** vs. **21.14 min** for 5-star ratings.
  * *Recommendation:* Prioritize SLA consistency and accurate ETA communication over shaving 1–2 minutes off already fast deliveries.
* **Zepto Leads Delivery Speed; Swiggy Instamart Leads Revenue:** Across every distance bracket, **Zepto** is the fastest platform (**6.59 min** in `0–2 km`; **9.64 min** overall) and achieves the highest service efficiency score (**0.332 rating points/min**, peaking in Delhi at **5.00 min** average delivery). Meanwhile, **Swiggy Instamart** leads gross revenue (**₹7.64 Crore**) and AOV (**₹644.93**) with the lowest discount reliance (**39.66%**).
  * *Recommendation:* Platforms lagging in delivery speed—particularly **Jio Mart** (**19.08 min** in `0–2 km`, lowest AOV at **₹482.91**) and **Amazon Now**—should optimize dark-store radius allocation before increasing promotional spend.
* **City-Level Infrastructure Bottlenecks:** **Haridwar** (**27.55 min**) and **Jaipur** (**20.55 min**) suffer significantly slower average delivery times than metro hubs like **Mumbai** (**17.52 min**) and **Bengaluru** (**16.52 min**) despite similar order volumes (~78.9K–79.0K orders each).
  * *Recommendation:* Expand dark-store density and rider fleet allocation in Tier-2 high-demand cities like Haridwar and Jaipur.

### Next Steps
* Incorporate item-level COGS and delivery fee data to calculate net contribution margin per order after promotional discounts.
* Add order timestamp granularity (hour-of-day and day-of-week) to model peak-hour rider surge bottlenecks.

---

## Data Storytelling: The 4-Part Analytical Narrative (`DA.sql`)
1. **Part 1 — The Discount Hook:** Investigates how frequently discounts are used (`40%` vs. `59%` non-discounted), whether they inflate basket size (`10 items` in both groups) or basket value (`₹712` vs. `₹476` AOV), and which categories attract the most discounted orders (`Dairy`: 54,638; `Groceries`: 54,485; `Beverages`: 54,343).
2. **Part 2 — The Delivery Rush:** Evaluates operational fulfillment speed across distance tiers (`13.64 min` for `0–5 km` up to `19.27 min` for `10–15 km`), checks whether speed directly drives partner/customer ratings, and uncovers severe city-level delays in Haridwar (`27.55 min`) and Jaipur (`20.55 min`).
3. **Part 3 — Company Performance:** Benchmarks all 8 quick commerce players on order volume (`Flipkart Minutes` #1 at `118,965` orders), revenue and AOV (`Swiggy Instamart` #1 at `₹7.64 Cr` / `₹644.93` AOV), discount dependency (`~40%` across all competitors), and distance-controlled delivery speed (`Zepto` #1 across every distance tier).
4. **Part 4 — The Strategic Decision:** Synthesizes speed and satisfaction into a composite **Efficiency Score (`avg_customer_rating / avg_delivery_time_min`)**, identifying `Delhi + Zepto` (`0.6636`) and `Delhi + Blinkit` (`0.6354`) as the top-performing city-platform combinations, and pinpointing high-revenue, low-discount categories (`Dairy` at `₹7.81 Cr`, `Household` at `₹7.75 Cr`).

---

## Data Model Diagram (Star Schema)
![Star Schema ER Diagram](ER_diagram.png)

* **Cardinality (`1` $\rightarrow$ `*`):** All 5 dimension tables (`dim_company`, `dim_location`, `dim_customer`, `dim_product_category`, and `dim_payment`) maintain one-to-many relationships with the central `fact_orders` table.

---

## Data Cleaning & Normalization (Before vs. After)
* **Source Dataset:** [Quick Commerce Dataset (`quick_commerce_data_modified_cleaned.csv`)](https://www.kaggle.com/datasets/rohitgrewal/quick-commerce-dataset?select=quick_commerce_data_modified_cleaned.csv) on Kaggle.
* **Data Quality Audit:** Verified `947,752` total records across 13 attributes with **0 missing/null values** and **0 duplicate `Order_ID` entries**.
* **Schema Transformation (Flat CSV $\rightarrow$ Star Schema):** Replaced repeated text attributes (`Company`, `City`, `Product_Category`, `Payment_Method`) and `Customer_Age` in the flat file with integer foreign keys (`company_id`, `location_id`, `customer_id`, `product_category_id`, `payment_method_id`), eliminating text redundancy and structuring the database for analytical SQL queries.

| Transformation Stage | Structure & Row Count | Schema View |
| :--- | :--- | :--- |
| **Before (Raw Flat CSV)** | Single denormalized table (`947,752 rows × 13 columns`) containing repeated string values | Flat transactional CSV (`quick_commerce_data_modified_cleaned.csv`) |
| **After (Star Schema in SQLite)** | 1 Fact Table (`947,752 rows`) + 5 Lookup Dimension Tables (`74 total dimension rows`) | ![Star Schema ER Diagram](ER_diagram.png) |

---

## Data Dictionary Table

### 1. `fact_orders` (Central Fact Table — 947,752 Rows)
| Column Name | Data Type | Key Type | Description |
| :--- | :--- | :--- | :--- |
| `order_id` | `INTEGER` | Primary Key | Unique identifier for each quick commerce order |
| `company_id` | `INTEGER` | Foreign Key | References `dim_company(company_id)` |
| `location_id` | `INTEGER` | Foreign Key | References `dim_location(location_id)` |
| `customer_id` | `INTEGER` | Foreign Key | References `dim_customer(customer_id)` |
| `product_category_id` | `INTEGER` | Foreign Key | References `dim_product_category(product_category_id)` |
| `payment_method_id` | `INTEGER` | Foreign Key | References `dim_payment(payment_method_id)` |
| `order_value` | `INTEGER` | Measure | Total monetary value of the order (in INR ₹) |
| `delivery_time_min` | `INTEGER` | Measure | Total order delivery turnaround time (in minutes) |
| `distance_km` | `REAL` | Measure | Delivery distance between store and customer (in km) |
| `items_count` | `INTEGER` | Measure | Total number of items in the order basket |
| `discount_applied` | `INTEGER` | Flag | Binary indicator (`1` = Discount applied, `0` = No discount) |
| `customer_rating` | `INTEGER` | Measure | Post-delivery customer rating (`1` to `5` scale) |
| `delivery_partner_rating` | `INTEGER` | Measure | Rating assigned to the delivery partner (`1` to `5` scale) |

### 2. Dimension Tables (5 Lookup Tables)
| Table Name | Row Count | Key Column (`PK`) | Attribute Column | Description |
| :--- | :--- | :--- | :--- | :--- |
| `dim_company` | 8 | `company_id` (`INTEGER`) | `company_name` (`TEXT`) | Quick commerce platform name (Zepto, Blinkit, Swiggy Instamart, etc.) |
| `dim_location` | 12 | `location_id` (`INTEGER`) | `city_name` (`TEXT`) | Indian city where the order was fulfilled (Delhi, Mumbai, Bengaluru, Haridwar, etc.) |
| `dim_customer` | 42 | `customer_id` (`INTEGER`) | `Customer_Age` (`INTEGER`) | Customer age demographic cohorts |
| `dim_product_category` | 7 | `product_category_id` (`INTEGER`) | `category_name` (`TEXT`) | Product category (Dairy, Groceries, Household, Snacks, Beverages, Personal Care, Fruits & Vegetables) |
| `dim_payment` | 5 | `payment_method_id` (`INTEGER`) | `payment_method_name` (`TEXT`) | Payment method used at checkout (UPI, Card, Wallet, Cash on Delivery, etc.) |

---

## Highlighted Query Results (`DA.sql`)

### 1. Discount Impact on Revenue, AOV & Basket Size
| Discount Applied | Total Orders | Gross Revenue (₹) | Average Order Value (₹) | Avg Items / Basket | Avg Delivery Time (min) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **0 (No Discount)** | 567,906 | ₹270,560,159 | ₹476.42 | 10 | 16.51 min |
| **1 (Discounted)** | 379,846 | ₹270,522,838 | ₹712.19 | 10 | 16.50 min |

### 2. Platform Performance Comparison (All 8 Companies)
| Company Name | Total Orders | Gross Revenue (₹) | Avg Order Value (₹) | Discount Reliance (%) | Short-Distance Delivery (`0–2 km`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Swiggy Instamart** | 118,475 | ₹76,407,756 | ₹644.93 | 39.66% | 12.43 min |
| **Blinkit** | 118,887 | ₹72,499,575 | ₹609.82 | 40.13% | 11.47 min |
| **Zepto** | 118,565 | ₹70,339,672 | ₹593.26 | 40.21% | **6.59 min** |
| **Big Basket** | 118,047 | ₹67,884,762 | ₹575.07 | 40.02% | 14.27 min |
| **Flipkart Minutes** | **118,965** | ₹66,998,289 | ₹563.18 | 40.00% | 13.31 min |
| **Amazon Now** | 118,083 | ₹65,832,504 | ₹557.51 | 40.27% | 15.15 min |
| **Dunzo** | 118,463 | ₹64,007,579 | ₹540.32 | 40.07% | 10.56 min |
| **Jio Mart** | 118,267 | ₹57,112,860 | ₹482.91 | 40.27% | 19.08 min |

### 3. Top 5 Slowest Cities by Average Delivery Time
| City Name | Total Orders | Avg Delivery Time (min) |
| :--- | :--- | :--- |
| **Haridwar** | 78,939 | **27.55 min** |
| **Jaipur** | 78,879 | **20.55 min** |
| **Mumbai** | 79,056 | 17.52 min |
| **Bengaluru** | 78,949 | 16.52 min |
| **Amritsar** | 79,057 | 15.57 min |

### 4. Top 5 City + Platform Service Efficiency Combinations
| City | Platform | Total Orders | Avg Customer Rating | Avg Delivery Time (min) | Efficiency Score (`Rating / Min`) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Delhi** | **Zepto** | 9,958 | 3.32 | **5.00 min** | **0.6636** |
| **Delhi** | **Blinkit** | 9,816 | 3.66 | 5.77 min | **0.6354** |
| **Delhi** | **Swiggy Instamart** | 9,814 | 3.37 | 6.23 min | **0.5406** |
| **Delhi** | **Dunzo** | 10,009 | 2.48 | 5.43 min | 0.4574 |
| **Delhi** | **Flipkart Minutes** | 10,088 | 3.10 | 6.80 min | 0.4553 |

---

## Repository Files
* **`README.md`**: Full project documentation, executive summary, Star Schema data dictionary, and query findings.
* **`DA.sql`**: Complete SQL analysis script with business question prompts, queries, and inline result comments.
* **`ER_diagram.png`**: Entity-Relationship / Star Schema diagram illustrating the `1` $\rightarrow$ `*` relationships between the 5 dimension tables and `fact_orders`.
