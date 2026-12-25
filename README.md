# Merchant Fraud Risk Monitor

Finding where card fraud concentrates, and testing simple rules that a risk team could use to prioritise reviews.

**Tools:** BigQuery (SQL), Python (Colab, data loading), generative AI (Google Colab AI), Power BI

## Data

[Credit Card Transactions Fraud Detection Dataset](https://www.kaggle.com/datasets/kartik2112/fraud-detection) (Kaggle). The data is **simulated**.

| Set | Transactions | Fraud rate |
|---|---|---|
| Train | 1,296,675 | 0.58% |
| Test | 555,719 | about 0.39% |

Names, addresses and birth dates were dropped before loading, as the analysis does not need them.

## Key findings (training data)

- `shopping_net` has the highest fraud rate (1.76%) and the largest fraud loss (about $1.7M).
- The top 20 merchants by fraud loss are all in `shopping_net` (merchants with at least 500 transactions). They account for about 46% of that category's loss.
- The fraud rate peaked in February 2019 (1.04%). December 2019 had the most transactions but a low rate (0.42%).

## Rules tested

| Rule | Logic |
|---|---|
| 1. Amount spike | Amount above 5x the card's earlier average |
| 2. Velocity | 3 or more transactions on one card within an hour |
| 3. Risky category | Over $500 in `shopping_net`, `grocery_pos` or `misc_net` |

| Rule | Data | Alerts | Recall | Precision |
|---|---|---|---|---|
| 1 | Train | 24,557 | 51.4% | 15.7% |
| 1 | Test | 9,605 | 54.2% | 12.1% |
| 2 | Train | 28,631 | 16.6% | 4.3% |
| 3 | Train | 6,752 | 35.0% | 38.9% |
| 3 | Test | 2,594 | 36.0% | 29.8% |

Rule 2 was rejected: more alerts than Rule 1, with far lower recall and precision.

## Recommendation

1. Use **Rule 3 as the priority review queue**. On test data it caught 36% of fraud, and 30% of its alerts were real.
2. Use it for **review, not automatic blocking**, because about 7 in 10 alerts are false.
3. **Review the `shopping_net` category** as a whole, not only single merchants.

## GenAI review notes

A Colab notebook drafts a two-sentence review note for each of the top 5 merchants by fraud loss. The model is given only figures queried from BigQuery and told to calculate nothing.

An automated check flags any number in a note that was not in those figures. All 5 notes passed, and their figures matched the dashboard.

The check cannot tell whether a number is used wrongly or a claim is overstated, so an analyst should still read each note.

## Limitations

- Results come from simulated data and may not carry over to real transactions.
- The rule categories and thresholds were chosen using the training data.
- Rule 3 still misses about two thirds of fraud.

## Dashboard

![Overview](Overview.png)
![Merchants](Merchant.png)
![Rules](Rules.png)

## Files

- `sql/01` to `sql/03`: category, merchant and monthly analysis
- `sql/04` to `sql/07`: rule testing
- `Merchant_Fraud_Dashboard.pbix`: Power BI dashboard
- `genai_merchant_summaries.ipynb`: generates and checks the review notes
- `merchant_summaries.csv`: the generated notes
