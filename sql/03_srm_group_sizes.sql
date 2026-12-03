-- Question: are customers split evenly between the three groups?
-- Technique(s): GROUP BY, window SUM() OVER ().
-- Finding: 21,307 Mens / 21,306 control / 21,387 Womens (33.29% / 33.29% / 33.42%); the largest deviation
--   from one third is 0.08 pp. The chi-square test is in notebooks/01_eda.ipynb.

SELECT
    segment,
    COUNT(*)                                                        AS n,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)              AS share_pct,
    ROUND(SUM(COUNT(*)) OVER ()::numeric / 3, 1)                    AS expected_n,
    COUNT(*) - ROUND(SUM(COUNT(*)) OVER ()::numeric / 3, 1)         AS diff,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER () - 100.0 / 3, 2)  AS diff_pp_from_one_third
FROM assignments
GROUP BY segment
ORDER BY segment;
