# SQL Implementations and PySpark Examples

This document contains concise SQL and PySpark snippets for key AGG and INT tables. Use these as starting points when implementing pipelines in your environment.

1) AGG_HCP_CALL_ACTIVITY
- Purpose: measure field call coverage and frequency
- SQL (BigQuery/Hive style):
  ```sql
  SELECT hcp_id, brand, DATE(call_date) AS call_date, COUNT(*) AS total_calls
  FROM (
    SELECT * FROM STG_VEEVA_CALLS
    WHERE status = 'Completed'
  ) c
  GROUP BY hcp_id, brand, DATE(call_date);
  ```
- PySpark:
  ```python
  calls = spark.table('STG_VEEVA_CALLS').filter(col('status')=='Completed')
  calls = calls.dropDuplicates(['source_id','call_id'])
  agg = calls.groupBy('hcp_id','brand',to_date('call_date').alias('call_date')).count().withColumnRenamed('count','total_calls')
  ```

2) AGG_EMAIL_ENGAGEMENT
- Purpose: compute opens/CTR per campaign
- SQL:
  ```sql
  SELECT campaign_id, DATE(send_ts) AS send_date,
    COUNT(DISTINCT send_id) AS emails_sent,
    SUM(CASE WHEN opened_ts IS NOT NULL THEN 1 ELSE 0 END) AS opens
  FROM STG_VEEVA_EMAILS
  GROUP BY campaign_id, DATE(send_ts);
  ```

3) AGG_SALES_MONTHLY
- Purpose: monthly TRx/NRx by HCP and brand
- SQL:
  ```sql
  SELECT hcp_id, brand, EXTRACT(YEAR FROM invoice_date) AS year, EXTRACT(MONTH FROM invoice_date) AS month,
    SUM(trx_qty) AS trx, SUM(nrx_qty) AS nrx, SUM(sales_amount) AS revenue
  FROM STG_RX_SALES
  WHERE invoice_status = 'Valid'
  GROUP BY hcp_id, brand, year, month;
  ```

4) INT_HCP_360
- Purpose: single HCP profile combining engagement and sales
- SQL snippet (merge/upsert): see `sql/integrated/int_hcp_360.sql` for full example.

5) INT_ENGAGEMENT_EFFECTIVENESS
- Purpose: estimate pre/post lift around engagements
- Approach: build matched cohorts, compute pre/post TRx, optionally use uplift modeling.
- SQL snippet (pre/post): see `sql/integrated/int_engagement_effectiveness.sql`.

Best practices
- Document each KPI in a catalog and store in a central metadata table.
- Implement idempotent ETL jobs (use upserts or partition overwrite with atomic rename).
- Validate aggregates by reconciling counts with staging (row counts, distinct keys, null rates).
- Parameterize time windows, weights, and attribution rules in `configs/project_config.yml`.

References
- `sql/staging/` contains staging table templates and ingestion notes.
- `sql/aggregated/` and `sql/integrated/` contain template SQL for each AGG/INT table.
