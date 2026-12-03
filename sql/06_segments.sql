-- Question: does the pattern hold across customer segments? (exploratory)
-- Technique(s): long format with UNION ALL, CASE banding, a small-sample flag.
-- Finding: in all 11 segment values the conversion order is Mens > Womens > control (33 rows = 11 values
--   x 3 groups; smallest cell 2,577 customers, 18 to 148 buyers). New customers convert at 0.374% in
--   control, 1.114% with Mens and 0.901% with Womens. Hypotheses for a next test, not conclusions.

WITH base AS (
    SELECT
        a.segment,
        CASE WHEN c.newbie = 1 THEN 'new' ELSE 'existing' END                    AS newbie,
        c.channel,
        c.zip_code,
        CASE WHEN c.recency <= 3 THEN '1) 1-3'
             WHEN c.recency <= 6 THEN '2) 4-6'
             ELSE '3) 7-12' END                                                  AS recency_band,
        o.conversion,
        o.spend
    FROM assignments a
    JOIN customers c USING (customer_id)
    JOIN outcomes  o USING (customer_id)
),
long AS (  -- one shape so that every dimension is aggregated the same way
    SELECT 'newbie'       AS dimension, newbie       AS value, segment, conversion, spend FROM base
    UNION ALL SELECT 'channel',      channel,      segment, conversion, spend FROM base
    UNION ALL SELECT 'zip_code',     zip_code,     segment, conversion, spend FROM base
    UNION ALL SELECT 'recency_band', recency_band, segment, conversion, spend FROM base
)
SELECT
    dimension,
    value,
    segment,
    COUNT(*)                                                      AS n,
    SUM(conversion)                                               AS buyers,
    ROUND(100.0 * SUM(conversion) / NULLIF(COUNT(*), 0), 3)       AS conversion_rate_pct,
    ROUND(AVG(spend), 3)                                          AS avg_spend,
    CASE WHEN COUNT(*) < 500 THEN 'UNRELIABLE (n<500)' ELSE 'ok' END AS reliability
FROM long
GROUP BY dimension, value, segment
ORDER BY dimension, value,
         CASE segment WHEN 'No E-Mail' THEN 0 WHEN 'Mens E-Mail' THEN 1 ELSE 2 END;
