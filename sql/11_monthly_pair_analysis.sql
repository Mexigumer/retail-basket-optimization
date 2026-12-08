-- Retail Basket Optimization | Nathan Matsuguma
-- GoogleSQL (BigQuery) | 11_monthly_pair_analysis.sql
-- Objective: Explore monthly frequencies of four selected pairs.
-- Source: original project technical documentation; changes noted inline.

-- Original selected pairs; added same-month join safeguard. Counts are not monthly lift or confidence; absent months are not explicitly zero-filled.
WITH monthly_baskets AS (
  SELECT DISTINCT
    InvoiceNo,
    FORMAT_DATE('%Y-%m', InvoiceDate) AS invoice_month,
    StockCode
  FROM `mexiguma.uci_transactional_data.trans_cleaned`
),

monthly_pairs AS (
  SELECT
    a.invoice_month,
    a.StockCode AS product_a,
    b.StockCode AS product_b,
    COUNT(*) AS pair_invoices

  FROM monthly_baskets a
  JOIN monthly_baskets b
    ON a.InvoiceNo = b.InvoiceNo
   AND a.invoice_month = b.invoice_month
   AND a.StockCode < b.StockCode

  GROUP BY
    a.invoice_month,
    product_a,
    product_b
)

SELECT
  invoice_month,
  product_a,
  product_b,
  pair_invoices

FROM monthly_pairs

WHERE
 (product_a = '22697' AND product_b = '22698')
  OR (product_a = '22698' AND product_b = '22699')
  OR (product_a = '22697' AND product_b = '22699')
  OR (product_a = '22086' AND product_b = '22910')

ORDER BY
  invoice_month,
  pair_invoices DESC;
