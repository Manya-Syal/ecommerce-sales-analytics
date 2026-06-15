# ClassicModels Power BI Dashboard — Implementation Guide

## 1. Data Model (Star Schema)
Connect to `classicmodels` MySQL database. Build the following relationships:
- **Fact Table**: `orderdetails` (central fact)
- **Dimension Tables**: products, productlines, customers, orders, employees, offices, payments

### Relationships
| From | To | Key |
|------|----|-----|
| orderdetails | orders | orderNumber |
| orderdetails | products | productCode |
| products | productlines | productLine |
| orders | customers | customerNumber |
| customers | employees | salesRepEmployeeNumber |
| employees | offices | officeCode |
| payments | customers | customerNumber |

---

## 2. Calculated Measures (DAX)

```dax
-- Total Revenue
Total Revenue = SUMX(orderdetails, orderdetails[quantityOrdered] * orderdetails[priceEach])

-- Gross Profit
Gross Profit = SUMX(orderdetails,
    orderdetails[quantityOrdered] * (orderdetails[priceEach] - RELATED(products[buyPrice])))

-- Gross Margin %
Gross Margin % = DIVIDE([Gross Profit], [Total Revenue]) * 100

-- Average Order Value
Avg Order Value = DIVIDE([Total Revenue], DISTINCTCOUNT(orders[orderNumber]))

-- Customer Lifetime Value
Customer LTV = SUMX(
    VALUES(customers[customerNumber]),
    CALCULATE([Total Revenue])
)

-- Month-over-Month Growth %
MoM Revenue Growth % = 
VAR CurrentMonth = [Total Revenue]
VAR PrevMonth = CALCULATE([Total Revenue], DATEADD(orderdetails[orderDate], -1, MONTH))
RETURN DIVIDE(CurrentMonth - PrevMonth, PrevMonth) * 100

-- Top 10 Customer Revenue %
Top10 Customer Share % = 
DIVIDE(
    SUMX(TOPN(10, VALUES(customers[customerNumber]), [Total Revenue], DESC), [Total Revenue]),
    [Total Revenue]
) * 100

-- On-Time Delivery Rate
On Time Delivery % = 
DIVIDE(
    COUNTROWS(FILTER(orders, orders[shippedDate] <= orders[requiredDate])),
    COUNTROWS(FILTER(orders, NOT(ISBLANK(orders[shippedDate]))))
) * 100
```

---

## 3. Dashboard Pages

### Page 1: Executive Overview
- **KPI Cards**: Total Revenue, Orders, Customers, Gross Margin%, Avg Order Value
- **Line Chart**: Monthly Revenue Trend with forecast line
- **Bar Chart**: Revenue by Year with MoM growth indicators
- **Slicers**: Year, Territory, Product Line, Order Status

### Page 2: Product Analysis
- **Horizontal Bar**: Revenue by Product Line
- **Stacked Bar**: Revenue vs COGS by Product Line
- **Table**: Top 20 Products (Code, Name, Units, Revenue, Margin%)
- **Bubble Chart**: Units vs Revenue vs Margin
- **Card**: Inventory Alert (Products with stock < 1000)

### Page 3: Customer Analytics
- **Map Visual**: Revenue by Country (choropleth)
- **Bar Chart**: Top 10 Customers
- **Scatter Plot**: Customer LTV vs Credit Limit
- **Table**: Customer segmentation (High/Medium/Low value)
- **Donut**: Repeat vs One-time buyers

### Page 4: Sales Performance
- **Bar Chart**: Sales Rep Revenue Ranking
- **Table**: Rep vs Customers vs Revenue vs Avg Order
- **Gauge**: Territory Target vs Actual
- **Treemap**: Revenue by Territory → Office → Rep hierarchy

### Page 5: Operations & Finance
- **Donut**: Order Status Distribution
- **KPI Card**: Avg Days to Ship, On-Time %
- **Bar Chart**: Monthly Payment Collections
- **Waterfall**: Revenue → COGS → Gross Profit

---

## 4. Slicers (Filters) to Include
1. **Date Range** (orderDate) — relative date slicer
2. **Year** — single/multi select
3. **Quarter** — Q1/Q2/Q3/Q4
4. **Territory** — NA / EMEA / APAC / Japan
5. **Product Line** — 7 categories
6. **Order Status** — Shipped, Cancelled, On Hold, etc.
7. **Country** — customer country
8. **Sales Rep** — employee name

---

## 5. Key Visuals Summary

| Visual Type | Use Case |
|-------------|----------|
| Line Chart | Revenue trend over time |
| Clustered Bar | Product line comparison |
| Donut/Pie | Status distribution, territory share |
| Stacked Bar | Revenue vs COGS (margin stack) |
| Bubble Chart | Multi-KPI product analysis |
| Map | Geographic revenue |
| Heatmap/Matrix | Quarterly performance grid |
| Scatter Plot | LTV vs credit limit |
| Treemap | Hierarchical revenue |
| Waterfall | Revenue decomposition |
| KPI Cards | Top-line metrics |
| Table/Matrix | Detailed drill-down |
