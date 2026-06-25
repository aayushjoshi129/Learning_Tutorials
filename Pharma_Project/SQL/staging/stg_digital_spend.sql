-- STG_DIGITAL_SPEND
-- Purpose: Raw digital advertising spend (impressions, clicks, cost) from DSPs
-- Source: Ad platforms (Google, LinkedIn, programmatic DSPs)
-- Expected fields: spend_id, campaign_id, channel, impressions, clicks, cost, start_date, end_date, targeting_criteria, brand, raw_payload
-- Load notes: Map campaign_id to brand and region; compute CPM/CPC metrics in AGG layer.

-- Sample KPI
-- CPM = cost / (impressions/1000)
-- CTR = clicks / impressions
