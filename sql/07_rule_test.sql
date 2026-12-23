WITH all_txns AS (
  SELECT 'train' AS dataset, * FROM merchant_risk.txn_train
  UNION ALL
  SELECT 'test' AS dataset, * FROM merchant_risk.txn_test
),
history AS (
  SELECT
    dataset, is_fraud, amt, category,
    AVG(amt) OVER (
      PARTITION BY cc_num ORDER BY txn_time
      ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
    ) AS avg_before
  FROM all_txns
),
rules AS (
  SELECT
    dataset, is_fraud,
    IFNULL(amt > 5 * avg_before, FALSE) AS r1,
    category IN ('shopping_net', 'grocery_pos', 'misc_net') AND amt > 500 AS r3
  FROM history
),
flagged AS (
  SELECT dataset, is_fraud, rule_name, IF(hit, 1, 0) AS flag
  FROM rules,
  UNNEST([
    STRUCT('1_amount_spike' AS rule_name, r1 AS hit),
    ('3_risky_category', r3),
    ('either_rule', r1 OR r3),
    ('both_rules', r1 AND r3)
  ])
)
SELECT
  dataset, rule_name,
  SUM(flag) AS alerts,
  ROUND(100 * SUM(flag * is_fraud) / SUM(is_fraud), 2) AS recall_pct,
  ROUND(100 * SAFE_DIVIDE(SUM(flag * is_fraud), SUM(flag)), 2) AS precision_pct
FROM flagged
GROUP BY dataset, rule_name
ORDER BY dataset, rule_name;
