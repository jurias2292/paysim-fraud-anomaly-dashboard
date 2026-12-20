--Check nulls, duplicates, and negative amounts before modeling
SELECT
    COUNT(*) AS total_rows,
    COUNTIF(nameOrig IS NULL OR amount IS NULL OR step IS NULL) AS null_critical_fields,
    COUNTIF(amount < 0) AS negative_amounts,
    ROUND(SAFE_DIVIDE(SUM(isFraud), COUNT(*)) * 100, 4) AS fraud_rate_pct
FROM `data-qa-prep.telecom_qa.transactions`;
