-- STG_REMOTE_DETAILING
-- Purpose: Virtual detailing sessions (video calls, remote demos)
-- Source: Virtual meeting platforms / Veeva remote detail records
-- Expected fields: session_id, hcp_id, rep_id, start_ts, end_ts, duration_minutes, content_shared, attended_flag, recording_url, brand, raw_payload
-- Load notes: Map session participants and compute duration; dedupe on session_id.

-- Sample query
-- SELECT hcp_id, COUNT(*) AS sessions FROM stg_remote_detailing WHERE attended_flag = true GROUP BY hcp_id;
