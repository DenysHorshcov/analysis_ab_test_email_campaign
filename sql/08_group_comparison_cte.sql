-- Question: how large are the differences for all three hypotheses (H1, H2, H3)?
-- Technique(s): CTEs and a self-join of the group summary.
-- Finding: conversion differences are +0.681 pp (Mens vs control), +0.311 pp (Womens vs control) and
--   +0.369 pp (Mens vs Womens); spend per recipient differences are +0.7698, +0.4244 and +0.3454.
--   Significance is assessed in Python with a Holm correction.

WITH by_group AS (
    SELECT
        a.segment,
        COUNT(*)                                          AS n,
        100.0 * AVG(o.visit::numeric)                     AS visit_rate,
        100.0 * AVG(o.conversion::numeric)                AS conv_rate,
        AVG(o.spend)                                      AS avg_spend
    FROM assignments a
    JOIN outcomes o USING (customer_id)
    GROUP BY a.segment
),
pairs (comparison, test_segment, base_segment, hypothesis) AS (
    VALUES ('Mens vs control',   'Mens E-Mail',   'No E-Mail',     'H1'),
           ('Womens vs control', 'Womens E-Mail', 'No E-Mail',     'H2'),
           ('Mens vs Womens',    'Mens E-Mail',   'Womens E-Mail', 'H3')
)
SELECT
    p.hypothesis,
    p.comparison,
    ROUND(t.visit_rate - b.visit_rate, 2)                                         AS visit_diff_pp,
    ROUND(100 * (t.visit_rate - b.visit_rate) / NULLIF(b.visit_rate, 0), 1)       AS visit_rel_lift_pct,
    ROUND(t.conv_rate - b.conv_rate, 3)                                           AS conv_diff_pp,
    ROUND(100 * (t.conv_rate - b.conv_rate) / NULLIF(b.conv_rate, 0), 1)          AS conv_rel_lift_pct,
    ROUND(t.avg_spend - b.avg_spend, 4)                                           AS avg_spend_diff,
    ROUND(100 * (t.avg_spend - b.avg_spend) / NULLIF(b.avg_spend, 0), 1)          AS avg_spend_rel_lift_pct
FROM pairs p
JOIN by_group t ON t.segment = p.test_segment
JOIN by_group b ON b.segment = p.base_segment
ORDER BY p.hypothesis;
