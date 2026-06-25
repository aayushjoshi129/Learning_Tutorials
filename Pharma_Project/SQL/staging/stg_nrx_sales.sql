-- STG_NRX_SALES
-- Purpose: New-prescription level data (first dispensing events)
-- Source: Pharmacy or claims deduped new-prescription extracts
-- Expected fields: nrx_id, patient_id, hcp_id, product_code, first_fill_date, payer_type, raw_payload
-- Load notes: NRx definition depends on brand (first-ever vs first-in-window). Document definition in configs.

-- Sample NRx count
-- SELECT product_code, COUNT(*) AS nrx FROM stg_nrx_sales WHERE first_fill_date BETWEEN '2026-01-01' AND '2026-06-30' GROUP BY product_code;
