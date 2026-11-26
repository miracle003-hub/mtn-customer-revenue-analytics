# MTN Customer & Revenue Analytics

**SQL Server | Python | Power BI**
Portfolio project by **Meera** ([Data with Meera](https://github.com/))

![MTN dashboard](mtn data5.png)

> **Note:** all data in this project is **simulated**. It was generated with Python for practice and is not real MTN data.

---

## The scenario
I play a newly hired data analyst at MTN. Management has years of customer, recharge and complaint records but no clear picture of:

- where revenue comes from,
- which customers matter most,
- who is about to leave, and
- what to do about it.

My job: build the database, answer these questions with SQL, and present the answers in a dashboard a manager can use.

## Headline numbers
| Metric | Value |
|---|---|
| Total revenue (Jan 2025 to Oct 2026) | ₦33.06M |
| Customers | 500 |
| Recharge transactions | 29,567 |
| Customers at churn risk (no recharge in 60+ days) | 94 (18.8%) |
| Share of revenue from the top 10% of customers | 38.3% |

## Key findings and recommendations
| # | Finding | Recommendation |
|---|---|---|
| 1 | **Lagos earns the most** (₦8.7M) and Kaduna the least (₦0.8M) | Keep investing in Lagos; study why Kaduna lags |
| 2 | **Enugu has the highest revenue per customer (ARPU)**, Anambra the lowest | Grow the customer base in Enugu; run spend-boosting offers in Anambra |
| 3 | **Monthly revenue is stable** at about ₦1.4M to ₦1.7M, peaking in July 2026 | Watch the dip after July |
| 4 | **Daily 100MB sells most often**, but **Xtra Combo 5000 earns the most**; SMS Bundle 100 earns the least | Promote higher-value combos; review the SMS bundle |
| 5 | **94 of 500 customers (18.8%) are at churn risk** | Win-back offers, biggest spenders first |
| 6 | **USSD brings 40.1% of revenue**, MyMTN App 25.0%, Agent 20.4%, MoMo 9.6%, Bank 4.9% | Move USSD users to the app |
| 7 | **Network is the top complaint** (131 of 300) and the slowest to resolve (about 8.5 days) | Put more resources into network fault resolution |
| 8 | **The top 10% of customers bring 38.3% of revenue** | Create a loyalty programme; protect these customers from churn |

## How it was built
1. **Database design (SQL Server):** 5 tables (`Customers`, `Plans`, `Recharges`, `Usage`, `Complaints`) linked with primary and foreign keys.
2. **Data generation (Python):** a script creates realistic Nigerian names, states, plans, recharge behaviour, churn and complaints, then loads everything with `pyodbc`.
3. **Analysis (SQL):** queries answer each business question.
4. **Views:** `vw_RechargeDetails` joins recharges, customers and plans once; `vw_ChurnRisk` lists customers inactive for 60+ days.
5. **Dashboard (Power BI):** connects to the views and shows revenue, channels, plans, complaints and churn, with a state filter.

## Business questions and where to find them
| Question | Query in `04_analysis_queries.sql` |
|---|---|
| How is revenue trending month to month? | Query 1 |
| Which states earn the most? | Query 2 |
| Which plans sell best and earn most? | Queries 3A, 3B |
| Who are the top 10% of customers? | Queries 4A, 4B |
| What is ARPU by state and customer type? | Query 5 |
| Who is at risk of churning? | Query 6 |
| Which channel drives the most sales? | Query 7 |
| Which complaints take longest to resolve? | Query 8 |
| Do customers with complaints spend differently? | Query 9 |

## Repository contents
| File | Purpose |
|---|---|
| `01_create_tables.sql` | Creates the `MTN_Analytics` database and tables |
| `02_load_mtn_data.py` | Generates and loads the sample data |
| `03_create_views.sql` | Creates the two views used by Power BI |
| `04_analysis_queries.sql` | The analysis queries |
| `MTN_Dashboard.pbix` | The Power BI dashboard |
| `dashboard.png` | Dashboard screenshot |

## Run it yourself
**You need:** SQL Server and SSMS, Python 3 with `pyodbc`, and Power BI Desktop (Windows).

1. Run `01_create_tables.sql` in SSMS.
2. Open `02_load_mtn_data.py`, set `SERVER` to your server name, then run:
   ```
   pip install pyodbc
   python 02_load_mtn_data.py
   ```
3. Run `03_create_views.sql` in SSMS.
4. Run the queries in `04_analysis_queries.sql` one at a time.
5. Open `MTN_Dashboard.pbix` in Power BI Desktop and update the data source to your server.

## Skills demonstrated
- **SQL:** JOINs, GROUP BY, HAVING, CASE, CTEs, window functions (`LAG`, `NTILE`, `RANK`), date functions, views
- **Python:** synthetic data generation, database loading with `pyodbc`
- **Power BI:** data modelling from views, line, bar, column and donut charts, KPI cards, slicers, layout and branding
- **Analysis:** turning data into findings and recommendations

## Limitations and next steps
- The data is simulated, so the findings illustrate the method, not real MTN performance.
- The churn definition (60+ days without a recharge) is a simple rule; a next step is a model that predicts churn.
- Next: customer segmentation (RFM) in Python and a complaints-vs-spend analysis in the dashboard.
