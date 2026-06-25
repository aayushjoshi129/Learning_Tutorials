-- AGG_EMAIL_ENGAGEMENT
-- Business purpose: Measure email program reach and engagement by HCP/campaign.
-- Sources: STG_VEEVA_EMAILS, STG_MASS_EMAILS, STG_HCP_MASTER
-- Join keys: email.hcp_id = hcp.hcp_id OR recipient_email -> hcp.email
-- Transformations: classify events into sent/delivered/open/click, compute rates per campaign/brand
-- Filtering: exclude bounce events, dedupe on message_id or event_id
-- Deduplication: keep latest event record per event_id
-- KPIs: emails_sent, delivered, opens, clicks, open_rate, ctr, engagement_score

-- Sample SQL:
SELECT
  COALESCE(e.hcp_id,m.hcp_id) AS hcp_id,
  COALESCE(e.campaign_id,m.campaign_name) AS campaign_id,
  DATE(e.send_ts) AS send_date,
  COUNT(DISTINCT e.send_id) AS emails_sent,
  SUM(CASE WHEN e.delivered_ts IS NOT NULL THEN 1 ELSE 0 END) AS delivered,
  SUM(CASE WHEN e.opened_ts IS NOT NULL THEN 1 ELSE 0 END) AS opens,
  SUM(CASE WHEN e.clicked_ts IS NOT NULL THEN 1 ELSE 0 END) AS clicks,
  CASE WHEN SUM(CASE WHEN e.delivered_ts IS NOT NULL THEN 1 ELSE 0 END) = 0 THEN 0
       ELSE SAFE_DIVIDE(SUM(CASE WHEN e.opened_ts IS NOT NULL THEN 1 ELSE 0 END), SUM(CASE WHEN e.delivered_ts IS NOT NULL THEN 1 ELSE 0 END)) END AS open_rate,
  CASE WHEN COUNT(DISTINCT e.send_id) = 0 THEN 0 ELSE SAFE_DIVIDE(SUM(CASE WHEN e.clicked_ts IS NOT NULL THEN 1 ELSE 0 END), COUNT(DISTINCT e.send_id)) END AS ctr
FROM STG_VEEVA_EMAILS e
FULL OUTER JOIN STG_MASS_EMAILS m ON e.send_id = m.send_id
GROUP BY hcp_id, campaign_id, DATE(e.send_ts);

-- PySpark: similar logic using groupBy and agg with counts and conditional sums.
