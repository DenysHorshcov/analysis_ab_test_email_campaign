-- Question: what happens to revenue when a join meets several rows per customer?
-- Technique(s): aggregate-before-join compared with a naive join and a DISTINCT workaround.
-- Finding: the naive join doubles revenue (134,516.26 instead of 67,258.13) and buyers (1,156 instead
--   of 578); aggregating first restores the true totals. The two-rows-per-customer e-mail log is
--   simulated in a CTE; nothing is written to the database.

WITH email_log AS (   -- simulated log with two messages per customer
    SELECT c.customer_id, s.touch_no
    FROM customers c
    CROSS JOIN generate_series(1, 2) AS s(touch_no)
),
naive AS (            -- wrong on purpose: each outcome row is repeated per log row
    SELECT COUNT(*) AS rows_after_join,
           SUM(o.spend) AS total_spend,
           SUM(o.conversion) AS buyers
    FROM email_log l
    JOIN outcomes o USING (customer_id)
),
distinct_hack AS (    -- correct only while customer_id is part of DISTINCT
    SELECT COUNT(*) AS rows_after_join, SUM(spend) AS total_spend, SUM(conversion) AS buyers
    FROM (SELECT DISTINCT o.customer_id, o.spend, o.conversion
          FROM email_log l JOIN outcomes o USING (customer_id)) d
),
fixed AS (            -- fix: bring the log to one row per customer before joining
    SELECT COUNT(*) AS rows_after_join,
           SUM(o.spend) AS total_spend,
           SUM(o.conversion) AS buyers
    FROM (SELECT customer_id, COUNT(*) AS messages FROM email_log GROUP BY customer_id) l
    JOIN outcomes o USING (customer_id)
),
truth AS (            -- reference taken straight from outcomes
    SELECT COUNT(*) AS rows_after_join, SUM(spend) AS total_spend, SUM(conversion) AS buyers FROM outcomes
)
SELECT 'naive JOIN (wrong)'            AS variant, * FROM naive
UNION ALL SELECT 'DISTINCT workaround',     * FROM distinct_hack
UNION ALL SELECT 'aggregate before JOIN',   * FROM fixed
UNION ALL SELECT 'truth (outcomes only)',   * FROM truth;
