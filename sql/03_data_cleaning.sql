-- Retail Basket Optimization | Nathan Matsuguma
-- GoogleSQL (BigQuery) | 03_data_cleaning.sql
-- Objective: Create merchandise sales line-item table.
-- Source: original project technical documentation; changes noted inline.

-- Replaces destination table; retains repeated line items and excludes non-merchandise rows, not entire invoices.
CREATE OR REPLACE TABLE
  `mexiguma.uci_transactional_data.trans_cleaned`
AS

SELECT
  InvoiceNo,
  StockCode,
  TRIM(Description) AS Description,
  Quantity,
  InvoiceDate,
  SAFE.PARSE_TIME('%H:%M', LPAD(Time, 5, '0')) AS InvoiceTime,
  UnitPrice,
  CustomerID,
  Country,
  ROUND(Quantity * UnitPrice, 2) AS LineRevenue

FROM `mexiguma.uci_transactional_data.trans`

WHERE Quantity > 0
  AND UnitPrice > 0
  AND NOT STARTS_WITH(InvoiceNo, 'C')
  AND StockCode NOT IN (
    'POST', 'DOT', 'AMAZONFEE', 'B',
    'M', 'm', 'S', 'C2', '23444', 'BANK CHARGES'
  );
