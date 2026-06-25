-- AGG_CLAIMS_MONTHLY
-- Business purpose: Patient-level and aggregated claims metrics to measure real-world utilization and persistence.
-- Sources: STG_PHARMACY_CLAIMS, STG_MEDICAL_CLAIMS, STG_PATIENT_DEMOGRAPHICS
-- Join keys: claim.patient_id = patient.patient_id; claim.hcp_id -> hcp_master
-- Transformations: compute first_fill_date, refill_counts, days_supply, PDC/MPR, therapy gaps
-- Filtering: exclude claims without product mapping or invalid dates
-- Deduplication: dedupe on claim_id
-- KPIs: new_patients, refill_rate, days_supply_sum, adherence_pct (PDC)

-- Sample SQL:
WITH first_fill AS (
  SELECT patient_id, product_code, MIN(fill_date) AS first_fill_date
  FROM STG_PHARMACY_CLAIMS
  GROUP BY patient_id, product_code
)
SELECT
  c.product_code,
  EXTRACT(YEAR FROM c.fill_date) AS year,
  EXTRACT(MONTH FROM c.fill_date) AS month,
  COUNT(DISTINCT CASE WHEN c.fill_date = f.first_fill_date THEN c.patient_id END) AS new_patients,
  SUM(c.days_supply) AS total_days_supply
FROM STG_PHARMACY_CLAIMS c
LEFT JOIN first_fill f ON c.patient_id = f.patient_id AND c.product_code = f.product_code
GROUP BY c.product_code, year, month;

-- PySpark: use window functions to compute first_fill and then aggregate per month.
