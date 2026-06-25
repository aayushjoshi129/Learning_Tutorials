-- STG_COUNTRY_MAPPING
-- Purpose: Country-level mapping and currency/locale info
-- Source: Internal global mappings
-- Expected fields: country_code, country_name, currency, timezone, locale, raw_payload
-- Load notes: Useful for multi-country rollups and currency normalization.

-- Example
-- SELECT country_code, currency FROM stg_country_mapping;
