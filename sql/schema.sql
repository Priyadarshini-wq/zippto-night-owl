-- Zippto Night Owl — Analytical Schema (DuckDB / Standard SQL)
-- All timestamps in cleaned tables are normalized to Asia/Kolkata (IST).

CREATE OR REPLACE TABLE stores AS
SELECT * FROM read_parquet('data/processed/stores_clean.parquet');

CREATE OR REPLACE TABLE riders AS
SELECT * FROM read_parquet('data/processed/riders_clean.parquet');

CREATE OR REPLACE TABLE customers AS
SELECT * FROM read_parquet('data/processed/customers_clean.parquet');

CREATE OR REPLACE TABLE experiment_assignment AS
SELECT * FROM read_parquet('data/processed/experiment_assignment_clean.parquet');

CREATE OR REPLACE TABLE cost_rider_by_hour AS
SELECT * FROM read_parquet('data/processed/cost_rider_by_hour.parquet');

-- Deduplicated, non-test, non-refund orders (DELIVERED + CANCELLED)
CREATE OR REPLACE TABLE orders_all_clean AS
SELECT * FROM read_parquet('data/processed/orders_all_clean.parquet');

-- Delivered, non-test, deduplicated analytical fact table with linked refunds and unit economics.
CREATE OR REPLACE TABLE orders_clean AS
SELECT * FROM read_parquet('data/processed/orders_clean.parquet');

CREATE OR REPLACE TABLE refunds_clean AS
SELECT * FROM read_parquet('data/processed/refunds_clean.parquet');

-- Complete grid includes zero-order store-nights.
CREATE OR REPLACE TABLE store_nights AS
SELECT * FROM read_parquet('data/processed/store_nights.parquet');
