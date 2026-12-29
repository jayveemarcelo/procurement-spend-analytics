-- How few suppliers make up 80% of 2026 spend?
-- A supplier counts when the suppliers larger than it haven't reached 80% yet.
WITH by_supplier AS (
  SELECT supplier_key, SUM(amount) AS spend
  FROM fact_spend
  WHERE year = 2026
  GROUP BY supplier_key
),
running AS (
  SELECT spend,
         SUM(spend) OVER () AS total,
         COALESCE(SUM(spend) OVER (ORDER BY spend DESC
           ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), 0) AS larger,
         ROW_NUMBER() OVER (ORDER BY spend DESC) AS place
  FROM by_supplier
)
SELECT COUNT(*) AS suppliers,
       COUNT(CASE WHEN larger < 0.8 * total AND spend > 0 THEN 1 END) AS suppliers_for_80_percent,
       SUM(CASE WHEN place <= 10 THEN spend END) / MAX(total) AS top_10_share
FROM running;
