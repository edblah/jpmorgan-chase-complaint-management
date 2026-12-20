/*
Project: JPMorgan Chase Consumer Banking Complaint Management
Purpose: Create the PostgreSQL database, schemas, and core tables.
Source: CFPB Consumer Complaint Database.
Note: Independent portfolio project using public data.
*/

-- ============================================================
-- 1. CREATE DATABASE
-- ============================================================

-- Run this script while connected to the default "postgres"
-- database. The database must not already exist.

CREATE DATABASE jpmorgan_complaints;

\connect jpmorgan_complaints

-- ============================================================
-- 2. CREATE SCHEMAS
-- ============================================================

CREATE SCHEMA raw;
CREATE SCHEMA analytics;

-- ============================================================
-- 3. RAW COMPLAINT STAGING TABLE
-- ============================================================

-- Preserve imported CSV values as text before type conversion.

CREATE TABLE raw.cfpb_complaints_staging (
    date_received TEXT,
    product TEXT,
    sub_product TEXT,
    issue TEXT,
    sub_issue TEXT,
    company_public_response TEXT,
    company TEXT,
    state TEXT,
    zip_code TEXT,
    tags TEXT,
    submitted_via TEXT,
    date_sent_to_company TEXT,
    company_response_to_consumer TEXT,
    timely_response TEXT,
    complaint_id TEXT
);

-- ============================================================
-- 4. ANALYTICS COMPLAINT TABLE
-- ============================================================

-- Store validated complaint data using appropriate data types.

CREATE TABLE analytics.complaints (
    complaint_id BIGINT PRIMARY KEY,
    date_received TIMESTAMPTZ NOT NULL,
    product TEXT NOT NULL,
    sub_product TEXT,
    issue TEXT NOT NULL,
    sub_issue TEXT,
    company_public_response TEXT,
    company TEXT NOT NULL,
    state TEXT,
    zip_code TEXT,
    tags TEXT,
    submitted_via TEXT NOT NULL,
    date_sent_to_company TIMESTAMPTZ NOT NULL,
    company_response_to_consumer TEXT,
    timely_response BOOLEAN NOT NULL
);

-- ============================================================
-- 5. RAW PRODUCT MAPPING STAGING TABLE
-- ============================================================

CREATE TABLE raw.product_mapping_staging (
    product TEXT,
    sub_product TEXT,
    complaint_count INTEGER,
    standardized_product TEXT,
    standardized_sub_product TEXT,
    project_scope TEXT,
    mapping_rationale TEXT,
    review_required TEXT
);

-- ============================================================
-- 6. ANALYTICS PRODUCT MAPPING TABLE
-- ============================================================

-- mapping_id provides a unique identifier.
-- Original sub_product is nullable to preserve unmapped
-- or blank source sub-product values.

CREATE TABLE analytics.product_mapping (
    mapping_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product TEXT NOT NULL,
    sub_product TEXT,
    complaint_count INTEGER NOT NULL,
    standardized_product TEXT NOT NULL,
    standardized_sub_product TEXT NOT NULL,
    project_scope TEXT NOT NULL
        CHECK (project_scope IN ('Primary', 'Secondary')),
    mapping_rationale TEXT,
    review_required BOOLEAN NOT NULL
);

-- ============================================================
-- END OF DATABASE SETUP
-- ============================================================
