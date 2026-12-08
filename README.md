# Retail Basket Optimization
### A Transaction-Level Analysis of Product Performance, Purchasing Patterns, and Product Associations

[![Tableau Public](https://img.shields.io/badge/Tableau-Interactive_Dashboard-4E79A7?logo=tableau&logoColor=white)](https://public.tableau.com/views/MarketBasketAnalysis_17948851919500/Dashboard2)
[![SQL](https://img.shields.io/badge/SQL-Google_BigQuery-4285F4?logo=googlebigquery&logoColor=white)](sql/)

## Project Overview

This project explores historical retail transaction data to identify purchasing patterns, evaluate product performance, and quantify statistical associations between frequently co-purchased products.

Using SQL, Google BigQuery, and Tableau, raw transactional data was transformed into actionable business insights through a structured analytical workflow.

This project was completed as part of the Google Data Analytics Professional Certificate capstone.

## Business Problem

Retail businesses generate substantial volumes of transactional data. However, individual product sales metrics alone provide limited insight into how products are purchased together and how purchasing behavior changes over time.

Understanding these relationships can support more informed decisions regarding product assortment, merchandising, performance monitoring, and inventory planning.

**Business Question**

What are the most frequently purchased product combinations, how strong are their statistical associations, and what broader purchasing patterns can be identified from historical retail transactions?

## Analytical Objectives

1. Identify the highest-performing products by revenue and units sold.
2. Examine basket size, composition, and purchasing characteristics.
3. Identify the most frequently co-purchased product combinations.
4. Quantify product associations using support, confidence, and lift.
5. Examine monthly purchasing patterns and potential seasonal trends.

## Dataset

**Source:** UCI Machine Learning Repository — Online Retail Dataset

**Observation Period:** December 2010 – December 2011

The dataset contains historical transactions from a UK-based online retailer, including substantial wholesale-oriented purchasing activity.

[Original Dataset](https://archive.ics.uci.edu/dataset/352/online+retail)

### Cleaned Dataset

| Metric | Value |
|---|---:|
| Unique invoices | 19,773 |
| Unique invoice-product combinations | 517,244 |
| Duplicate invoice-product combinations | 0 |
| Average units per invoice | 282.05 |
| Average distinct products per invoice | 26.16 |

## Tools & Technologies

| Tool | Application |
|---|---|
| Microsoft Excel / Google Sheets | Initial data inspection and preparation |
| SQL | Data cleaning, transformation, aggregation, and analysis |
| Google BigQuery | Data storage, processing, and query execution |
| Tableau Public | Data visualization and dashboard development |
| Microsoft PowerPoint | Business presentation and communication |
| Google Docs | Technical documentation |

## Analytical Process

The project followed the six-phase Google Data Analytics framework.

### 1. Ask

Defined the business problem, stakeholders, analytical objectives, and supporting research questions.

### 2. Prepare

Examined the dataset structure, source reliability, data types, and potential limitations.

### 3. Process

- Excluded transactions with non-positive quantities or unit prices.
- Excluded credit-note invoices.
- Standardized relevant data types.
- Constructed a deduplicated invoice-product basket table.
- Validated the resulting dataset for duplicate invoice-product combinations.

### 4. Analyze

Conducted five complementary analyses:

- Product performance analysis
- Basket size and composition analysis
- Product-pair frequency analysis
- Product association analysis
- Monthly purchasing pattern analysis

### Association Analysis Methodology

Product associations were evaluated using three descriptive measures:

| Metric | Definition |
|---|---|
| Support | Proportion of invoices containing both products |
| Confidence | Conditional probability of purchasing one product given the purchase of another |
| Lift | Observed co-purchase frequency relative to the expectation under independence |

The product-pair frequency analysis was conducted without basket-size or association-strength restrictions.

For the association-strength analysis, the following screening criteria were applied:

| Criterion | Threshold |
|---|---:|
| Minimum co-purchase invoices | 50 |
| Minimum support | 0.005 |
| Minimum confidence A → B | 0.20 |
| Minimum confidence B → A | 0.20 |
| Minimum lift | 2.0 |

These researcher-defined thresholds focus the analysis on recurring, bidirectional positive associations while reducing the influence of rare co-purchases.

They are descriptive screening criteria, not formal statistical significance tests. No upper basket-size restriction was imposed.

### 5. Share

Developed Tableau visualizations and a 14-slide business analytics presentation to communicate the results.

### 6. Act

Translated analytical findings into potential business recommendations and identified opportunities for further investigation.

## Key Findings

### Product Performance

- Regency Cakestand 3 Tier generated the highest revenue at £174,484.74.
- Paper Craft, Little Birdie recorded the highest unit sales at 80,995 units.
- Exceptional individual transactions can substantially influence product performance rankings.

### Basket Characteristics

- The average invoice contained 282.05 units.
- The median invoice contained 153 units.
- 88.38% of invoices contained more than 30 units.
- Large baskets are an important characteristic of the dataset.

### Co-purchase Frequency

The most frequently purchased product combination was Jumbo Bag Pink Polkadot and Jumbo Bag Red Retrospot, appearing together in 825 invoices.

Leading combinations predominantly involved related products and variations within the same product category.

### Association Strength

The strongest qualifying association was between Christmas Tree Decoration with Bell and Christmas Tree Heart Decoration.

| Metric | Result |
|---|---:|
| Co-purchase invoices | 110 |
| Support | 0.56% |
| Confidence A → B | 88.00% |
| Confidence B → A | 61.11% |
| Lift | 96.67 |

Among qualifying product pairs, higher co-purchase frequency did not necessarily correspond to higher lift.

### Monthly Purchasing Patterns

November 2011 recorded the highest monthly purchasing activity across all three measures.

| Metric | November 2011 |
|---|---:|
| Revenue | Approximately £1.46 million |
| Units sold | 750,057 |
| Invoice count | 2,751 |

The limited observation period prevents definitive conclusions about recurring annual seasonality.


## Tableau Visualizations

Explore the interactive Tableau workbook to examine product performance, purchasing patterns, and statistical associations.

**[View Interactive Tableau Dashboard](https://public.tableau.com/views/MarketBasketAnalysis_17948851919500/Dashboard2)**

The following Tableau dashboards communicate the key analytical findings across product performance, basket characteristics, statistical associations, and monthly purchasing patterns.

### 1. Product Performance

![Product Performance Dashboard](visualizations/product_performance.png)

**Key Insights:**

- Regency Cakestand 3 Tier generated the highest revenue at £174,484.74.
- Paper Craft, Little Birdie recorded the highest unit sales at 80,995 units.
- Product rankings differ depending on whether performance is measured by revenue or quantity sold.
- Exceptional bulk purchases can substantially influence individual product rankings.

---

### 2. Basket Characteristics and Statistical Associations

![Basket Characteristics and Statistical Associations](visualizations/basket_associations.png)

**Key Insights:**

- 88.38% of invoices contained more than 30 units.
- Basket size distribution exhibits a right-skewed pattern.
- The most frequently co-purchased product pair appeared in 825 invoices.
- The strongest qualifying product association achieved a lift of 96.67.
- High co-purchase frequency does not necessarily correspond to high association strength.

**Analytical Methodology:**

Association-strength analysis applied minimum thresholds of 50 co-purchase invoices, 0.5% support, 20% confidence in both directions, and a lift of 2.0.

No upper basket-size restriction was imposed.

---

### 3. Monthly Purchasing Patterns

![Monthly Purchasing Patterns](visualizations/monthly_purchasing_patterns.png)

**Key Insights:**

- Purchasing activity increased substantially between August and November 2011.
- November 2011 recorded the highest monthly revenue, units sold, and invoice frequency.
- Peak monthly revenue reached approximately £1.46 million.
- Peak monthly unit sales reached 750,057 units across 2,751 invoices.

**Note:** December 2011 contains only nine days of transaction data. The limited observation period also prevents definitive conclusions about recurring annual seasonality.

---


## Business Recommendations

**Merchandising and Product Assortment**

Investigate coordinated product recommendations and merchandising strategies involving frequently co-purchased or strongly associated product families.

**Product Performance Monitoring**

Evaluate revenue, unit sales, and invoice frequency together to distinguish recurring purchasing activity from exceptional transactions.

**Inventory and Demand Planning**

Investigate periods of elevated purchasing activity and validate historical patterns using additional years of transaction data.

These recommendations represent opportunities for further investigation rather than proven improvements in business performance.

## Limitations

- Historical data may not reflect contemporary purchasing behavior.
- Large wholesale-oriented transactions may influence product-pair frequencies.
- Basket size alone cannot definitively distinguish wholesale and retail customers.
- Association screening criteria exclude less prevalent, weaker, or asymmetric relationships.
- Observational associations do not establish causation.
- Limited time coverage prevents reliable conclusions about recurring annual seasonality.
- December 2011 represents a partial observation month.

## Conclusion

This project demonstrates how SQL-based transactional analysis and data visualization can provide a multidimensional understanding of retail purchasing behavior.

The findings highlight the importance of evaluating product performance, co-purchase frequency, association strength, basket characteristics, and purchasing trends collectively rather than relying on a single analytical measure.

## Future Research

- Compare purchasing behavior across basket-size segments.
- Conduct customer-level purchasing analysis.
- Validate monthly patterns using additional years of data.
- Incorporate product margins and profitability.
- Evaluate merchandising recommendations through controlled experiments.
