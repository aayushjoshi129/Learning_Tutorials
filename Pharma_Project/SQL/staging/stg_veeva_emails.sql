-- STG_VEEVA_EMAILS
-- Purpose: Raw email sends and engagement (delivered, opened, clicked)
-- Source: Veeva Engage / Mass email system
-- Expected fields: message_id, send_id, hcp_id, email, send_ts, delivered_ts, opened_ts, clicked_ts, link_url, campaign_id, status, raw_payload
-- Load notes: Normalize timestamps; keep event-level rows for opens and clicks.

-- Sample metrics
-- Emails_Sent = COUNT(DISTINCT send_id)
-- Opens = COUNT(opened_ts)  -- ensure dedupe on event ids
