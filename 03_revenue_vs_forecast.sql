-- Виконання плану по виручці: накопичувальна фактична виручка, накопичений прогноз
-- та відсоток виконання плану по кожній даті.

WITH union_data AS (
  -- прогноз виручки по днях
  SELECT
    date,
    predict,
    0 AS revenue
  FROM `data-analytics-mate.DA.revenue_predict`

  UNION ALL

  -- фактична виручка по днях
  SELECT
    s.date,
    0 AS predict,
    SUM(p.price) AS revenue
  FROM `data-analytics-mate.DA.order` o
  JOIN `data-analytics-mate.DA.product` p
    ON o.item_id = p.item_id
  JOIN `data-analytics-mate.DA.session` s
    ON o.ga_session_id = s.ga_session_id
  GROUP BY s.date
),

-- один рядок на дату: прогноз і факт
daily_data AS (
  SELECT
    date,
    SUM(predict) AS predict,
    SUM(revenue) AS revenue
  FROM union_data
  GROUP BY date
),

-- накопичувальні суми
running_data AS (
  SELECT
    date,
    SUM(revenue) OVER (ORDER BY date) AS running_revenue,
    SUM(predict) OVER (ORDER BY date) AS running_predict
  FROM daily_data
)

SELECT
  date,
  running_revenue,
  running_predict,
  -- відсоток виконання плану
  ROUND(SAFE_DIVIDE(running_revenue, running_predict) * 100, 2) AS goal_percent
FROM running_data
ORDER BY date;
