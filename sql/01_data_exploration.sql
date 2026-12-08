-- Retail Basket Optimization | Nathan Matsuguma
-- GoogleSQL (BigQuery) | 01_data_exploration.sql
-- Objective: Profile raw transactions.
-- Source: original project technical documentation; changes noted inline.

-- Raw counts and date range
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT InvoiceNo) AS unique_transactions,
  COUNT(DISTINCT StockCode) AS unique_products,
  COUNT(DISTINCT CustomerID) AS unique_customers,
  MIN(InvoiceDate) AS earliest_transaction,
  MAX(InvoiceDate) AS latest_transaction
FROM `mexiguma.uci_transactional_data.trans`;

-- Missing values and nonpositive values
SELECT
  COUNTIF(InvoiceNo IS NULL) AS missing_invoice_no,
  COUNTIF(StockCode IS NULL) AS missing_stock_code,
  COUNTIF(Description IS NULL) AS missing_description,
  COUNTIF(Quantity IS NULL) AS missing_quantity,
  COUNTIF(InvoiceDate IS NULL) AS missing_invoice_date,
  COUNTIF(UnitPrice IS NULL) AS missing_unit_price,
  COUNTIF(CustomerID IS NULL) AS missing_customer_id,
  COUNTIF(Quantity <= 0) AS nonpositive_quantity,
  COUNTIF(UnitPrice <= 0) AS nonpositive_price
FROM
  `mexiguma.uci_transactional_data.trans`;

-- Cancellation invoices
SELECT COUNT(DISTINCT InvoiceNo)
FROM `mexiguma.uci_transactional_data.trans`
WHERE InvoiceNo LIKE 'C%';

-- Initial repeated-row assessment (excludes Time)
SELECT
  COUNT(*) AS duplicate_groups,
  SUM(row_count - 1) AS duplicate_rows
FROM (
  SELECT
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country,
    COUNT(*) AS row_count
  FROM
    `mexiguma.uci_transactional_data.trans`
  GROUP BY
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    UnitPrice,
    CustomerID,
    Country
  HAVING COUNT(*) > 1
);

-- Preview time conversion
SELECT
  Time AS original_time,
  SAFE.PARSE_TIME('%H:%M', LPAD(Time, 5, '0')) AS converted_time
FROM `mexiguma.uci_transactional_data.trans`
LIMIT 10;

-- Validate time conversion
SELECT
  COUNT(*) AS total_rows,
  COUNTIF(
    SAFE.PARSE_TIME('%H:%M', LPAD(Time, 5, '0')) IS NULL
  ) AS invalid_time
FROM `mexiguma.uci_transactional_data.trans`;
