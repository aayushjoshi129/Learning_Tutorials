-- STG_FIELD_FORCE_EXPENSES
-- Purpose: Rep-level expense claims (travel, meals, mileage)
-- Source: Expense management system
-- Expected fields: expense_id, rep_id, expense_date, amount, expense_type, merchant, territory_id, project_code, brand, raw_payload
-- Load notes: Useful for sales force cost allocation and cost-per-call analysis.

-- Sample aggregation
-- SELECT rep_id, SUM(amount) AS total_expenses FROM stg_field_force_expenses WHERE expense_date BETWEEN '2026-01-01' AND '2026-03-31' GROUP BY rep_id;
