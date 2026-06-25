-- STG_POPULATION
-- Purpose: Population-level metrics (zip-level population counts, age bands)
-- Source: Census / public datasets
-- Expected fields: zip, population_total, population_by_age_bands, median_income, urban_rural_flag, raw_payload
-- Load notes: Used for normalizing claims and calculating per-100k rates.

-- Example
-- SELECT zip, population_total FROM stg_population WHERE state = 'NY';
