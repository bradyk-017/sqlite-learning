-- Exercises for lesson 07.
-- Use the four units from the lesson file. The solution creates them.

-- Exercise 1
-- How many units are in each condition?
-- Return condition and unit_count. Order by condition.


-- Exercise 2
-- What is the total cost_cents of units that are still in_stock?
-- Call the column total_cents. Use COALESCE so an empty shelf would show 0.


-- Exercise 3
-- Create an index on units(status).
-- Then show the query plan for:
--   SELECT id, color FROM units WHERE status = 'in_stock';
