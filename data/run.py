"""Loads the CSVs, runs sql/ in DuckDB, checks the results and writes data/results.json.
Run: pip install duckdb && python data/run.py
"""
import json, pathlib, duckdb
ROOT = pathlib.Path(__file__).parent.parent
db = duckdb.connect()
MONEY = ["Amount"]
for f in sorted((ROOT / "data").glob("*.csv")):
    head = f.open().readline().strip().split(",")
    fix = ", ".join(f'"{c}"::DECIMAL(14,2) AS "{c}"' for c in head if c in MONEY)
    db.execute(f"CREATE TABLE {f.stem.lower().replace(' ', '_')} AS SELECT * {f'REPLACE ({fix})' if fix else ''} FROM read_csv('{f}', sample_size=-1)")
sql = lambda n: (ROOT / "sql" / n).read_text()
db.execute(sql("01_model.sql"))
one = lambda s: float(db.execute(s).fetchone()[0] or 0)
def rows(name):
    c = db.execute(sql(name)); cols = [d[0] for d in c.description]
    return [{k: v if isinstance(v, (str, int)) or v is None else round(float(v), 4) for k, v in zip(cols, r)} for r in c.fetchall()]
category, coverage = rows("02_change_by_category.sql"), rows("03_contract_coverage.sql")
suppliers, ending = rows("04_supplier_concentration.sql")[0], rows("05_contracts_ending.sql")[0]
last = coverage[-1]
checks = [
  ["2026 spend by category equals total 2026 spend", one("SELECT SUM(amount) FROM fact_spend WHERE year = 2026"), round(sum(c["spend_2026"] for c in category), 2)],
  ["On contract, expired, and no contract add up to 2026 spend", last["spend"], round(last["on_contract"] + last["expired"] + last["no_contract"], 2)],
  ["Invoices minus credits equals all spend", one("SELECT SUM(amount) FROM fact_spend"), one("SELECT SUM(CASE WHEN line_type = 'Credit' THEN -ABS(amount) ELSE amount END) FROM fact_spend")],
  ["Invoices whose stored contract status differs from the dates", 0, one("""SELECT COUNT(*) FROM fact_spend s LEFT JOIN dim_contract k USING (contract_key)
     WHERE s.contract_status <> CASE WHEN k.contract_key IS NULL THEN 'No Contract' WHEN s.invoice_date BETWEEN k.start_date AND k.end_date THEN 'On Contract' ELSE 'Expired Contract' END""")],
  ["Invoice count before and after joining every dimension", one("SELECT COUNT(*) FROM spend"), one("""SELECT COUNT(*) FROM spend JOIN supplier USING ("SupplierKey") JOIN category USING ("CategoryKey")
     JOIN source USING ("SourceKey") JOIN business_unit USING ("UnitKey") JOIN contract USING ("ContractKey")""")],
]
for n, a, b in checks: assert abs(a - b) < .005, (n, a, b)
res = {"by_category": category, "contract_coverage": coverage, "suppliers": suppliers, "contracts_ending": ending, "checks": checks}
(ROOT / "data/results.json").write_text(json.dumps(res, indent=1)); print(json.dumps(res, indent=1))
