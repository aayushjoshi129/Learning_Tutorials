-- STG_MASS_EMAILS
-- Purpose: Mass email system raw events (for non-Veeva blasts)
-- Source: Marketing automation platform (e.g., Marketo, Eloqua)
-- Expected fields: event_id, recipient_email, hcp_id (if resolved), campaign_name, send_ts, delivered_flag, open_flag, click_flag, bounce_flag, raw_payload
-- Load notes: Map recipient_email to `STG_HCP_MASTER` when possible to attach hcp_id.

-- Sample dedupe
-- SELECT * FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY event_id ORDER BY load_audit.loaded_at DESC) rn FROM stg_mass_emails) WHERE rn = 1;
