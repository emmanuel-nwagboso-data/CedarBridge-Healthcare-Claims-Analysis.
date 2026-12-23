<div align="center">

# Healthcare Claims Processing & Operational Performance Analysis

**Why are claims refused, which providers struggle, and is the team keeping up?**
A SQL and Power BI analysis of 2,000 insurance claims for a fictional US health network.

![MySQL](https://img.shields.io/badge/MySQL-SQL%20analysis-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-4%20page%20dashboard-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Data](https://img.shields.io/badge/Data-Synthetic%20%28fictional%29-6c757d?style=for-the-badge)

[Overview](#overview) · [Problem](#business-problem-and-objectives) · [Data](#dataset) · [Workflow](#analytical-workflow) · [SQL](#sql-analysis) · [Dashboard](#dashboard) · [Findings](#key-findings) · [Recommendations](#recommendations) · [Skills](#skills-demonstrated) · [Limitations](#challenges-and-limitations) · [Run it](#how-to-run-it)

</div>

> **Disclaimer.** CedarBridge Health Network is a fictional organisation. All data in this repository is synthetic and was created for portfolio practice. It is not Molina Healthcare data and does not describe any real company, patient or provider.

<p align="center">
  <img src="dashboard/page1-claims-overview.png" alt="Claims Overview dashboard page" width="900">
</p>

---

## Overview

Health insurers receive bills, called claims, from doctors, hospitals, pharmacies and other providers. Each claim is either paid, sent back for a fix (rejected), refused (denied) or still waiting. Refusals cost providers time and cost the insurer rework, and a slow claims team makes both worse.

This project analyses one year (January to December 2025) of claims for CedarBridge Health Network. The data is checked and analysed with SQL in MySQL, and the results are presented in a four-page Power BI dashboard.

| At a glance | |
|---|---|
| Claims analysed | 2,000 |
| Providers | 50 |
| Total billed | $2,958,273.77 |
| Total paid | $1,532,028.18 |
| Finished claims paid | 83% (1,532 of 1,848) |
| Rejected or denied | 316 claims (17.1% of finished claims) |
| Still open at year end | 152 claims |

## Business problem and objectives

The claims manager wants to know where money and time are being lost. The project answers four questions:

1. How many claims arrived, and where does the money go?
2. Why are claims rejected or denied, and which providers have the most trouble?
3. Is the team keeping up with the work each month?
4. What should the organisation change?

## Dataset

Three related tables, all invented. Every row carries a `Data_Label` column marking it as fictional. A full column list is in [`data/data_dictionary.md`](data/data_dictionary.md).

| File | Rows | What one row is | Key columns |
|---|---|---|---|
| [`Claims.csv`](data/Claims.csv) | 2,000 | One claim | Claim_ID, Submission_Date, Provider_ID, Claim_Type, Billed / Approved / Paid_Amount, Claim_Status, Processing_Days, Rejection_Reason, Documentation_Status |
| [`Providers.csv`](data/Providers.csv) | 50 | One provider | Provider_ID, Provider_Type, Region, Network_Status |
| [`Monthly_Operations.csv`](data/Monthly_Operations.csv) | 12 | One month of 2025 | Claims_Received, Claims_Processed, Pending_Claims, Average_Processing_Days, Staff_Available, Backlog |

Each claim has a valid provider. Approved never exceeds billed, and paid never exceeds approved. Claim statuses are Paid, Rejected, Denied, Pending and Under Review.

- **Rejected** means the claim was sent back for an error and can usually be resubmitted. **Denied** means it was assessed and refused.
- Claims that are still open have blank decision date, approved amount, paid amount and processing days. They are left empty on purpose, because a zero would wrongly say a decision was made.
- The same data is also available as an Excel workbook: [`CedarBridge_FICTIONAL_Data.xlsx`](data/CedarBridge_FICTIONAL_Data.xlsx).

## Tools

| Tool | Used for |
|---|---|
| MySQL and MySQL Workbench | Building the database, data quality checks and analysis queries |
| Power BI Desktop | Measures, visuals and the four-page dashboard |
| Excel | Workbook copy of the dataset |

## Analytical workflow

```text
Synthetic data  →  MySQL database  →  Data quality checks  →  SQL analysis  →  Power BI dashboard  →  Recommendations
```

| Step | What was done | Where |
|---|---|---|
| 1. Load | Created the `cedarbridge` database with three tables, primary keys and a foreign key from claims to providers, then inserted all rows | [`sql/CedarBridge_MySQL_setup.sql`](sql/CedarBridge_MySQL_setup.sql) |
| 2. Validate | Nine checks: row counts, duplicate IDs, missing key values, category spelling, unknown providers, money rules, status and reason agreement, date logic, and a reconciliation of the monthly table to the claims | [`sql/analysis_queries.sql`](sql/analysis_queries.sql), Part 1 |
| 3. Analyse | Seven queries covering status, rejection reasons, paperwork, network status, providers, claim type and monthly operations | [`sql/analysis_queries.sql`](sql/analysis_queries.sql), Part 2 |
| 4. Visualise | Four dashboard pages built in Power BI | [`powerbi/CedarBridge_Health.pbix`](powerbi/CedarBridge_Health.pbix) |
| 5. Conclude | Findings turned into four recommendations | [Recommendations](#recommendations) |

**Definitions used throughout**

- **Finished (decided) claims:** Paid, Rejected or Denied. Open claims are excluded from the rejection rate because they have no result yet.
- **Rejection rate:** rejected plus denied claims, divided by finished claims.
- **Backlog:** open claims that have waited more than 30 days at month end.

## SQL analysis

The full script has comments explaining the purpose and expected result of every query. Four techniques stand out.

**1. Checking for broken relationships.** A `LEFT JOIN` keeps every claim, so any claim without a matching provider shows up. The result was no rows.

```sql
SELECT c.Claim_ID, c.Provider_ID
FROM claims c
LEFT JOIN providers p ON c.Provider_ID = p.Provider_ID
WHERE p.Provider_ID IS NULL;
```

**2. Reconciling two tables.** The monthly table is checked against the claims so the two sources agree. No rows came back, which means every month matches.

```sql
SELECT MONTH(m.Month) AS month_no, m.Claims_Received, COUNT(c.Claim_ID) AS counted
FROM monthly_operations m
JOIN claims c ON MONTH(c.Submission_Date) = MONTH(m.Month)
GROUP BY m.Month, m.Claims_Received
HAVING COUNT(c.Claim_ID) <> m.Claims_Received;
```

**3. Calculating a rate inside a group.** In MySQL a true/false test averages to a share, so `AVG(Claim_Status IN (...))` gives the proportion of refused claims in each paperwork group. Only finished claims are included.

```sql
SELECT Documentation_Status, COUNT(*) AS decided,
  ROUND(100 * AVG(Claim_Status IN ('Rejected','Denied')), 1) AS rejection_rate_pct,
  ROUND(AVG(Processing_Days), 1) AS avg_days
FROM claims
WHERE Claim_Status IN ('Paid','Rejected','Denied')
GROUP BY Documentation_Status;
```

| Documentation | Finished claims | Rejection rate | Average days |
|---|---|---|---|
| Complete | 1,657 | 8.8% | 19.2 |
| Incomplete | 124 | 87.1% | 28.2 |
| Missing | 67 | 94.0% | 27.3 |

**4. Ranking providers without small-sample noise.** `HAVING` keeps only providers with at least 20 finished claims, so a provider with two claims cannot top the list.

```sql
SELECT p.Provider_Name, COUNT(*) AS decided,
  ROUND(100 * AVG(c.Claim_Status IN ('Rejected','Denied')), 1) AS rejection_rate_pct
FROM claims c
JOIN providers p ON c.Provider_ID = p.Provider_ID
WHERE c.Claim_Status IN ('Paid','Rejected','Denied')
GROUP BY p.Provider_ID, p.Provider_Name
HAVING COUNT(*) >= 20
ORDER BY rejection_rate_pct DESC
LIMIT 5;
```

## Power BI measures

The dashboard is driven by measures, so every number recalculates when a filter changes.

| Measure | Meaning |
|---|---|
| Total Claims, Total Billed, Total Paid | Count of claims and the sums of billed and paid money |
| Rejected or Denied | Claims with status Rejected or Denied |
| Decided Claims | Claims with status Paid, Rejected or Denied |
| Rejection Rate | Rejected or Denied divided by Decided Claims |
| Still Open | Claims with status Pending or Under Review |
| Paperwork Problems | Refusals where the reason is incomplete or missing documentation |
| Avg Processing Days | Average days from submission to decision |
| Fewest Staff, Slowest Month Days, Largest Backlog, Year End Backlog | Summary values for the operations page |

## Dashboard

### Page 1: Claims Overview
<p align="center">
  <img src="dashboard/page1-claims-overview.png" alt="Claims Overview dashboard" width="900">
</p>

*Of the 1,848 claims that reached a decision, 83% were paid, and 152 are still waiting. Hospital (institutional) claims take $1,022K of the $1.53M paid, about two thirds of all payments.*

### Page 2: Rejection Analysis
<p align="center">
  <img src="dashboard/page2-rejection-analysis.png" alt="Rejection Analysis dashboard" width="900">
</p>

*Incomplete and missing documentation are the two largest refusal reasons, and refusal rates jump from 8.8% for complete files to 87.1% and 94.0% when paperwork is incomplete or missing. The provider table lists providers with 20 or more finished claims, with a region slicer for filtering.*

### Page 3: Operations Performance
<p align="center">
  <img src="dashboard/page3-operations-performance.png" alt="Operations Performance dashboard" width="900">
</p>

*Staff fell from 14 to 10 in July and August. In the same months, average processing time reached 30.2 days and finished claims fell behind incoming claims. The backlog peaked at 74 in September.*

### Page 4: Insights and Recommendations
<p align="center">
  <img src="dashboard/page4-insights-recommendations.png" alt="Insights and Recommendations dashboard" width="900">
</p>

*Each row links a finding to its evidence and to an action, so a reader who only opens this page can still see what to do.*

## Key findings

All figures come from the data and queries in this repository.

**Claims and money**

| Status | Claims |
|---|---|
| Paid | 1,532 |
| Rejected | 193 |
| Denied | 123 |
| Under Review | 93 |
| Pending | 59 |

Refused claims carried $514,031.38 in billed value (the Rejected and Denied billed totals in query 1).

**Why claims are refused**

| Reason | Claims |
|---|---|
| Incomplete Documentation | 108 |
| Missing Documentation | 63 |
| Incorrect Coding | 36 |
| Missing Prior Authorization | 28 |
| Member Not Eligible | 23 |
| Invalid Member Information | 20 |
| Duplicate Claim | 17 |
| Service Not Covered | 13 |
| Late Filing | 8 |

- Paperwork problems cause **171 of the 316** refusals (54%). Their billed value is $253,679.38 (the two paperwork reasons in query 2).
- **Out-of-network** claims were refused 25.4% of the time, against 15.8% for in-network claims.
- The highest refusal rates among providers with 20 or more finished claims:

| Provider (fictional) | Network | Finished claims | Rejection rate |
|---|---|---|---|
| Harborview Counseling Partners | In | 23 | 39.1% |
| Bluefield Imaging & Lab | Out | 22 | 36.4% |
| Stonegate Imaging & Lab | Out | 36 | 30.6% |
| Stonegate Dental Associates | Out | 33 | 27.3% |
| Willow Medical Center | Out | 26 | 26.9% |

**Monthly operations**

| Month | Staff | Received | Processed | Avg days | Backlog |
|---|---|---|---|---|---|
| Jan | 14 | 165 | 62 | 13.9 | 0 |
| Feb | 14 | 155 | 158 | 16.7 | 2 |
| Mar | 14 | 170 | 164 | 16.2 | 7 |
| Apr | 14 | 162 | 172 | 17.1 | 10 |
| May | 13 | 168 | 161 | 15.5 | 12 |
| Jun | 11 | 172 | 113 | 19.0 | 23 |
| Jul | 10 | 178 | 148 | 25.7 | 38 |
| Aug | 10 | 175 | 150 | 30.2 | 58 |
| Sep | 12 | 165 | 191 | 27.8 | 74 |
| Oct | 14 | 172 | 223 | 21.2 | 57 |
| Nov | 14 | 160 | 138 | 16.3 | 58 |
| Dec | 13 | 158 | 168 | 16.4 | 61 |

January shows few processed claims because the data starts with no work carried over from earlier months.

## Recommendations

| # | Recommendation | Evidence |
|---|---|---|
| 1 | Add a document checklist before a claim is accepted | 171 of 316 refusals are paperwork related. Claims with complete files are refused 8.8% of the time |
| 2 | Send clear submission rules to out-of-network providers | Out-of-network refusal rate is 25.4% against 15.8% in-network |
| 3 | Offer training to providers with the highest refusal rates, and review them monthly | Three providers are above 30% |
| 4 | Plan staff cover for low-staff months | Staff dropped to 10 while processing time peaked at 30.2 days and backlog at 74 |

## Skills demonstrated

| Area | What the repository shows |
|---|---|
| SQL | Joins, grouping, filtering with `WHERE` and `HAVING`, aggregate functions, date functions and boolean aggregation |
| Data quality | Nine validation checks, including referential integrity and reconciliation between tables |
| Database design | Three related tables with primary and foreign keys |
| Power BI | A four-page report with custom measures, a slicer, and a consistent design |
| Business analysis | Turning a vague question into measurable questions, then into recommendations tied to evidence |
| Communication | Plain-language page headlines and a findings-to-action summary page |

## Challenges and limitations

**Challenges handled**
- **Open claims have no result.** Rejection rate and average processing days only use finished claims, so open claims do not distort them.
- **Month order in charts.** Power BI sorted months by value, not by calendar, so the month axis is sorted ascending.
- **Two data sources must agree.** The monthly table is checked against the claims with a reconciliation query.

**Limitations**
- The data is synthetic. Patterns, such as the link between paperwork and refusals, come from how the data was built and are not evidence about real healthcare.
- The monthly table is derived from the claims, and staff numbers are invented inputs. Staffing and delays moved together, but this does not prove one caused the other.
- Page headlines on the dashboard are fixed text, so they need updating if the data changes.

## How to run it

1. Open MySQL Workbench and run [`sql/CedarBridge_MySQL_setup.sql`](sql/CedarBridge_MySQL_setup.sql). It creates the `cedarbridge` database and loads the data.
2. Run [`sql/analysis_queries.sql`](sql/analysis_queries.sql) one query at a time. Part 1 checks the data and Part 2 answers the questions.
3. Open [`powerbi/CedarBridge_Health.pbix`](powerbi/CedarBridge_Health.pbix) in Power BI Desktop, which is free to download.

## Repository structure

```text
├── README.md
├── data/        3 CSV files, Excel workbook, data dictionary
├── sql/         MySQL setup script, data quality checks and analysis queries
├── powerbi/     Power BI dashboard file
└── dashboard/   Dashboard screenshots
```

## Author

**Emmanuel Nwagboso** · [GitHub](https://github.com/emmanuel-nwagboso-data)
