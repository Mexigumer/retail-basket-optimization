-- Retail Basket Optimization | Nathan Matsuguma
-- GoogleSQL (BigQuery) | 02_cleaning_investigation.sql
-- Objective: Investigate exclusions before cleaning.
-- Source: original project technical documentation; changes noted inline.

-- Classify cancellation and negative quantity records
SELECT
  CASE
    WHEN STARTS_WITH(InvoiceNo, 'C')
         AND Quantity < 0
      THEN 'Cancellation with negative quantity'

    WHEN STARTS_WITH(InvoiceNo, 'C')
         AND Quantity >= 0
      THEN 'Cancellation with nonnegative quantity'

    WHEN NOT STARTS_WITH(InvoiceNo, 'C')
         AND Quantity < 0
      THEN 'Negative quantity without cancellation'

    ELSE 'Other records'
  END AS transaction_type,

  COUNT(*) AS total_rows,
  COUNT(DISTINCT InvoiceNo) AS unique_invoices

FROM `mexiguma.uci_transactional_data.trans`

GROUP BY transaction_type
ORDER BY total_rows DESC;

-- Inspect negative quantities outside cancellations
SELECT
  InvoiceNo,
  StockCode,
  Description,
  Quantity,
  UnitPrice,
  InvoiceDate
FROM `mexiguma.uci_transactional_data.trans`
WHERE Quantity < 0
  AND NOT STARTS_WITH(InvoiceNo, 'C')
ORDER BY Quantity ASC
LIMIT 30;

-- Classify prices
SELECT
  CASE
    WHEN UnitPrice < 0 THEN 'Negative price'
    WHEN UnitPrice = 0 THEN 'Zero price'
    ELSE 'Positive price'
  END AS price_category,

  COUNT(*) AS total_rows,
  COUNT(DISTINCT InvoiceNo) AS unique_invoices
FROM `mexiguma.uci_transactional_data.trans`

WHERE Quantity > 0
  AND NOT STARTS_WITH(InvoiceNo, 'C') --- Filter out C and negative quantity.

GROUP BY price_category
ORDER BY total_rows DESC;

-- Inspect nonpositive prices
SELECT
  InvoiceNo,
  StockCode,
  Description,
  Quantity,
  UnitPrice,
  InvoiceDate

FROM `mexiguma.uci_transactional_data.trans`

WHERE Quantity > 0
  AND NOT STARTS_WITH(InvoiceNo, 'C')
  AND UnitPrice <= 0

ORDER BY Quantity DESC
LIMIT 30;

-- Inspect negative prices
SELECT
  InvoiceNo,
  StockCode,
  Description,
  Quantity,
  UnitPrice,
  InvoiceDate
FROM `mexiguma.uci_transactional_data.trans`
WHERE Quantity > 0
  AND NOT STARTS_WITH(InvoiceNo, 'C')
  AND UnitPrice < 0;

-- Check candidate descriptions
SELECT
  COUNT(*) AS total_candidate_rows,
  COUNTIF(
    Description IS NULL
    OR TRIM(Description) = ''
  ) AS missing_descriptions
FROM `mexiguma.uci_transactional_data.trans`
WHERE Quantity > 0
  AND UnitPrice > 0
  AND NOT STARTS_WITH(InvoiceNo, 'C');

-- Assess repeated rows including Time; do not automatically delete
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
    Time,
    UnitPrice,
    CustomerID,
    Country,
    COUNT(*) AS row_count
  FROM
    `mexiguma.uci_transactional_data.trans`
  WHERE Quantity > 0
    AND UnitPrice > 0
    AND NOT STARTS_WITH(InvoiceNo, 'C')
  GROUP BY
    InvoiceNo,
    StockCode,
    Description,
    Quantity,
    InvoiceDate,
    Time,
    UnitPrice,
    CustomerID,
    Country
  HAVING COUNT(*) > 1
);

-- Inspect alphabetic stock codes
SELECT
  StockCode,
  Description,
  COUNT(*) AS total_rows,
  COUNT(DISTINCT InvoiceNo) AS unique_invoices,
  SUM(Quantity * UnitPrice) AS total_revenue
FROM `mexiguma.uci_transactional_data.trans`
WHERE Quantity > 0
  AND UnitPrice > 0
  AND NOT STARTS_WITH(InvoiceNo, 'C')
  AND REGEXP_CONTAINS(StockCode, r'^[A-Za-z]+$')
GROUP BY
  StockCode,
  Description
ORDER BY total_rows DESC;

-- Inspect manual and sample codes
SELECT
  *
FROM `mexiguma.uci_transactional_data.trans`
WHERE Quantity > 0
  AND UnitPrice > 0
  AND NOT STARTS_WITH(InvoiceNo, 'C')
  AND StockCode IN ('M', 'm', 'S')
ORDER BY StockCode, UnitPrice DESC;

-- Search other possible non-merchandise descriptions
SELECT
  StockCode,
  Description,
  COUNT(*) AS total_rows,
  COUNT(DISTINCT InvoiceNo) AS unique_invoices
FROM `mexiguma.uci_transactional_data.trans`
WHERE Quantity > 0
  AND UnitPrice > 0
  AND NOT STARTS_WITH(InvoiceNo, 'C')
  AND StockCode NOT IN (
    'POST', 'DOT', 'AMAZONFEE', 'B',
    'M', 'm', 'S'
  )
  AND REGEXP_CONTAINS(
    LOWER(Description),
    r'postage|shipping|delivery|discount|fee|adjustment|carriage|bank charges'
  )
GROUP BY StockCode, Description
ORDER BY total_rows DESC;
