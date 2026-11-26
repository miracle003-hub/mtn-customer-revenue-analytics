/* ==========================================================
   MTN CUSTOMER & REVENUE ANALYTICS - ANALYSIS QUERIES
   Database: MTN_Analytics   (SAMPLE DATA)
   Data period: 2025-01-01 to 2026-10-31

   HOW TO USE
   1. Open this file in SSMS (File > Open > File), or paste it into New Query.
   2. Highlight ONE query at a time (from its heading to its semicolon) and press F5.
   3. To export a result: click the results grid, press Ctrl+A,
      then right-click > "Copy with Headers", and paste into Excel.
   ========================================================== */

USE MTN_Analytics;
GO

/* ----------------------------------------------------------
   QUERY 0: Check the data loaded correctly
   Expected: 12 plans, 500 customers, 29567 recharges, 300 complaints
   ---------------------------------------------------------- */
SELECT 'Plans' AS table_name, COUNT(*) AS row_count FROM Plans
UNION ALL SELECT 'Customers', COUNT(*) FROM Customers
UNION ALL SELECT 'Recharges', COUNT(*) FROM Recharges
UNION ALL SELECT 'Usage', COUNT(*) FROM Usage
UNION ALL SELECT 'Complaints', COUNT(*) FROM Complaints;


/* ----------------------------------------------------------
   QUERY 1: Monthly revenue and month-over-month growth
   Business question: How is revenue trending?
   Uses: CTE, GROUP BY, LAG window function
   ---------------------------------------------------------- */
WITH monthly AS (
    SELECT DATEFROMPARTS(YEAR(recharge_date), MONTH(recharge_date), 1) AS month_start,
           SUM(amount) AS revenue
    FROM Recharges
    GROUP BY DATEFROMPARTS(YEAR(recharge_date), MONTH(recharge_date), 1)
)
SELECT month_start,
       revenue,
       LAG(revenue) OVER (ORDER BY month_start) AS previous_month_revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month_start)) * 100.0
             / NULLIF(LAG(revenue) OVER (ORDER BY month_start), 0), 1) AS growth_percent
FROM monthly
ORDER BY month_start;


/* ----------------------------------------------------------
   QUERY 2: Revenue by state
   Business question: Which states earn the most?
   Uses: JOIN, GROUP BY, RANK
   ---------------------------------------------------------- */
SELECT RANK() OVER (ORDER BY SUM(r.amount) DESC) AS rank_no,
       c.state,
       COUNT(DISTINCT c.customer_id) AS customers,
       SUM(r.amount) AS total_revenue
FROM Recharges r
JOIN Customers c ON c.customer_id = r.customer_id
GROUP BY c.state
ORDER BY total_revenue DESC;


/* ----------------------------------------------------------
   QUERY 3A: Revenue and sales count by plan
   Business question: Which plans sell most, and which sell least?
   ---------------------------------------------------------- */
SELECT p.plan_name,
       p.category,
       p.price,
       COUNT(*) AS times_sold,
       SUM(r.amount) AS total_revenue
FROM Recharges r
JOIN Plans p ON p.plan_id = r.plan_id
GROUP BY p.plan_name, p.category, p.price
ORDER BY total_revenue DESC;

/* QUERY 3B: Revenue share by plan category (Data / Voice / Combo / SMS) */
SELECT p.category,
       SUM(r.amount) AS total_revenue,
       ROUND(SUM(r.amount) * 100.0 / SUM(SUM(r.amount)) OVER (), 1) AS revenue_share_percent
FROM Recharges r
JOIN Plans p ON p.plan_id = r.plan_id
GROUP BY p.category
ORDER BY total_revenue DESC;


/* ----------------------------------------------------------
   QUERY 4A: Top 10% of customers by spend
   Business question: Who are our most valuable customers?
   Uses: CTE, NTILE
   ---------------------------------------------------------- */
