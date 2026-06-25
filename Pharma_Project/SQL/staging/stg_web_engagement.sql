-- STG_WEB_ENGAGEMENT
-- Purpose: Raw website and digital touch events (visits, page views, conversions)
-- Source: Web analytics exports, tracking pixels
-- Expected fields: event_id, visitor_id, hcp_id (if available), page, action, campaign_id, referrer, timestamp, user_agent, session_id, raw_payload
-- Load notes: Sessionize on session_id; if hcp_id missing attempt deterministic/hybrid resolution using email or hashed identifier.

-- Example usage
-- SELECT visitor_id, COUNT(*) AS page_views FROM stg_web_engagement WHERE page LIKE '%brand%' GROUP BY visitor_id;
