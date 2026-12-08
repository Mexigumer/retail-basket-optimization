-- Retail Basket Optimization | Nathan Matsuguma
-- GoogleSQL (BigQuery) | 04_data_validation.sql
-- Objective: Check cleaned table integrity.
-- Source: original project technical documentation; changes noted inline.

-- Added validation query reconstructed from documented checks; expected 527713 rows, 19773 invoices, 3912 products; invalid counts zero.
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT InvoiceNo) AS unique_invoices,
  COUNT(DISTINCT StockCode) AS unique_products,
  COUNTIF(InvoiceTime IS NULL) AS invalid_times,
  COUNTIF(Description IS NULL OR TRIM(Description) = '') AS missing_descriptions,
  COUNTIF(Quantity IS NULL OR Quantity <= 0) AS invalid_quantities,
  COUNTIF(UnitPrice IS NULL OR UnitPrice <= 0) AS invalid_prices,
  COUNTIF(InvoiceNo IS NULL OR STARTS_WITH(InvoiceNo, 'C')) AS invalid_invoices,
  COUNTIF(StockCode IS NULL OR StockCode IN ('POST','DOT','AMAZONFEE','B','M','m','S','C2','23444','BANK CHARGES')) AS invalid_stock_codes
FROM `mexiguma.uci_transactional_data.trans_cleaned`;
