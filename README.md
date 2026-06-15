# E-commerce Sales Performance & Revenue Analytics

An end-to-end data analytics and business intelligence workflow exploring transactional data. This project leverages Python for ETL, performance profiling, and customer data engineering, synthesizing results into automated metrics and highly interactive reporting layouts.

## 📁 Repository Structure

*   `ecommerce_analysis.ipynb`: Central development notebook containing the Python pipeline for data type-casting, operational metrics mapping, visual distribution rendering, and automated Excel exporting.
*   `ecommerce_analysis_report.xlsx`: The final multi-sheet analysis workbook compiled with aggregated business dimensions.
*   `images/`: Exported high-resolution visualization plots (trends, category shares, and performance metrics) for use in presentations and dashboards.

---

## 📊 Comprehensive Data Summary (`ecommerce_analysis_report.xlsx`)

The generated workbook separates core business pillars across 10 specialized analysis tabs:

### 1. Sales Summary
High-level operational and monetary performance tracking.
*   **Total Volume:** 1,615 orders processed from 1,445 unique customers.
*   **Item Metrics:** 7,078 total units sold covering 307 unique products.
*   **Revenue Engine:** $8,578,988.88 gross revenue converted to **$7,689,116.56 net revenue** after $889,872.32 in promotional discounts.
*   **Ticket Value:** Average order value sitting at $1,628.36.

### 2. Store Performance
Regional drilldown highlighting geographic storefront contribution.
*   **Baldwin Bikes (NY):** The undisputed flagship location generating **$5,215,751.28 in net revenue** across 1,093 orders.
*   **Santa Cruz Bikes (CA):** Secured $1,605,823.04 net revenue across 348 orders.
*   **Rowlett Bikes (TX):** Produced $867,542.24 net revenue over 174 orders.

### 3. Top Products
Performance matrix tracking high-demand lines.
*   **The Powerhouse:** The **Trek Slash 8 27.5 (2016)** bike captured the top spot, single-handedly pulling in **$555,558.61 in net revenue** with 154 units sold.
*   **Runner Up:** The *Trek Conduit+ (2016)* drove $389,248.70 across 101 transaction occurrences.

### 4. Top Customers
Individual lifetime value metrics tracking high-affinity accounts.
*   Highlights the top 20 accounts ranked by transactional volume, led by accounts exceeding **$33,000+ in individual customer lifetime value (LTV)**.

### 5. Monthly Trend
Temporal analysis tracking order velocities, volume spikes, and net revenue trajectories over a multi-year historical timeline.

### 6. Categories
Product inventory segment evaluation.
*   **Mountain Bikes:** The core category driver, generating **$2,715,079.53 in net revenue** over 866 orders.
*   **Road Bikes:** The secondary value segment, accounting for $1,665,098.49 net revenue.

### 7. Order Status
System health evaluation profiling operational order throughput.
*   **Fulfillment Rate:** An exceptional **89.47% completion rate** (Status 4) representing 1,445 finalized orders.
*   Remaining volumes are segmented through processing, pending, and rejected channels.

### 8. Staff Performance
Front-line individual metric scoring.
*   Led by performance accounts like Marcelene Boyer ($2.62M in sales handled) and Venita Daniel ($2.59M in sales handled).

### 9. Inventory
Stock allocation analysis by product lines tracking available units, tracking items out-of-stock, and isolating constraints across categories like *Cruisers Bicycles* and *Mountain Bikes*.

### 10. Customer Segments
Cohort evaluation tracking demographic buyer behavior patterns.
*   **First-time Buyers:** Form the bulk of the database footprint (**90.93% of customer base**), generating $5.99M in total volume.
*   **Occasional Buyers:** Representing 9.07% of customers, carrying a significantly higher individual value tier with an **average lifetime value of $12,921.79**.

---

## 🛠️ Tooling & Technical Framework

*   **Language:** Python 3.x
*   **Data Libraries:** Pandas (Data transformation & Multi-index pivoting), NumPy (Vectorized mathematical aggregates)
*   **Visualization Engine:** Matplotlib, Seaborn
*   **Output Architecture:** OpenPyXL engine mapping calculations cleanly into native Excel formatting.
