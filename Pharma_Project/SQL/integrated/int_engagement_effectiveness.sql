-- INT_ENGAGEMENT_EFFECTIVENESS
-- Business objective: Provide attribution and channel-effectiveness metrics linking engagement to prescribing outcomes.
-- Input AGG tables: AGG_HCP_CALL_ACTIVITY, AGG_EMAIL_ENGAGEMENT, AGG_EVENT_ATTENDANCE, AGG_DIGITAL_ENGAGEMENT, AGG_SALES_MONTHLY, AGG_SPEND_EFFICIENCY
-- Business assumptions:
--  - Attribution windows (e.g., 30/60/90 days) are defined in configs.
--  - Matches between engagements and TRx use deterministic HCP mapping or time-windowed patient cohorts.
-- Integration logic:
--  - Grain = hcp_id + brand + engagement_window_start + engagement_window_end.
--  - Compute pre/post engagement TRx and sales to estimate incremental lift using matched cohorts or uplift modeling.
-- Surrogate key strategy:
--  - `engagement_effectiveness_id` = CONCAT(hcp_id,'|',brand,'|',window_start,'|',window_end) hashed.
-- Refresh frequency:
--  - Weekly for campaign measurement; monthly for model refresh.
-- Data quality checks:
--  - Ensure engagement windows do not overlap incorrectly; verify counts of control vs exposed cohorts.
-- Incremental loading strategy:
--  - Process new engagements since last run and append results; maintain model artifacts externally (ML store).

-- Sample SQL (cohort pre/post comparison simplified):
WITH engagements AS (
  SELECT hcp_id, brand, MIN(call_date) AS first_engagement_date
  FROM AGG_HCP_CALL_ACTIVITY
  WHERE call_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY)
  GROUP BY hcp_id, brand
),
pre_post AS (
  SELECT e.hcp_id, e.brand,
    SUM(CASE WHEN s.invoice_date BETWEEN DATE_SUB(e.first_engagement_date, INTERVAL 30 DAY) AND DATE_SUB(e.first_engagement_date, INTERVAL 1 DAY) THEN s.trx ELSE 0 END) AS trx_pre_30d,
    SUM(CASE WHEN s.invoice_date BETWEEN e.first_engagement_date AND DATE_ADD(e.first_engagement_date, INTERVAL 30 DAY) THEN s.trx ELSE 0 END) AS trx_post_30d
  FROM engagements e
  LEFT JOIN AGG_SALES_MONTHLY s ON e.hcp_id = s.hcp_id AND e.brand = s.brand
  GROUP BY e.hcp_id, e.brand
)
SELECT hcp_id, brand, trx_pre_30d, trx_post_30d, trx_post_30d - trx_pre_30d AS trx_lift_30d FROM pre_post;

-- PySpark: build matched cohorts, compute pre/post KPIs, call ML uplift models for robust attribution, store results in this INT table.
