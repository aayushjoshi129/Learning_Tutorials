-- STG_VEEVA_EVENTS
-- Purpose: Veeva-managed event attendance and registrations (speaker programs, congresses)
-- Source: Veeva Events export
-- Expected fields: event_id, registration_id, hcp_id, hcp_role, event_name, event_date, attended_flag, sessions_attended, brand, cost_center, raw_payload
-- Load notes: Keep attended_flag and session details for attribution.

-- Sample query
-- SELECT event_id, hcp_id, event_date, attended_flag FROM stg_veeva_events WHERE attended_flag = true;
