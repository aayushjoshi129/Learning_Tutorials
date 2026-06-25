-- AGG_EVENT_ATTENDANCE
-- Business purpose: Aggregate event registrations and attendance for speaker programs and conferences.
-- Sources: STG_VEEVA_EVENTS, STG_SPEAKER_PROGRAM_SPEND, STG_HCP_MASTER
-- Join keys: event.registration_id = registration_id, hcp_id mapping
-- Transformations: compute attendance_flag, sessions_attended, cost_per_attendee
-- Filtering: events with null event_date are excluded
-- KPIs: registrations, attendees, attendance_rate, cost_per_attendee

-- Sample SQL:
SELECT
  e.event_id,
  e.brand,
  DATE(e.event_date) AS event_date,
  COUNT(DISTINCT e.registration_id) AS registrations,
  SUM(CASE WHEN e.attended_flag = TRUE THEN 1 ELSE 0 END) AS attendees,
  SAFE_DIVIDE(SUM(CASE WHEN e.attended_flag = TRUE THEN 1 ELSE 0 END), COUNT(DISTINCT e.registration_id)) AS attendance_rate,
  COALESCE(s.honorarium_amount + s.venue_cost + s.travel_cost,0) / GREATEST(SUM(CASE WHEN e.attended_flag = TRUE THEN 1 ELSE 0 END),1) AS cost_per_attendee
FROM STG_VEEVA_EVENTS e
LEFT JOIN STG_SPEAKER_PROGRAM_SPEND s ON e.event_id = s.event_id
GROUP BY e.event_id, e.brand, DATE(e.event_date), s.honorarium_amount, s.venue_cost, s.travel_cost;

-- PySpark: use joins and groupBy('event_id','brand','event_date') with aggregations.
