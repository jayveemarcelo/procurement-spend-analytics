# Procurement Spend Analytics

**Where is the money going, and how much of it is on contract?**

Spend reached $502.1 million in 2026, up 8.0%, across 814 suppliers. 71.0% of it was on a contract in force that day.

[**See the Live Report**](https://jayveemarcelo.com/work/procurement-spend) on my site, along with how I built it.

![The Spend Overview page. Spend rose 8.0% to $502.1 million in 2026, across 814 suppliers, with 71.0% on contract.](images/overview.webp)

The data is generated. No real company or supplier is behind the numbers.

## What the Report Shows

- **Technology drove the increase.** It grew $28.2 million, while Professional Services fell $9.8 million and Marketing fell $5.2 million.
- **Expired contracts are the new problem.** Spend on contracts that had already ended went from $2.0 million to $23.6 million. Spend with no contract at all fell slightly, to $122.1 million.
- **A few suppliers matter most.** 157 of the 814 suppliers make up 80% of spend.

![The Contracts page. 71% of spend was on a contract in force, and spend on expired contracts reached $23.6 million.](images/contracts.webp)

## What's Here

| Folder | What It Holds |
|---|---|
| `report/` | The Power BI project: six pages, the data model, and every measure, saved as text files |
| `data/` | The CSV files behind the report, and the results of the checks |
| `sql/` | The same numbers worked out a second time in SQL |
| `dax/` | The three calculations worth reading first |

## The Data Model

One row in Spend is one invoice or one credit. Everything else describes it, and every relationship filters one way, from the description to the invoice.

| Table | One Row Is | Rows |
|---|---|---:|
| Spend | An invoice or credit | 32,997 |
| Supplier | A supplier | 890 |
| Contract | A contract, plus one row for no contract | 1,087 |
| Category | A subcategory, with its category | 45 |
| Business Unit | A business unit | 6 |
| Source | A system the invoice came from | 5 |

Calendar and Contract Status also filter Spend.

## The Calculation Behind the Headline

```dax
On Contract % =
DIVIDE ( [On Contract Spend] + 0, [Spend] )
```

The share is simple. Deciding what counts as on contract takes more care. The invoice has to name a contract, and that contract has to be in force on the invoice date. A supplier with a contract on file can still be paid months after it ended, so the report keeps expired contracts apart from purchases that never had one. The fixes are different.

## How It Was Checked

I worked the numbers out again in SQL, and they match the report. The SQL works out each invoice's contract status from the dates and doesn't rely on the report's column.

| Check | Expected | Actual |
|---|---:|---:|
| 2026 spend against the category totals | $502,066,538.91 | $502,066,538.91 |
| 2026 spend against on contract, expired, and no contract | $502,066,538.91 | $502,066,538.91 |
| Invoices whose stored status differs from the dates | 0 | 0 |
| Row count before and after joining every table | 32,997 | 32,997 |

## Try It

**The report:** download this repository, extract it, and open `report/Procurement Spend Analytics.pbip` in Power BI Desktop on Windows. Select Refresh once. The data is stored in the model, so there is nothing to connect.

**The SQL checks:**

```
pip install duckdb
python data/run.py
```

## Limitations

- It shows a method. It says nothing about a real company's spending.
- Spend is invoices minus credits, by invoice date. 2026 runs through December 28 and is compared with the same days in 2025.
- Repeated invoices are counted and shown. They aren't removed.

## Rights

© 2026 Jayvee Marcelo. All rights reserved. You're welcome to download the files and look through them. Please ask me before you reuse or republish them.
