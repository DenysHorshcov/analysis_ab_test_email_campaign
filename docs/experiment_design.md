# Experiment design: e-mail campaign (Hillstrom)

**Goal:** fix the hypotheses, metrics and decision rule for choosing which e-mail to send before testing.

**Status:** fixed before the formal statistical tests, 2026-11-16
**Data:** Hillstrom MineThatData E-Mail Analytics and Data Mining Challenge (2008), `data/raw/`

> **Transparency.** Group sizes and descriptive group means (visit, conversion, spend) had been seen before this document was written. Formal tests, confidence intervals and segment analysis had not been run. The design is therefore not fully blind: metrics and rules follow from the business question and the data structure, not from p-values.

---

## 1. Business question

For customers who bought within the last 12 months: send the **men's** e-mail, the **women's** e-mail or **nothing**, and does the e-mail pay for itself?

## 2. Experiment

| Parameter | Value |
|---|---|
| Unit of randomisation and analysis | customer |
| Groups (`segment`) | `Mens E-Mail`, `Womens E-Mail`, `No E-Mail` (control) |
| Group sizes | 21,307 / 21,387 / 21,306 (64,000 in total) |
| Expected split | 1/3 : 1/3 : 1/3 |
| Observation window | 2 weeks after the e-mail |
| Dates and events | not in the data |

## 3. Hypotheses

All tests are two-sided; the null hypothesis is no difference.

- **H1.** The men's e-mail changes conversion compared with control.
- **H2.** The women's e-mail changes conversion compared with control.
- **H3.** The men's and women's e-mails differ in conversion.

Secondary metrics are evaluated for each hypothesis.

## 4. Metrics

| Role | Metric | Definition | Test |
|---|---|---|---|
| **Primary** | `conversion` | share of customers who bought within 2 weeks | two-proportion z-test, CI of the difference |
| Secondary | `visit` | share of customers who visited the site | two-proportion z-test |
| Secondary | `spend` per customer | mean purchase amount, zeros included | Welch t-test, bootstrap CI, Mann-Whitney as a check |
| Secondary | `spend` per buyer | mean purchase amount where `conversion = 1` | bootstrap CI (small sample, about 578 buyers) |
| Consistency check | `visit` >= `conversion` | no purchase without a visit | descriptive |

The decision rests on the **single primary metric**. Secondary metrics explain the mechanism but cannot rescue the decision.

**There are no guardrail metrics in the data** (unsubscribes, spam complaints, returns), so the harm from sending cannot be measured, only the gain.

## 5. Statistical rules

- **Significance level:** alpha = 0.05, two-sided.
- **Multiple comparisons:** Holm correction (a step-down adjustment that controls the chance of any false positive) across H1 to H3, separately for each metric; Bonferroni is shown for comparison.
- **Intervals:** a 95% confidence interval for every difference.
- **Effect size:** absolute difference (pp) and relative lift (%).
- **Duplicates:** the source has no `customer_id`, and 6,562 rows repeat another row in all values. They are treated as different customers and kept; `customer_id` is added as the row number at load time.
- **Outliers in `spend`:** kept. Large purchases are part of the signal; the skew is handled with bootstrap and a rank-based check.

## 6. Quality checks before the main tests

1. **SRM** (sample ratio mismatch: group sizes that do not match the planned split): chi-square against 1/3 each.
2. **Covariate balance:** `recency`, `history`, `newbie`, `channel`, `zip_code`, `mens`, `womens` should be similar across groups; effect sizes are SMD (standardised mean difference) and Cramér's V (association between two categorical variables, 0 to 1). A difference is a reason to check the data, not to adjust the test.
3. **Logical consistency:** `spend > 0` exactly when `conversion = 1`.
4. **Known spelling issue:** `zip_code` contains `Surburban`, as in the original file. It is kept unchanged.

## 7. Sample size and sensitivity

Based on the control group: n = 21,306, baseline conversion **0.573%** (122 buyers), baseline visit rate **10.6%**. Power 80%. MDE (minimum detectable effect) is the smallest true difference the test is likely to detect.

| Comparison | alpha | MDE |
|---|---|---|
| Conversion: e-mail vs control | 0.05 | **0.22 pp** (about 39% relative) |
| Conversion: e-mail vs control | 0.05/3 | **0.26 pp** (about 45% relative) |
| Conversion: men's vs women's | 0.05/3 | **about 0.32 pp** (base about 0.88%) |
| Visit rate: e-mail vs control | 0.05/3 | about 0.99 pp |
| Spend per customer | 0.05/3 | about $0.36 (d about 0.031) with the control SD; $0.47 with the SD of all customers |

Customers needed per group to detect a conversion uplift over 0.573% (power 80%):

| Uplift | alpha = 0.05 | alpha = 0.05/3 |
|---|---|---|
| +0.2 pp | 26,074 | 34,778 |
| +0.3 pp | 12,377 | 16,509 |
| +0.5 pp | 5,003 | 6,673 |

**Sensitivity.** Conversion is rare (below 1%), so only fairly large effects, roughly a quarter to a half of the baseline, are detected reliably. A non-significant result does not show that there is no effect.

## 8. Segment analysis

Segments: `newbie`, `channel`, `zip_code`, `history_segment`, `recency` bands.

- **Exploratory**; not part of the decision rule.
- Each split reduces the sample, so results are hypotheses for a next test.
- Randomisation supports a causal reading of the e-mail effect, not of the customer attributes.

## 9. Decision rule

An e-mail is worth sending if **both** conditions hold:

1. The conversion uplift against control is positive and **significant after Holm** (alpha = 0.05).
2. The estimated extra revenue per recipient (`spend` of the e-mail group minus control) **exceeds the cost of one e-mail**, `c`.

If both e-mails qualify, choose the one with the higher estimated extra revenue per recipient. If H3 is not significant, treat them as statistically indistinguishable and say that the choice rests on the point estimate. If neither qualifies, do not send.

### Cost assumption

Neither the e-mail cost nor the margin is in the data.

- Extra income is measured as revenue (`spend`), not margin.
- `c` is unknown, so the result is reported as a sensitivity: the break-even `c` equals the estimated extra revenue per recipient.

## 10. Out of scope

- No interim looks or early stopping: the data were complete and are analysed once.
- Metrics and hypotheses do not change after seeing results; anything added later is labelled exploratory.
- Categorical variables are compared with shares, chi-square and Cramér's V, not Pearson correlation on codes.

## 11. Limitations

- Data from 2008; the customer selection process is unknown.
- No dates or events: no dynamics, cohort retention or daily funnel.
- No `customer_id` in the source, no unsubscribes, complaints or returns.
- Conversion is rare, so the test is sensitive only to large effects (section 7).
- E-mail cost and margin are unknown.
