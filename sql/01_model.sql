-- One row per invoice or credit. Credits are negative, so a plain SUM is net spend.
CREATE OR REPLACE VIEW fact_spend AS
SELECT "Invoice Number"  AS invoice_number,
       "Invoice Date"    AS invoice_date,
       YEAR("Invoice Date") AS year,
       "SupplierKey"     AS supplier_key,
       "CategoryKey"     AS category_key,
       "ContractKey"     AS contract_key,
       "Contract Status" AS contract_status,
       "Line Type"       AS line_type,
       "Amount"          AS amount,
       "Repeated"        AS repeated
FROM spend;

-- Key 0 stands for spend with no contract, so it is left out here.
CREATE OR REPLACE VIEW dim_contract AS
SELECT "ContractKey" AS contract_key, "Contract ID" AS contract_id,
       "Start Date" AS start_date, "End Date" AS end_date, "Renewal" AS renewal
FROM contract
WHERE "ContractKey" <> 0;

-- 2026 stops on the last invoice date. 2025 has to stop on the same day,
-- or a full year would be compared with a partial one.
CREATE OR REPLACE VIEW comparable_spend AS
SELECT f.*
FROM fact_spend f
CROSS JOIN (SELECT MAX(invoice_date) AS last_day FROM fact_spend) d
WHERE (f.year = 2026 AND f.invoice_date <= d.last_day)
   OR (f.year = 2025 AND f.invoice_date <= d.last_day - INTERVAL 1 YEAR);