WITH spend AS (
    SELECT c.customer_id,
           c.full_name,
           c.state,
           c.customer_type,
           SUM(r.amount) AS total_spend,
           NTILE(10) OVER (ORDER BY SUM(r.amount) DESC) AS decile
    FROM Customers c
    JOIN Recharges r ON r.customer_id = c.customer_id
    GROUP BY c.customer_id, c.full_name, c.state, c.customer_type
)
SELECT customer_id, full_name, state, customer_type, total_spend
FROM spend
WHERE decile = 1
ORDER BY total_spend DESC;

/* QUERY 4B: How much of total revenue comes from the top 10%? */
WITH spend AS (
    SELECT customer_id,
           SUM(amount) AS total_spend,
           NTILE(10) OVER (ORDER BY SUM(amount) DESC) AS decile
    FROM Recharges
    GROUP BY customer_id
)
SELECT ROUND(SUM(CASE WHEN decile = 1 THEN total_spend ELSE 0 END) * 100.0
             / SUM(total_spend), 1) AS top10_share_of_revenue_percent
FROM spend;


/* ----------------------------------------------------------
   QUERY 5: ARPU (average revenue per user) by state and customer type
   ARPU = total revenue / number of paying customers
   ---------------------------------------------------------- */
SELECT c.state,
       c.customer_type,
       COUNT(DISTINCT c.customer_id) AS paying_customers,
       SUM(r.amount) AS total_revenue,
       ROUND(SUM(r.amount) / COUNT(DISTINCT c.customer_id), 0) AS arpu
FROM Customers c
JOIN Recharges r ON r.customer_id = c.customer_id
GROUP BY c.state, c.customer_type
ORDER BY c.state, c.customer_type;


/* ----------------------------------------------------------
   QUERY 6: Churn-risk customers (no recharge in 60+ days)
   Business question: Who is about to leave us?
   Reference date = end of data period (2026-10-31)
   ---------------------------------------------------------- */
SELECT c.customer_id,
       c.full_name,
       c.state,
       c.customer_type,
       MAX(r.recharge_date) AS last_recharge_date,
       DATEDIFF(DAY, MAX(r.recharge_date), '2026-10-31') AS days_since_last_recharge,
       SUM(r.amount) AS total_spend
FROM Customers c
JOIN Recharges r ON r.customer_id = c.customer_id
GROUP BY c.customer_id, c.full_name, c.state, c.customer_type
HAVING DATEDIFF(DAY, MAX(r.recharge_date), '2026-10-31') > 60
ORDER BY total_spend DESC;


/* ----------------------------------------------------------
   QUERY 7: Sales by channel
   Business question: Which channel drives the most sales?
   ---------------------------------------------------------- */
SELECT channel,
       COUNT(*) AS transactions,
       SUM(amount) AS total_revenue,
       ROUND(SUM(amount) * 100.0 / SUM(SUM(amount)) OVER (), 1) AS revenue_share_percent
FROM Recharges
GROUP BY channel
ORDER BY total_revenue DESC;


/* ----------------------------------------------------------
   QUERY 8: Complaint resolution time by category
   Business question: Which complaint types take longest to fix?
   ---------------------------------------------------------- */
SELECT category,
       COUNT(*) AS total_complaints,
       SUM(CASE WHEN status = 'Open' THEN 1 ELSE 0 END) AS still_open,
       AVG(CAST(DATEDIFF(DAY, date_opened, date_closed) AS DECIMAL(5,1))) AS avg_days_to_resolve
FROM Complaints
GROUP BY category
ORDER BY avg_days_to_resolve DESC;


/* ----------------------------------------------------------
   QUERY 9: Do customers with complaints spend differently?
   ---------------------------------------------------------- */
WITH customer_spend AS (
    SELECT c.customer_id,
           ISNULL(SUM(r.amount), 0) AS total_spend,
           CASE WHEN EXISTS (SELECT 1 FROM Complaints k WHERE k.customer_id = c.customer_id)
                THEN 'Has complaint' ELSE 'No complaint' END AS complaint_group
    FROM Customers c
    LEFT JOIN Recharges r ON r.customer_id = c.customer_id
    GROUP BY c.customer_id
)
SELECT complaint_group,
       COUNT(*) AS customers,
       ROUND(AVG(total_spend), 0) AS avg_total_spend
FROM customer_spend
GROUP BY complaint_group;
