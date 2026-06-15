-- ============================================================
-- ClassicModels Database - Comprehensive SQL Analysis
-- Senior Data Analyst Report
-- ============================================================

-- ============================================================
-- SECTION 1: DATABASE OVERVIEW & DATA MODEL
-- ============================================================

-- 1.1 Total Records Per Table
SELECT 'productlines' AS table_name, COUNT(*) AS record_count FROM productlines
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'offices', COUNT(*) FROM offices
UNION ALL SELECT 'employees', COUNT(*) FROM employees
UNION ALL SELECT 'customers', COUNT(*) FROM customers
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'orders', COUNT(*) FROM orders
UNION ALL SELECT 'orderdetails', COUNT(*) FROM orderdetails;

-- ============================================================
-- SECTION 2: REVENUE & FINANCIAL KPIs
-- ============================================================

-- 2.1 Total Revenue (All Time)
SELECT 
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS total_revenue,
    ROUND(SUM(od.quantityOrdered * od.priceEach) / COUNT(DISTINCT o.orderNumber), 2) AS avg_order_value,
    COUNT(DISTINCT o.orderNumber) AS total_orders,
    SUM(od.quantityOrdered) AS total_units_sold
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
WHERE o.status = 'Shipped';

-- 2.2 Revenue by Year
SELECT 
    SUBSTR(o.orderDate, 1, 4) AS year,
    COUNT(DISTINCT o.orderNumber) AS total_orders,
    SUM(od.quantityOrdered) AS units_sold,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS revenue,
    ROUND(SUM(od.quantityOrdered * od.priceEach) / COUNT(DISTINCT o.orderNumber), 2) AS avg_order_value
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
WHERE o.status = 'Shipped'
GROUP BY year
ORDER BY year;

-- 2.3 Revenue by Quarter
SELECT 
    SUBSTR(o.orderDate, 1, 4) AS year,
    CASE 
        WHEN CAST(SUBSTR(o.orderDate, 6, 2) AS INTEGER) BETWEEN 1 AND 3 THEN 'Q1'
        WHEN CAST(SUBSTR(o.orderDate, 6, 2) AS INTEGER) BETWEEN 4 AND 6 THEN 'Q2'
        WHEN CAST(SUBSTR(o.orderDate, 6, 2) AS INTEGER) BETWEEN 7 AND 9 THEN 'Q3'
        ELSE 'Q4'
    END AS quarter,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS revenue,
    COUNT(DISTINCT o.orderNumber) AS orders
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
WHERE o.status = 'Shipped'
GROUP BY year, quarter
ORDER BY year, quarter;

-- 2.4 Monthly Revenue Trend
SELECT 
    SUBSTR(o.orderDate, 1, 7) AS year_month,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS monthly_revenue,
    COUNT(DISTINCT o.orderNumber) AS orders
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
WHERE o.status = 'Shipped'
GROUP BY year_month
ORDER BY year_month;

-- ============================================================
-- SECTION 3: PRODUCT LINE ANALYSIS
-- ============================================================

-- 3.1 Revenue by Product Line
SELECT 
    p.productLine,
    COUNT(DISTINCT p.productCode) AS num_products,
    SUM(od.quantityOrdered) AS total_units,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS total_revenue,
    ROUND(SUM(od.quantityOrdered * od.priceEach) / SUM(od.quantityOrdered), 2) AS avg_unit_price,
    ROUND(AVG(p.MSRP - p.buyPrice), 2) AS avg_profit_margin_per_unit
FROM products p
JOIN orderdetails od ON p.productCode = od.productCode
JOIN orders o ON od.orderNumber = o.orderNumber
WHERE o.status = 'Shipped'
GROUP BY p.productLine
ORDER BY total_revenue DESC;

-- 3.2 Top 10 Products by Revenue
SELECT 
    p.productCode,
    p.productName,
    p.productLine,
    SUM(od.quantityOrdered) AS total_units_sold,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS total_revenue,
    ROUND(AVG(od.priceEach), 2) AS avg_selling_price,
    p.MSRP AS list_price,
    p.quantityInStock AS current_stock
FROM products p
JOIN orderdetails od ON p.productCode = od.productCode
JOIN orders o ON od.orderNumber = o.orderNumber
WHERE o.status = 'Shipped'
GROUP BY p.productCode
ORDER BY total_revenue DESC
LIMIT 10;

-- 3.3 Inventory Status - Low Stock Alert
SELECT 
    productCode, productName, productLine,
    quantityInStock,
    buyPrice, MSRP,
    ROUND((MSRP - buyPrice) / MSRP * 100, 1) AS margin_pct
FROM products
WHERE quantityInStock < 1000
ORDER BY quantityInStock ASC;

-- 3.4 Product Profitability Analysis
SELECT 
    p.productCode,
    p.productName,
    p.productLine,
    p.buyPrice,
    p.MSRP,
    ROUND((p.MSRP - p.buyPrice), 2) AS gross_profit_per_unit,
    ROUND((p.MSRP - p.buyPrice) / p.MSRP * 100, 1) AS margin_pct,
    SUM(od.quantityOrdered) AS units_sold,
    ROUND(SUM(od.quantityOrdered * (od.priceEach - p.buyPrice)), 2) AS total_profit
