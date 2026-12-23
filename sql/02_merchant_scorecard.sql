SELECT
  REPLACE(merchant, 'fraud_', '') AS merchant_name,
  category,
  COUNT(*) AS txns,
  SUM(is_fraud) AS frauds,
  ROUND(100 * SUM(is_fraud) / COUNT(*), 2) AS fraud_rate_pct,
  ROUND(SUM(IF(is_fraud = 1, amt, 0)), 0) AS fraud_amount
FROM merchant_risk.txn_train
GROUP BY merchant_name, category
HAVING COUNT(*) >= 500
ORDER BY fraud_amount DESC
LIMIT 20;
