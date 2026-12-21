/*
  Purpose: Data quality and fraud summary check on the telecom transactions table.
  Checks row volume, unique senders/recipients, null/invalid amounts, and overall fraud rate.
*/
SELECT 
    COUNT(*) AS total_rows,
    COUNT(DISTINCT nameOrig) AS distinct_senders,
    COUNT(DISTINCT nameDest) AS distinct_recipients,
    SUM(CASE WHEN nameOrig IS NULL THEN 1 ELSE 0 END) AS null_senders, -- Check for missing sender IDs
    ROUND(100.0 * SUM(CASE WHEN amount IS NULL OR amount <= 0 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0), 4) AS pct_zero_or_null_amount,
    SUM(isFraud) AS total_fraud_rows,
    ROUND(100.0 * SUM(isFraud) / NULLIF(COUNT(*), 0), 4) AS fraud_rate_pct -- Percentage of total rows flagged as fraud
FROM `data-qa-prep.telecom_qa.transactions`;
