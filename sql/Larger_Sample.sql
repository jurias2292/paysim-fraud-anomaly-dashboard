-- Export a fast, realistic sample: ALL confirmed fraud senders + 20,000 normal senders
(
  SELECT *
  FROM `data-qa-prep.telecom_qa.sender_activity_features`
  WHERE confirmed_fraud_label = 1
)
UNION ALL
(
  SELECT *
  FROM `data-qa-prep.telecom_qa.sender_activity_features`
  WHERE confirmed_fraud_label = 0
  ORDER BY FARM_FINGERPRINT(sender_id)
  LIMIT 20000
);
