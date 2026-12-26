-- Actual sales plus a forecast through December 2027. Feeds the forecast chart.
CREATE OR REPLACE TABLE `spirits_review.forecast_2027` AS
WITH history AS (
  SELECT month, CONCAT(channel, ' | ', grp) AS series, SUM(sales) AS sales
  FROM (
    SELECT month, channel, sales, 'All spirits' AS grp FROM `spirits_review.monthly_full`
    UNION ALL
    SELECT month, channel, sales, spirit FROM `spirits_review.monthly_full`
    WHERE spirit IN ('Ready-to-drink')
  )
  GROUP BY month, series
)
SELECT month, series, 'Actual' AS type, sales,
       CAST(NULL AS FLOAT64) AS low, CAST(NULL AS FLOAT64) AS high
FROM history
UNION ALL
SELECT DATE(forecast_timestamp), series, 'Forecast', forecast_value,
       prediction_interval_lower_bound, prediction_interval_upper_bound
FROM AI.FORECAST(
  (SELECT * FROM history),
  data_col => 'sales', timestamp_col => 'month',
  id_cols => ['series'], horizon => 13, confidence_level => 0.8);
