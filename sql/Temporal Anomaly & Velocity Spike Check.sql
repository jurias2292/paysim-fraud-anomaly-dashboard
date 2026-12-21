/*
  Purpose: Temporal Anomaly & Velocity Spike Check (Window Functions)
  Flags transaction types whose volume in a given time step spikes more than 3 standard deviations
  above their rolling 14-step baseline.
*/
WITH step_counts AS (
    SELECT 
        type,
        step,
        COUNT(*) AS step_volume
    FROM `data-qa-prep.telecom_qa.transactions`
    GROUP BY type, step
),
rolling_stats AS (
    SELECT 
        type,
        step,
        step_volume,
        AVG(step_volume * 1.0) OVER (
            PARTITION BY type 
            ORDER BY step 
            ROWS BETWEEN 14 PRECEDING AND 1 PRECEDING
        ) AS rolling_14_avg,
        STDDEV_SAMP(step_volume * 1.0) OVER (
            PARTITION BY type 
            ORDER BY step 
            ROWS BETWEEN 14 PRECEDING AND 1 PRECEDING
        ) AS rolling_14_std
    FROM step_counts
)
SELECT 
    type,
    step,
    step_volume,
    ROUND(rolling_14_avg, 2) AS baseline_avg,
    ROUND((step_volume - rolling_14_avg) / NULLIF(rolling_14_std, 0), 2) AS z_score
FROM rolling_stats
WHERE rolling_14_std > 0 
  AND (step_volume - rolling_14_avg) / rolling_14_std > 3.0
ORDER BY z_score DESC
LIMIT 100;
