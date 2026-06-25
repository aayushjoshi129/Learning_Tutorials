-- AGG_PATIENT_JOURNEY
-- Business purpose: Build patient-level journey metrics (first fill, refills, switches, discontinuation) for adherence and support programs.
-- Sources: AGG_CLAIMS_MONTHLY, STG_PATIENT_DEMOGRAPHICS, STG_PHARMACY_CLAIMS
-- Join keys: patient_id
-- Transformations: compute therapy start, time-to-second-fill, gaps, persistence windows
-- Filtering: exclude patients with incomplete enrollment windows
-- KPIs: time_to_second_fill, persistence_6m, adherence_pdc, churn_flag

-- Sample SQL:
WITH fills AS (
  SELECT patient_id, product_code, fill_date, days_supply,
    ROW_NUMBER() OVER (PARTITION BY patient_id, product_code ORDER BY fill_date) AS fill_rank
  FROM STG_PHARMACY_CLAIMS
)
SELECT
  patient_id,
  product_code,
  MIN(CASE WHEN fill_rank = 1 THEN fill_date END) AS first_fill_date,
  MIN(CASE WHEN fill_rank = 2 THEN fill_date END) AS second_fill_date,
  DATE_DIFF(MIN(CASE WHEN fill_rank = 2 THEN fill_date END), MIN(CASE WHEN fill_rank = 1 THEN fill_date END), DAY) AS days_to_second_fill
FROM fills
GROUP BY patient_id, product_code;

-- PySpark: use window function to rank fills per patient/product and compute timestamps and diffs.
