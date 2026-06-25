-- STG_SALES
-- Purpose: Generic sales ingestion for combined sales exports (invoices, ship-tos)
-- Source: ERP / distributor feeds
-- Expected fields: invoice_id, invoice_date, hcp_id, hco_id, product_code, units, sales_amount, invoice_status, currency, territory_id, raw_payload
-- Load notes: Keep invoice_status to filter returns/voids; currency conversions applied in AGG layer.

-- Sample: aggregate invoice-level revenue
-- SELECT product_code, SUM(sales_amount) AS revenue FROM stg_sales WHERE invoice_status = 'Valid' GROUP BY product_code;
