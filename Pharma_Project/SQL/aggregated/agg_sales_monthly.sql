-- AGG_SALES_MONTHLY
-- Business purpose: Monthly sales/prescription aggregates by HCP, brand, and territory for performance tracking.
-- Sources: STG_RX_SALES, STG_NRX_SALES, STG_TRX_SALES, STG_HCP_MASTER, STG_BRICK_UNIVERSE
-- Join keys: sales.hcp_id = hcp.hcp_id; hcp.zip -> zip_to_territory
-- Transformations: standardize brand codes, convert currencies, classify NBRx vs RRx
-- Filtering: exclude invoice_status IN ('Return','Voided')
-- Deduplication: dedupe on invoice_id/claim_id
-- KPIs: TRx, NRx, NBRx, revenue, units

-- Sample SQL:
SELECT
  s.hcp_id,
  h.specialty,
  s.brand,
  EXTRACT(YEAR FROM s.invoice_date) AS year,
  EXTRACT(MONTH FROM s.invoice_date) AS month,
  SUM(s.trx_qty) AS trx,
  SUM(s.nrx_qty) AS nrx,
  SUM(s.sales_amount) AS revenue
FROM STG_RX_SALES s
JOIN STG_HCP_MASTER h ON s.hcp_id = h.hcp_id
WHERE s.invoice_status = 'Valid'
GROUP BY s.hcp_id, h.specialty, s.brand, year, month;

-- PySpark: read sales, filter status, map brand codes, groupBy hcp_id,brand,year,month and sum columns.
