-- Question: how is the CSV loaded into the model?
-- Technique(s): staging table filled by a client-side COPY (src/load_data.py), then INSERT ... SELECT.
-- Finding: 64,000 rows in each of customers, assignments and outcomes.
INSERT INTO customers
SELECT customer_id, recency, history_segment, history, mens, womens, zip_code, newbie, channel
FROM stg_hillstrom;
INSERT INTO assignments SELECT customer_id, segment FROM stg_hillstrom;
INSERT INTO outcomes    SELECT customer_id, visit, conversion, spend FROM stg_hillstrom;
DROP TABLE stg_hillstrom;
