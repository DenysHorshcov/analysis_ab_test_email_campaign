-- Question: does every customer appear in all three tables, in every direction?
-- Technique(s): anti-join (LEFT JOIN ... IS NULL), ARRAY_AGG for example ids.
-- Finding: 0 orphan rows in all 6 directions.

WITH orphans AS (
    SELECT 'customers without assignment' AS issue, c.customer_id
    FROM customers c LEFT JOIN assignments a USING (customer_id) WHERE a.customer_id IS NULL
    UNION ALL
    SELECT 'customers without outcome', c.customer_id
    FROM customers c LEFT JOIN outcomes o USING (customer_id) WHERE o.customer_id IS NULL
    UNION ALL
    SELECT 'assignments without customer', a.customer_id
    FROM assignments a LEFT JOIN customers c USING (customer_id) WHERE c.customer_id IS NULL
    UNION ALL
    SELECT 'outcomes without customer', o.customer_id
    FROM outcomes o LEFT JOIN customers c USING (customer_id) WHERE c.customer_id IS NULL
    UNION ALL
    SELECT 'assignments without outcome', a.customer_id
    FROM assignments a LEFT JOIN outcomes o USING (customer_id) WHERE o.customer_id IS NULL
    UNION ALL
    SELECT 'outcomes without assignment', o.customer_id
    FROM outcomes o LEFT JOIN assignments a USING (customer_id) WHERE a.customer_id IS NULL
),
issues (issue) AS (
    VALUES ('customers without assignment'), ('customers without outcome'),
           ('assignments without customer'), ('outcomes without customer'),
           ('assignments without outcome'),  ('outcomes without assignment')
)
SELECT
    i.issue,
    COUNT(o.customer_id)                                             AS found,
    0                                                                AS expected,
    CASE WHEN COUNT(o.customer_id) = 0 THEN 'OK' ELSE 'FAIL' END     AS status,
    COALESCE((ARRAY_AGG(o.customer_id ORDER BY o.customer_id) FILTER (WHERE o.customer_id IS NOT NULL))[1:5], '{}') AS example_ids
FROM issues i
LEFT JOIN orphans o USING (issue)
GROUP BY i.issue
ORDER BY i.issue;
