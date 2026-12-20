/*
Project: JPMorgan Chase Consumer Banking Complaint Management
Purpose: Analyze complaint geography and CFPB response timeliness.
Source: analytics.vw_complaints_enriched
*/

\connect jpmorgan_complaints

-- ============================================================
-- 1. STATE-LEVEL COMPLAINT DISTRIBUTION
-- ============================================================

SELECT
    state,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_primary_scope
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY state
ORDER BY complaint_count DESC;

-- ============================================================
-- 2. TOP 15 STATES
-- ============================================================

SELECT
    state,
    COUNT(*) AS complaint_count,
    ROUND(
        100.0 * COUNT(*) / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage_of_primary_scope
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY state
ORDER BY complaint_count DESC
LIMIT 15;

-- ============================================================
-- 3. STATE-LEVEL RESPONSE TIMELINESS
-- ============================================================

SELECT
    state,
    COUNT(*) AS total_complaints,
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
GROUP BY state
ORDER BY untimely_responses DESC, total_complaints DESC;

-- ============================================================
-- 4. TIMELY RESPONSE BY PRODUCT
-- ============================================================

SELECT
    standardized_product,
    COUNT(*) AS total_complaints,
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
ORDER BY total_complaints DESC;

-- ============================================================
-- 5. OVERALL RESPONSE TIMELINESS
-- ============================================================

SELECT
    COUNT(*) AS total_primary_complaints,
    COUNT(*) FILTER (
        WHERE timely_response IS TRUE
    ) AS timely_responses,
    COUNT(*) FILTER (
        WHERE timely_response IS FALSE
    ) AS untimely_responses,
    COUNT(*) FILTER (
        WHERE timely_response IS NULL
    ) AS missing_timeliness_values,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE timely_response IS TRUE
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS timely_response_percentage
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary';

-- ============================================================
-- 6. ANNUAL RESPONSE TIMELINESS
-- ============================================================

SELECT
    EXTRACT(YEAR FROM received_date_eastern)::INTEGER AS complaint_year,
    COUNT(*) AS total_complaints,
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
GROUP BY complaint_year
ORDER BY complaint_year;

-- ============================================================
-- 7. STATES WITH UNTIMELY RESPONSES
-- ============================================================

SELECT
    state,
    COUNT(*) AS total_complaints,
    COUNT(*) FILTER (
        WHERE timely_response IS FALSE
    ) AS untimely_responses,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE timely_response IS FALSE
        ) / NULLIF(COUNT(*), 0),
        2
    ) AS untimely_response_percentage
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary'
GROUP BY state
HAVING COUNT(*) FILTER (
    WHERE timely_response IS FALSE
) > 0
ORDER BY untimely_responses DESC, untimely_response_percentage DESC;

-- ============================================================
-- 8. SHARE OF UNTIMELY RESPONSES BY STATE
-- ============================================================

WITH state_results AS (
    SELECT
        state,
        COUNT(*) FILTER (
            WHERE timely_response IS FALSE
        ) AS untimely_responses
    FROM analytics.vw_complaints_enriched
    WHERE project_scope = 'Primary'
    GROUP BY state
),
total_untimely AS (
    SELECT SUM(untimely_responses) AS total_untimely
    FROM state_results
)
SELECT
    s.state,
    s.untimely_responses,
    ROUND(
        100.0 * s.untimely_responses /
        NULLIF(t.total_untimely, 0),
        2
    ) AS percentage_of_all_untimely_responses
FROM state_results s
CROSS JOIN total_untimely t
WHERE s.untimely_responses > 0
ORDER BY s.untimely_responses DESC;

-- ============================================================
-- 9. STATE CONCENTRATION
-- ============================================================

WITH state_volumes AS (
    SELECT
        state,
        COUNT(*) AS complaint_count
    FROM analytics.vw_complaints_enriched
    WHERE project_scope = 'Primary'
    GROUP BY state
),
ranked_states AS (
    SELECT
        state,
        complaint_count,
        RANK() OVER (
            ORDER BY complaint_count DESC
        ) AS state_rank
    FROM state_volumes
)
SELECT
    state,
    complaint_count,
    state_rank,
    ROUND(
        100.0 * complaint_count /
        SUM(complaint_count) OVER (),
        2
    ) AS percentage_of_primary_scope
FROM ranked_states
WHERE state_rank <= 15
ORDER BY state_rank;

-- ============================================================
-- 10. FINAL GEOGRAPHIC AND TIMELINESS RECONCILIATION
-- ============================================================

SELECT
    COUNT(*) AS primary_scope_complaints,
    COUNT(DISTINCT complaint_id) AS unique_complaint_ids,
    COUNT(*) FILTER (
        WHERE state IS NULL
    ) AS missing_states,
    COUNT(*) FILTER (
        WHERE timely_response IS NULL
    ) AS missing_timeliness_values,
    COUNT(*) FILTER (
        WHERE timely_response IS FALSE
    ) AS untimely_responses
FROM analytics.vw_complaints_enriched
WHERE project_scope = 'Primary';

-- ============================================================
-- INTERPRETATION NOTES
-- ============================================================

-- State complaint volumes are not adjusted for population,
-- customer counts, account counts, or market share.
--
-- Geographic counts therefore do not establish differences
-- in state-level operational performance.
--
-- timely_response is the CFPB's reported response-timeliness
-- indicator. It is not an internal bank SLA or a precise measure
-- of investigation or resolution duration.
--
-- 2026 represents a partial calendar year through December 10,
-- 2026, and should not be compared with full years without noting
-- the difference in observation periods.

-- ============================================================
-- END OF GEOGRAPHIC AND TIMELINESS ANALYSIS
-- ============================================================
