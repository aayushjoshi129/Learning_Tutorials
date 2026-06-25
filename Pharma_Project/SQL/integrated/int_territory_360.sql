-- INT_TERRITORY_360
-- Business objective: Territory-level performance mart for sales ops and commercial excellence.
-- Input AGG tables: AGG_TERRITORY_PERFORMANCE (if present), AGG_SALES_MONTHLY, AGG_SPEND_EFFICIENCY, AGG_HCP_CALL_ACTIVITY, AGG_HCP_OMNICHANNEL_SCORE, STG_BRICK_UNIVERSE, STG_ZIP_TO_TERRITORY
-- Business assumptions:
--  - Territory definitions are time-effective; brick mappings include history for realignments.
--  - Sales targets are provided from external planning systems and ingested to STG_SPEND_SALESFORCE or configs.
-- Integration logic:
--  - Grain = territory_id + month (year-month) for time-series analysis.
--  - Aggregate HCP-level metrics to territory by mapping HCP -> territory via most recent `STG_HCP_MASTER.territory_id` or ZIP->territory join for patients/sales.
-- Surrogate key strategy:
--  - `territory_month_id` = CONCAT(territory_id,'|',year,'|',month) or auto-generated.
-- Refresh frequency:
--  - Daily for nearline KPIs; weekly for planning cycles.
-- Data quality checks:
--  - Territory rollup totals (TRx, spend) reconcile to source totals within a tolerance.
--  - Check for HCPs without assigned territory; report and route to territory assignment process.
-- Incremental loading strategy:
--  - Partitioned by year-month; incremental loads insert or upsert partitions for the month being updated.

-- Sample SQL:
SELECT
  t.territory_id,
  s.year,
  s.month,
  SUM(s.trx) AS trx_total,
  SUM(s.revenue) AS revenue_total,
  SUM(sp.total_spend) AS spend_total,
  SAFE_DIVIDE(SUM(sp.total_spend), GREATEST(SUM(s.trx),1)) AS cost_per_trx,
  AVG(h.avg_call_duration) AS avg_call_duration
FROM AGG_SALES_MONTHLY s
LEFT JOIN (
  -- pre-aggregated spend by territory-month
  SELECT brand, territory_id, EXTRACT(YEAR FROM start_date) AS year, EXTRACT(MONTH FROM start_date) AS month, SUM(amount) AS total_spend
  FROM STG_SPEND_SALESFORCE GROUP BY brand, territory_id, year, month
) sp ON s.brand = sp.brand AND s.year = sp.year AND s.month = sp.month
LEFT JOIN (
  SELECT hcp_id, brand, year, month, total_calls, avg_call_duration FROM AGG_HCP_CALL_ACTIVITY
) h ON s.hcp_id = h.hcp_id AND s.year = h.year AND s.month = h.month
LEFT JOIN STG_ZIP_TO_TERRITORY t ON s.hcp_id = t.hcp_id
GROUP BY t.territory_id, s.year, s.month;

-- PySpark: group AGG_SALES_MONTHLY by territory (via HCP mapping), join to spend and call activity, compute KPIs and write partitioned by year/month.
