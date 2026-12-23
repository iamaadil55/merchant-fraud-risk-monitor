WITH flagged AS (
  SELECT
    limit_amt,
    is_fraud,
    IF(category IN ('shopping_net', 'grocery_pos', 'misc_net')
       AND amt > limit_amt, 1, 0) AS flag
  FROM merchant_risk.txn_train,
       UNNEST([200, 500, 800]) AS limit_amt
)
SELECT
  limit_amt,
  SUM(flag) AS alerts,
  SUM(flag * is_fraud) AS frauds_caught,
  ROUND(100 * SUM(flag * is_fraud) / SUM(is_fraud), 2) AS recall_pct,
  ROUND(100 * SAFE_DIVIDE(SUM(flag * is_fraud), SUM(flag)), 2) AS precision_pct
FROM flagged
GROUP BY limit_amt
ORDER BY limit_amt;
