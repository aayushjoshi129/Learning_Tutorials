-- STG_RX_SALES
-- Purpose: Pharmacy (retail) prescription sales/raw claims for Rx volumes
-- Source: Pharmacy partners / wholesaler sales
-- Expected fields: record_id, claim_id, patient_id, hcp_id, pharmacy_id, product_code, fill_date, days_supply, quantity, sales_amount, payer_type, raw_payload
-- Load notes: Map product_code to brand catalog; keep patient_id hashed/anonymized where required.

-- Sample: TRx by product
-- SELECT product_code, COUNT(DISTINCT claim_id) AS trx, SUM(sales_amount) AS revenue FROM stg_rx_sales GROUP BY product_code;
