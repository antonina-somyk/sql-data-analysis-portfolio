-- Місячна активність email по акаунтах: частка листів акаунта від усіх листів місяця,
-- перша та остання дата відправлення в місяці.

WITH email_dates AS (
  SELECT
    es.id_account,
    es.id_message,
    -- фактична дата відправлення листа
    DATE_ADD(s.date, INTERVAL es.sent_date DAY) AS sent_date,
    -- перший день місяця відправлення
    DATE_TRUNC(DATE_ADD(s.date, INTERVAL es.sent_date DAY), MONTH) AS sent_month
  FROM `data-analytics-mate.DA.email_sent` es
  JOIN `data-analytics-mate.DA.account_session` ac
    ON es.id_account = ac.account_id
  JOIN `data-analytics-mate.DA.session` s
    ON ac.ga_session_id = s.ga_session_id
)

SELECT DISTINCT
  sent_month,
  id_account,
  -- частка листів акаунта від усіх листів місяця, %
  COUNT(id_message) OVER (PARTITION BY id_account, sent_month) * 100.0
    / COUNT(id_message) OVER (PARTITION BY sent_month) AS sent_msg_percent_from_this_month,
  -- перша і остання дата відправлення в місяці
  MIN(sent_date) OVER (PARTITION BY id_account, sent_month) AS first_sent_date,
  MAX(sent_date) OVER (PARTITION BY id_account, sent_month) AS last_sent_date
FROM email_dates
ORDER BY sent_month, id_account;
