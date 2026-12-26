-- Adds May to November 2026 from Iowa's own 2026 file.
-- The BigQuery public copy stopped at April 30, 2026.
CREATE OR REPLACE TABLE `spirits_review.monthly_full` AS
SELECT month, channel, spirit, sales, liters, stores, items
FROM `spirits_review.monthly_channel`
UNION ALL
SELECT
  DATE_TRUNC(ordered_on, MONTH) AS month,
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
  SUM(sales_dollars) AS sales,
  SUM(sales_liters) AS liters,
  COUNT(DISTINCT store_no) AS stores,
  COUNT(DISTINCT item_no) AS items
FROM `spirits_review.iowa_2026_raw`
WHERE ordered_on >= '2026-05-01'
  AND REGEXP_CONTAINS(UPPER(store_name), r"SAM'?S CLUB|COSTCO|HY-?VEE|FAREWAY")
GROUP BY month, channel, spirit;
