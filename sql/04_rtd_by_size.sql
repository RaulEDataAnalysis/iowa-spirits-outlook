-- Ready-to-drink sales by bottle size. Feeds the "Small Bottles, Big Growth" chart.
-- Party packs are grouped by name and size because their listed size changed in 2026.
CREATE OR REPLACE TABLE `spirits_review.rtd_monthly_size` AS
WITH all_rtd AS (
  SELECT date, store_name, item_description AS item, bottle_volume_ml,
         bottles_sold AS bottles, sale_dollars AS sales
  FROM `bigquery-public-data.iowa_liquor_sales.sales`
  WHERE date BETWEEN '2016-09-01' AND '2026-04-30'
    AND category_name = 'COCKTAILS/RTD'
  UNION ALL
  SELECT ordered_on, store_name, im_desc, bottle_volume_ml, sales_bottles, sales_dollars
  FROM `spirits_review.iowa_2026_raw`
  WHERE ordered_on >= '2026-05-01'
    AND category_name = 'COCKTAILS/RTD'
)
SELECT
  DATE_TRUNC(date, MONTH) AS month,
  EXTRACT(YEAR FROM DATE_ADD(date, INTERVAL 1 MONTH)) AS year_ending_nov,
  IF(REGEXP_CONTAINS(UPPER(store_name), r"SAM'?S CLUB|COSTCO"), "Club", "Grocery") AS channel,
  CASE
    WHEN REGEXP_CONTAINS(UPPER(item), r"TWISTED SHOTZ|TOOTERS|SHOTTYS")
      OR bottle_volume_ml IN (25, 50, 100, 1800, 2250, 3750, 4500) THEN "Party packs"
    WHEN bottle_volume_ml = 1750 THEN "1.75 L"
    WHEN bottle_volume_ml = 750 THEN "750 ml"
    WHEN bottle_volume_ml = 375 THEN "375 ml"
    ELSE "Other sizes"
  END AS size_group,
  SUM(sales) AS sales,
  SUM(bottles) AS bottles
FROM all_rtd
WHERE REGEXP_CONTAINS(UPPER(store_name), r"SAM'?S CLUB|COSTCO|HY-?VEE|FAREWAY")
GROUP BY month, year_ending_nov, channel, size_group;
