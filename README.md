# 🦉 Zippto Night Owl
**India AI Open · Round 2 · Data Analyst (Gen AI)**

**Question:** Are late-night grocery orders making or losing money?

This repository contains a public Streamlit decision dashboard and aggregated, non-customer-level analysis outputs. The raw competition dataset and customer/order-level data are deliberately not published.

## Key findings
- 316,981 cleaned delivered orders across the 16-week period.
- Since launch (28 Sep 2026), 29,343 night orders represent 16.89% of delivered volume.
- Night contribution margin: **−₹21.52/order**; day contribution margin: **+₹97.17/order**.
- Night repeat rate: **85.72%**.
- Free delivery increased night orders per assigned user by **14.85%**, but conversion lift was not statistically significant (p = 0.377).

## Live dashboard
The live dashboard is available at https://zippto-night-owl-wekgx9cspxfsj4rmangtae.streamlit.app/. The Streamlit app entry point is `app.py`.

### Deploy on Streamlit Community Cloud
1. Sign in at https://share.streamlit.io/ using the GitHub account that owns this repository.
2. Select **Create app**.
3. Repository: `Priyadarshini-wq/zippto-night-owl`
4. Branch: `main`
5. Main file path: `app.py`
6. Deploy. No secrets are required.

## Public project files
- `app.py`: interactive dashboard with business overview, city economics, experiment interpretation, methodology, and aggregated CSV downloads.
- `reports/business_answers.csv`: all 12 business answers.
- `reports/CFO_memo.md`: decision memo.
- `reports/data_quality_report.md`: data-cleaning summary.
- `reports/AI_judgment.md`: AI use and validation notes.
- `reports/validation.md`: validation summary.
- `requirements.txt`: dashboard dependencies.

## Main findings
| Metric | Night | Day |
|---|---:|---:|
| AOV | ₹475.08 | ₹575.30 |
| On-time delivery | 80.31% | 66.58% |
| Refund rate | 2.72% | 1.81% |
| Contribution margin / order | −₹21.52 | +₹97.17 |

## City-level night contribution margin
| City | Night CM / order |
|---|---:|
| Bengaluru | −₹1.77 |
| Mumbai | −₹9.41 |
| Gurugram | −₹50.65 |
| Hyderabad | −₹52.14 |

## Definitions
- Night = 00:00 inclusive to 04:00 exclusive, IST.
- Since launch = 28 Sep 2026 onwards.
- Analysis uses cleaned, delivered, non-test orders.
- Experiment results use intention-to-treat over all 42,000 assigned users, including users with zero orders.

## Validation
The local analysis package was independently audited: 12/12 cleaning assertions, 21/21 SQL-versus-Pandas checks, and 8/8 independent audit tests passed.

## Privacy
No raw CSV dataset, customer-level data, processed order rows, database files, or credentials are published in this repository.


## Final submission links
- **Live dashboard:** https://zippto-night-owl-wekgx9cspxfsj4rmangtae.streamlit.app/
- **Final report (12 business answers + CFO memo):** [reports/FINAL_SUBMISSION_REPORT.md](reports/FINAL_SUBMISSION_REPORT.md)
- **One-page CFO memo:** [reports/CFO_memo.md](reports/CFO_memo.md)
- **12 answers with their SQL, explanations and interpretations:** [reports/business_answers.csv](reports/business_answers.csv)
- **SQL source:** [sql/business_questions.sql](sql/business_questions.sql), [sql/data_quality_checks.sql](sql/data_quality_checks.sql), [sql/experiment_analysis.sql](sql/experiment_analysis.sql), [sql/schema.sql](sql/schema.sql)

The public repository excludes raw competition data and customer/order-level records. Reproduction of the analysis requires the authorized raw dataset locally; see the project instructions and SQL README.
