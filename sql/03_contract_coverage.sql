-- On contract means the contract was in force on the invoice date.
-- The status is worked out from the dates here, not read from the report's column.
SELECT s.year,
       SUM(s.amount) AS spend,
       SUM(CASE WHEN s.invoice_date BETWEEN k.start_date AND k.end_date THEN s.amount ELSE 0 END) AS on_contract,
       SUM(CASE WHEN s.invoice_date > k.end_date THEN s.amount ELSE 0 END) AS expired,
       SUM(CASE WHEN k.contract_key IS NULL THEN s.amount ELSE 0 END) AS no_contract
FROM comparable_spend s
LEFT JOIN dim_contract k ON k.contract_key = s.contract_key
GROUP BY s.year
ORDER BY s.year;
