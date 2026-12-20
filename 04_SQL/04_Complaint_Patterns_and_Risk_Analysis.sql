/*
Project: JPMorgan Chase Consumer Banking Complaint Management
Purpose: Analyze complaint issues, product-level patterns,
sub-issue coverage, concentration, and response outcomes.
Source: analytics.vw_complaints_enriched
*/

\connect jpmorgan_complaints

-- ============================================================
-- 1. ANNUAL ISSUE VOLUMES
-- ============================================================

SELECT
    EXTRACT(YEAR FROM received_date_eastern)::INTEGER AS complaint_year,
    issue,
    COUNT(*) AS complaint_count
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY complaint_year, issue
ORDER BY complaint_year, complaint_count DESC;

-- ============================================================
-- 2. TOP FIVE ISSUES ACROSS THE PRIMARY SCOPE
-- ============================================================

WITH top_issues AS (
    SELECT
        issue,
        COUNT(*) AS total_complaints
    FROM analytics.vw_complaints_enriched
    WHERE project_scope = 'Primary'
    GROUP BY issue
    ORDER BY total_complaints DESC
    LIMIT 5
)
SELECT
    EXTRACT(YEAR FROM c.received_date_eastern)::INTEGER AS complaint_year,
    c.issue,
    COUNT(*) AS complaint_count
FROM analytics.vw_complaints_enriched c
INNER JOIN top_issues t
    ON c.issue = t.issue
WHERE c.project_scope = 'Primary'
GROUP BY complaint_year, c.issue
ORDER BY complaint_year, c.issue;

-- ============================================================
-- 3. CREATE ANNUAL TOP-ISSUE TRENDS VIEW
-- ============================================================

CREATE VIEW analytics.vw_annual_top_issue_trends AS
WITH top_issues AS (
    SELECT issue
    FROM analytics.vw_complaints_enriched
    WHERE project_scope = 'Primary'
    GROUP BY issue
    ORDER BY COUNT(*) DESC
    LIMIT 5
)
SELECT
    EXTRACT(YEAR FROM c.received_date_eastern)::INTEGER AS complaint_year,
    c.issue,
    COUNT(*) AS complaint_count
FROM analytics.vw_complaints_enriched c
INNER JOIN top_issues t
    ON c.issue = t.issue
WHERE c.project_scope = 'Primary'
GROUP BY complaint_year, c.issue;

SELECT *
FROM analytics.vw_annual_top_issue_trends
ORDER BY complaint_year, issue;

-- ============================================================
-- 4. OVERALL ISSUE DISTRIBUTION
-- ============================================================

CREATE VIEW analytics.vw_primary_issue_summary AS
SELECT
    issue,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_primary_scope
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY issue;

SELECT *
FROM analytics.vw_primary_issue_summary
ORDER BY complaint_count DESC;

SELECT COUNT(*) AS total_issue_categories
FROM analytics.vw_primary_issue_summary;

-- ============================================================
-- 5. ISSUE DISTRIBUTION WITHIN EACH PRODUCT
-- ============================================================

CREATE VIEW analytics.vw_product_issue_summary AS
SELECT
    standardized_product,
    issue,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (PARTITION BY standardized_product),
        2
    ) AS percentage_within_product
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY standardized_product, issue;

-- Validate percentage totals by product.

SELECT
    standardized_product,
    COUNT(*) AS issue_categories,
    SUM(complaint_count) AS total_complaints,
    SUM(percentage_within_product) AS percentage_check
FROM analytics.vw_product_issue_summary
GROUP BY standardized_product
ORDER BY total_complaints DESC;

-- Rank issues within each product.

SELECT
    standardized_product,
    issue,
    complaint_count,
    percentage_within_product,
    RANK() OVER (
        PARTITION BY standardized_product
        ORDER BY complaint_count DESC
    ) AS issue_rank
FROM analytics.vw_product_issue_summary
ORDER BY standardized_product, issue_rank;

SELECT COUNT(*) AS total_product_issue_combinations
FROM analytics.vw_product_issue_summary;

-- ============================================================
-- 6. TOP FIVE ISSUES BY PRODUCT
-- ============================================================

WITH ranked_issues AS (
    SELECT
        standardized_product,
        issue,
        complaint_count,
        percentage_within_product,
        RANK() OVER (
            PARTITION BY standardized_product
            ORDER BY complaint_count DESC
        ) AS issue_rank
    FROM analytics.vw_product_issue_summary
)
SELECT *
FROM ranked_issues
WHERE issue_rank <= 5
ORDER BY standardized_product, issue_rank;

-- ============================================================
-- 7. TOP-FIVE ISSUE CONCENTRATION BY PRODUCT
-- ============================================================

WITH ranked_issues AS (
    SELECT
        standardized_product,
        issue,
        complaint_count,
        RANK() OVER (
            PARTITION BY standardized_product
            ORDER BY complaint_count DESC
        ) AS issue_rank
    FROM analytics.vw_product_issue_summary
),
top_five AS (
    SELECT
        standardized_product,
        SUM(complaint_count) AS top_five_complaints
    FROM ranked_issues
    WHERE issue_rank <= 5
    GROUP BY standardized_product
),
product_totals AS (
    SELECT
        standardized_product,
        SUM(complaint_count) AS total_complaints
    FROM analytics.vw_product_issue_summary
    GROUP BY standardized_product
)
SELECT
    p.standardized_product,
    p.total_complaints,
    t.top_five_complaints,
    ROUND(
        100.0 * t.top_five_complaints / p.total_complaints,
        2
    ) AS top_five_issue_percentage
FROM product_totals p
JOIN top_five t
    ON p.standardized_product = t.standardized_product
ORDER BY top_five_issue_percentage DESC;

