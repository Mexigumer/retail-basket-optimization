-- Retail Basket Optimization | Nathan Matsuguma
-- GoogleSQL (BigQuery) | 09_association_analysis.sql
-- Objective: Screen recurring positive bidirectional associations.
-- Source: original project technical documentation; changes noted inline.

-- Confirmed AND confidence and inclusive lift; filter unrounded metrics. All invoices eligible. At N=19773, support requires 99 invoices, so 50 is redundant. Thresholds are descriptive, not significance tests. Original alphabetical description mapping retained.
WITH eligible_invoices AS (
  SELECT
    InvoiceNo
  FROM `mexiguma.uci_transactional_data.trans_retail_basket`
  GROUP BY InvoiceNo
),

basket AS (
  SELECT DISTINCT
    r.InvoiceNo,
    r.StockCode
  FROM `mexiguma.uci_transactional_data.trans_retail_basket` r
  JOIN eligible_invoices e
    ON r.InvoiceNo = e.InvoiceNo
),

total_baskets AS (
  SELECT
    COUNT(DISTINCT InvoiceNo) AS total_invoices
  FROM basket
),

product_frequency AS (
  SELECT
    StockCode,
    COUNT(*) AS product_invoices
  FROM basket
  GROUP BY StockCode
),

pair_frequency AS (
  SELECT
    a.StockCode AS product_a,
    b.StockCode AS product_b,
    COUNT(*) AS pair_invoices
  FROM basket a
  JOIN basket b
    ON a.InvoiceNo = b.InvoiceNo
   AND a.StockCode < b.StockCode
  GROUP BY 1, 2
),

product_descriptions AS (
  SELECT
    StockCode,
    ARRAY_AGG(
      Description IGNORE NULLS
      ORDER BY Description
      LIMIT 1
    )[SAFE_OFFSET(0)] AS Description
  FROM `mexiguma.uci_transactional_data.trans_cleaned`
  GROUP BY StockCode
),

association_metrics AS (
  SELECT
    p.product_a,
    da.Description AS description_a,
    p.product_b,
    db.Description AS description_b,
    p.pair_invoices,

    SAFE_DIVIDE(p.pair_invoices, t.total_invoices) AS support,

    SAFE_DIVIDE(p.pair_invoices, a.product_invoices) AS confidence_a_to_b,

    SAFE_DIVIDE(p.pair_invoices, b.product_invoices) AS confidence_b_to_a,

    SAFE_DIVIDE(
        p.pair_invoices * t.total_invoices,
        a.product_invoices * b.product_invoices
      ) AS lift

  FROM pair_frequency p

  CROSS JOIN total_baskets t

  JOIN product_frequency a
    ON p.product_a = a.StockCode

  JOIN product_frequency b
    ON p.product_b = b.StockCode

  LEFT JOIN product_descriptions da
    ON p.product_a = da.StockCode

  LEFT JOIN product_descriptions db
    ON p.product_b = db.StockCode
)

SELECT product_a, description_a, product_b, description_b, pair_invoices,
  ROUND(support, 4) AS support,
  ROUND(confidence_a_to_b, 4) AS confidence_a_to_b,
  ROUND(confidence_b_to_a, 4) AS confidence_b_to_a,
  ROUND(lift, 2) AS lift
FROM association_metrics
WHERE pair_invoices >= 50
  AND support >= 0.005
  AND confidence_a_to_b >= 0.20
  AND confidence_b_to_a >= 0.20
  AND lift >= 2.0
ORDER BY association_metrics.lift DESC, pair_invoices DESC;
