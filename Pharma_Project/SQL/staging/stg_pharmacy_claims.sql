-- STG_PHARMACY_CLAIMS
-- Purpose: Pharmacy claims with NDC, fill patterns, copay data
-- Source: PBM / claims vendors
-- Expected fields: claim_id, patient_id, hcp_id, ndc_code, product_code, fill_date, days_supply, paid_amount, payer_type, raw_payload
-- Load notes: Map NDC to product_code using product master; compute days_supply windows for adherence.

-- Sample adherence calc source
-- SELECT patient_id, product_code, SUM(days_supply) AS total_days FROM stg_pharmacy_claims GROUP BY patient_id, product_code;
