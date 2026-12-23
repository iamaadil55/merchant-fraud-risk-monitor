WITH history AS (
  SELECT
    is_fraud,
    COUNT(*) OVER (
      PARTITION BY cc_num
      ORDER BY UNIX_SECONDS(txn_time)
      RANGE BETWEEN 3600 PRECEDING AND CURRENT ROW
    ) AS txns_1h
  FROM merchant_risk.txn_train
),
flagged AS (
  SELECT
    min_txns,
    is_fraud,
    IF(txns_1h >= min_txns, 1, 0) AS flag
  FROM history
  CROSS JOIN UNNEST([3, 4, 5]) AS min_txns
)
SELECT
  min_txns,
  SUM(flag) AS alerts,
  SUM(flag * is_fraud) AS frauds_caught,
  ROUND(100 * SUM(flag * is_fraud) / SUM(is_fraud), 2) AS recall_pct,
  ROUND(100 * SAFE_DIVIDE(SUM(flag * is_fraud), SUM(flag)), 2) AS precision_pct
FROM flagged
GROUP BY min_txns
ORDER BY min_txns;
