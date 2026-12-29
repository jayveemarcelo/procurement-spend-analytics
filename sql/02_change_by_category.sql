-- Which categories drove the change in spend?
SELECT c."Category" AS category,
       SUM(CASE WHEN s.year = 2025 THEN s.amount ELSE 0 END) AS spend_2025,
       SUM(CASE WHEN s.year = 2026 THEN s.amount ELSE 0 END) AS spend_2026,
       SUM(CASE WHEN s.year = 2026 THEN s.amount ELSE -s.amount END) AS change
FROM comparable_spend s
JOIN category c ON c."CategoryKey" = s.category_key
GROUP BY 1
ORDER BY change DESC;
