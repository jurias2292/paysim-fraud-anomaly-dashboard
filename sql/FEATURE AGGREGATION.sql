--FEATURE AGGREGATION: Roll up raw logs per sender account for ML & BI
CREATE OR REPLACE TABLE `data-qa-prep.telecom_qa.sender_activity_features` AS
SELECT
    nameOrig AS sender_id,
    COUNT(*) AS tx_count,
    COUNT(DISTINCT step) AS active_hours,
    ROUND(SAFE_DIVIDE(COUNT(*), GREATEST(COUNT(DISTINCT step), 1)), 2) AS avg_tx_per_hour,
    ROUND(SUM(amount), 2) AS total_volume,
    ROUND(MAX(amount), 2) AS max_single_tx,
    -- Flag accounts that drained their entire balance (classic takeover/abuse behavior)
    SUM(CASE WHEN oldbalanceOrg > 0 AND newbalanceOrig = 0 THEN 1 ELSE 0 END) AS zero_out_events,
    MAX(isFraud) AS confirmed_fraud_label
FROM `data-qa-prep.telecom_qa.transactions`
WHERE amount > 0
GROUP BY nameOrig;
