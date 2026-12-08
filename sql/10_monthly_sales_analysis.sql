-- Retail Basket Optimization | Nathan Matsuguma
-- GoogleSQL (BigQuery) | 10_monthly_sales_analysis.sql
-- Objective: Summarize monthly sales activity.
-- Source: original project technical documentation; changes noted inline.

-- December 2011 is partial; do not infer recurring seasonality from one year.
SELECT
  EXTRACT(YEAR FROM InvoiceDate) AS year,
  EXTRACT(MONTH FROM InvoiceDate) AS month,
  COUNT(DISTINCT InvoiceNo) AS total_invoices,
  COUNT(DISTINCT StockCode) AS unique_products,
  SUM(Quantity) AS total_units_sold,
  ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue

FROM `mexiguma.uci_transactional_data.trans_cleaned`

GROUP BY year, month

ORDER BY year, month;
