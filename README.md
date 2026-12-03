# E-mail Campaign A/B Test: Men's vs Women's vs No E-mail

## Project Background
A retailer sent one of two e-mail campaigns (men's or women's merchandise) to customers who had bought within the last 12 months, and kept a third group without e-mail as a control. This project answers the marketing question: **which e-mail should be sent, and does it pay for itself?**

The data come from a randomised experiment with 64,000 customers (about one third per group) observed for two weeks. Hypotheses, metrics and the decision rule were written down before the formal tests ([experiment design](docs/experiment_design.md)).

Insights are provided on the following areas:

- **Campaign effect:** change in conversion, visits and revenue per recipient against the control group.
- **Where the lift comes from:** more visitors, more buyers or larger purchases.
- **Customer segments:** whether the effect differs between groups of customers (exploratory).
- **Experiment quality:** sample ratio mismatch, covariate balance and simulations of the testing procedure.

**Tools:** PostgreSQL (analytical SQL), Python (pandas, SciPy, statsmodels, NumPy), Power BI.

## Data Structure
The source is one flat CSV with 12 columns. It is loaded into three tables:

```mermaid
erDiagram
    customers ||--|| assignments : "customer_id"
    customers ||--|| outcomes : "customer_id"
    customers {
        int customer_id PK
        smallint recency
        text history_segment
        numeric history
        smallint mens
        smallint womens
        text zip_code
        smallint newbie
        text channel
    }
    assignments {
        int customer_id PK, FK
        text segment
    }
    outcomes {
        int customer_id PK, FK
        smallint visit
        smallint conversion
        numeric spend
    }
```

The source has no customer id, so `customer_id` is the row number in the CSV. All 35 [data quality checks](sql/02_data_quality.sql) pass.

## Executive Summary
### Overview of Findings

- **Both e-mails raise conversion.** Against 0.573% in the control group, the men's e-mail adds **+0.681 pp** (95% CI 0.500 to 0.861; Holm p = 4.6e-13) and the women's e-mail **+0.311 pp** (95% CI 0.150 to 0.472; Holm p = 3.1e-4).
- **The men's e-mail is the stronger one:** +0.369 pp over the women's e-mail (95% CI 0.174 to 0.564; Holm p = 3.1e-4).
- **Revenue per recipient rises** by $0.77 with the men's e-mail (95% CI $0.49 to $1.06) and by $0.42 with the women's e-mail (95% CI $0.17 to $0.68).
- **The gain comes from more buyers, not bigger baskets:** no change in spend per buyer was detected.
- **The experiment can be trusted:** group sizes match an equal split (SRM p = 0.90) and the largest standardised mean difference between groups is 0.008.

![Experiment result](images/dashboard_result.png)
*Figure 1. Dashboard, result page: conversion uplift of both e-mails and net revenue per 1,000 e-mails across e-mail costs.*

| Group | Recipients | Visit rate | Conversion | Revenue per recipient |
|---|---|---|---|---|
| No e-mail (control) | 21,306 | 10.62% | 0.573% | $0.65 |
| Men's e-mail | 21,307 | 18.28% | 1.253% | $1.42 |
| Women's e-mail | 21,387 | 15.14% | 0.884% | $1.08 |

### Where the Lift Comes From
- E-mails mainly bring people to the site: the visit rate rises from 10.62% to 18.28% (men's) and 15.14% (women's).
- Visit-to-purchase conversion moves much less: from 5.39% to 6.86% and 5.84%.
- Spend per buyer is $113.53 (men's), $121.89 (women's) and $114.00 (control). All three bootstrap intervals for the differences include zero. Who buys depends on the e-mail, so this comparison is descriptive rather than causal.
- 99.10% of customers spent nothing, so mean revenue is checked with a Welch test, a bootstrap interval and a Mann-Whitney test.

![Where the lift comes from](images/dashboard_drivers.png)
*Figure 2. Dashboard, drivers page: funnel per group, and revenue per recipient split into share of buyers and revenue per buyer.*

### Customer Segments (exploratory)
- The men's e-mail converts better than the women's e-mail, and the women's better than control, in all 11 values of recency band, channel, area type and new or existing customer.
- The women's e-mail looks weaker for existing customers: +0.09 pp against +0.53 pp for new customers.
- These are **hypotheses for a next test**: intervals are not adjusted for multiple comparisons, differences between segments were not tested, and segments do not enter the decision.

