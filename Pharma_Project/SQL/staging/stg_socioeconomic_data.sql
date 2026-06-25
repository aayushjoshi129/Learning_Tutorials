-- STG_SOCIOECONOMIC_DATA
-- Purpose: Socioeconomic indicators by geography (zip/tract) used for segmentation
-- Source: Public datasets (ACS), purchased vendors
-- Expected fields: zip, median_income, unemployment_rate, education_pct_college, deprivation_index, raw_payload
-- Load notes: Join to patient or HCP zip to enrich targeting and potential modeling.

-- Sample usage
-- SELECT zip, median_income FROM stg_socioeconomic_data WHERE deprivation_index > 0.6;
