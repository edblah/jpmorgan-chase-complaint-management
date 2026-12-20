# JPMorgan Chase Consumer Banking Complaint Management

## Project Overview

An independent business analysis and data analytics portfolio project examining consumer complaints associated with JPMorgan Chase & Co. The project uses publicly available Consumer Financial Protection Bureau (CFPB) complaint data to identify complaint patterns, evaluate product-level trends, and develop a proposed complaint management and process improvement solution.

The work combines business analysis, data preparation, SQL-based investigation, process modeling, requirements development, solution design, testing documentation, and Power BI reporting.

**Project type:** Independent Business Analysis Portfolio Project  
**Company analyzed:** JPMorgan Chase & Co.  
**Primary data source:** CFPB Consumer Complaint Database  
**Analysis snapshot:** December 14, 2026  
**Data coverage:** December 1, 2011 – December 10, 2026

## Business Problem

Consumer complaints provide insight into recurring product issues, operational weaknesses, and potential areas for process improvement. However, complaint records must be organized and analyzed before they can support meaningful business decisions.

This project examines publicly reported complaints associated with JPMorgan Chase and proposes a structured complaint management approach designed to support:

- Consistent complaint classification and routing.
- Improved visibility into recurring issues and product-level trends.
- More effective escalation and investigation workflows.
- Clearer resolution tracking and management reporting.
- Better monitoring of complaint response performance.

The proposed capabilities are analytical and conceptual. They do not represent confirmed JPMorgan Chase internal procedures, systems, or operational practices.

## Data Scope

The original CFPB data was consolidated from four source files covering different time periods.

| Dataset | Records |
|---|---:|
| Consolidated source dataset | 182,576 |
| Primary in-scope complaints | 141,112 |
| Secondary / out-of-scope complaints | 41,464 |

The primary analysis covers five consumer banking product groups:

- Checking and Savings Accounts
- Credit Cards
- Mortgages
- Money Transfers and Payment Services
- Auto Loans and Leases

The consolidated dataset contains 15 original fields. Duplicate complaint IDs were investigated, and overlapping records were removed during consolidation.

## Selected Analytical Findings

The analysis identified several patterns in the primary complaint population:

| Finding | Result |
|---|---:|
| Checking and Savings complaints | 53,691 |
| Credit Card complaints | 48,953 |
| Mortgage complaints | 25,930 |
| Money Transfer and Payment Services complaints | 8,924 |
| Auto Loan and Lease complaints | 3,614 |
| Primary issue categories | 97 |
| Complaints closed with explanation | 112,268 (79.56%) |
| Complaints closed with monetary relief | 17,535 (12.43%) |
| CFPB-reported timely response rate | Approximately 99.95% |

Managing an account was the most frequently reported primary issue, with 26,871 complaints (19.04%).

These findings describe the analyzed CFPB complaint records. They should not be interpreted as a measure of the total number of customer problems, the bank's overall service quality, or the prevalence of issues among all JPMorgan Chase customers.

## Tools and Technologies

- **Python:** Data consolidation, classification support, profiling, and validation.
- **Pandas:** Data manipulation and preparation.
- **PostgreSQL:** Relational database development, SQL analysis, and validation.
- **SQL:** Product-level analysis, complaint trends, issue patterns, geographic analysis, and response timeliness.
- **Microsoft Excel:** Data dictionaries, mapping workbooks, analysis, and testing documentation.
- **Power BI:** Interactive dashboards and business reporting.
- **Draw.io:** Current-state and future-state process maps, ERD, and system architecture.
- **Microsoft Word:** Business requirements, business analysis, and solution design documentation.

## Project Deliverables

| Folder | Contents |
|---|---|
| `01_Project_Definition` | Project charter, stakeholder register, research, and product mapping methodology |
| `02_Data/Raw` | Local source datasets downloaded separately from the CFPB; excluded from GitHub |
| `02_Data/Processed` | Data dictionary, product mapping, and supporting analysis workbooks; the large consolidated CSV is excluded from GitHub |
| `03_Python` | Data preparation, classification, profiling, and validation scripts |
| `04_SQL` | Database setup, import, validation, and analytical SQL scripts |
| `05_Business_Analysis` | Business process analysis, findings, database documentation, SQL report, and solution design |
| `06_Process_Maps` | Current-state process, future-state process, proposed ERD, and system architecture |
| `07_Requirements` | Business Requirements Document |
| `08_Testing` | Complaint management test plan and test cases |
| `09_PowerBI` | Power BI report, PDF export, and dashboard screenshots |
| `10_Final_Presentation` | Project outcomes presentation and project execution and technical methodology presentation |

## Power BI Dashboards

The Power BI report contains four analytical pages:

1. **Executive Overview:** Complaint volume, product distribution, major issues, monthly trends, and response outcomes.
2. **Product Analysis:** Product and sub-product comparisons, issue patterns, and geographic distribution.
3. **Geographic Analysis:** State-level complaint distribution and product patterns.
4. **Response & Timeliness:** CFPB-reported timely responses and response outcome comparisons across products.

The interactive report is available as `09_PowerBI/JPMorgan_Chase_Complaint_Management.pbix`, with a PDF export and individual dashboard screenshots in the same folder.

## Business Analysis and Proposed Solution

The project includes documentation covering:

- Stakeholder identification and project scope.
- Current-state complaint process analysis.
- Future-state complaint management workflow.
- Business requirements and functional requirements.
- Nonfunctional requirements and acceptance criteria.
- Proposed database structure and system architecture.
- Testing strategy, test cases, and SQL validation.
- Data-driven findings and process improvement opportunities.

The proposed solution is a conceptual design informed by public complaint data and business analysis. It is not an implementation of JPMorgan Chase's actual complaint management platform.

## Data Limitations and Assumptions

- CFPB complaint records are consumer-submitted reports and are not a representative sample of all bank customers.
- Complaint volumes do not account for differences in customer or account populations.
- CFPB response classifications are not measures of customer satisfaction.
- The CFPB timely-response field does not represent an independently verified internal bank service-level agreement.
- Public complaint data does not provide internal employee assignments, investigation activity, or complete complaint handling times.
- The 2026 data is partial and ends December 10, 2026.
- Geographic comparisons reflect reported complaint counts and are not population-adjusted.
- Product standardization uses a documented mapping methodology; some classifications require review.

## Project Status

The data preparation, SQL analysis, business analysis documentation, process modeling, requirements development, testing documentation, and Power BI dashboard development have been completed.

Project documentation, analysis, dashboards, and presentations are complete. GitHub publication and portfolio integration remain in progress.

## Disclaimer

This is an independent educational and portfolio project. It is not affiliated with, sponsored by, or endorsed by JPMorgan Chase & Co. The analysis uses publicly available CFPB data and does not rely on confidential company information or internal JPMorgan Chase systems.
