# SQL execution guide

Source: Copy of Retail_Basket_Optimization.docx (43 pages). Dataset: https://archive.ics.uci.edu/dataset/352/online+retail.

Run numbered scripts in order using GoogleSQL in BigQuery. Import the source CSV into `mexiguma.uci_transactional_data.trans` first; split InvoiceDate into DATE and Time into STRING, and use STRING for InvoiceNo and StockCode, STRING for Description and Country, INT64 for Quantity and CustomerID, FLOAT64 for UnitPrice. Replace project/dataset identifiers with your own if needed. Scripts 03 and 05 use CREATE OR REPLACE TABLE and overwrite destination tables. Queries may incur BigQuery charges. Run individual statements to inspect each result.

## Changes and verification

- Extracted original queries, added comments and statement terminators. Validation queries and segment summary are newly written from documented checks.
- Corrected segmentation to total units and calculated revenue from Quantity * UnitPrice.
- Association filters use AND in both directions, inclusive lift >= 2, and unrounded metrics. The original document rounded before filtering and used OR. User confirmed corrected BigQuery analysis; exact full result set and rounding behavior were not independently verified.
- Replaced hard-coded denominator in exploratory top-20 metrics with a dynamic count. Added a described product frequency query and same-month join condition for monthly pairs.
- Original product performance groups by StockCode and Description; description variants can split SKU totals. Tableau aggregation may differ. Description mapping also differs between original pair-frequency and lift queries (latest-date versus alphabetical).
- Expected documented counts: raw 541909, cleaned 527713, basket and described 517244, cleaned invoices 19773, products 3912. Leading pair 825, leading lift 96.67, small baskets 2298, large baskets 17475.
- No live BigQuery execution performed. Dashboard screenshot supports headline values but not all filters or rows.
- Monthly pair counts are exploratory and do not establish monthly association strength.

## Upload

Extract the ZIP and upload the sql folder and this guide to the repository root. No raw data or credentials included.
