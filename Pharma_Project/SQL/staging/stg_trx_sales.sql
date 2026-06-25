-- STG_TRX_SALES
-- Purpose: Transactional sales details for TRx calculation (repeat fills)
-- Source: Pharmacy/Distributor transactional extracts
-- Expected fields: trx_id, claim_id, hcp_id, product_code, fill_date, quantity, days_supply, sales_amount, pharmacy_id, raw_payload
-- Load notes: Keep fill_date normalized. Ensure linkage keys to `STG_HCP_MASTER` and `STG_PATIENT_DEMOGRAPHICS` where possible.

-- Example TRx aggregation
-- SELECT product_code, YEAR(fill_date) AS year, MONTH(fill_date) AS month, COUNT(trx_id) AS trx FROM stg_trx_sales GROUP BY product_code, YEAR(fill_date), MONTH(fill_date);
