-- AGG_SPEND_EFFICIENCY
-- Business purpose: Allocate spend to channels/territories and compute cost-per-engagement and cost-per-prescription for ROI analysis.
-- Sources: STG_SPEND_SALESFORCE, STG_DIGITAL_SPEND, STG_SPEAKER_PROGRAM_SPEND, AGG_SALES_MONTHLY, AGG_HCP_CALL_ACTIVITY
-- Join keys: spend.program_id -> campaign_id; territory_id
-- Transformation logic: allocate shared spend using allocation rules (pro rata by attendees or reach), normalize currency, map to month
-- KPIs: spend_by_channel, cost_per_engagement, cost_per_trx, roi, incremental_lift_estimate

-- Sample SQL (simplified):
SELECT
  s.brand,
  s.channel,
  EXTRACT(YEAR FROM s.start_date) AS year,
  EXTRACT(MONTH FROM s.start_date) AS month,
  SUM(s.amount) AS total_spend,
  SAFE_DIVIDE(SUM(s.amount), GREATEST(SUM(e.engagements),1)) AS cost_per_engagement,
  SAFE_DIVIDE(SUM(s.amount), GREATEST(SUM(sales.trx),1)) AS cost_per_trx
FROM (
  SELECT * FROM STG_SPEND_SALESFORCE
  UNION ALL SELECT * FROM STG_DIGITAL_SPEND
  UNION ALL SELECT * FROM STG_SPEAKER_PROGRAM_SPEND
) s
LEFT JOIN AGG_DIGITAL_ENGAGEMENT e ON s.campaign_id = e.campaign_id
LEFT JOIN AGG_SALES_MONTHLY sales ON s.brand = sales.brand AND EXTRACT(YEAR FROM s.start_date) = sales.year AND EXTRACT(MONTH FROM s.start_date) = sales.month
GROUP BY s.brand, s.channel, year, month;

-- PySpark: join spend to engagement and sales aggregates; perform allocations and compute KPIs.
