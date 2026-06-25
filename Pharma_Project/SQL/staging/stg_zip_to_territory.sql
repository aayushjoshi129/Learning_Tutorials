-- STG_ZIP_TO_TERRITORY
-- Purpose: Mapping of ZIP codes to commercial territory and brick identifiers
-- Source: Internal territory mapping files
-- Expected fields: zip, state, territory_id, brick_id, region_id, assigned_rep_id, effective_start_date, effective_end_date, raw_payload
-- Load notes: Maintain history for territory realignments.

-- Example: resolve territory for a claim
-- SELECT t.territory_id FROM stg_zip_to_territory t JOIN stg_pharmacy_claims c ON t.zip = c.patient_zip WHERE c.fill_date BETWEEN t.effective_start_date AND t.effective_end_date;
