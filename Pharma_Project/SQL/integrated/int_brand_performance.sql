-- INT_BRAND_PERFORMANCE
-- Business objective: Consolidated brand-level performance view for executives and brand teams.
-- Input AGG tables: AGG_SALES_MONTHLY, AGG_CLAIMS_MONTHLY, AGG_DIGITAL_ENGAGEMENT, AGG_SPEND_EFFICIENCY, AGG_EVENT_ATTENDANCE
-- Business assumptions:
--  - Brand mappings (product_code -> brand) are stable and maintained in product master configs.
--  - Market/category totals are available from claims or syndicated sources for market share computation.
-- Integration logic:
--  - Grain = brand + month (year-month).
--  - Combine sales and claims to compute TRx, NRx, revenue; join spend to compute ROI and cost KPIs.
-- Surrogate key strategy:
--  - `brand_month_id` = CONCAT(brand,'|',year,'|',month).
-- Refresh frequency:
--  - Weekly for operational monitoring; monthly for executive reporting.
-- Data quality checks:
--  - Reconcile TRx vs AGG_SALES_MONTHLY and AGG_CLAIMS_MONTHLY.
--  - Monitor extreme rate changes vs prior periods.
-- Incremental loading strategy:
--  - Partitioned by year/month; upsert last N months when new data arrives.

-- Sample SQL:
SELECT
  b.brand,
  s.year,
  s.month,
  SUM(s.trx) AS trx,
  SUM(s.nrx) AS nrx,
  SUM(s.revenue) AS revenue,
  COALESCE(SUM(c.new_patients),0) AS new_patients_claims,
  COALESCE(SUM(sp.total_spend),0) AS total_spend,
  SAFE_DIVIDE(SUM(s.revenue), GREATEST(SUM(sp.total_spend),1)) AS roi_revenue_per_spend
FROM AGG_SALES_MONTHLY s
LEFT JOIN AGG_CLAIMS_MONTHLY c ON s.brand = c.product_code AND s.year = c.year AND s.month = c.month
LEFT JOIN AGG_SPEND_EFFICIENCY sp ON s.brand = sp.brand AND s.year = sp.year AND s.month = sp.month
GROUP BY b.brand, s.year, s.month;

-- PySpark: read AGG tables, join on brand+year+month, compute KPIs, write partitioned by year/month.
