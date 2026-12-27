# AI Judgment

## Where AI helped
- Drafted repeatable cleaning, metric, experiment and reporting code.
- Helped structure the SQL/Pandas cross-validation and CFO-facing interpretation.
- Accelerated documentation and dashboard scaffolding.

## Checks performed
- 12/12 data-cleaning assertions passed.
- 21/21 SQL-versus-Pandas metric checks passed.
- Independent audit suite: 8/8 tests passed.
- Experiment denominator includes all 42,000 randomized users, including users with zero orders.

## Where automation can mislead
A simple timestamp parser can mix UTC and IST. The pipeline applies the UTC-to-IST conversion only to the 102,224 legacy POS rows identified as UTC, then deduplicates on normalized order identity. Refund rows are handled separately and linked to their delivered base orders to avoid double-counting.
