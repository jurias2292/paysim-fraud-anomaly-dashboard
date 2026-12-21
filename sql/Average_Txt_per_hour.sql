SELECT
  avg_tx_per_hour,
  COUNT(*) AS sender_count
FROM `data-qa-prep.telecom_qa.sender_activity_features`
GROUP BY avg_tx_per_hour
ORDER BY avg_tx_per_hour;
