-- Question: were the groups alike before the e-mail?
-- Technique(s): pivot by conditional aggregation, window shares, UNION ALL.
-- Finding: category shares differ by at most 0.84 pp (channel = Phone), mean recency by 0.024 months and
--   mean history by 1.95. SMD and chi-square tests are in notebooks/01_eda.ipynb.
--   For binary variables the share of 1 is reported.

WITH base AS (
    SELECT a.segment, c.recency, c.history, c.mens, c.womens, c.newbie,
           c.channel, c.zip_code, c.history_segment
    FROM assignments a
    JOIN customers c USING (customer_id)
),
numeric_part AS (
    SELECT variable, stat,
           ROUND(v_control, 3) AS no_email, ROUND(v_mens, 3) AS mens_email, ROUND(v_womens, 3) AS womens_email,
           ROUND(GREATEST(v_control, v_mens, v_womens) - LEAST(v_control, v_mens, v_womens), 3) AS max_diff,
           'value' AS unit
    FROM (
        SELECT 'recency' AS variable, 'mean' AS stat,
               AVG(recency) FILTER (WHERE segment = 'No E-Mail')     AS v_control,
               AVG(recency) FILTER (WHERE segment = 'Mens E-Mail')   AS v_mens,
               AVG(recency) FILTER (WHERE segment = 'Womens E-Mail') AS v_womens
        FROM base
        UNION ALL
        SELECT 'recency', 'stddev',
               STDDEV(recency) FILTER (WHERE segment = 'No E-Mail'),
               STDDEV(recency) FILTER (WHERE segment = 'Mens E-Mail'),
               STDDEV(recency) FILTER (WHERE segment = 'Womens E-Mail')
        FROM base
        UNION ALL
        SELECT 'history', 'mean',
               AVG(history) FILTER (WHERE segment = 'No E-Mail'),
               AVG(history) FILTER (WHERE segment = 'Mens E-Mail'),
               AVG(history) FILTER (WHERE segment = 'Womens E-Mail')
        FROM base
        UNION ALL
        SELECT 'history', 'stddev',
               STDDEV(history) FILTER (WHERE segment = 'No E-Mail'),
               STDDEV(history) FILTER (WHERE segment = 'Mens E-Mail'),
               STDDEV(history) FILTER (WHERE segment = 'Womens E-Mail')
        FROM base
    ) s
),
long AS (  -- one shape for all categorical variables
    SELECT 'newbie' AS variable, newbie::text AS level, segment FROM base
    UNION ALL SELECT 'channel',         channel,         segment FROM base
    UNION ALL SELECT 'zip_code',        zip_code,        segment FROM base
    UNION ALL SELECT 'history_segment', history_segment, segment FROM base
    UNION ALL SELECT 'mens',            mens::text,      segment FROM base
    UNION ALL SELECT 'womens',          womens::text,    segment FROM base
),
shares AS (  -- share of each level within a group
    SELECT variable, level,
           100.0 * COUNT(*) FILTER (WHERE segment = 'No E-Mail')     / SUM(COUNT(*) FILTER (WHERE segment = 'No E-Mail'))     OVER (PARTITION BY variable) AS v_control,
           100.0 * COUNT(*) FILTER (WHERE segment = 'Mens E-Mail')   / SUM(COUNT(*) FILTER (WHERE segment = 'Mens E-Mail'))   OVER (PARTITION BY variable) AS v_mens,
           100.0 * COUNT(*) FILTER (WHERE segment = 'Womens E-Mail') / SUM(COUNT(*) FILTER (WHERE segment = 'Womens E-Mail')) OVER (PARTITION BY variable) AS v_womens
    FROM long
    GROUP BY variable, level
),
categorical_part AS (
    SELECT variable, level AS stat,
           ROUND(v_control, 2), ROUND(v_mens, 2), ROUND(v_womens, 2),
           ROUND(GREATEST(v_control, v_mens, v_womens) - LEAST(v_control, v_mens, v_womens), 2),
           'pct' AS unit
    FROM shares
    WHERE NOT (variable IN ('mens','womens','newbie') AND level = '0')  -- the 0 share of a binary variable is redundant
)
SELECT * FROM numeric_part
UNION ALL
SELECT * FROM categorical_part
ORDER BY 1, 2;
