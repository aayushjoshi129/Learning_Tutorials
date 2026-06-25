-- STG_REGION_MAPPING
-- Purpose: Region / country / commercial alignment mapping
-- Source: Internal HR / commercial definitions
-- Expected fields: region_id, region_name, country, effective_start_date, effective_end_date, raw_payload
-- Load notes: Keep history for org changes; used in territory rollups.

-- Example
-- SELECT region_id, region_name FROM stg_region_mapping WHERE country = 'US';
