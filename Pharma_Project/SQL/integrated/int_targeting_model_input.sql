-- INT_TARGETING_MODEL_INPUT
-- Business objective: Feature-engineered dataset for propensity/targeting model training and scoring.
-- Input AGG tables: AGG_HCP_OMNICHANNEL_SCORE, AGG_SALES_MONTHLY, AGG_CLAIMS_MONTHLY, AGG_DIGITAL_ENGAGEMENT, AGG_SPEND_EFFICIENCY, STG_HCP_MASTER, INT_HCP_360
-- Business assumptions:
--  - Labels (e.g., NBRx within 90 days) are derived from claims/sales and are stable for training windows.
--  - Feature windows (e.g., last 6/12 months) are configurable.
-- Integration logic:
--  - Grain = hcp_id + scoring_date (snapshot_date).
--  - Join demographics, historical prescribing, engagement counts, channel response rates, spend exposure, and compute engineered features like recency, frequency, monetary (RFM), decile ranks, propensity label.
-- Surrogate key strategy:
--  - `model_input_id` = SHA256(CONCAT(hcp_id, '|', snapshot_date)).
-- Grain definition:
--  - One row per HCP per model snapshot date.
-- Refresh frequency:
--  - Weekly or on-demand prior to model retraining and scoring runs.
-- Data quality checks:
--  - Check for null feature rates; impute or flag missing values.
--  - Verify label leakage is prevented by ensuring label window occurs after feature window.
-- Incremental loading strategy:
--  - Append new snapshot rows; update rows for re-scoring when inputs change.

-- Sample SQL (feature assembly simplified):
SELECT
  h.hcp_id,
  CURRENT_DATE() AS snapshot_date,
  h.specialty,
  COALESCE(s.trx_last_6m,0) AS trx_last_6m,
  COALESCE(e.open_rate,0) AS email_open_rate,
  COALESCE(o.omnichannel_score,0) AS omnichannel_score,
  CASE WHEN future.nbrx_within_90d > 0 THEN 1 ELSE 0 END AS label_nbrx_90d
FROM STG_HCP_MASTER h
LEFT JOIN (
  SELECT hcp_id, SUM(trx) AS trx_last_6m FROM AGG_SALES_MONTHLY WHERE invoice_date BETWEEN DATE_SUB(CURRENT_DATE(), INTERVAL 180 DAY) AND CURRENT_DATE() GROUP BY hcp_id
) s ON h.hcp_id = s.hcp_id
LEFT JOIN AGG_EMAIL_ENGAGEMENT e ON h.hcp_id = e.hcp_id
LEFT JOIN AGG_HCP_OMNICHANNEL_SCORE o ON h.hcp_id = o.hcp_id
LEFT JOIN (
  SELECT hcp_id, SUM(nrx) AS nbrx_within_90d FROM AGG_NBRX_MONTHLY WHERE invoice_date BETWEEN CURRENT_DATE() AND DATE_ADD(CURRENT_DATE(), INTERVAL 90 DAY) GROUP BY hcp_id
) future ON h.hcp_id = future.hcp_id;

-- PySpark: assemble features using rolling windows, compute RFM features, decile ranks, persist as parquet/Delta table for model training and scoring.
