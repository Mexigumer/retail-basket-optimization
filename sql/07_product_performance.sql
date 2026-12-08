-- Retail Basket Optimization | Nathan Matsuguma
-- GoogleSQL (BigQuery) | 07_product_performance.sql
-- Objective: Rank merchandise by sales and invoice frequency.
-- Source: original project technical documentation; changes noted inline.

-- Units ranking; original grouping by code and description may split a SKU with multiple descriptions.
SELECT
StockCode,
Description,
ROUND(SUM(Quantity * UnitPrice), 2) as revenue,
SUM(Quantity) as total_unit_sold,
COUNT(DISTINCT InvoiceNo) as invoice_frequency

FROM `mexiguma.uci_transactional_data.trans_cleaned`

GROUP BY StockCode, Description
ORDER BY total_unit_sold DESC;

-- Revenue ranking; same original grouping
SELECT
StockCode,
Description,
ROUND(SUM(Quantity * UnitPrice), 2) as revenue,
SUM(Quantity) as total_unit_sold,
COUNT(DISTINCT InvoiceNo) as invoice_frequency

FROM `mexiguma.uci_transactional_data.trans_cleaned`

GROUP BY StockCode, Description
ORDER BY revenue DESC;

-- Invoice frequency by StockCode
SELECT
  StockCode,
  COUNT(*) AS transaction_frequency,
  ROUND(
    COUNT(*) * 100.0 /
    (SELECT COUNT(DISTINCT InvoiceNo)
     FROM `mexiguma.uci_transactional_data.trans_retail_basket`),
    2
  ) AS transaction_percentage

FROM `mexiguma.uci_transactional_data.trans_retail_basket`

GROUP BY StockCode
ORDER BY transaction_frequency DESC;

-- Added described frequency ranking using one description per SKU
SELECT
  StockCode,
  Description,
  COUNT(*) AS transaction_frequency,
  ROUND(
    COUNT(*) * 100.0 /
    (SELECT COUNT(DISTINCT InvoiceNo)
     FROM `mexiguma.uci_transactional_data.trans_retail_basket_described`),
    2
  ) AS transaction_percentage

FROM `mexiguma.uci_transactional_data.trans_retail_basket_described`

GROUP BY StockCode, Description
ORDER BY transaction_frequency DESC;
