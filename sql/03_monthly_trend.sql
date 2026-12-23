SELECT
  FORMAT_TIMESTAMP('%Y-%m', txn_time) AS month,
  COUNT(*) AS total_transactions,
  COUNTIF(is_fraud = 1) AS fraud_count,
  ROUND(100 * SAFE_DIVIDE(COUNTIF(is_fraud = 1), COUNT(*)), 2) AS fraud_rate_pct,
  ROUND(SUM(IF(is_fraud = 1, amt, 0)), 0) AS total_fraud_amount
FROM `merchant-fraud.merchant_risk.txn_train`
GROUP BY month
ORDER BY month ASC;
