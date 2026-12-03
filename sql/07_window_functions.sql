-- Question: how concentrated is spend among buyers in each group?
-- Technique(s): RANK, PERCENT_RANK, NTILE(4), SUM() OVER (PARTITION BY ...).
-- Finding: the top quarter of buyers brings 55.7% to 60.7% of group spend, the bottom quarter 6.2% to 6.6%.
--   Windows cover buyers only, because ranks over about 99% zeros carry no information; NTILE splits by
--   count, so equal amounts can fall into different quartiles.

WITH buyers AS (
    SELECT a.segment, o.customer_id, o.spend
    FROM assignments a
    JOIN outcomes o USING (customer_id)
    WHERE o.spend > 0
),
ranked AS (
    SELECT
        segment,
        customer_id,
        spend,
        RANK()         OVER w                                   AS spend_rank,
        PERCENT_RANK() OVER w                                   AS pct_rank,
        NTILE(4)       OVER w                                   AS spend_quartile,   -- 1 = highest spend
        spend / SUM(spend) OVER (PARTITION BY segment)          AS share_of_group_spend,
        SUM(spend) OVER (PARTITION BY segment)                  AS group_spend,
        SUM(spend) OVER ()                                      AS all_spend
    FROM buyers
    WINDOW w AS (PARTITION BY segment ORDER BY spend DESC)
)
SELECT
    segment,
    spend_quartile,
    COUNT(*)                                          AS buyers,
    MIN(spend_rank)                                   AS best_rank,
    MIN(spend)                                        AS min_spend,
    MAX(spend)                                        AS max_spend,
    ROUND(SUM(spend), 2)                              AS quartile_spend,
    ROUND(100 * SUM(share_of_group_spend), 1)         AS pct_of_group_spend,
    ROUND(100 * SUM(spend) / MAX(all_spend), 1)       AS pct_of_all_spend
FROM ranked
GROUP BY segment, spend_quartile
ORDER BY CASE segment WHEN 'No E-Mail' THEN 0 WHEN 'Mens E-Mail' THEN 1 ELSE 2 END, spend_quartile;
