-- INT_PATIENT_360
-- Business objective: Patient-level longitudinal view to support adherence programs and outcomes analytics.
-- Input AGG tables: AGG_CLAIMS_MONTHLY, AGG_PATIENT_JOURNEY, STG_PATIENT_DEMOGRAPHICS, STG_MEDICAL_CLAIMS
-- Business assumptions:
--  - Patient identifiers are hashed and stable within the environment.
--  - Enrollment windows for measurement periods are known and available.
-- Integration logic:
--  - Grain = patient_id + product_code + snapshot_date (monthly snapshot)
--  - Include demographic attributes, first_fill_date, persistence flags, PDC/MPR, and linked HCP(s).
-- Surrogate key strategy:
--  - `patient_360_id` = SHA256(CONCAT(patient_id, '|', product_code, '|', snapshot_date)).
-- Refresh frequency:
--  - Weekly for patient outreach programs; monthly for cohorts and executive summaries.
-- Data quality checks:
--  - Verify hashed patient_id uniqueness and no direct PHI present.
--  - Check enrollment coverage for cohort windows.
-- Incremental loading strategy:
--  - Partition by snapshot_date and upsert patient rows changed since last run.

-- Sample SQL:
SELECT
  p.patient_id,
  p.birth_year,
  p.gender,
  pj.product_code,
  pj.first_fill_date,
  pj.second_fill_date,
  CASE WHEN pj.second_fill_date IS NULL THEN 0 ELSE 1 END AS progressed_to_second_fill,
  pj.days_to_second_fill,
  c.pdc_6m AS pdc_6m
FROM STG_PATIENT_DEMOGRAPHICS p
LEFT JOIN AGG_PATIENT_JOURNEY pj ON p.patient_id = pj.patient_id
LEFT JOIN AGG_CLAIMS_MONTHLY c ON p.patient_id = c.patient_id AND pj.product_code = c.product_code;

-- PySpark: join patient demographics to patient journey and claims aggregates, compute snapshot, and write partitioned by snapshot_date.
