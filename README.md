# End-to-End Fraud & Anomaly Detection Dashboard (PaySim)

An end-to-end fraud analytics pipeline built with Google BigQuery (SQL), Python (Isolation Forest & Random Forest), and Power BI, designed to move from raw transaction profiling to an actionable investigator triage queue and account-level drill-through.

## Executive Summary
Using the PaySim synthetic mobile money dataset (~2.5M transactions loaded into BigQuery), this project identifies high-risk sender behavior in a severely imbalanced environment (~0.09% baseline fraud rate). Rather than relying on a single rigid rule, the pipeline combines unsupervised anomaly scoring with supervised probability modeling and surfaces the results in a three-page Power BI dashboard managed with Power BI Project (`.pbip`) version control.

## Why I Built This (Business Context)
In payment, fintech, and telecom environments, fraud teams operate under extreme class imbalance (here, ~0.09% baseline fraud) and high transaction volume. Relying on a single static rule, like flagging only full account zero-outs, leaves blind spots, while handing raw model scores to analysts without prioritization slows down investigations.

I built this project to simulate a full production-style analytics workflow: auditing and engineering features in BigQuery, pairing unsupervised anomaly detection with supervised risk scoring in Python, and translating those signals into an executive overview, a prioritized Power BI triage queue focused on dollar exposure, and a drill-through investigation view for line-item evidence.

## Key Metrics
- **Total Active Senders Evaluated:** 22K
- **High-Priority Flagged Share:** 8.71%
- **Total Flagged Volume:** $3.28B
- **Fraud Catch Rate (Recall):** 0.55

## Dashboard Walkthrough

### 1. Executive Overview
![Executive Overview](Executive_Overview.png)

- Visualizes Total Transaction Volume against Anomaly Score segmented by risk tier (`High Priority, Investigate`, `Medium, Monitor`, `Low, Normal`).
- **Data-Profiling Pivot:** Initial plotting of `avg_tx_per_hour` by `sender_id` produced a flat vertical line at `1.0`. A BigQuery validation check confirmed why: out of ~2.5M senders in `sender_activity_features`, 2,498,517 senders had only a single transaction in a single hour (only 24 had `2.0`). Pivoting the X-axis to the continuous `anomaly_score` revealed clear risk separation as scores cross `0.0` and dollar volume climbs toward $10M.

### 2. Investigator Triage Queue
![Investigator Triage Queue](Investigator_Triage_Queue.png?v=2)

- An operational, slicer-driven worklist filtered to `Anomaly Detected` and `High Risk (≥75%)`, sorted descending by Anomaly Score and displaying Total Volume for immediate exposure prioritization.
- **Key Finding, Why Multi-Signal Detection Matters:** Out of 207 flagged high-risk accounts, 191 experienced a zero-out event (`newbalanceOrig = 0`, red diamond). However, the remaining 16 accounts at the top of the queue showed `0` zero-out events (green circle) while still transferring $10,000,000 (PaySim's single-transfer cap). A rule-based system checking only for zero-outs would have missed these partial drains; combining volume, Isolation Forest anomaly scoring, and Random Forest probability successfully flags and ranks them at the top.

### 3. Account Transaction History (Drill-Through)
![Account Transaction History](Account_Transaction_History.png)

- Connected to the **Investigator Triage Queue** via a dedicated drill-through button (**View Account History**) and a one-to-many (`1:*`) data model relationship between `scored_risk_queue[sender_id]` and the filtered `raw_transactions[nameOrig]` table.
- **Top KPI Cards:** Displays the selected Account ID, Anomaly Score (4 decimal precision), Fraud Risk Probability (formatted as a percentage), Total Transactions, Total Volume, and Zero-Out Events.
- **Transaction Volume by Hour Step:** A column chart plotting transaction amounts across PaySim hourly time steps to make sudden spikes and $10M cap hits immediately visible.
- **Transaction Detail Log:** Shows granular, line-item transaction evidence (`Step`, `Transaction Type`, `Amount`, `Starting Balance`, `Ending Balance`, `Recipient Account`, and `Fraud Flag` with icon-only conditional formatting: green checkmark for legitimate `0`, red X for confirmed fraud `1`).
- **Account Risk & Activity Summary:** Pairs account-level model context (`Risk Tier`, `Fraud Risk Level`, `Anomaly Status`, `Active Hours`, and `Avg Tx / Hour`) directly below the transaction log so investigators can verify why a multi-signal model flagged an account alongside its historical ground-truth outcome.

## Tech Stack & Pipeline Architecture
1. **Data Storage & Feature Engineering:** Google BigQuery (`data-qa-prep.telecom_qa`) for SQL profiling, sender-level aggregation, and `SAFE_DIVIDE` validation checks.
2. **Modeling & Scoring:** Python for unsupervised Isolation Forest (`anomaly_score` / `anomaly_flag`) paired with a supervised Random Forest classifier (`fraud_risk_prob`).
3. **Visualization & Triage:** Power BI Desktop for KPI summary cards, risk-tier scatter analysis, conditional formatting, slicer-driven case prioritization, and account-level drill-through.
4. **Version Control:** Git & GitHub Desktop using the **Power BI Project (`.pbip`)** format (`Fraud Analysis.Report` and `Fraud Analysis.SemanticModel`), keeping report layouts, relationships, and DAX definitions in readable text files with a `.gitignore` excluding local cache and binary `.pbix` artifacts.
