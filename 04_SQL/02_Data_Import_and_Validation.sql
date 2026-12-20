/*
Project: JPMorgan Chase Consumer Banking Complaint Management
Purpose: Import CFPB complaint and product mapping CSV files,
convert source values into typed tables, and validate data quality.
*/

\connect jpmorgan_complaints

-- ============================================================
-- 1. IMPORT COMPLAINT DATA
-- ============================================================

\copy raw.cfpb_complaints_staging FROM '/Users/ednasir/Downloads/JPMorgan-Chase-Complaint-Management/02_Data/Processed/JPMorgan_Complaints_Consolidated_Deduplicated.csv' WITH (FORMAT CSV, HEADER TRUE);

-- ============================================================
-- 2. VALIDATE RAW COMPLAINT RECORDS
-- ============================================================

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT complaint_id) AS unique_complaint_ids,
    COUNT(*) - COUNT(DISTINCT complaint_id) AS duplicate_records
FROM raw.cfpb_complaints_staging;

SELECT
    COUNT(*) AS total_records,
    COUNT(*) FILTER (WHERE complaint_id IS NULL OR complaint_id = '') AS missing_complaint_ids,
    COUNT(*) FILTER (WHERE date_received IS NULL OR date_received = '') AS missing_received_dates,
    COUNT(*) FILTER (WHERE product IS NULL OR product = '') AS missing_products,
    COUNT(*) FILTER (WHERE issue IS NULL OR issue = '') AS missing_issues,
    COUNT(*) FILTER (WHERE company IS NULL OR company = '') AS missing_companies,
    COUNT(*) FILTER (WHERE date_sent_to_company IS NULL OR date_sent_to_company = '') AS missing_sent_dates
FROM raw.cfpb_complaints_staging;

SELECT
    COUNT(*) FILTER (WHERE sub_product IS NULL OR sub_product = '') AS missing_sub_product,
    COUNT(*) FILTER (WHERE sub_issue IS NULL OR sub_issue = '') AS missing_sub_issue,
    COUNT(*) FILTER (WHERE company_public_response IS NULL OR company_public_response = '') AS missing_public_response,
    COUNT(*) FILTER (WHERE state IS NULL OR state = '') AS missing_state,
    COUNT(*) FILTER (WHERE zip_code IS NULL OR zip_code = '') AS missing_zip,
    COUNT(*) FILTER (WHERE tags IS NULL OR tags = '') AS missing_tags,
    COUNT(*) FILTER (WHERE submitted_via IS NULL OR submitted_via = '') AS missing_submission_channel,
    COUNT(*) FILTER (WHERE company_response_to_consumer IS NULL OR company_response_to_consumer = '') AS missing_company_response,
    COUNT(*) FILTER (WHERE timely_response IS NULL OR timely_response = '') AS missing_timely_response
FROM raw.cfpb_complaints_staging;

-- ============================================================
-- 3. REVIEW SOURCE DATE VALUES
-- ============================================================

SELECT
    date_received,
    date_sent_to_company,
    complaint_id
FROM raw.cfpb_complaints_staging
ORDER BY date_received
LIMIT 10;

-- ============================================================
-- 4. REVIEW EASTERN DATE CONVERSION
-- ============================================================

SELECT
    complaint_id,
    date_received::TIMESTAMPTZ AS received_timestamp_utc,
    date_sent_to_company::TIMESTAMPTZ AS sent_timestamp_utc,
    (date_received::TIMESTAMPTZ AT TIME ZONE 'America/New_York')::DATE AS received_date_eastern,
    (date_sent_to_company::TIMESTAMPTZ AT TIME ZONE 'America/New_York')::DATE AS sent_date_eastern,
    (
        (date_sent_to_company::TIMESTAMPTZ AT TIME ZONE 'America/New_York')::DATE
        -
        (date_received::TIMESTAMPTZ AT TIME ZONE 'America/New_York')::DATE
    ) AS cfpb_transmission_calendar_days
FROM raw.cfpb_complaints_staging
ORDER BY date_received
LIMIT 10;

-- This measures CFPB receipt-to-transmission calendar days.
-- It is not a measure of internal bank processing time.

SELECT
    COUNT(*) FILTER (WHERE sent_date < received_date) AS earlier_dates,
    COUNT(*) FILTER (WHERE sent_date = received_date) AS same_day,
    COUNT(*) FILTER (WHERE sent_date > received_date) AS later_dates,
    ROUND(AVG(sent_date - received_date), 2) AS average_calendar_days,
    PERCENTILE_CONT(0.5) WITHIN GROUP (
        ORDER BY sent_date - received_date
    ) AS median_calendar_days
FROM (
    SELECT
        (date_received::TIMESTAMPTZ AT TIME ZONE 'America/New_York')::DATE AS received_date,
        (date_sent_to_company::TIMESTAMPTZ AT TIME ZONE 'America/New_York')::DATE AS sent_date
    FROM raw.cfpb_complaints_staging
) AS dates;

-- ============================================================
-- 5. POPULATE TYPED COMPLAINT TABLE
-- ============================================================

