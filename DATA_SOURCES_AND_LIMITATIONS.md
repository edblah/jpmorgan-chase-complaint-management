# Data Sources and Limitations

## 1. Data Source

This project uses publicly available consumer complaint records from the Consumer Financial Protection Bureau (CFPB) Consumer Complaint Database.

**Source:** https://www.consumerfinance.gov/data-research/consumer-complaints/

The analysis filtered records associated with the company name:

`JPMORGAN CHASE & CO.`

The CFPB database contains consumer-submitted complaints about financial products and services. Its records include information such as company, product, issue, submission date, state, submission channel, and company response classifications.

The dataset reflects information reported to the CFPB. It does not provide access to a financial institution's internal complaint-management systems or complete internal investigation records.

## 2. Data Coverage and Scope

The project uses records covering:

- **Start date:** December 1, 2011
- **End date:** December 10, 2026
- **Company filter:** JPMORGAN CHASE & CO.
- **Original dataset fields:** 15
- **Consolidated records:** 182,576
- **Unique Complaint IDs:** 182,576

The source data was collected in four time-period files:

| Source file period | Coverage |
|---|---|
| 2011–2017 | December 2011 through 2017 |
| 2018–2020 | 2018 through 2020 |
| 2021–2023 | 2021 through 2023 |
| 2024–2026 | 2024 through December 10, 2026 |

The four files were consolidated into a single dataset for analysis.

## 3. Data Preparation

Python and pandas were used to prepare and validate the source data.

The preparation process included:

1. Consolidating the four source files.
2. Reviewing column structure and data types.
3. Profiling missing values and data quality.
4. Checking Complaint ID uniqueness.
5. Identifying overlapping records between source files.
6. Removing duplicate Complaint IDs.
7. Investigating date and timezone-related anomalies.
8. Standardizing product and sub-product classifications.
9. Validating the consolidated dataset.

### Deduplication

The consolidation process identified 68 overlapping rows representing 34 duplicate Complaint IDs.

Duplicate records were removed using Complaint ID as the unique identifier.

The resulting consolidated dataset contained 182,576 records and 182,576 unique Complaint IDs.

## 4. Primary Analytical Scope

The project established a primary analytical scope of five consumer banking product groups.

| Standardized product group | Complaints | Share |
|---|---:|---:|
| Checking and Savings Accounts | 53,691 | 38.05% |
| Credit Cards | 48,953 | 34.69% |
| Mortgages | 25,930 | 18.38% |
| Money Transfers and Payment Services | 8,924 | 6.32% |
| Auto Loans and Leases | 3,614 | 2.56% |
| **Total primary scope** | **141,112** | **100.00%** |

The remaining 41,464 records were retained as secondary or out-of-scope complaints rather than included in the primary five-product analysis.

This distinction allowed the project to maintain a consistent analytical focus while preserving the broader source dataset.

## 5. Product Classification and Standardization

CFPB product and sub-product labels were reviewed and mapped into the five standardized product groups used in the project.

The mapping process covered:

- 117 product/sub-product combinations.
- Five combinations marked as requiring additional review.

The classification methodology and mapping decisions are documented separately in the project repository.

Standardization was necessary because the original CFPB product taxonomy does not always align directly with the business categories used in the proposed complaint-management analysis.

## 6. Data Dictionary

A data dictionary was created to document the source dataset's fields and their meaning.

The dictionary supports interpretation of the data and provides context for the analytical work performed in Python, PostgreSQL, SQL, Excel, and Power BI.

Refer to:

`02_Data/Processed/JPMorgan_Complaint_Data_Dictionary.xlsx`

## 7. Important Data Limitations

The CFPB database is useful for examining publicly reported consumer complaints, but it has important limitations.

### Public complaint records are not a complete view of internal operations

The dataset does not provide complete internal complaint-management workflows, employee assignments, investigation notes, internal escalation activity, or full handling-time records.

Consequently, the project cannot establish how JPMorgan Chase internally receives, investigates, routes, or resolves complaints.

### Complaint volume does not establish the underlying cause

A higher complaint count does not necessarily indicate a higher underlying error rate, poorer service quality, or greater operational failure.

Complaint counts may be influenced by factors such as customer population, product usage, reporting behavior, product distribution, and other factors not fully represented in the dataset.

### Geographic counts are not population-adjusted

State-level complaint counts represent reported complaint volume.

They should not be interpreted as complaint rates or direct comparisons of performance between states because the analysis does not adjust for population, customer base, or product usage.

### Submission channel has a specific meaning

The CFPB submission channel identifies how a consumer submitted a complaint to the CFPB.

It does not necessarily identify the original channel through which the consumer contacted the financial institution.

### Company response classifications are not customer satisfaction measures

Fields such as Closed with explanation and Closed with monetary relief describe CFPB-reported company response classifications.

They do not independently establish customer satisfaction, the quality of an investigation, or the overall adequacy of a resolution.

### Timely response is not an internal service-level metric

The CFPB timely-response field reflects the response classification reported in the public database.

It should not be interpreted as an independently verified internal JPMorgan Chase service-level agreement or operational performance measure.

### Partial 2026 coverage

The analysis ends on December 10, 2026.

Therefore, 2026 is not a complete calendar year. Comparisons between 2026 and prior full years should account for this partial-year coverage.

### Product classification requires judgment

Some source product and sub-product combinations required interpretation when being mapped into the project's standardized categories.

Five combinations were marked Review Required. These classifications should not be treated as definitive company-approved product taxonomy decisions.

## 8. Business Analysis and Solution Design Boundaries

The project uses public complaint data to inform a conceptual complaint-management process and proposed solution.

The current-state process map is a modeled representation of a complaint lifecycle for analytical purposes. It is not a verified representation of JPMorgan Chase's internal procedures.

The future-state process, business requirements, entity relationship diagram, and proposed system architecture are independent portfolio deliverables.

They describe proposed capabilities and design decisions. They do not represent an implemented or deployed JPMorgan Chase system.

## 9. Appropriate Interpretation of Findings

The analysis is intended to:

- Identify patterns in publicly reported consumer complaints.
- Compare complaint volumes across product groups.
- Examine recurring issue categories.
- Explore geographic and temporal patterns.
- Review CFPB-reported company response classifications.
- Inform potential business analysis and process improvement opportunities.

The findings should be interpreted as observations about the available public complaint records, not as definitive assessments of internal company performance.

## 10. Reproducibility and Project Files

The project repository includes the supporting materials used to prepare, analyze, and document the data.

| Folder | Contents |
|---|---|
| `02_Data/Raw` | Original time-period source files |
| `02_Data/Processed` | Consolidated data, data dictionary, and product mapping files |
| `03_Python` | Data preparation, profiling, classification, and validation scripts |
| `04_SQL` | Database setup, import, validation, and analytical SQL scripts |
| `05_Business_Analysis` | Analytical findings and business analysis documentation |
| `07_Requirements` | Business Requirements Document |
| `09_PowerBI` | Power BI report, PDF export, and dashboard screenshots |

The Python scripts, SQL scripts, data dictionary, mapping files, and documentation provide supporting evidence of the project's methodology.

## 11. Disclaimer

This is an independent educational and portfolio project.

It is not affiliated with, sponsored by, commissioned by, or endorsed by JPMorgan Chase & Co. or the Consumer Financial Protection Bureau.

All company-related analysis is based on publicly available CFPB complaint data. No confidential or internal JPMorgan Chase information was used.

The proposed processes, requirements, and system designs are conceptual and should not be interpreted as descriptions of existing JPMorgan Chase systems or procedures.
