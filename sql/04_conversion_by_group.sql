-- Question: how do visit and conversion rates differ from the control group?
-- Technique(s): conditional aggregation, CTEs, CROSS JOIN with the control row.
-- Finding: conversion is 1.253% for Mens (+0.681 pp, +118.8%) and 0.884% for Womens (+0.311 pp, +54.3%)
--   against 0.573% in control; visit rates are 18.28%, 15.14% and 10.62%. Point estimates only;
--   intervals and p-values are in notebooks/02_analysis.ipynb.

WITH by_group AS (
    SELECT
        a.segment,
        COUNT(*)                                  AS n,
        COUNT(*) FILTER (WHERE o.visit = 1)       AS visits,
        COUNT(*) FILTER (WHERE o.conversion = 1)  AS buyers
    FROM assignments a
    JOIN outcomes o USING (customer_id)
    GROUP BY a.segment
),
rates AS (
    SELECT *,
           100.0 * visits / NULLIF(n, 0) AS visit_rate,
           100.0 * buyers / NULLIF(n, 0) AS conv_rate
    FROM by_group
),
control AS (  -- taken from the data so that no baseline is hard-coded
    SELECT visit_rate AS c_visit_rate, conv_rate AS c_conv_rate
    FROM rates
    WHERE segment = 'No E-Mail'
)
SELECT
    r.segment,
    r.n,
    r.visits,
    ROUND(r.visit_rate, 2)                                         AS visit_rate_pct,
    r.buyers,
    ROUND(r.conv_rate, 3)                                          AS conversion_rate_pct,
    CASE WHEN r.segment = 'No E-Mail' THEN NULL
         ELSE ROUND(r.conv_rate - c.c_conv_rate, 3) END            AS conv_diff_vs_control_pp,
    CASE WHEN r.segment = 'No E-Mail' THEN NULL
         ELSE ROUND(100.0 * (r.conv_rate - c.c_conv_rate) / NULLIF(c.c_conv_rate, 0), 1) END AS conv_rel_lift_pct,
    CASE WHEN r.segment = 'No E-Mail' THEN NULL
         ELSE ROUND(r.visit_rate - c.c_visit_rate, 2) END          AS visit_diff_vs_control_pp
FROM rates r
CROSS JOIN control c
ORDER BY CASE r.segment WHEN 'No E-Mail' THEN 0 WHEN 'Mens E-Mail' THEN 1 ELSE 2 END;