-- ============================================================
-- 8. TOP THREE ISSUE CONCENTRATION BY PRODUCT
-- ============================================================

WITH ranked_issues AS (
    SELECT
        standardized_product,
        issue,
        complaint_count,
        percentage_within_product,
        ROW_NUMBER() OVER (
            PARTITION BY standardized_product
            ORDER BY complaint_count DESC
        ) AS issue_rank
    FROM analytics.vw_product_issue_summary
)
SELECT
    standardized_product,
    SUM(complaint_count) AS top_three_complaints,
    MAX(
        CASE
            WHEN issue_rank = 1 THEN complaint_count
        END
    ) AS largest_issue_count,
    ROUND(SUM(percentage_within_product), 2) AS top_three_percentage
FROM ranked_issues
WHERE issue_rank <= 3
GROUP BY standardized_product
ORDER BY top_three_percentage DESC;

-- Show the three leading issues for each product.

WITH ranked_issues AS (
    SELECT
        standardized_product,
        issue,
        complaint_count,
        percentage_within_product,
        ROW_NUMBER() OVER (
            PARTITION BY standardized_product
            ORDER BY complaint_count DESC
        ) AS issue_rank
    FROM analytics.vw_product_issue_summary
)
SELECT
    standardized_product,
    issue_rank,
    issue,
    complaint_count,
    percentage_within_product
FROM ranked_issues
WHERE issue_rank <= 3
ORDER BY standardized_product, issue_rank;

-- ============================================================
-- 9. SUB-ISSUE DISTRIBUTION AND COVERAGE
-- ============================================================

CREATE VIEW analytics.vw_product_sub_issue_summary AS
SELECT
    standardized_product,
    issue,
    sub_issue,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) /
        SUM(COUNT(*)) OVER (PARTITION BY standardized_product),
        2
    ) AS percentage_within_product
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
  AND sub_issue IS NOT NULL
GROUP BY standardized_product, issue, sub_issue;

SELECT
    standardized_product,
    COUNT(*) AS total_complaints,
    COUNT(*) FILTER (
        WHERE sub_issue IS NOT NULL
    ) AS complaints_with_sub_issue,
    COUNT(*) FILTER (
        WHERE sub_issue IS NULL
    ) AS complaints_without_sub_issue,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE sub_issue IS NOT NULL
        ) / COUNT(*),
        2
    ) AS sub_issue_coverage_percentage
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY standardized_product
ORDER BY total_complaints DESC;

SELECT
    standardized_product,
    SUM(complaint_count) AS complaints_with_sub_issue,
    COUNT(*) AS issue_sub_issue_combinations
FROM analytics.vw_product_sub_issue_summary
GROUP BY standardized_product
ORDER BY complaints_with_sub_issue DESC;

-- Sub-issue counts and within-product percentages.

SELECT
    standardized_product,
    issue,
    sub_issue,
    SUM(complaint_count) AS complaint_count,
    ROUND(
        100.0 * SUM(complaint_count) /
        SUM(SUM(complaint_count)) OVER (
            PARTITION BY standardized_product
        ),
        2
    ) AS percentage_within_product
FROM analytics.vw_product_sub_issue_summary
GROUP BY standardized_product, issue, sub_issue
ORDER BY standardized_product, complaint_count DESC;

-- Top five sub-issues by product.

WITH ranked_sub_issues AS (
    SELECT
        standardized_product,
        issue,
        sub_issue,
        complaint_count,
        percentage_within_product,
        RANK() OVER (
            PARTITION BY standardized_product
            ORDER BY complaint_count DESC
        ) AS issue_rank
    FROM analytics.vw_product_sub_issue_summary
)
SELECT
    standardized_product,
    issue,
    sub_issue,
    complaint_count,
    percentage_within_product,
    issue_rank
FROM ranked_sub_issues
WHERE issue_rank <= 5
ORDER BY standardized_product, issue_rank;

-- Focused ranking for mortgages and money transfers.

WITH ranked_sub_issues AS (
    SELECT
        standardized_product,
        issue,
        sub_issue,
        complaint_count,
        percentage_within_product,
        ROW_NUMBER() OVER (
            PARTITION BY standardized_product
            ORDER BY complaint_count DESC
        ) AS issue_rank
    FROM analytics.vw_product_sub_issue_summary
    WHERE standardized_product IN (
        'Mortgages',
        'Money Transfers and Payment Services'
    )
)
SELECT
    standardized_product,
    issue,
    sub_issue,
    complaint_count,
    percentage_within_product,
    issue_rank
FROM ranked_sub_issues
WHERE issue_rank <= 5
ORDER BY standardized_product, issue_rank;

-- ============================================================
-- 10. CFPB SUBMISSION CHANNEL DISTRIBUTION
-- ============================================================

SELECT
    submitted_via,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_complaints
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY submitted_via
ORDER BY complaint_count DESC;

-- submitted_via describes how consumers submitted complaints
-- to the CFPB, not necessarily how they first contacted the bank.

-- ============================================================
-- 11. COMPANY RESPONSE OUTCOME DISTRIBUTION
-- ============================================================

SELECT
    company_response_to_consumer,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_complaints
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY company_response_to_consumer
ORDER BY complaint_count DESC;

-- Response classifications do not independently establish
-- customer satisfaction, resolution quality, or root cause.

-- ============================================================
-- INTERPRETATION NOTES
-- ============================================================

-- Complaint counts and concentration identify where CFPB
-- complaints are clustered; they do not measure failure rates.
--
-- Sub-issue percentages are based on records with published
-- sub-issue values. Missing values do not prove that no further
-- detail exists in the underlying customer interaction.
--
-- ============================================================
-- END OF COMPLAINT PATTERNS AND RISK ANALYSIS
-- ============================================================
