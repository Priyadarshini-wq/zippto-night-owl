# Zippto Night Owl
### Late-night grocery delivery profitability and growth analysis

India AI Open — Round 2 project.

This repository contains the analysis code, SQL, tests, aggregated non-customer-level results, and the interactive Streamlit dashboard for the question: **Are late-night orders making or losing money?**

## Key findings
- 316,981 cleaned delivered orders across the 16-week analysis period.
- Night orders (00:00–03:59 IST) are 16.89% of delivered orders since launch.
- Night contribution margin is **-₹21.52 per order**, versus **+₹97.17** for day orders.
- Night repeat rate is **85.72%**.
- The free-delivery experiment increased night order frequency by **14.85%**, while conversion lift was not statistically significant.

## Run the dashboard
Python 3.12 recommended.

```bash
pip install -r requirements.txt
streamlit run dashboard/app.py
```

The public dashboard uses only aggregated, non-PII files in `reports/`. The raw competition dataset and row-level processed tables are intentionally excluded from this public repository.

## Repository contents
- `dashboard/`: Streamlit dashboard
- `src/`: cleaning, metrics, unit economics, experiment analysis and report pipeline
- `sql/`: SQL analysis and data-quality queries
- `tests/`: automated audit tests
- `reports/`: aggregated outputs, validation, CFO memo and final report
- `notebooks/`: reproducible analysis notebooks (outputs cleared for privacy)

## Metric definitions
- Night: order time from 00:00 inclusive to 04:00 exclusive, IST.
- Since launch: 28 September 2026 onwards.
- Contribution margin: net revenue after discounts plus delivery fee, less rider, packaging and allocated night-store costs.
- Experiment analysis: intention-to-treat denominator includes all 42,000 assigned users, including users with zero orders.

## Validation
The independent audit suite passes **8/8 tests**; the SQL/Pandas metric validation passes **21/21 checks**.

## Privacy and data handling
The raw source dataset, customer-level tables, processed row-level data, local databases, caches and compiled files are not published. Aggregated report outputs are retained for public review.