FROM products p
JOIN orderdetails od ON p.productCode = od.productCode
JOIN orders o ON od.orderNumber = o.orderNumber
WHERE o.status = 'Shipped'
GROUP BY p.productCode
ORDER BY total_profit DESC
LIMIT 15;

-- ============================================================
-- SECTION 4: CUSTOMER ANALYSIS
-- ============================================================

-- 4.1 Customer Segmentation by Revenue (RFM-style)
SELECT 
    c.customerNumber,
    c.customerName,
    c.country,
    COUNT(DISTINCT o.orderNumber) AS total_orders,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS lifetime_value,
    ROUND(SUM(od.quantityOrdered * od.priceEach) / COUNT(DISTINCT o.orderNumber), 2) AS avg_order_value,
    MAX(o.orderDate) AS last_order_date,
    c.creditLimit
FROM customers c
JOIN orders o ON c.customerNumber = o.customerNumber
JOIN orderdetails od ON o.orderNumber = od.orderNumber
WHERE o.status = 'Shipped'
GROUP BY c.customerNumber
ORDER BY lifetime_value DESC
LIMIT 20;

-- 4.2 Revenue by Country
SELECT 
    c.country,
    COUNT(DISTINCT c.customerNumber) AS num_customers,
    COUNT(DISTINCT o.orderNumber) AS total_orders,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS total_revenue,
    ROUND(AVG(od.quantityOrdered * od.priceEach), 2) AS avg_order_item_value
FROM customers c
JOIN orders o ON c.customerNumber = o.customerNumber
JOIN orderdetails od ON o.orderNumber = od.orderNumber
WHERE o.status = 'Shipped'
GROUP BY c.country
ORDER BY total_revenue DESC
LIMIT 15;

-- 4.3 Customer Credit vs Payment Analysis
SELECT 
    c.customerName,
    c.country,
    c.creditLimit,
    ROUND(SUM(p.amount), 2) AS total_paid,
    ROUND(c.creditLimit - SUM(p.amount), 2) AS available_credit,
    ROUND(SUM(p.amount) / c.creditLimit * 100, 1) AS credit_utilization_pct
FROM customers c
JOIN payments p ON c.customerNumber = p.customerNumber
WHERE c.creditLimit > 0
GROUP BY c.customerNumber
HAVING total_paid > 0
ORDER BY total_paid DESC
LIMIT 15;

-- 4.4 Customers with No Orders (Inactive Customers)
SELECT 
    c.customerNumber, c.customerName, c.country, c.creditLimit
FROM customers c
LEFT JOIN orders o ON c.customerNumber = o.customerNumber
WHERE o.orderNumber IS NULL
ORDER BY c.creditLimit DESC;

-- ============================================================
-- SECTION 5: SALES TEAM PERFORMANCE
-- ============================================================

-- 5.1 Sales Rep Performance
SELECT 
    e.employeeNumber,
    e.firstName || ' ' || e.lastName AS sales_rep,
    e.jobTitle,
    off.city AS office,
    off.country AS office_country,
    COUNT(DISTINCT c.customerNumber) AS customers_managed,
    COUNT(DISTINCT o.orderNumber) AS orders_generated,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS total_sales,
    ROUND(SUM(od.quantityOrdered * od.priceEach) / COUNT(DISTINCT c.customerNumber), 2) AS sales_per_customer
FROM employees e
JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
JOIN orders o ON c.customerNumber = o.customerNumber
JOIN orderdetails od ON o.orderNumber = od.orderNumber
JOIN offices off ON e.officeCode = off.officeCode
WHERE o.status = 'Shipped'
GROUP BY e.employeeNumber
ORDER BY total_sales DESC;

-- 5.2 Revenue by Office/Territory
SELECT 
    off.city,
    off.country,
    off.territory,
    COUNT(DISTINCT e.employeeNumber) AS sales_reps,
    COUNT(DISTINCT c.customerNumber) AS customers,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS total_revenue,
    ROUND(SUM(od.quantityOrdered * od.priceEach) / COUNT(DISTINCT e.employeeNumber), 2) AS revenue_per_rep
FROM offices off
JOIN employees e ON off.officeCode = e.officeCode
JOIN customers c ON e.employeeNumber = c.salesRepEmployeeNumber
JOIN orders o ON c.customerNumber = o.customerNumber
JOIN orderdetails od ON o.orderNumber = od.orderNumber
WHERE o.status = 'Shipped'
GROUP BY off.officeCode
ORDER BY total_revenue DESC;

-- ============================================================
-- SECTION 6: ORDER STATUS & OPERATIONAL KPIs
-- ============================================================

-- 6.1 Order Status Distribution
SELECT 
    status,
    COUNT(*) AS order_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders), 1) AS percentage
