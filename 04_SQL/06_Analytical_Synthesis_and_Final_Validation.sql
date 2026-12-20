/*
Project: JPMorgan Chase Consumer Banking Complaint Management
Purpose: Consolidate analytical findings and perform final
database and analytical validation.
Source: analytics.vw_complaints_enriched
*/

\connect jpmorgan_complaints

-- ============================================================
-- 1. FINAL PRODUCT-LEVEL SUMMARY
-- ============================================================

SELECT
    standardized_product,
    COUNT(*) AS complaint_count,
    COUNT(DISTINCT issue) AS distinct_issue_categories,
    COUNT(*) FILTER (
        WHERE timely_response IS TRUE
    ) AS timely_responses,
    COUNT(*) FILTER (
        WHERE timely_response IS FALSE
    ) AS untimely_responses,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE timely_response IS TRUE
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS timely_response_percentage
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY standardized_product
ORDER BY complaint_count DESC;

-- ============================================================
-- 2. PRIMARY AND SECONDARY SCOPE RECONCILIATION
-- ============================================================

SELECT
    project_scope,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_total
FROM analytics.vw_complaints_enriched
GROUP BY project_scope
ORDER BY complaint_count DESC;

-- ============================================================
-- 3. PRIMARY PRODUCT TOTAL RECONCILIATION
-- ============================================================

WITH product_totals AS (
    SELECT
        standardized_product,
        COUNT(*) AS complaint_count
    FROM analytics.vw_complaints_enriched
    WHERE project_scope = 'Primary'
    GROUP BY standardized_product
),
primary_total AS (
    SELECT COUNT(*) AS complaint_count
    FROM analytics.vw_complaints_enriched
    WHERE project_scope = 'Primary'
)
SELECT
    SUM(p.complaint_count) AS sum_of_product_complaints,
    t.complaint_count AS total_primary_complaints,
    SUM(p.complaint_count) - t.complaint_count AS reconciliation_difference
FROM product_totals p
CROSS JOIN primary_total t
GROUP BY t.complaint_count;

-- ============================================================
-- 4. ISSUE CATEGORY COVERAGE
-- ============================================================

SELECT
    COUNT(*) AS total_primary_complaints,
    COUNT(*) FILTER (
        WHERE issue IS NOT NULL
    ) AS complaints_with_issue,
    COUNT(*) FILTER (
        WHERE issue IS NULL
    ) AS complaints_without_issue,
    COUNT(DISTINCT issue) AS distinct_issue_categories,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE issue IS NOT NULL
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS issue_coverage_percentage
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary';

-- ============================================================
-- 5. ENRICHED VIEW RECORD INTEGRITY
-- ============================================================

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT complaint_id) AS unique_complaint_ids,
    COUNT(*) - COUNT(DISTINCT complaint_id) AS duplicate_records,
    COUNT(*) FILTER (
        WHERE standardized_product IS NULL
    ) AS missing_standardized_products,
    COUNT(*) FILTER (
        WHERE project_scope IS NULL
    ) AS missing_project_scopes,
    COUNT(*) FILTER (
        WHERE project_scope NOT IN ('Primary', 'Secondary')
    ) AS invalid_project_scopes
FROM analytics.vw_complaints_enriched;

-- ============================================================
-- 6. PRODUCT MAPPING COVERAGE
-- ============================================================

SELECT
    COUNT(*) AS total_complaints,
    COUNT(*) FILTER (
        WHERE standardized_product IS NOT NULL
    ) AS mapped_complaints,
    COUNT(*) FILTER (
        WHERE standardized_product IS NULL
    ) AS unmapped_complaints,
    COUNT(*) FILTER (
        WHERE project_scope = 'Primary'
    ) AS primary_scope_complaints,
    COUNT(*) FILTER (
        WHERE project_scope = 'Secondary'
    ) AS secondary_scope_complaints
FROM analytics.vw_complaints_enriched;

-- ============================================================
-- 7. DATABASE OBJECT INVENTORY
-- ============================================================

SELECT
    table_schema,
    table_type,
    COUNT(*) AS object_count
FROM information_schema.tables
WHERE table_schema IN ('raw', 'analytics')
GROUP BY table_schema, table_type
ORDER BY table_schema, table_type;

-- List the project's analytical views.

SELECT
    table_schema,
    table_name
FROM information_schema.views
WHERE table_schema = 'analytics'
ORDER BY table_name;

-- ============================================================
-- 8. FINAL PRODUCT BASELINE CHECK
-- ============================================================

SELECT
    standardized_product,
    COUNT(*) AS complaint_count
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY standardized_product
ORDER BY complaint_count DESC;

-- ============================================================
-- 9. FINAL ISSUE SUMMARY CHECK
-- ============================================================

SELECT
    issue,
    complaint_count,
    percentage_of_primary_scope
FROM analytics.vw_primary_issue_summary
ORDER BY complaint_count DESC
LIMIT 10;

-- ============================================================
-- 10. FINAL TIMELINESS CHECK
-- ============================================================

SELECT
    COUNT(*) AS primary_complaints,
    COUNT(*) FILTER (
        WHERE timely_response IS TRUE
    ) AS timely_responses,
    COUNT(*) FILTER (
        WHERE timely_response IS FALSE
    ) AS untimely_responses,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE timely_response IS TRUE
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS timely_response_percentage
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary';

-- ============================================================
-- INTERPRETATION AND VALIDATION NOTES
-- ============================================================

-- Expected final enriched dataset: 182,576 records.
-- Expected primary scope: 141,112 complaints.
-- Expected secondary scope: 41,464 complaints.
-- Expected primary product total: 141,112 complaints.
-- Expected distinct primary issue categories: 97.
--
-- Expected final integrity checks:
-- 182,576 unique complaint IDs.
-- Zero duplicate records.
-- Zero missing standardized products.
-- Zero missing project scopes.
-- Zero invalid project scopes.
--
-- These checks validate the prepared dataset and analytical
-- structure. They do not establish the completeness of CFPB
-- reporting or the quality of any internal bank process.
--
-- ============================================================
-- END OF ANALYTICAL SYNTHESIS AND FINAL VALIDATION
-- ============================================================
