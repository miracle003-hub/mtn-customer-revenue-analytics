-- ============================================
-- Step 3: Views used by the Power BI dashboard
-- Run AFTER the data has been loaded (02_load_mtn_data.py)
-- ============================================
USE MTN_Analytics;
GO

-- View 1: every recharge with customer and plan details in one table
CREATE VIEW vw_RechargeDetails AS
SELECT r.recharge_id,
       r.recharge_date,
       r.amount,
       r.channel,
       c.customer_id,
       c.full_name,
       c.gender,
       c.age_group,
       c.state,
       c.customer_type,
       c.status,
       p.plan_name,
       p.category AS plan_category,
       p.price
FROM Recharges r
JOIN Customers c ON c.customer_id = r.customer_id
JOIN Plans p     ON p.plan_id     = r.plan_id;
GO

-- View 2: customers who have not recharged in 60+ days
CREATE VIEW vw_ChurnRisk AS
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
HAVING DATEDIFF(DAY, MAX(r.recharge_date), '2026-10-31') > 60;
GO