INSERT INTO analytics.complaints (
    complaint_id,
    date_received,
    product,
    sub_product,
    issue,
    sub_issue,
    company_public_response,
    company,
    state,
    zip_code,
    tags,
    submitted_via,
    date_sent_to_company,
    company_response_to_consumer,
    timely_response
)
SELECT
    complaint_id::BIGINT,
    date_received::TIMESTAMPTZ,
    product,
    NULLIF(sub_product, ''),
    issue,
    NULLIF(sub_issue, ''),
    NULLIF(company_public_response, ''),
    company,
    NULLIF(state, ''),
    NULLIF(zip_code, ''),
    NULLIF(tags, ''),
    submitted_via,
    date_sent_to_company::TIMESTAMPTZ,
    NULLIF(company_response_to_consumer, ''),
    CASE
        WHEN timely_response = 'Yes' THEN TRUE
        WHEN timely_response = 'No' THEN FALSE
    END
FROM raw.cfpb_complaints_staging;

-- ============================================================
-- 6. VALIDATE TYPED COMPLAINT TABLE
-- ============================================================

SELECT
    COUNT(*) AS total_records,
    COUNT(DISTINCT complaint_id) AS unique_complaint_ids,
    COUNT(*) FILTER (WHERE timely_response IS TRUE) AS timely_yes,
    COUNT(*) FILTER (WHERE timely_response IS FALSE) AS timely_no,
    COUNT(*) FILTER (WHERE date_received IS NULL) AS missing_received_dates,
    COUNT(*) FILTER (WHERE date_sent_to_company IS NULL) AS missing_sent_dates,
    COUNT(*) FILTER (WHERE product IS NULL) AS missing_products,
    COUNT(*) FILTER (WHERE issue IS NULL) AS missing_issues
FROM analytics.complaints;

-- ============================================================
-- 7. IMPORT PRODUCT MAPPING
-- ============================================================

\copy raw.product_mapping_staging FROM '/Users/ednasir/Downloads/JPMorgan-Chase-Complaint-Management/02_Data/Processed/JPMorgan_Product_Mapping.csv' WITH (FORMAT CSV, HEADER TRUE);

SELECT
    COUNT(*) AS total_mapping_rows,
    COUNT(*) FILTER (
        WHERE standardized_product IS NULL OR standardized_product = ''
    ) AS missing_standardized_products,
    COUNT(*) FILTER (
        WHERE standardized_sub_product IS NULL OR standardized_sub_product = ''
    ) AS missing_standardized_sub_products,
    COUNT(*) FILTER (
        WHERE project_scope NOT IN ('Primary', 'Secondary')
    ) AS invalid_scope_values,
    COUNT(*) FILTER (
        WHERE review_required NOT IN ('Yes', 'No')
    ) AS invalid_review_values
FROM raw.product_mapping_staging;

-- ============================================================
-- 8. POPULATE FINAL PRODUCT MAPPING TABLE
-- ============================================================

INSERT INTO analytics.product_mapping (
    product,
    sub_product,
    complaint_count,
    standardized_product,
    standardized_sub_product,
    project_scope,
    mapping_rationale,
    review_required
)
SELECT
    product,
    NULLIF(sub_product, ''),
    complaint_count,
    standardized_product,
    standardized_sub_product,
    project_scope,
    mapping_rationale,
    CASE
        WHEN review_required = 'Yes' THEN TRUE
        WHEN review_required = 'No' THEN FALSE
    END
FROM raw.product_mapping_staging;

-- ============================================================
-- 9. VALIDATE PRODUCT MAPPING
-- ============================================================

SELECT
    COUNT(*) AS total_mappings,
    COUNT(DISTINCT mapping_id) AS unique_mapping_ids,
    COUNT(*) FILTER (WHERE sub_product IS NULL) AS missing_original_sub_products,
    COUNT(*) FILTER (WHERE standardized_product IS NULL) AS missing_standardized_products,
    COUNT(*) FILTER (WHERE standardized_sub_product IS NULL) AS missing_standardized_sub_products,
    COUNT(*) FILTER (WHERE project_scope = 'Primary') AS primary_mappings,
    COUNT(*) FILTER (WHERE project_scope = 'Secondary') AS secondary_mappings,
    COUNT(*) FILTER (WHERE review_required IS TRUE) AS mappings_requiring_review
FROM analytics.product_mapping;

SELECT
    COUNT(*) AS total_complaints,
    COUNT(*) FILTER (WHERE pm.mapping_id IS NOT NULL) AS matched_complaints,
    COUNT(*) FILTER (WHERE pm.mapping_id IS NULL) AS unmatched_complaints,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE pm.mapping_id IS NOT NULL) / COUNT(*),
        2
    ) AS mapping_coverage_percentage
FROM analytics.complaints c
LEFT JOIN analytics.product_mapping pm
    ON c.product = pm.product
    AND c.sub_product IS NOT DISTINCT FROM pm.sub_product;

-- ============================================================
-- END OF IMPORT AND VALIDATION
-- ============================================================
