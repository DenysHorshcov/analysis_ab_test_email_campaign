-- Question: how much do customers spend, per recipient and per buyer?
-- Technique(s): AVG with FILTER, PERCENTILE_CONT.
-- Finding: spend per recipient is 1.4226 (Mens), 1.0772 (Womens), 0.6528 (control), while spend per buyer is
--   close (113.53, 121.89, 114.00): the extra revenue comes from more buyers. Spend is heavily skewed
--   (about 99% zeros, Mens median buyer 66.98 against a mean of 113.53), so outliers are kept and
--   rank-based and bootstrap checks follow in Python.

SELECT
    a.segment,
    COUNT(*)                                                              AS n,
    COUNT(*) FILTER (WHERE o.spend > 0)                                   AS buyers,
    ROUND(100.0 * COUNT(*) FILTER (WHERE o.spend = 0) / NULLIF(COUNT(*), 0), 2) AS zero_spend_pct,
    ROUND(SUM(o.spend), 2)                                                AS total_spend,
    ROUND(AVG(o.spend), 4)                                                AS avg_spend_per_customer,
    ROUND(AVG(o.spend) FILTER (WHERE o.spend > 0), 2)                     AS avg_spend_per_buyer,
    ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY o.spend)
           FILTER (WHERE o.spend > 0))::numeric, 2)                       AS median_spend_per_buyer,
    MAX(o.spend)                                                          AS max_spend
FROM assignments a
JOIN outcomes o USING (customer_id)
GROUP BY a.segment
ORDER BY CASE a.segment WHEN 'No E-Mail' THEN 0 WHEN 'Mens E-Mail' THEN 1 ELSE 2 END;
