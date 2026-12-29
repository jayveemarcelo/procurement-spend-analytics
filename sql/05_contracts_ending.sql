-- Contracts used in the last 12 months that end in the next 90 days.
WITH d AS (SELECT MAX(invoice_date) AS last_day FROM fact_spend),
used AS (
  SELECT s.contract_key, SUM(s.amount) AS spend
  FROM fact_spend s, d
  WHERE s.invoice_date > d.last_day - INTERVAL 1 YEAR
  GROUP BY s.contract_key
)
SELECT COUNT(*) AS contracts_ending,
       SUM(u.spend) AS spend_last_12_months,
       COUNT(CASE WHEN k.renewal = 'No Decision Yet' THEN 1 END) AS no_decision
FROM dim_contract k
JOIN used u ON u.contract_key = k.contract_key, d
WHERE k.end_date > d.last_day AND k.end_date <= d.last_day + 90 AND u.spend > 0;
