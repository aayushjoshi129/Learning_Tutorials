-- STG_SPEAKER_PROGRAM_SPEND
-- Purpose: Raw spend and attendance costs for speaker programs
-- Source: Event management / finance uploads
-- Expected fields: spend_id, event_id, speaker_name, honorarium_amount, venue_cost, travel_cost, attendees_count, brand, program_code, raw_payload
-- Load notes: Useful for ROI and cost-per-attendee calculations.

-- Sample metric
-- Cost_per_Attendee = (honorarium_amount + venue_cost + travel_cost) / GREATEST(attendees_count,1)
