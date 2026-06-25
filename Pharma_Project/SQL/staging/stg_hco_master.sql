-- STG_HCO_MASTER
-- Purpose: Healthcare organization (HCO) master (hospitals, clinics)
-- Source: Vendor HCO datasets or internal provider directories
-- Expected fields: hco_id, name, address, city, state, zip, phone, hco_type, affiliated_hcps ARRAY, raw_payload
-- Load notes: Useful to roll-up claims and sales to organization-level accounts.

-- SAMPLE
-- SELECT hco_id, name FROM stg_hco_master WHERE state = 'CA';
