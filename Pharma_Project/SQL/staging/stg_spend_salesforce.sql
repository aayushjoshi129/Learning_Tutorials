-- STG_SPEND_SALESFORCE
-- Purpose: SalesForce-driven spend and budget records (promotional allowances, event budgets)
-- Source: Salesforce / internal expense uploads
-- Expected fields: spend_id, program_id, amount, currency, start_date, end_date, cost_category, territory_id, brand, raw_payload
-- Load notes: Map spend to months and territories; normalize currency to USD in AGG layer.

-- Sample allocation query
-- SELECT territory_id, SUM(amount) AS total_spend FROM stg_spend_salesforce WHERE brand = 'Trelegy' GROUP BY territory_id;
