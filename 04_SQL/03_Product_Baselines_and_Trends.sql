/*
Project: JPMorgan Chase Consumer Banking Complaint Management
Purpose: Analyze primary-scope complaint volumes by product and year.
Source: analytics.vw_complaints_enriched
*/

\connect jpmorgan_complaints

-- ============================================================
-- 1. PRIMARY PRODUCT DISTRIBUTION
-- ============================================================

SELECT
    standardized_product,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_primary_scope
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY standardized_product
ORDER BY complaint_count DESC;

-- ============================================================
-- 2. CREATE PRIMARY PRODUCT SUMMARY VIEW
-- ============================================================

CREATE VIEW analytics.vw_primary_product_summary AS
SELECT
    standardized_product,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_primary_scope
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY standardized_product;

SELECT *
FROM analytics.vw_primary_product_summary
ORDER BY complaint_count DESC;

-- ============================================================
-- 3. ANNUAL COMPLAINT VOLUME
-- ============================================================

SELECT
    EXTRACT(YEAR FROM received_date_eastern)::INTEGER AS complaint_year,
    COUNT(*) AS complaint_count,
    COUNT(*) FILTER (
        WHERE project_scope = 'Primary'
    ) AS primary_scope_complaints,
    COUNT(*) FILTER (
        WHERE project_scope = 'Secondary'
    ) AS secondary_scope_complaints
FROM analytics.vw_complaints_enriched
GROUP BY complaint_year
ORDER BY complaint_year;

-- ============================================================
-- 4. CREATE ANNUAL COMPLAINT TRENDS VIEW
-- ============================================================

CREATE VIEW analytics.vw_annual_complaint_trends AS
SELECT
    EXTRACT(YEAR FROM received_date_eastern)::INTEGER AS complaint_year,
    COUNT(*) AS complaint_count,
    COUNT(*) FILTER (
        WHERE project_scope = 'Primary'
    ) AS primary_scope_complaints,
    COUNT(*) FILTER (
        WHERE project_scope = 'Secondary'
    ) AS secondary_scope_complaints
FROM analytics.vw_complaints_enriched
GROUP BY complaint_year;

SELECT *
FROM analytics.vw_annual_complaint_trends
ORDER BY complaint_year;

-- ============================================================
-- 5. ANNUAL PRODUCT VOLUMES
-- ============================================================

SELECT
    EXTRACT(YEAR FROM received_date_eastern)::INTEGER AS complaint_year,
    standardized_product,
    COUNT(*) AS complaint_count
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY complaint_year, standardized_product
ORDER BY complaint_year, standardized_product;

-- Separate view of recent annual product volumes, beginning
-- in 2022, to support focused recent-trend comparisons.

SELECT
    EXTRACT(YEAR FROM received_date_eastern)::INTEGER AS complaint_year,
    standardized_product,
    COUNT(*) AS complaint_count
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
  AND received_date_eastern >= DATE '2022-01-01'
GROUP BY complaint_year, standardized_product
ORDER BY complaint_year, standardized_product;

-- ============================================================
-- 6. YEAR-OVER-YEAR PRODUCT CHANGES
-- ============================================================

WITH annual_volume AS (
    SELECT
        EXTRACT(YEAR FROM received_date_eastern)::INTEGER AS complaint_year,
        standardized_product,
        COUNT(*) AS complaint_count
    FROM analytics.vw_complaints_enriched
    WHERE project_scope = 'Primary'
    GROUP BY complaint_year, standardized_product
),
annual_changes AS (
    SELECT
        complaint_year,
        standardized_product,
        complaint_count,
        LAG(complaint_count) OVER (
            PARTITION BY standardized_product
            ORDER BY complaint_year
        ) AS previous_year_count
    FROM annual_volume
)
SELECT
    complaint_year,
    standardized_product,
    complaint_count,
    previous_year_count,
    complaint_count - previous_year_count AS change_in_complaints,
    ROUND(
        100.0 * (complaint_count - previous_year_count)
        / NULLIF(previous_year_count, 0),
        2
    ) AS year_over_year_change_percentage
FROM annual_changes
WHERE complaint_year >= 2022
ORDER BY standardized_product, complaint_year;

-- ============================================================
-- INTERPRETATION NOTES
-- ============================================================

-- Complaint counts represent CFPB complaints, not customer-level
-- complaint rates. Customer or account denominators are unavailable.
--
-- 2026 data is partial through December 10, 2026 and must not be
-- compared with completed calendar years as if it were a full year.
--
-- Year-over-year changes describe complaint-volume changes only;
-- they do not independently establish changes in product quality
-- or the underlying rate of customer problems.

-- ============================================================
-- END OF PRODUCT BASELINES AND TRENDS
-- ============================================================
