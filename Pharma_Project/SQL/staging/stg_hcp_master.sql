-- STG_HCP_MASTER
-- Purpose: HCP reference master from vendor (NPI, specialties, addresses, affiliations)
-- Source: IQVIA / internal HCP master
-- Expected fields: hcp_id, npi, first_name, last_name, specialty, specialty_code, address_line1, city, state, zip, phone, email, hco_id, taxonomy, practice_name, territory_id, last_updated_ts, raw_payload
-- Load notes: HCP master is the single source of truth for identity mapping across systems. Keep previous versions for lineage.

-- Important: Implement near-real-time updates and soft-delete handling.

-- Sample query
-- SELECT hcp_id, specialty, city, state FROM stg_hcp_master WHERE specialty LIKE '%Pulmonology%';
