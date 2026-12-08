-- Retail Basket Optimization | Nathan Matsuguma
-- GoogleSQL (BigQuery) | 06_basket_characteristics.sql
-- Objective: Measure basket variety and units; segment by units.
-- Source: original project technical documentation; changes noted inline.

-- Distinct products per invoice
SELECT
  InvoiceNo,
  COUNT(DISTINCT StockCode) AS basket_size

FROM `mexiguma.uci_transactional_data.trans_retail_basket`

GROUP BY InvoiceNo
ORDER BY basket_size DESC;

-- Basket summary; approximate median
WITH basket_sizes AS (
  SELECT
    InvoiceNo,
    COUNT(*) AS basket_size
  FROM `mexiguma.uci_transactional_data.trans_retail_basket`
  GROUP BY InvoiceNo
)

SELECT
  COUNT(*) AS total_baskets,
  ROUND(AVG(basket_size), 2) AS average_basket_size,
  APPROX_QUANTILES(basket_size, 100)[OFFSET(50)]
    AS median_basket_size,
  MIN(basket_size) AS smallest_basket,
  MAX(basket_size) AS largest_basket

FROM basket_sizes;

-- Distinct-product distribution
WITH basket_sizes AS (
  SELECT
    InvoiceNo,
    COUNT(*) AS basket_size
  FROM `mexiguma.uci_transactional_data.trans_retail_basket`
  GROUP BY InvoiceNo
)

SELECT
  basket_size,
  COUNT(*) AS number_of_baskets

FROM basket_sizes

GROUP BY basket_size
ORDER BY basket_size;

-- Units and product variety percentiles
WITH invoice_sizes AS (
  SELECT
    InvoiceNo,
    SUM(Quantity) AS total_units,
    COUNT(DISTINCT StockCode) AS unique_products
  FROM `mexiguma.uci_transactional_data.trans_cleaned`
  GROUP BY InvoiceNo
)

SELECT
  COUNT(*) AS total_invoices,

  ROUND(AVG(total_units), 2) AS avg_units,
  APPROX_QUANTILES(total_units, 100)[OFFSET(50)] AS median_units,
  APPROX_QUANTILES(total_units, 100)[OFFSET(75)] AS p75_units,
  APPROX_QUANTILES(total_units, 100)[OFFSET(90)] AS p90_units,

  ROUND(AVG(unique_products), 2) AS avg_unique_products,
  APPROX_QUANTILES(unique_products, 100)[OFFSET(50)] AS median_unique_products,
  APPROX_QUANTILES(unique_products, 100)[OFFSET(75)] AS p75_unique_products,
  APPROX_QUANTILES(unique_products, 100)[OFFSET(90)] AS p90_unique_products

FROM invoice_sizes;

-- Explore unit cutoffs
WITH invoice_sizes AS (
  SELECT
    InvoiceNo,
    SUM(Quantity) AS total_units,
    COUNT(DISTINCT StockCode) AS unique_products
  FROM `mexiguma.uci_transactional_data.trans_cleaned`
  GROUP BY InvoiceNo
)

SELECT
  COUNT(*) AS total_invoices,

  COUNTIF(total_units <= 10) AS invoices_10_or_less,
  COUNTIF(total_units <= 20) AS invoices_20_or_less,
  COUNTIF(total_units <= 30) AS invoices_30_or_less,
  COUNTIF(total_units <= 50) AS invoices_50_or_less,

  ROUND(
    100 * COUNTIF(total_units <= 10) / COUNT(*), 2
  ) AS pct_10_or_less,

  ROUND(
    100 * COUNTIF(total_units <= 20) / COUNT(*), 2
  ) AS pct_20_or_less,

  ROUND(
    100 * COUNTIF(total_units <= 30) / COUNT(*), 2
  ) AS pct_30_or_less,

  ROUND(
    100 * COUNTIF(total_units <= 50) / COUNT(*), 2
  ) AS pct_50_or_less

FROM invoice_sizes;

-- Corrected segmentation: use units, not revenue; compute revenue from quantity and price. Basket size is not customer type.
SELECT
  InvoiceNo,
  MIN(InvoiceDate) AS invoice_date,
  COUNT(DISTINCT StockCode) AS unique_products,
  SUM(Quantity) AS total_units,
  ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue,
  CASE
    WHEN SUM(Quantity) <= 30 THEN 'Small Basket'
    ELSE 'Large Basket'
  END AS basket_segment
FROM `mexiguma.uci_transactional_data.trans_cleaned`
GROUP BY InvoiceNo
ORDER BY total_units DESC;

-- Added segment summary; expected 2298 small and 17475 large invoices
WITH invoice_sizes AS (
  SELECT InvoiceNo, SUM(Quantity) AS total_units
  FROM `mexiguma.uci_transactional_data.trans_cleaned`
  GROUP BY InvoiceNo
), segments AS (
  SELECT IF(total_units <= 30, 'Small Basket', 'Large Basket') AS basket_segment
  FROM invoice_sizes
)
SELECT basket_segment, COUNT(*) AS invoices,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS percentage
FROM segments GROUP BY basket_segment;
