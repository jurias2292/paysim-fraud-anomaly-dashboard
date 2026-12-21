/*
  Purpose: Referential Integrity & Orphan Record Check
  Single-table adaptation: flags transactions with missing sender/recipient IDs,
  or recipient accounts (nameDest) that never appear as a known sender (nameOrig).
*/
WITH known_senders AS (
    SELECT DISTINCT nameOrig
    FROM `data-qa-prep.telecom_qa.transactions`
    WHERE nameOrig IS NOT NULL
)
SELECT 
    t.nameDest AS account_id,
    COUNT(*) AS tx_count,
    SUM(CASE WHEN t.nameOrig IS NULL OR t.nameDest IS NULL THEN 1 ELSE 0 END) AS null_id_rows,
    MIN(t.step) AS earliest_step,
    MAX(t.step) AS latest_step,
    SUM(t.isFraud) AS fraud_tx_count
FROM `data-qa-prep.telecom_qa.transactions` t
LEFT JOIN known_senders s
    ON t.nameDest = s.nameOrig
WHERE s.nameOrig IS NULL
   OR t.nameOrig IS NULL
   OR t.nameDest IS NULL
GROUP BY t.nameDest
ORDER BY tx_count DESC
LIMIT 100;