FROM orders
GROUP BY status
ORDER BY order_count DESC;

-- 6.2 Average Shipping/Fulfillment Time
SELECT 
    ROUND(AVG(JULIANDAY(shippedDate) - JULIANDAY(orderDate)), 1) AS avg_days_to_ship,
    MIN(JULIANDAY(shippedDate) - JULIANDAY(orderDate)) AS min_days_to_ship,
    MAX(JULIANDAY(shippedDate) - JULIANDAY(orderDate)) AS max_days_to_ship,
    COUNT(*) AS shipped_orders
FROM orders
WHERE status = 'Shipped' AND shippedDate IS NOT NULL;

-- 6.3 On-Time vs Late Deliveries
SELECT 
    CASE 
        WHEN shippedDate <= requiredDate THEN 'On Time'
        ELSE 'Late'
    END AS delivery_status,
    COUNT(*) AS count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM orders WHERE shippedDate IS NOT NULL), 1) AS pct
FROM orders
WHERE shippedDate IS NOT NULL
GROUP BY delivery_status;

-- ============================================================
-- SECTION 7: PAYMENT ANALYSIS
-- ============================================================

-- 7.1 Total Payments by Year
SELECT 
    SUBSTR(paymentDate, 1, 4) AS year,
    COUNT(*) AS payment_count,
    ROUND(SUM(amount), 2) AS total_collected,
    ROUND(AVG(amount), 2) AS avg_payment
FROM payments
GROUP BY year
ORDER BY year;

-- 7.2 Top Paying Customers
SELECT 
    c.customerName,
    c.country,
    COUNT(p.checkNumber) AS payment_count,
    ROUND(SUM(p.amount), 2) AS total_paid,
    ROUND(AVG(p.amount), 2) AS avg_payment,
    ROUND(MAX(p.amount), 2) AS max_single_payment
FROM customers c
JOIN payments p ON c.customerNumber = p.customerNumber
GROUP BY c.customerNumber
ORDER BY total_paid DESC
LIMIT 15;

-- ============================================================
-- SECTION 8: ADVANCED KPIs & METRICS
-- ============================================================

-- 8.1 Gross Profit Margin by Product Line
SELECT 
    p.productLine,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS revenue,
    ROUND(SUM(od.quantityOrdered * p.buyPrice), 2) AS cogs,
    ROUND(SUM(od.quantityOrdered * (od.priceEach - p.buyPrice)), 2) AS gross_profit,
    ROUND(SUM(od.quantityOrdered * (od.priceEach - p.buyPrice)) / 
          SUM(od.quantityOrdered * od.priceEach) * 100, 1) AS gp_margin_pct
FROM products p
JOIN orderdetails od ON p.productCode = od.productCode
JOIN orders o ON od.orderNumber = o.orderNumber
WHERE o.status = 'Shipped'
GROUP BY p.productLine
ORDER BY gp_margin_pct DESC;

-- 8.2 Customer Retention - Repeat vs One-Time Buyers
SELECT 
    CASE WHEN order_count > 1 THEN 'Repeat Customer' ELSE 'One-Time Buyer' END AS segment,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM (
        SELECT customerNumber FROM orders GROUP BY customerNumber
    )), 1) AS pct
FROM (
    SELECT customerNumber, COUNT(DISTINCT orderNumber) AS order_count
    FROM orders
    WHERE status = 'Shipped'
    GROUP BY customerNumber
) x
GROUP BY segment;

-- 8.3 Revenue Concentration (Top 10 Customers % of total)
WITH customer_rev AS (
    SELECT c.customerNumber, c.customerName,
           SUM(od.quantityOrdered * od.priceEach) AS revenue
    FROM customers c
    JOIN orders o ON c.customerNumber = o.customerNumber
    JOIN orderdetails od ON o.orderNumber = od.orderNumber
    WHERE o.status = 'Shipped'
    GROUP BY c.customerNumber
),
total_rev AS (SELECT SUM(revenue) AS grand_total FROM customer_rev)
SELECT 
    ROUND(SUM(r.revenue) / t.grand_total * 100, 1) AS top10_customer_revenue_pct,
    ROUND(t.grand_total, 2) AS total_revenue
FROM (SELECT * FROM customer_rev ORDER BY revenue DESC LIMIT 10) r
CROSS JOIN total_rev t;

-- 8.4 Month-over-Month Growth
WITH monthly AS (
    SELECT SUBSTR(o.orderDate, 1, 7) AS ym,
           SUM(od.quantityOrdered * od.priceEach) AS rev
    FROM orders o JOIN orderdetails od ON o.orderNumber = od.orderNumber
    WHERE o.status = 'Shipped'
    GROUP BY ym
)
SELECT ym,
       ROUND(rev, 2) AS revenue,
       ROUND((rev - LAG(rev) OVER (ORDER BY ym)) / LAG(rev) OVER (ORDER BY ym) * 100, 1) AS mom_growth_pct
FROM monthly
ORDER BY ym;

