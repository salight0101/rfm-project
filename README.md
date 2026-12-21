# RFM Customer Segmentation with Customer 360

This project segments customers by their purchase behavior using RFM analysis (Recency, Frequency, Monetary) in MySQL. The segments are mapped to a BCG-style matrix and visualized in Power BI to show which groups the business should retain, win back, or grow.

## Dataset

Two tables, stored as CSV in `00.Raw_data/`:

| Table | Columns |
|---|---|
| `customer_registered` | ID, Contract, LocationID, BranchCode, Status, created_date, stopdate |
| `customer_transaction` | Transaction_ID, CustomerID, Purchase_Date, GMV |

Transactions cover June to August 2022. The reporting date is 2022-09-01.

## Method

**1. Calculate R, F and M for each customer**

- **Recency**: days between the last purchase and 2022-09-01.
- **Frequency**: number of distinct purchase days, divided by contract age in years.
- **Monetary**: total GMV, divided by contract age in years.

Contract age is the time from `created_date` to 2022-09-01. Dividing by it puts long-time and new customers on the same scale.

**2. Score each metric from 1 to 4**

Each metric is ranked with `row_number()` and split at the 25th, 50th and 75th percentiles. A score of 1 is the weakest and 4 is the strongest. For recency, fewer days means a higher score. The three scores are joined into an RFM code such as `344` or `214`.

**3. Group customers into segments**

| Segment | Rule | RFM codes |
|---|---|---|
| Champion | R, F and M all 3 or 4 | 444, 443, 434, 433, 344, 343, 334, 333 |
| Loyal | R or F is 1–2, M is 3–4 | 424, 423, 414, 413, 324, 323, 314, 313, 244, 243, 234, 233, 224, 223, 214, 213 |
| Potential | R and F are 3–4, M is 1–2 | 441, 431, 341, 331 |
| At risk | Low scores, M is 1–2 | 421, 411, 321, 311, 241, 231, 221, 211 |

## Results

About 60K customers were scored.

| Segment | Share |
|---|---|
| Champion | 39% |
| Loyal | 36% |
| At risk | 24% |
| Potential | 1% |

- Champions and Loyal customers make up 75% of the base. The largest single code is `344`, with about 8K customers.
- 24% of customers are at risk of churning, and some of them used to spend a lot.
- Only 1% fall into Potential, so there are few new customers coming up to replace today's core.
- Around 4.1K customers buy rarely but spend heavily when they do.

## Recommendations

1. **Retain VIPs**: loyalty points and exclusive perks for customers with high M and F scores.
2. **Win back the At-risk group**: automated emails, push notifications and vouchers, starting with former high spenders.
3. **Grow the new-customer funnel**: improve acquisition and onboarding to lift the Potential segment to 10–15%.
4. **Cross-sell to big spenders who buy rarely**, so they purchase more often.

## Repository structure

```
├── 00.Raw_data/
│   ├── Customer_Registered.csv
│   └── Customer_Transaction.csv
├── RFM.sql        # ad-hoc queries: quartile table, RFM scores, RFM index counts
├── View.sql       # views: q_table, cus_rfm, rfm_index, count_rfm_index
└── Final RFM Project 360 Insights Framework.pdf   # slide deck with charts and insights
```

## How to run

1. Import both CSV files into MySQL as `customer_registered` and `customer_transaction`.
2. Run `View.sql` to create the views.
3. Query the views, for example `SELECT * FROM count_rfm_index;`, or connect Power BI to them.

## Tools

MySQL (CTEs, window functions, views), Power BI and Canva.

## Next steps

- Replace the manual percentile cutoffs with `NTILE(4)` so tied values don't leave a score level empty.
- Add demographic and interaction data to build a fuller Customer 360 profile.
- Automate the scoring and send the segments to a CRM.
