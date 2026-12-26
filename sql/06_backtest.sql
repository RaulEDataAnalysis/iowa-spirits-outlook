-- Tests the forecast on a year with known results.
-- The model sees data through November 2025, then predicts December 2025 to November 2026.
-- Its miss is compared with a simple guess: same sales as last year.
WITH history AS (
  SELECT month, CONCAT(channel, ' | ', grp) AS series, SUM(sales) AS sales
  FROM (
    SELECT month, channel, sales, 'All spirits' AS grp FROM `spirits_review.monthly_full`
    UNION ALL
    SELECT month, channel, sales, spirit FROM `spirits_review.monthly_full`
    WHERE spirit IN ('Ready-to-drink', 'Vodka', 'Tequila', 'Whiskey')
  )
  GROUP BY month, series
),
forecast AS (
  SELECT series, DATE(forecast_timestamp) AS month, forecast_value
  FROM AI.FORECAST(
    (SELECT * FROM history WHERE month < '2025-12-01'),
    data_col => 'sales', timestamp_col => 'month',
    id_cols => ['series'], horizon => 12, confidence_level => 0.8)
)
SELECT
  a.series,
  ROUND(SUM(a.sales)) AS actual,
  ROUND(SUM(f.forecast_value)) AS model_forecast,
  ROUND(SUM(l.sales)) AS last_year,
  ROUND(100 * (SUM(f.forecast_value) / SUM(a.sales) - 1), 1) AS model_miss_pct,
  ROUND(100 * (SUM(l.sales) / SUM(a.sales) - 1), 1) AS last_year_miss_pct
FROM history a
JOIN forecast f USING (series, month)
JOIN history l
  ON l.series = a.series AND l.month = DATE_SUB(a.month, INTERVAL 1 YEAR)
GROUP BY a.series
ORDER BY a.series;