![Segments](images/dashboard_segments.png)
*Figure 3. Dashboard, segments page (exploratory): conversion uplift for existing and new customers and by past spend, with 95% intervals.*

### Experiment Quality
- **Sample ratio mismatch:** chi-square = 0.2025, df = 2, p = 0.90.
- **Balance:** no pre-campaign attribute separates the groups (largest |SMD| 0.0076, largest Cramér's V 0.0101).
- **Sensitivity:** with about 21,300 customers per group, the smallest detectable conversion uplift is 0.22 to 0.26 pp (power 80%). Smaller effects could be missed.

![Experiment quality](images/dashboard_quality.png)
*Figure 4. Dashboard, quality page: sample ratio mismatch and covariate balance.*

### Can the Testing Procedure Be Trusted?
The [simulations notebook](notebooks/03_simulations.ipynb) uses **synthetic data only**; just the baseline rates and group size come from the experiment. None of these numbers describe real customers.

- 1,000 A/A tests give 5.7% false positives, consistent with the 5% level.
- Peeking with early stopping raises false winners to 23.9% with 20 looks.
- With 20 metrics and no true effect, 63.6% of experiments have a false finding without correction and 4.6% with Holm.
- Simulated power agrees with the formula within 1.1 pp.

![Peeking](images/sim_peeking.png)
*Figure 5. Synthetic data: the more often a test is checked for early stopping, the more false winners it produces.*

![Multiple comparisons](images/sim_multiple_comparisons.png)
*Figure 6. Synthetic data: false significant results among 20 metrics, without correction and with Holm.*

## Recommendations
1. **Send the men's e-mail** if one e-mail costs less than $0.77, the estimated extra revenue per recipient. At an assumed cost of $0.10 this is about $670 net revenue per 1,000 recipients (95% CI $388 to $958).
2. **Check the cost and margin before rollout.** The figures are revenue, not profit, and the data contain neither the e-mail cost nor the margin.
3. **Test the women's e-mail on new and existing customers separately**, with a design sized for the difference between the two effects.
4. **Add guardrail metrics to the next experiment** (unsubscribes, spam complaints, returns), so that the harm from sending can be measured too.
5. **Fix the horizon and the primary metric in advance**, and apply a multiple-comparison correction.

## Experiment Design
| Item | Choice |
|---|---|
| Unit of randomisation and analysis | customer |
| Hypotheses | H1 men's vs control, H2 women's vs control, H3 men's vs women's (two-sided) |
| Primary metric | conversion |
| Secondary metrics | visit, spend per customer, spend per buyer |
| Significance | alpha = 0.05, Holm correction across the three comparisons |
| Decision rule | send if the conversion uplift is significant and extra revenue per recipient exceeds the e-mail cost |

Group sizes and descriptive means had been seen before the design was written, so it is not fully blind. Details are in [docs/experiment_design.md](docs/experiment_design.md).

## How It Was Done
### SQL
| Query | Question | Techniques |
|---|---|---|
| [02_data_quality](sql/02_data_quality.sql) | Are the data complete and consistent? | `UNION ALL`, anti-join, `FILTER`, `jsonb_each` |
| [03_srm_group_sizes](sql/03_srm_group_sizes.sql) | Is the split even? | window `SUM() OVER ()` |
| [04_conversion_by_group](sql/04_conversion_by_group.sql) | How do rates differ from control? | conditional aggregation, CTEs |
| [05_spend_by_group](sql/05_spend_by_group.sql) | How much do customers spend? | `PERCENTILE_CONT`, `FILTER` |
| [06_segments](sql/06_segments.sql) | Does the pattern hold in segments? | `UNION ALL`, `CASE`, small-sample flag |
| [07_window_functions](sql/07_window_functions.sql) | How concentrated is spend? | `RANK`, `PERCENT_RANK`, `NTILE` |
| [08_group_comparison_cte](sql/08_group_comparison_cte.sql) | How large are the H1 to H3 differences? | CTEs, self-join |
| [09_balance_check](sql/09_balance_check.sql) | Were the groups alike? | pivot by conditional aggregation |
| [10_funnel_visit_to_purchase](sql/10_funnel_visit_to_purchase.sql) | At which step does behaviour change? | CTEs, `COUNT(*) FILTER` |
| [anti_join_check](sql/anti_join_check.sql) | Is every customer in all tables? | `LEFT JOIN ... IS NULL` |
| [join_duplicates_trap](sql/join_duplicates_trap.sql) | What does a one-to-many join do to revenue? | aggregate before join |
| [top_n_per_group](sql/top_n_per_group.sql) | Who are the largest buyers? | `ROW_NUMBER() OVER (PARTITION BY ...)` |

**Example 1: spend concentration with window functions** ([07](sql/07_window_functions.sql))

```sql
SELECT
    segment,
    customer_id,
    spend,
    NTILE(4) OVER (PARTITION BY segment ORDER BY spend DESC) AS spend_quartile,
    spend / SUM(spend) OVER (PARTITION BY segment)           AS share_of_group_spend
FROM buyers
```

Result: the top quarter of buyers brings 55.7% to 60.7% of group revenue, the bottom quarter 6.2% to 6.6%.

**Example 2: the one-to-many join trap** ([join_duplicates_trap](sql/join_duplicates_trap.sql), with a simulated two-message e-mail log)

| Variant | Rows after join | Total spend | Buyers |
|---|---|---|---|
| Naive join (wrong) | 128,000 | 134,516.26 | 1,156 |
| Aggregate before join | 64,000 | 67,258.13 | 578 |
| Reference (`outcomes` only) | 64,000 | 67,258.13 | 578 |

### Python
- [01_eda](notebooks/01_eda.ipynb): SRM and balance checks.
- [02_analysis](notebooks/02_analysis.ipynb): z-tests, Welch, bootstrap, Mann-Whitney, Holm and Bonferroni, sample size and MDE, break-even cost.
- [03_simulations](notebooks/03_simulations.ipynb): A/A tests, peeking, multiple comparisons, power, SRM detection.
- Test functions are in [src/ab_stats.py](src/ab_stats.py), covered by [pytest tests](tests/).

### Power BI
[powerbi/ab_test.pbip](powerbi/ab_test.pbip) is a five-page report (result, drivers, segments, quality, details) saved as a Power BI Project, so the model and DAX measures are readable text files. The first four pages are shown above, and all five can be viewed without Power BI in the [PDF export](powerbi/ab_test.pdf).

![Test details](images/dashboard_details.png)
*Figure 7. Dashboard, details page: every comparison with its interval, method and Holm p-value, plus a metric dictionary.*

## Limitations
- The data are from 2008, and how customers were selected is unknown.
- There are no dates or events: no dynamics, retention or daily funnel.
- Conversion is below 1%, so only fairly large effects are detected reliably.
- Segment analysis is exploratory.
- E-mail cost and margin are assumptions; there are no unsubscribe or complaint data.
- Simulations use synthetic data.

## Reproduce
Requirements: Python 3.12, PostgreSQL 16 (local or Docker), Power BI Desktop for the report.

1. Download the dataset and save it as `data/raw/email_hillstrom.csv`.
2. Create the environment: `python -m venv .venv`, activate it, then `pip install -r requirements.txt`.
3. Copy `.env.example` to `.env` and set `DATABASE_URI`.
4. Optional database in Docker: `docker compose up -d` (host port 5433, user and database as in `docker-compose.yml`).
5. Run:

```bash
python src/load_data.py          # create the schema and load the CSV
python src/run_queries.py        # run the SQL and save results/*.csv
python -m pytest tests           # test the statistical functions
python src/load_report_tables.py # load Python results for Power BI
```

6. Run the notebooks in order (`01`, `02`, `03`).
7. Open `powerbi/ab_test.pbip`, set the parameters `PgServer` and `PgDatabase` if needed, sign in with your PostgreSQL user and press **Refresh**.

## Data & Licenses
Kevin Hillstrom, *MineThatData E-Mail Analytics and Data Mining Challenge* (2008), published on the [MineThatData blog](https://blog.minethatdata.com/2008/03/minethatdata-e-mail-analytics-and-data.html). The dataset is not redistributed in this repository; check the source for terms of use.

## Use of AI Tools
Claude Code (Anthropic) was used as a development assistant for SQL, Python, the Power BI project and the project texts.
