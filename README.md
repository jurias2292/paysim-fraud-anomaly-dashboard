# End-to-End Fraud & Anomaly Detection Dashboard (PaySim)

An end-to-end fraud analytics pipeline built with **Google BigQuery (SQL)**, **Python (Isolation Forest & Random Forest)**, and **Power BI**, designed to move from raw transaction profiling to an actionable investigator triage queue.

## Executive Summary
Using the PaySim synthetic mobile money dataset (~2.5M transactions loaded into BigQuery), this project identifies high-risk sender behavior in a severely imbalanced environment (~0.09% baseline fraud rate). Rather than relying on a single rigid rule, the pipeline combines unsupervised anomaly scoring with supervised probability modeling and surfaces the results in a two-page Power BI dashboard.

## Why I Built This (Business Context)
In payment, fintech, and telecom environments, fraud teams operate under extreme class imbalance (here, ~0.09% baseline fraud) and high transaction volume. Relying on a single static rule—like flagging only full account zero-outs—leaves blind spots, while handing raw model scores to analysts without prioritization slows down investigations. 

I built this project to simulate a full production-style analytics workflow: auditing and engineering features in **BigQuery**, pairing unsupervised anomaly detection with supervised risk scoring in **Python**, and translating those signals into an executive overview and prioritized **Power BI** triage queue focused on dollar exposure.

### Key Metrics
* **Total Active Senders Evaluated:** 22K
* **High-Priority Flagged Share:** 8.71%
* **Total Flagged Volume:** $3.28B
* **Fraud Catch Rate (Recall):** 0.55

---

## Dashboard Walkthrough

### 1. Executive Overview
![Executive Overview](Executive_Overview.png)
* Visualizes **Total Transaction Volume** against **Anomaly Score** segmented by risk tier (`High Priority - Investigate`, `Medium - Monitor`, `Low - Normal`).
* **Data-Profiling Pivot:** Initial plotting of `avg_tx_per_hour` by `sender_id` produced a flat vertical line at `1.0`. A BigQuery validation check confirmed why: out of ~2.5M senders in `sender_activity_features`, **2,498,517** senders had only a single transaction in a single hour (only **24** had `2.0`). Pivoting the X-axis to the continuous `anomaly_score` revealed clear risk separation as scores cross `0.0` and dollar volume climbs toward `$10M`.

### 2. Investigator Triage Queue
![Investigator Triage Queue](Investigator_Triage_Queue.png)
* An operational, slicer-driven worklist filtered to **Anomaly Detected** and **High Risk (≥75%)**, sorted descending by **Anomaly Score** and displaying **Total Volume** for immediate exposure prioritization.
* **Key Finding — Why Multi-Signal Detection Matters:** Out of **207** flagged high-risk accounts, **191** experienced a zero-out event (`newbalanceOrig = 0`, red diamond). However, the remaining **16** accounts at the top of the queue showed `0` zero-out events (green circle) while still transferring **$10,000,000** (PaySim's single-transfer cap). A rule-based system checking only for zero-outs would have missed these partial drains; combining volume, Isolation Forest anomaly scoring, and Random Forest probability successfully flags and ranks them at the top.

---

## Tech Stack & Pipeline Architecture
1. **Data Storage & Feature Engineering:** Google BigQuery (`data-qa-prep.telecom_qa`) — SQL profiling, sender-level aggregation, and `SAFE_DIVIDE` validation checks.
2. **Modeling & Scoring:** Python — Unsupervised **Isolation Forest** (`anomaly_score` / `anomaly_flag`) paired with a supervised **Random Forest** classifier (`fraud_risk_prob`).
3. **Visualization & Triage:** Power BI Desktop — KPI summary cards, risk-tier scatter analysis, conditional formatting, and slicer-driven case prioritization.
