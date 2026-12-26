-- Which spirit types are gaining or losing, in dollars and liters. Years end in April.
SELECT
  channel, spirit,
  ROUND(SUM(IF(month BETWEEN '2017-05-01' AND '2018-04-01', sales, 0))) AS sales_2018,
  ROUND(SUM(IF(month BETWEEN '2023-05-01' AND '2024-04-01', sales, 0))) AS sales_2024,
  ROUND(SUM(IF(month BETWEEN '2025-05-01' AND '2026-04-01', sales, 0))) AS sales_2026,
  ROUND(SUM(IF(month BETWEEN '2023-05-01' AND '2024-04-01', liters, 0))) AS liters_2024,
  ROUND(SUM(IF(month BETWEEN '2025-05-01' AND '2026-04-01', liters, 0))) AS liters_2026
FROM `spirits_review.monthly_full`
GROUP BY channel, spirit
ORDER BY channel, sales_2026 DESC;
