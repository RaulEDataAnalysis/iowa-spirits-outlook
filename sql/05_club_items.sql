-- Every ready-to-drink item bought by club stores. Years end in April.
SELECT
  item_number,
  ANY_VALUE(item_description) AS item,
  ANY_VALUE(vendor_name) AS vendor,
  ANY_VALUE(bottle_volume_ml) AS size_ml,
  ROUND(SUM(IF(date < '2024-05-01', sale_dollars, 0))) AS sales_2024,
  ROUND(SUM(IF(date BETWEEN '2024-05-01' AND '2025-04-30', sale_dollars, 0))) AS sales_2025,
  ROUND(SUM(IF(date >= '2025-05-01', sale_dollars, 0))) AS sales_2026,
  COUNT(DISTINCT IF(date >= '2025-05-01', store_number, NULL)) AS stores_2026
FROM `bigquery-public-data.iowa_liquor_sales.sales`
WHERE date BETWEEN '2023-05-01' AND '2026-04-30'
  AND category_name = 'COCKTAILS/RTD'
  AND REGEXP_CONTAINS(UPPER(store_name), r"SAM'?S CLUB|COSTCO")
GROUP BY item_number
ORDER BY sales_2026 DESC;
