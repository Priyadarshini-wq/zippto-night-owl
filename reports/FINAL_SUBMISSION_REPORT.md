# Zippto Night Owl — Final Analysis Report
**India AI Open · Round 2 · Data Analyst (Gen AI)**

## Executive summary
Across 16 complete weeks (3 Aug–22 Nov 2026 IST), the cleaning pipeline retained **316,981 delivered orders**. It removed **3,702 duplicate rows**, excluded **900 test orders** and **8,661 cancelled orders**, and separated **10,005 unique refund rows**. **102,224** raw rows carried UTC timestamps and were converted to IST.

Since launch (28 Sep 2026), night orders (00:00–03:59 IST) represent **16.89%** of delivered volume (29,343 orders). Night repeat rate is **85.72%**, but night contribution margin is **−₹21.52/order** (approximately **−₹6.32 lakh** total), compared with **+₹97.17/order** during the day.

## Answers to the 12 business questions
| # | Question | Verified answer |
|---|---|---|
| 1 | Cleaned delivered orders, all 16 weeks | **316,981** |
| 2 | Net GMV by city since launch | Bengaluru ₹32,123,771.74; Mumbai ₹29,164,027.49; Gurugram ₹17,017,372.66; Hyderabad ₹16,815,852.52 |
| 3 | Night share since launch | **16.89%** (29,343 / 173,726) |
| 4 | AOV, night vs day | **₹475.08** vs **₹575.30** |
| 5 | On-time %, night vs day | **80.31%** vs **66.58%** |
| 6 | CM/order, night vs day | **−₹21.52** vs **+₹97.17** |
| 7 | Worst city night CM/order | **Hyderabad: −₹52.14** |
| 8 | Night repeat rate | **85.72%** (7,687 / 8,968 night customers) |
| 9 | Refund rate, night vs day | **2.72%** vs **1.81%** |
| 10 | Duplicate rows removed | **3,702** |
| 11 | Raw UTC timestamp rows | **102,224** |
| 12 | Night orders per assigned user, free vs control | **0.7467** vs **0.6501**, lift **+14.85%** |

## Unit economics
Net revenue is calculated as **0.22 × (GMV − discount) + delivery fee**. Contribution margin subtracts rider cost, ₹7 packaging per order, and allocated fixed night-store cost of ₹2,300 per enabled store-night.

| City | Night orders | CM/order |
|---|---:|---:|
| Bengaluru | 10,070 | −₹1.77 |
| Mumbai | 8,973 | −₹9.41 |
| Gurugram | 5,239 | −₹50.65 |
| Hyderabad | 5,061 | −₹52.14 |

The complete grid contains 896 enabled store-nights (16 stores × 56 nights); no zero-order store-nights were observed.

## Free-delivery experiment
The intention-to-treat analysis includes all 42,000 assigned users, including zero-order users. Night orders per assigned user increased from 0.6501 in control to 0.7467 in treatment (**+14.85%**, p = 1.64e−10). Night conversion was 21.53% vs 21.18%; the difference was **not statistically significant** (p = 0.377). Weekly frequency lift faded from +36.57% in launch week 1 to −0.03% in week 8, consistent with a novelty effect.

## CFO recommendation
Do not scale blanket free night delivery. Test a ₹499–₹599 minimum-order-value waiver, restore delivery fees where density supports it, and pilot hub consolidation in Gurugram and Hyderabad. Static fee-restoration scenarios estimate Bengaluru at +₹11.49/order and Mumbai at +₹4.26/order, holding volume constant; these are scenarios, not causal forecasts.

## Validation and limitations
- Data-cleaning assertions: **12/12 PASS**.
- SQL vs Pandas cross-validation: **21/21 PASS**.
- Independent automated audit: **8/8 PASS**.
- Daytime spillover is observational and cannot establish causality.
- Static fee-restoration scenarios hold volume constant; test demand response before rollout.


---

# CFO Decision Memo — Zippto Night Owl

## Decision
Do not scale blanket free night delivery. Retain night demand, but redesign economics city by city and test a ₹499–₹599 minimum-order-value waiver rather than a universal fee waiver.

## Evidence
1. Night demand is meaningful and habitual: 29,343 night orders since launch (16.89% of delivered orders); 85.72% of night customers placed at least two night orders.
2. Night unit economics are negative: -₹21.52 contribution margin per night order, versus +₹97.17 for day orders. Night total contribution margin is approximately -₹6.32 lakh.
3. The experiment increased night order frequency by 14.85% (0.7467 vs 0.6501 orders per assigned user), but conversion was not significantly different (21.53% vs 21.18%, p=0.377). The frequency lift decayed from +36.57% in launch week 1 to -0.03% in week 8.

## City action
- Bengaluru: -₹1.77/night order; static ₹25 fee restoration scenario estimates +₹11.49/order.
- Mumbai: -₹9.41/night order; static ₹25 fee restoration scenario estimates +₹4.26/order.
- Gurugram: -₹50.65/night order; consolidate night hubs.
- Hyderabad: -₹52.14/night order; consolidate night hubs.

The fee-restoration estimates hold volume constant; they are scenarios, not causal forecasts. Pilot before rollout.

## Risks and guardrails
- Repricing may reduce conversion or order frequency; measure both alongside contribution margin.
- Fixed night-store cost is material (₹2,300 per enabled store-night); test hub consolidation and a 02:00–04:00 operating window in lower-density cities.
- Refund accounting sensitivity should remain visible: deducting 22% lost margin on refunded night GMV moves estimated night CM to -₹24.36/order; a worst-case 100% loss assumption gives -₹34.44/order.

## Experiment interpretation
Use intention-to-treat: all 42,000 assigned users, including zero-order users. Frequency lift is statistically significant; conversion lift is not. The weekly novelty decay argues against interpreting launch-period uplift as a stable long-term effect.
