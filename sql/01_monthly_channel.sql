-- Monthly sales by channel and spirit type, September 2016 to April 2026.
-- Starts in September 2016 because Iowa renamed its categories in late August 2016.
CREATE OR REPLACE TABLE `spirits_review.monthly_channel` AS
SELECT
  DATE_TRUNC(date, MONTH) AS month,
  IF(REGEXP_CONTAINS(UPPER(store_name), r"SAM'?S CLUB|COSTCO"), "Club", "Grocery") AS channel,
  CASE
    WHEN category_name = "COCKTAILS/RTD" THEN "Ready-to-drink"
    WHEN REGEXP_CONTAINS(category_name, r"VODKA") THEN "Vodka"
    WHEN REGEXP_CONTAINS(category_name, r"TEQUILA|MEZCAL") THEN "Tequila"
    WHEN REGEXP_CONTAINS(category_name, r"LIQUEUR|SCHNAPPS|CORDIAL|TRIPLE SEC") THEN "Liqueur"
    WHEN REGEXP_CONTAINS(category_name, r"WHISK|BOURBON|SCOTCH") THEN "Whiskey"
    WHEN REGEXP_CONTAINS(category_name, r"RUM") THEN "Rum"
    WHEN REGEXP_CONTAINS(category_name, r"GIN") THEN "Gin"
    WHEN REGEXP_CONTAINS(category_name, r"BRAND") THEN "Brandy"
    ELSE "Other"
  END AS spirit,
  SUM(sale_dollars) AS sales,
  SUM(volume_sold_liters) AS liters,
  COUNT(DISTINCT store_number) AS stores,
  COUNT(DISTINCT item_number) AS items
FROM `bigquery-public-data.iowa_liquor_sales.sales`
WHERE date BETWEEN '2016-09-01' AND '2026-04-30'
  AND REGEXP_CONTAINS(UPPER(store_name), r"SAM'?S CLUB|COSTCO|HY-?VEE|FAREWAY")
GROUP BY month, channel, spirit;
