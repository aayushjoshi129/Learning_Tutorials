-- AGG_DIGITAL_ENGAGEMENT
-- Business purpose: Aggregate web, portal, and ad interactions at HCP and campaign level.
-- Sources: STG_WEB_ENGAGEMENT, STG_ADOBE_PORTALS, STG_DIGITAL_SPEND
-- Join keys: visitor_id or hcp_id mapping; campaign_id
-- Transformations: compute impressions, visits, page_views, conversions, assign brand context
-- Filtering: filter bot traffic, invalid timestamps
-- KPIs: visits, page_views, conversions, conversion_rate

-- Sample SQL:
SELECT
  COALESCE(w.hcp_id,a.hcp_id) AS hcp_id,
  w.campaign_id,
  DATE(w.timestamp) AS event_date,
  COUNT(1) AS events,
  SUM(CASE WHEN w.action = 'conversion' THEN 1 ELSE 0 END) AS conversions
FROM STG_WEB_ENGAGEMENT w
LEFT JOIN STG_ADOBE_PORTALS a ON w.session_id = a.session_id
WHERE w.user_agent NOT LIKE '%bot%'
GROUP BY hcp_id, campaign_id, DATE(w.timestamp);

-- PySpark: similar aggregation with filters and mapping to hcp via deterministic resolver.
