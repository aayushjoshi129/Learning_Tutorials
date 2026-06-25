-- STG_BRICK_UNIVERSE
-- Purpose: Brick-level geographic universe used in sales planning
-- Source: Internal geo-definitions
-- Expected fields: brick_id, brick_name, state, counties, population, target_structure, raw_payload
-- Load notes: Useful for map visualizations and brick-level benchmarking.

-- Example
-- SELECT brick_id, brick_name, population FROM stg_brick_universe WHERE state = 'TX';
