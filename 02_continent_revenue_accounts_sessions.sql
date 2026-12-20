-- Зведена таблиця по континентах: виручка (загальна, з мобільних, з десктопів),
-- частка континенту у світовій виручці, кількість акаунтів (усіх і верифікованих)
-- та кількість сесій.

WITH
  -- Виручка по континентах та пристроях
  revenue_data AS (
    SELECT
      sp.continent,
      SUM(p.price) AS revenue,
      SUM(CASE WHEN sp.device = 'Mobile' THEN p.price ELSE 0 END) AS revenue_from_mobile,
      SUM(CASE WHEN sp.device = 'Desktop' THEN p.price ELSE 0 END) AS revenue_from_desktop
    FROM `data-analytics-mate.DA.order` o
    JOIN `data-analytics-mate.DA.product` p
      ON o.item_id = p.item_id
    JOIN `data-analytics-mate.DA.session_params` sp
      ON o.ga_session_id = sp.ga_session_id
    GROUP BY sp.continent
  ),

  -- Частка континенту у загальній виручці, %
  revenue_from_total AS (
    SELECT
      continent,
      revenue,
      revenue_from_mobile,
      revenue_from_desktop,
      ROUND(revenue / SUM(revenue) OVER () * 100, 2) AS revenue_from_total
    FROM revenue_data
  ),

  -- Кількість акаунтів (усіх і верифікованих)
  account_data AS (
    SELECT
      sp.continent,
      COUNT(DISTINCT a.id) AS account_cnt,
      COUNT(DISTINCT CASE WHEN a.is_verified = 1 THEN a.id END) AS verified_account
    FROM `data-analytics-mate.DA.account_session` acs
    JOIN `data-analytics-mate.DA.session_params` sp
      ON acs.ga_session_id = sp.ga_session_id
    JOIN `data-analytics-mate.DA.account` a
      ON acs.account_id = a.id
    GROUP BY sp.continent
  ),

  -- Кількість сесій
  session_data AS (
    SELECT
      continent,
      COUNT(ga_session_id) AS session_cnt
    FROM `data-analytics-mate.DA.session_params`
    GROUP BY continent
  )

SELECT
  sd.continent,
  r.revenue,
  r.revenue_from_mobile,
  r.revenue_from_desktop,
  r.revenue_from_total,
  a.account_cnt,
  a.verified_account,
  sd.session_cnt
FROM session_data sd
LEFT JOIN revenue_from_total r
  ON sd.continent = r.continent
LEFT JOIN account_data a
  ON sd.continent = a.continent
ORDER BY r.revenue DESC;
