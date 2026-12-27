# Data Quality Report

- Raw order rows: 340,249.
- Unique order IDs after deduplication: 336,547.
- Duplicate rows removed: 3,702 (1,133 exact duplicates; 2,569 representation duplicates caused by city spelling/timezone representation differences).
- Raw UTC timestamp rows: 102,224; app timestamps were IST.
- Test orders after deduplication: 900.
- Cancelled orders after deduplication: 8,661.
- Unique refund rows: 10,005; refund rows were reconciled to delivered base orders and treated separately.
- City spellings normalized to four canonical cities.
- Analysis window: 16 complete weeks, 3 Aug–22 Nov 2026 IST.
- Night window: 00:00 inclusive to 04:00 exclusive IST.
- Since launch: 28 Sep 2026 onward.
- 16 night-enabled stores × 56 nights = 896 store-nights; all 896 had at least one order.
- Cleaning audit assertions: 12/12 passed.
