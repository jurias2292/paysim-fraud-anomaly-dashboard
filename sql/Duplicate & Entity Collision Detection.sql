/*
  Purpose: Duplicate & Entity Collision Detection (Mule Account / Fan-In Check)
  Identifies recipient accounts (nameDest) receiving transactions from multiple distinct senders (nameOrig).
  Uses `step` (hourly time bucket) for first_seen / last_seen if you don't have a timestamp column.
*/
WITH entity_clusters AS (
    SELECT 
        nameDest,
        COUNT(DISTINCT nameOrig) AS linked_sender_count,
        COUNT(*) AS total_tx_count,
        ROUND(SUM(amount), 2) AS total_amount_received,
        SUM(isFraud) AS fraud_tx_count,
        -- Limited to 10 sample senders to avoid exceeding BigQuery's string size limit on massive accounts
        STRING_AGG(DISTINCT nameOrig, ', ' LIMIT 10) AS sample_senders,
        MIN(step) AS first_seen_step,
        MAX(step) AS last_seen_step
    FROM `data-qa-prep.telecom_qa.transactions`
    WHERE nameDest IS NOT NULL
    GROUP BY nameDest
)
SELECT *
FROM entity_clusters
WHERE linked_sender_count > 1
ORDER BY linked_sender_count DESC
LIMIT 100;
