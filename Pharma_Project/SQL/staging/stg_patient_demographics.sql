-- STG_PATIENT_DEMOGRAPHICS
-- Purpose: Patient-level demographic data (age, gender, zip, payer)
-- Source: Claims vendor / EHR extracts
-- Expected fields: patient_id (hashed), birth_year, gender, zip, race, payer_type, enrollment_status, raw_payload
-- Load notes: Patient_id must be anonymized/hashed to comply with PHI rules. Never store direct identifiers in staging.

-- Example join to claims
-- SELECT p.patient_id, m.claim_id, m.fill_date FROM stg_patient_demographics p JOIN stg_pharmacy_claims m ON p.patient_id = m.patient_id;
