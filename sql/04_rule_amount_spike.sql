WITH history AS (
  SELECT
    is_fraud,
    amt,
    AVG(amt) OVER (
      PARTITION BY cc_num
      ORDER BY txn_time
      ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
    ) AS avg_before
  FROM merchant_risk.txn_train
),
flagged AS (
  SELECT
    multiplier,
    is_fraud,
    IF(amt > multiplier * avg_before, 1, 0) AS flag
  FROM history
  CROSS JOIN UNNEST([3, 5, 10]) AS multiplier
)
SELECT
  multiplier,
  SUM(flag) AS alerts,
  SUM(flag * is_fraud) AS frauds_caught,
  ROUND(100 * SUM(flag * is_fraud) / SUM(is_fraud), 2) AS recall_pct,
  ROUND(100 * SAFE_DIVIDE(SUM(flag * is_fraud), SUM(flag)), 2) AS precision_pct
FROM flagged
GROUP BY multiplier
ORDER BY multiplier;
