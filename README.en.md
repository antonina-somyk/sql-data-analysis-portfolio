🇺🇦 [Українська версія](README.md)

# SQL Data Analysis Portfolio

A collection of SQL queries I wrote during my Data Analysis course.

Tools: SQL (Google BigQuery).

## Projects

### 1. Account and Email Metrics by Country

- **Task:** combine account creation metrics and email activity metrics (messages sent, opened, clicked) into one table by date, country and account parameters (send_interval, is_verified, is_unsubscribed), and identify the top 10 countries by number of accounts and by number of emails sent.
- **Data:** `DA.account`, `DA.account_session`, `DA.session`, `DA.session_params`, `DA.email_sent`, `DA.email_open`, `DA.email_visit`.
- **What's in the code:** CTEs, `JOIN` / `LEFT JOIN`, `UNION ALL`, window functions `SUM() OVER`, `DENSE_RANK()`, filtering by rank.
- **Result:** a single dataset for a dashboard showing the dynamics of accounts and email metrics for the top 10 countries.
- 📄 [01_account_email_metrics.sql](01_account_email_metrics.sql)

### 2. Continent Summary: Revenue, Accounts, Sessions

- **Task:** build a summary table by continent: revenue (total, from mobile and from desktop), the continent's share of global revenue, number of accounts (all and verified) and number of sessions.
- **Data:** `DA.order`, `DA.product`, `DA.session_params`, `DA.account_session`, `DA.account`.
- **What's in the code:** CTEs, `JOIN` / `LEFT JOIN`, conditional aggregation `SUM(CASE WHEN ...)`, window function `SUM() OVER ()`.
- **Result:** one table for comparing continents by revenue, engagement and activity.
- 📄 [02_continent_revenue_accounts_sessions.sql](02_continent_revenue_accounts_sessions.sql)

### 3. Revenue vs Forecast: Running Totals

- **Task:** compare actual revenue with the forecast, calculate running totals by date and the percentage of the plan achieved.
- **Data:** `DA.revenue_predict`, `DA.order`, `DA.product`, `DA.session`.
- **What's in the code:** CTEs, `JOIN`, `UNION ALL`, cumulative window functions `SUM() OVER (ORDER BY ...)`, `SAFE_DIVIDE`.
- **Result:** a table by date with running revenue, running forecast and plan completion percentage.
- 📄 [03_revenue_vs_forecast.sql](03_revenue_vs_forecast.sql)

### 4. Monthly Email Activity by Account

- **Task:** for each account and month, determine its share of all emails sent that month, as well as the dates of the first and last email in that month.
- **Data:** `DA.email_sent`, `DA.account_session`, `DA.session`.
- **What's in the code:** CTE, `JOIN`, window functions `COUNT() OVER`, `MIN() OVER`, `MAX() OVER` with different `PARTITION BY`, `DATE_TRUNC`, `DATE_ADD`.
- **Result:** an "account × month" table with the email share and the sending period boundaries.
- 📄 [04_monthly_email_activity.sql](04_monthly_email_activity.sql)

## Skills demonstrated

- Multi-table JOINs, CTEs
- Window functions: ranking, running totals, `PARTITION BY`
- Conditional aggregation (`CASE WHEN`), `UNION ALL`
- Working with dates in BigQuery
