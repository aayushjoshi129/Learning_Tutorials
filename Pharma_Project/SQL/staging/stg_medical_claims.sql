-- STG_MEDICAL_CLAIMS
-- Purpose: Medical claims for diagnosis, procedures, and provider linkage
-- Source: Payer / claims vendors
-- Expected fields: claim_id, patient_id, provider_id, hcp_id (if mapped), diagnosis_codes, procedure_codes, claim_date, claim_amount, payer, raw_payload
-- Load notes: Sensitive patient fields must be anonymized; store mapping keys in secure store.

-- Example: join to patient demographics
-- SELECT m.claim_id, p.age, p.gender FROM stg_medical_claims m JOIN stg_patient_demographics p ON m.patient_id = p.patient_id WHERE m.claim_date >= '2026-01-01';
