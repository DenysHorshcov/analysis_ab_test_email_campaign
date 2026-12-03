-- Question: at which step do e-mails change behaviour: visiting the site or buying after the visit?
-- Technique(s): CTEs, COUNT(*) FILTER, differences against the control row.
-- Finding: recipient-to-visit is 18.28% (Mens), 15.14% (Womens), 10.62% (control); visit-to-purchase is
--   6.86%, 5.84% and 5.39%. Most of the change is in the visit step. The data have no events or dates,
--   so this is a three-flag funnel.

WITH funnel AS (
    SELECT
        a.segment,
        COUNT(*)                                  AS recipients,
        COUNT(*) FILTER (WHERE o.visit = 1)       AS visited,
        COUNT(*) FILTER (WHERE o.conversion = 1)  AS purchased
    FROM assignments a
    JOIN outcomes o USING (customer_id)
    GROUP BY a.segment
),
rates AS (
    SELECT *,
           100.0 * visited   / NULLIF(recipients, 0) AS recipient_to_visit,
           100.0 * purchased / NULLIF(visited, 0)    AS visit_to_purchase,
           100.0 * purchased / NULLIF(recipients, 0) AS purchase_per_recipient
    FROM funnel
),
control AS (
    SELECT recipient_to_visit AS c_r2v, visit_to_purchase AS c_v2p, purchase_per_recipient AS c_ppr
    FROM rates
    WHERE segment = 'No E-Mail'
)
SELECT
    r.segment,
    r.recipients,
    r.visited,
    r.purchased,
    ROUND(r.recipient_to_visit, 2)                                      AS recipient_to_visit_pct,
    ROUND(r.visit_to_purchase, 2)                                       AS visit_to_purchase_pct,
    ROUND(r.purchase_per_recipient, 3)                                  AS purchase_per_recipient_pct,
    CASE WHEN r.segment = 'No E-Mail' THEN NULL
         ELSE ROUND(r.recipient_to_visit - c.c_r2v, 2) END             AS visit_step_diff_vs_control_pp,
    CASE WHEN r.segment = 'No E-Mail' THEN NULL
         ELSE ROUND(r.visit_to_purchase - c.c_v2p, 2) END              AS purchase_step_diff_vs_control_pp
FROM rates r
CROSS JOIN control c
ORDER BY CASE r.segment WHEN 'No E-Mail' THEN 0 WHEN 'Mens E-Mail' THEN 1 ELSE 2 END;
