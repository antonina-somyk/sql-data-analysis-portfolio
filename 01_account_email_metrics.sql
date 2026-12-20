-- Метрики створення акаунтів та email-активності у розрізі дати, країни
-- та параметрів акаунта (send_interval, is_verified, is_unsubscribed).
-- У результат потрапляють лише ТОП-10 країн за кількістю акаунтів
-- або за кількістю відправлених листів.

WITH
  -- Метрики створення акаунтів
  account_data AS (
    SELECT
      -- дата створення акаунта = дата сесії
      s.date AS date,
      sp.country,
      a.send_interval,
      a.is_verified,
      a.is_unsubscribed,

      -- кількість створених акаунтів
      COUNT(DISTINCT a.id) AS account_cnt,

      -- для UNION додаємо пусті email-метрики
      0 AS sent_msg,
      0 AS open_msg,
      0 AS visit_msg
    FROM `data-analytics-mate.DA.account` a
    -- зв'язок акаунта із сесією
    JOIN `data-analytics-mate.DA.account_session` ac
      ON a.id = ac.account_id
    -- отримуємо дату створення акаунта
    JOIN `data-analytics-mate.DA.session` s
      ON ac.ga_session_id = s.ga_session_id
    -- отримуємо країну користувача
    JOIN `data-analytics-mate.DA.session_params` sp
      ON s.ga_session_id = sp.ga_session_id
    GROUP BY
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed
  ),

  -- Метрики email-активності
  email_data AS (
    SELECT
      -- дата відправлення листа
      DATE_ADD(s.date, INTERVAL es.sent_date DAY) AS date,
      sp.country,
      a.send_interval,
      a.is_verified,
      a.is_unsubscribed,

      -- для UNION додаємо пусту account-метрику
      0 AS account_cnt,

      -- кількість відправлених листів
      COUNT(DISTINCT es.id_message) AS sent_msg,
      -- кількість відкритих листів
      COUNT(DISTINCT eo.id_message) AS open_msg,
      -- кількість переходів по листах
      COUNT(DISTINCT ev.id_message) AS visit_msg
    FROM `data-analytics-mate.DA.email_sent` es
    -- приєднуємо акаунти
    JOIN `data-analytics-mate.DA.account` a
      ON es.id_account = a.id
    -- знаходимо сесію створення акаунта
    JOIN `data-analytics-mate.DA.account_session` ac
      ON a.id = ac.account_id
    -- отримуємо дату створення акаунта
    JOIN `data-analytics-mate.DA.session` s
      ON ac.ga_session_id = s.ga_session_id
    -- отримуємо країну користувача
    JOIN `data-analytics-mate.DA.session_params` sp
      ON s.ga_session_id = sp.ga_session_id
    -- відкриття листів
    LEFT JOIN `data-analytics-mate.DA.email_open` eo
      ON es.id_message = eo.id_message
      AND es.id_account = eo.id_account
    -- переходи по листах
    LEFT JOIN `data-analytics-mate.DA.email_visit` ev
      ON es.id_message = ev.id_message
      AND es.id_account = ev.id_account
    GROUP BY
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed
  ),

  -- Об'єднуємо метрики акаунтів та email
  union_data AS (
    SELECT * FROM account_data
    UNION ALL
    SELECT * FROM email_data
  ),

  -- Розрахунок фінальних метрик
  final_data AS (
    SELECT
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed,

      -- основні метрики
      SUM(account_cnt) AS account_cnt,
      SUM(sent_msg) AS sent_msg,
      SUM(open_msg) AS open_msg,
      SUM(visit_msg) AS visit_msg,

      -- загальна кількість акаунтів по країні
      SUM(SUM(account_cnt)) OVER (PARTITION BY country) AS total_country_account_cnt,
      -- загальна кількість листів по країні
      SUM(SUM(sent_msg)) OVER (PARTITION BY country) AS total_country_sent_cnt
    FROM union_data
    GROUP BY
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed
  ),

  -- Ранжування країн
  ranked_data AS (
    SELECT
      *,
      -- рейтинг країн за кількістю акаунтів
      DENSE_RANK() OVER (ORDER BY total_country_account_cnt DESC) AS rank_total_country_account_cnt,
      -- рейтинг країн за кількістю відправлених листів
      DENSE_RANK() OVER (ORDER BY total_country_sent_cnt DESC) AS rank_total_country_sent_cnt
    FROM final_data
  )

-- Фінальний результат
SELECT
  date,
  country,
  send_interval,
  is_verified,
  is_unsubscribed,
  account_cnt,
  sent_msg,
  open_msg,
  visit_msg,
  total_country_account_cnt,
  total_country_sent_cnt,
  rank_total_country_account_cnt,
  rank_total_country_sent_cnt
FROM ranked_data
-- залишаємо тільки ТОП-10 країн
WHERE
  rank_total_country_account_cnt <= 10
  OR rank_total_country_sent_cnt <= 10
ORDER BY
  date,
  country;
