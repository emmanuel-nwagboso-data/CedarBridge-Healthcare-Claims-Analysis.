# Healthcare Claims Processing & Operational Performance Analysis

An end-to-end data analysis project using **Excel, MySQL and Power BI**.

> **Disclaimer:** CedarBridge Health Network is a **fictional** US healthcare organisation. All data is synthetic and was created for portfolio practice. It is not Molina Healthcare data and does not represent any real organisation, patient or provider.

## Business problem
A health network receives claims (bills) from doctors, hospitals, pharmacies and other providers. Some are paid, some are refused and some are still waiting. This project answers four questions:
1. How many claims are there, and where does the money go?
2. Why are claims rejected or denied, and which providers need help?
3. Is the claims team keeping up with the work each month?
4. What should the organisation do about it?

## Tools used
- **Excel:** data checking, cleaning and quick pivot tables
- **MySQL:** database setup, data quality checks and analysis queries
- **Power BI:** a three-page interactive dashboard

## Dashboard
![Claims Overview](dashboard/page1-claims-overview.png)
![Rejection Analysis](dashboard/page2-rejection-analysis.png)
![Operations Performance](dashboard/page3-operations-performance.png)

## Key findings
- **2,000 claims** were received in 2025. Billed amount: **$2.96M**. Paid: **$1.53M**.
- Of 1,848 finished claims, **83% were paid** and **17.1% were rejected or denied**. 152 claims were still open at year end.
- **Paperwork is the biggest cause of refusals:** incomplete or missing documents account for 171 of 316 refused claims (54%). Claims with complete documents were refused 8.8% of the time, against 87.1% (incomplete) and 94.0% (missing).
- **Out-of-network providers** were refused more often: 25.4% against 15.8% for in-network.
- **Operations:** staff fell to 10 in July and August. Average processing time peaked at 30.2 days in August, and the backlog peaked at 74 claims in September.

*These are patterns in invented data, not proof of cause.*

## Recommendations
1. Add a document checklist before a claim is accepted.
2. Send clear submission rules to out-of-network providers.
3. Offer training to the providers with the highest refusal rates.
4. Plan staff cover for low-staff months.

## Project structure
| Folder | Contents |
|---|---|
| `data/` | The three CSV datasets, an Excel workbook and the data dictionary |
| `sql/` | MySQL setup script and the data quality and analysis queries |
| `powerbi/` | The Power BI dashboard file (`CedarBridge_Dashboard.pbix`) |
| `dashboard/` | Dashboard screenshots |
| `docs/` | Dashboard presentation |

## How to reproduce
1. Open MySQL Workbench and run `sql/CedarBridge_MySQL_setup.sql`. This creates the `cedarbridge` database and loads the data.
2. Run `sql/analysis_queries.sql` one query at a time.
3. Open `powerbi/CedarBridge_Dashboard.pbix` in Power BI Desktop. To refresh it, point the data source at your own MySQL server (localhost, database `cedarbridge`).

## Skills shown
SQL (joins, grouping, filtering, data quality checks), data modelling, DAX measures, dashboard design and data storytelling.
