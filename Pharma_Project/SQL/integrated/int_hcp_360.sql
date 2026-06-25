-- INT_HCP_360
-- Business objective: A single, consolidated physician profile for commercial decisioning and targeting.
-- Input AGG tables: AGG_HCP_CALL_ACTIVITY, AGG_EMAIL_ENGAGEMENT, AGG_EVENT_ATTENDANCE, AGG_DIGITAL_ENGAGEMENT, AGG_SALES_MONTHLY, AGG_HCP_OMNICHANNEL_SCORE
-- Business assumptions:
--  - `hcp_id` is the canonical identifier across sources and exists in `STG_HCP_MASTER`.
--  - Time window for aggregated measures is configurable (default: last 12 months).
-- Integration logic:
--  - One row per `hcp_id` per `snapshot_date` (monthly snapshot by default).
--  - Merge latest demographic fields from `STG_HCP_MASTER` and roll up aggregated metrics from AGG_* tables using the snapshot period.
-- Surrogate key strategy:
--  - `hcp_360_id` = SHA256(CONCAT(hcp_id, '|', DATE(snapshot_date))) or an auto-increment surrogate in the target system.
-- Grain definition:
--  - Grain = (hcp_id, snapshot_date) — represents a physician snapshot for a reporting period.
-- Refresh frequency:
--  - Daily nearline for field ops; weekly for reporting; monthly for executive snapshots.
-- Data quality checks:
--  - 100% of AGG records must map to an `hcp_id` in `STG_HCP_MASTER`.
--  - Null counts for specialty, territory should be below a threshold (e.g., 1%).
--  - Stability checks on `omnichannel_score` distribution vs prior snapshot.
-- Incremental loading strategy:
--  - Upsert by `hcp_id` + `snapshot_date` using `last_modified` or CDC flags from AGG tables.

-- Sample SQL (merge/upsert style, ANSI):
MERGE INTO INT_HCP_360 T
USING (
  SELECT
    h.hcp_id,
    CURRENT_DATE() AS snapshot_date,
    h.npi,
    h.first_name,
    h.last_name,
    h.specialty,
    COALESCE(SUM(c.total_calls),0) AS calls_last_12m,
    COALESCE(SUM(s.trx),0) AS trx_last_12m,
    COALESCE(MAX(o.omnichannel_score),0) AS omnichannel_score
  FROM STG_HCP_MASTER h
  LEFT JOIN AGG_HCP_CALL_ACTIVITY c ON h.hcp_id = c.hcp_id
  LEFT JOIN AGG_SALES_MONTHLY s ON h.hcp_id = s.hcp_id
  LEFT JOIN AGG_HCP_OMNICHANNEL_SCORE o ON h.hcp_id = o.hcp_id
  WHERE c.call_date BETWEEN DATE_SUB(CURRENT_DATE(), INTERVAL 365 DAY) AND CURRENT_DATE()
  GROUP BY h.hcp_id, h.npi, h.first_name, h.last_name, h.specialty
) S
ON (T.hcp_id = S.hcp_id AND T.snapshot_date = S.snapshot_date)
WHEN MATCHED THEN UPDATE SET
  T.npi = S.npi,
  T.first_name = S.first_name,
  T.last_name = S.last_name,
  T.specialty = S.specialty,
  T.calls_last_12m = S.calls_last_12m,
  T.trx_last_12m = S.trx_last_12m,
  T.omnichannel_score = S.omnichannel_score,
  T.last_updated = CURRENT_TIMESTAMP()
WHEN NOT MATCHED THEN INSERT (
  hcp_id, snapshot_date, npi, first_name, last_name, specialty, calls_last_12m, trx_last_12m, omnichannel_score, created_at
) VALUES (
  S.hcp_id, S.snapshot_date, S.npi, S.first_name, S.last_name, S.specialty, S.calls_last_12m, S.trx_last_12m, S.omnichannel_score, CURRENT_TIMESTAMP()
);

-- PySpark outline:
-- Read STG_HCP_MASTER and AGG tables, filter last 12 months, group and join, compute snapshot_date, then write with mode 'merge' or 'overwrite' partitioned by snapshot_date.
