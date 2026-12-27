# SQL queries — Zippto Night Owl

This folder contains the DuckDB SQL source used for the 12 business answers, data-quality checks, schema loading, and experiment analysis.

## Files
- `schema.sql`: loads the cleaned analytical tables from local Parquet outputs.
- `business_questions.sql`: Q1–Q12, including the zero-order store-night fixed-cost allocation and intention-to-treat experiment denominator.
- `data_quality_checks.sql`: post-cleaning integrity and reconciliation checks.
- `experiment_analysis.sql`: randomization balance, ITT outcomes, and weekly novelty analysis.

## Run locally
The raw competition dataset and processed customer/order-level data are intentionally not committed to this public repository. After placing the authorized raw files under `data/raw/`, run the project cleaning pipeline to create `data/processed/`, then execute these SQL files in DuckDB. See the root README for the workflow.

**Definitions:** Night is 00:00 inclusive to 04:00 exclusive IST. Since launch begins 28 Sep 2026 00:00 IST. The experiment uses all assigned users, including users with zero orders.
