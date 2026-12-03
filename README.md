 
# E-commerce Sales & Customer Intelligence | SQL

## Executive Dashboard

![E-commerce Analytics Dashboard](retail_dashboard.png)

## Project Overview

An end-to-end e-commerce analytics project using SQL to transform 541,909 transaction records into actionable business insights.

This independent portfolio project combines data analytics, commercial strategy and customer relationship management (CRM) to identify revenue opportunities, customer behaviour patterns and business performance drivers.

## Business Objectives

- Evaluate overall sales and financial performance.
- Identify revenue trends and seasonal demand patterns.
- Assess international market performance.
- Investigate product performance and transaction anomalies.
- Analyse repeat purchasing behaviour.
- Develop actionable customer segments using RFM analysis.
- Translate analytical findings into strategic marketing recommendations.

## Dataset

- Source: [UCI Machine Learning Repository – Online Retail](https://archive.ics.uci.edu/dataset/352/online+retail)
- Industry: E-commerce and retail
- Period: December 2010 – December 2011
- Original records: 541,909
- Variables: 8
- Currency: GBP (£)

The dataset represents transactions from a UK-based online retailer. This is an independent case study using publicly available data.

## Tools & Technical Skills

- SQL
- DuckDB
- Data cleaning and validation
- Exploratory data analysis
- Common Table Expressions (CTEs)
- Window functions
- SQL joins
- Conditional logic (CASE WHEN)
- Aggregation and calculated metrics
- Anomaly detection
- RFM customer segmentation

## 1. Data Quality & Preparation

An initial data quality audit identified:

| Data quality issue | Records |
|---|---:|
| Missing customer IDs | 135,080 |
| Missing product descriptions | 1,454 |
| Negative quantities | 10,624 |
| Zero or negative unit prices | 2,517 |

A dedicated sales view was created to isolate positive, non-cancelled transaction lines while preserving the original dataset.

- Original records: 541,909
- Filtered sales records: 530,104
- Records retained: 97.82%

Missing customer IDs were retained for overall sales analysis where appropriate but excluded from customer-level analysis.

## 2. Executive Performance Summary

| KPI | Result |
|---|---:|
| Gross sales | £10,666,684.54 |
| Estimated net sales | £9,769,872.05 |
| Returns and cancellations | £896,812.49 |
| Return and cancellation value rate | 8.41% |
| Recorded purchase orders | 19,960 |
| Identifiable purchasing customers | 4,338 |
| Gross average order value | £534.40 |
| Gross units ordered | 5,588,376 |
| Repeat purchase rate | 65.58% |

## 3. Sales Performance & Growth

Monthly sales analysis revealed significant growth between August and November 2011.

- November was the strongest month, generating £1.51 million in gross sales.
- February was the weakest complete month, generating £523,632.
- September recorded 39.45% month-over-month growth.
- November recorded 30.69% month-over-month growth.
- September to November generated approximately 34.9% of total gross sales.

### Business Recommendation

Prepare inventory, promotional campaigns and operational resources ahead of the autumn sales peak.

## 4. International Market Analysis

| Market | Gross sales | Average order value |
|---|---:|---:|
| United Kingdom | £9,025,222 | £500.87 |
| Netherlands | £285,446 | £3,036.66 |
| Ireland | £283,454 | £984.22 |
| Germany | £228,867 | £500.80 |
| France | £209,715 | £534.99 |
| Australia | £138,521 | £2,430.20 |
| Spain | £61,577 | £684.19 |

The United Kingdom accounted for 84.61% of gross sales, indicating significant geographical concentration.

The Netherlands and Australia demonstrated particularly high average order values, suggesting potential wholesale or high-value customer opportunities.

### Business Recommendation

Investigate international expansion opportunities, particularly in Germany and France, while evaluating customer concentration, logistics costs and profitability in high-value markets.

## 5. Product Performance & Anomaly Detection

Product-level analysis identified Regency Cakestand 3 Tier as a leading merchandise item, generating £174,484.74 in gross sales.

Further investigation uncovered an unusual transaction involving 80,995 units of Paper Craft, Little Birdie, valued at £168,469.60.

The original transaction was fully reversed 12 minutes later.

| Transaction | Value |
|---|---:|
| Original purchase | £168,469.60 |
| Cancellation | -£168,469.60 |
| Net transaction value | £0.00 |

This single cancellation represented approximately 18.8% of total reversed transaction value.

The analysis also identified £362,460.92 in gross transaction value associated with postage and manual transaction codes among the top-ranked stock codes.

### Business Recommendation

Separate merchandise performance from administrative and delivery charges, monitor unusually large transactions and distinguish gross sales from net sales when making inventory decisions.

## 6. Customer Purchase Behaviour

| Metric | Result |
|---|---:|
| Identifiable customers | 4,338 |
| One-time customers | 1,493 |
| Repeat customers | 2,845 |
| Repeat purchase rate | 65.58% |
| Average orders per customer | 4.27 |

The results indicate an established repeat customer base, alongside opportunities to convert one-time purchasers into returning customers.

## 7. RFM Customer Segmentation

Customers were classified using three behavioural dimensions:

- **Recency:** Days since the most recent recorded purchase.
- **Frequency:** Number of distinct recorded purchase orders.
- **Monetary:** Net transaction spending.

| Customer segment | Customers | Customer share | Net spending |
|---|---:|---:|---:|
| Champions | 326 | 7.51% | £4,084,785 |
| Loyal Customers | 717 | 16.53% | £1,882,820 |
| Potential Loyalists | 1,629 | 37.55% | £1,411,405 |
| Inactive Customers | 833 | 19.20% | £366,561 |
| Need Attention | 535 | 12.33% | £349,815 |
| At Risk | 71 | 1.64% | £153,404 |
| New Customers | 206 | 4.75% | £64,506 |
| Non-positive net value | 21 | 0.48% | -£2,818 |

### Key Strategic Insight

Champions and Loyal Customers represent approximately 24% of the segmented customer base but contribute approximately 72% of its net spending.

This highlights the commercial importance of customer retention, loyalty programmes and personalised CRM strategies.

## 8. Strategic Marketing Recommendations

| Customer segment | Recommended strategy |
|---|---|
| Champions | VIP programmes and exclusive access |
| Loyal Customers | Loyalty rewards and cross-selling |
| Potential Loyalists | Personalised recommendations and repeat-purchase campaigns |
| At Risk | Targeted win-back campaigns |
| Inactive Customers | Reactivation campaigns |
| New Customers | Automated welcome and second-purchase flows |
| Need Attention | Personalised engagement campaigns |
| Non-positive net value | Transaction and refund investigation |

## 9. Proposed Business Targets

- Reduce the return and cancellation value rate from 8.41% to 6%.
- Increase the conversion of one-time customers into repeat purchasers.
- Protect high-value customer relationships through targeted retention strategies.
- Reduce geographical dependency through validated international opportunities.
- Improve inventory planning ahead of peak sales periods.

These are proposed objectives, not achieved business results.

## 10. Methodology & Limitations

- Gross sales exclude negative quantities and cancellation invoices but include positive orders subsequently cancelled.
- Estimated net sales incorporate signed transaction values with positive unit prices.
- Negative quantities may include adjustments as well as returns and cancellations.
- Customer analysis excludes transactions without customer IDs.
- Repeat purchase rate measures observed purchasing behaviour, not annual retention.
- Recency and frequency may include subsequently cancelled purchases.
- December 2011 is an incomplete month.
- RFM thresholds are custom analytical rules and require business validation.
- Profitability, marketing costs and customer acquisition costs were unavailable.
- All recommendations are analytical proposals rather than implemented business initiatives.

## Conclusion

This project demonstrates the application of SQL to large-scale commercial data, combining technical analysis with customer intelligence and strategic marketing.

The analysis highlights opportunities in customer retention, international market development, revenue protection and personalised CRM strategies.

## Author

**Hanae Boussouf**

Digital Marketing | Business Analytics | Customer Intelligence | E-commerce Strategy

