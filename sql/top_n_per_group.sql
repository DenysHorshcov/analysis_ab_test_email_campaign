-- Question: who are the 10 largest buyers in each group?
-- Technique(s): ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...) with customer_id as a tie-breaker.
-- Finding: the maximum, 499.00, occurs 2 times in control, 6 in Mens and 4 in Womens, hence the
--   tie-breaker. The top 30 span all 3 channels and 6 of the 7 history segments.

WITH ranked AS (
    SELECT
        a.segment,
        o.customer_id,
        o.spend,
        c.channel,
        c.history_segment,
        ROW_NUMBER() OVER (PARTITION BY a.segment ORDER BY o.spend DESC, o.customer_id) AS rn
    FROM assignments a
    JOIN outcomes  o USING (customer_id)
    JOIN customers c USING (customer_id)
    WHERE o.spend > 0
)
SELECT segment, rn AS rank_in_group, customer_id, spend, channel, history_segment
FROM ranked
WHERE rn <= 10
ORDER BY CASE segment WHEN 'No E-Mail' THEN 0 WHEN 'Mens E-Mail' THEN 1 ELSE 2 END, rn;
