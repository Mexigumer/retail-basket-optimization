-- Retail Basket Optimization | Nathan Matsuguma
-- GoogleSQL (BigQuery) | 05_basket_construction.sql
-- Objective: Create unique invoice-product baskets and attach descriptions.
-- Source: original project technical documentation; changes noted inline.

-- Replaces basket table; presence rather than quantity
CREATE OR REPLACE TABLE
  `mexiguma.uci_transactional_data.trans_retail_basket`

AS

SELECT DISTINCT
  InvoiceNo,
  StockCode

FROM `mexiguma.uci_transactional_data.trans_cleaned`;

-- Replaces described table; one latest-date description per StockCode
CREATE OR REPLACE TABLE
  `mexiguma.uci_transactional_data.trans_retail_basket_described`
AS

WITH product_descriptions AS (
  SELECT
    StockCode,
    ARRAY_AGG(
      TRIM(Description)
      ORDER BY InvoiceDate DESC, Description
      LIMIT 1
    )[OFFSET(0)] AS Description

  FROM `mexiguma.uci_transactional_data.trans_cleaned`

  GROUP BY StockCode
)

SELECT
  b.InvoiceNo,
  b.StockCode,
  p.Description

FROM `mexiguma.uci_transactional_data.trans_retail_basket` AS b

LEFT JOIN product_descriptions AS p
  ON b.StockCode = p.StockCode;

-- Added validation: expected 517244 rows, 19773 invoices, 3912 products in each table; zero missing descriptions
SELECT 'basket' AS table_name, COUNT(*) AS total_rows, COUNT(DISTINCT InvoiceNo) AS invoices, COUNT(DISTINCT StockCode) AS products, CAST(NULL AS INT64) AS missing_descriptions FROM `mexiguma.uci_transactional_data.trans_retail_basket`
UNION ALL
SELECT 'described', COUNT(*), COUNT(DISTINCT InvoiceNo), COUNT(DISTINCT StockCode), COUNTIF(Description IS NULL OR TRIM(Description) = '') FROM `mexiguma.uci_transactional_data.trans_retail_basket_described`;

-- Added duplicate check: expected zero rows in each result
SELECT InvoiceNo, StockCode, COUNT(*) AS row_count
FROM `mexiguma.uci_transactional_data.trans_retail_basket`
GROUP BY InvoiceNo, StockCode HAVING COUNT(*) > 1;

SELECT InvoiceNo, StockCode, COUNT(*) AS row_count
FROM `mexiguma.uci_transactional_data.trans_retail_basket_described`
GROUP BY InvoiceNo, StockCode HAVING COUNT(*) > 1;
