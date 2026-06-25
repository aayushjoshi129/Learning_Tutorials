-- AGG_HCP_OMNICHANNEL_SCORE
-- Business purpose: Composite engagement score per HCP combining calls, emails, events, digital touches to prioritize outreach.
-- Sources: AGG_HCP_CALL_ACTIVITY, AGG_EMAIL_ENGAGEMENT, AGG_EVENT_ATTENDANCE, AGG_DIGITAL_ENGAGEMENT, AGG_SALES_MONTHLY
-- Join keys: hcp_id
-- Transformation logic: normalize channel metrics, assign weights (configurable), compute weighted sum as Omnichannel_Score
-- Filtering: require minimum activity window (e.g., last 6 months)
-- KPIs: omnichannel_score, channel_breakdown, decile_rank

-- Sample SQL (simplified weights):
SELECT
  h.hcp_id,
  COALESCE(c.total_calls,0) AS calls,
  COALESCE(e.opens,0) AS email_opens,
  COALESCE(ev.attendees,0) AS event_attendance,
  COALESCE(d.clicks,0) AS digital_clicks,
  (0.4 * COALESCE(c.total_calls,0) + 0.2 * COALESCE(e.opens,0) + 0.3 * COALESCE(ev.attendees,0) + 0.1 * COALESCE(d.clicks,0)) AS omnichannel_score
FROM STG_HCP_MASTER h
LEFT JOIN AGG_HCP_CALL_ACTIVITY c ON h.hcp_id = c.hcp_id
LEFT JOIN AGG_EMAIL_ENGAGEMENT e ON h.hcp_id = e.hcp_id
LEFT JOIN AGG_EVENT_ATTENDANCE ev ON h.hcp_id = ev.hcp_id
LEFT JOIN AGG_DIGITAL_ENGAGEMENT d ON h.hcp_id = d.hcp_id;

-- PySpark: read the AGG tables, fillna(0), apply weights and compute score, then percentile rank.
