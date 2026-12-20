🇬🇧 [English version](README.en.md)

# SQL Data Analysis Portfolio

Добірка SQL-запитів, які я написала під час курсу з аналізу даних.

Інструменти: SQL (Google BigQuery).

## Проекти

### 1. Account and Email Metrics by Country

- **Задача:** зібрати в одну таблицю метрики створення акаунтів та email-активності (надіслані, відкриті листи, переходи) у розрізі дати, країни та параметрів акаунта (send_interval, is_verified, is_unsubscribed), а також визначити топ-10 країн за кількістю акаунтів і за кількістю надісланих листів.
- **Дані:** `DA.account`, `DA.account_session`, `DA.session`, `DA.session_params`, `DA.email_sent`, `DA.email_open`, `DA.email_visit`.
- **Що в коді:** CTE, `JOIN` / `LEFT JOIN`, `UNION ALL`, віконні функції `SUM() OVER`, `DENSE_RANK()`, фільтрація за рейтингом.
- **Результат:** єдиний набір даних для дашборду з динамікою акаунтів та email-метрик по топ-10 країнах.
- 📄 [01_account_email_metrics.sql](01_account_email_metrics.sql)

### 2. Continent Summary: Revenue, Accounts, Sessions

- **Задача:** зібрати зведену таблицю по континентах: виручка (загальна, з мобільних і з десктопів), частка континенту у світовій виручці, кількість акаунтів (усіх і верифікованих) та кількість сесій.
- **Дані:** `DA.order`, `DA.product`, `DA.session_params`, `DA.account_session`, `DA.account`.
- **Що в коді:** CTE, `JOIN` / `LEFT JOIN`, умовна агрегація `SUM(CASE WHEN ...)`, віконна функція `SUM() OVER ()`.
- **Результат:** одна таблиця для порівняння континентів за виручкою, залученням і активністю.
- 📄 [02_continent_revenue_accounts_sessions.sql](02_continent_revenue_accounts_sessions.sql)

### 3. Revenue vs Forecast: Running Totals

- **Задача:** порівняти фактичну виручку з прогнозом, обчислити накопичувальні суми за датами та відсоток виконання плану.
- **Дані:** `DA.revenue_predict`, `DA.order`, `DA.product`, `DA.session`.
- **Що в коді:** CTE, `JOIN`, `UNION ALL`, накопичувальні віконні функції `SUM() OVER (ORDER BY ...)`, `SAFE_DIVIDE`.
- **Результат:** таблиця за датами з накопиченою виручкою, накопиченим прогнозом та відсотком виконання плану.
- 📄 [03_revenue_vs_forecast.sql](03_revenue_vs_forecast.sql)

### 4. Monthly Email Activity by Account

- **Задача:** для кожного акаунта по місяцях визначити, яку частку від усіх листів місяця він отримав, а також дату першого й останнього листа в цьому місяці.
- **Дані:** `DA.email_sent`, `DA.account_session`, `DA.session`.
- **Що в коді:** CTE, `JOIN`, віконні функції `COUNT() OVER`, `MIN() OVER`, `MAX() OVER` з різними `PARTITION BY`, `DATE_TRUNC`, `DATE_ADD`.
- **Результат:** таблиця «акаунт × місяць» з часткою листів і межами періоду відправлення.
- 📄 [04_monthly_email_activity.sql](04_monthly_email_activity.sql)

## Навички, які демонструє репозиторій

- JOIN кількох таблиць, CTE
- Віконні функції: ранжування, накопичувальні суми, `PARTITION BY`
- Умовна агрегація (`CASE WHEN`), `UNION ALL`
- Робота з датами в BigQuery
