-- Retail Basket Optimization | Nathan Matsuguma
-- GoogleSQL (BigQuery) | 08_pair_frequency.sql
-- Objective: Rank all unordered co-purchased pairs.
-- Source: original project technical documentation; changes noted inline.

-- No association or basket-size filters; inequality prevents reversed and self pairs. Expected leading count: 825.
SELECT
  a.StockCode AS product_a,
  a.Description AS description_a,
  b.StockCode AS product_b,
  b.Description AS description_b,
  COUNT(*) AS times_bought_together

FROM `mexiguma.uci_transactional_data.trans_retail_basket_described` AS a

JOIN `mexiguma.uci_transactional_data.trans_retail_basket_described` AS b
  ON a.InvoiceNo = b.InvoiceNo
  AND a.StockCode < b.StockCode

GROUP BY
  product_a,
  description_a,
  product_b,
  description_b

ORDER BY times_bought_together DESC;

-- Original exploratory top-20 pair metrics; denominator is dynamically calculated instead of hard-coded.
WITH product_frequency AS (
  SELECT
    StockCode,
    COUNT(*) AS product_invoices
  FROM `mexiguma.uci_transactional_data.trans_retail_basket_described`
  GROUP BY StockCode
),

product_pairs AS (
  SELECT
    a.StockCode AS product_a,
    a.Description AS description_a,
    b.StockCode AS product_b,
    b.Description AS description_b,
    COUNT(*) AS pair_invoices

  FROM `mexiguma.uci_transactional_data.trans_retail_basket_described` AS a

  JOIN `mexiguma.uci_transactional_data.trans_retail_basket_described` AS b
    ON a.InvoiceNo = b.InvoiceNo
    AND a.StockCode < b.StockCode

  GROUP BY 1, 2, 3, 4
)

SELECT
  p.product_a,
  p.description_a,
  p.product_b,
  p.description_b,
  p.pair_invoices,

  ROUND(p.pair_invoices / (SELECT COUNT(DISTINCT InvoiceNo) FROM `mexiguma.uci_transactional_data.trans_retail_basket`), 4) AS support,

  ROUND(
    SAFE_DIVIDE(p.pair_invoices, fa.product_invoices),
    4
  ) AS confidence_a_to_b,

  ROUND(
    SAFE_DIVIDE(p.pair_invoices, fb.product_invoices),
    4
  ) AS confidence_b_to_a,

  ROUND(
    SAFE_DIVIDE(
      p.pair_invoices * (SELECT COUNT(DISTINCT InvoiceNo) FROM `mexiguma.uci_transactional_data.trans_retail_basket`),
      fa.product_invoices * fb.product_invoices
    ),
    2
  ) AS lift

FROM product_pairs AS p

JOIN product_frequency AS fa
  ON p.product_a = fa.StockCode

JOIN product_frequency AS fb
  ON p.product_b = fb.StockCode

ORDER BY p.pair_invoices DESC
LIMIT 20;
