-- AGG_HCP_CALL_ACTIVITY
-- Business purpose: Aggregated view of field call activity by HCP and time window to measure coverage and frequency.
-- Source tables: STG_VEEVA_CALLS, STG_HCP_MASTER, STG_REGION_MAPPING
-- Join keys: stg_veeva_calls.hcp_id = stg_hcp_master.hcp_id; hcp.territory_id = region.territory_id
-- Transformation logic: normalize call types, compute duration, extract date parts, tag brand(s) discussed, compute outcomes
-- Filtering logic: include only status='Completed', call_end_ts IS NOT NULL
-- Deduplication rules: dedupe on (source_id, call_id) keeping latest load timestamp
-- KPIs: total_calls, unique_hcps_contacted, calls_per_hcp, avg_call_duration, coverage_rate

-- Sample SQL (ANSI SQL / BigQuery style):
-- CREATE OR REPLACE TABLE AGG_HCP_CALL_ACTIVITY AS
SELECT
  c.hcp_id,
  h.specialty,
  c.brand,
  DATE(c.call_date) AS call_date,
  EXTRACT(YEAR FROM c.call_date) AS year,
  EXTRACT(MONTH FROM c.call_date) AS month,
  COUNT(1) AS total_calls,
  COUNT(DISTINCT c.rep_id) AS unique_reps,
  COUNT(DISTINCT c.hcp_id) OVER () AS unique_hcps_contacted,
  AVG(c.call_duration_minutes) AS avg_call_duration
FROM (
  SELECT * EXCEPT (rn) FROM (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY source_id,call_id ORDER BY load_audit.loaded_at DESC) rn
    FROM STG_VEEVA_CALLS
    WHERE status = 'Completed'
  ) WHERE rn = 1
) c
JOIN STG_HCP_MASTER h ON c.hcp_id = h.hcp_id
GROUP BY c.hcp_id, h.specialty, c.brand, DATE(c.call_date), EXTRACT(YEAR FROM c.call_date), EXTRACT(MONTH FROM c.call_date);

-- Sample PySpark
-- calls = spark.table('STG_VEEVA_CALLS').filter(col('status')=='Completed')
-- calls = calls.dropDuplicates(['source_id','call_id'])
-- hcp = spark.table('STG_HCP_MASTER')
-- agg = calls.join(hcp, 'hcp_id').withColumn('call_date', to_date('call_date'))
-- agg = agg.groupBy('hcp_id','brand','call_date').agg(count('*').alias('total_calls'), avg('call_duration_minutes').alias('avg_call_duration'))
-- agg.write.saveAsTable('AGG_HCP_CALL_ACTIVITY')
