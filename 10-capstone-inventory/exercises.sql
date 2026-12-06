-- Exercises for lesson 10.
-- Build the database first, from this directory:
--   rm -f inventory.db
--   sqlite3 inventory.db ".read schema.sql"
--   sqlite3 inventory.db ".read seed.sql"
-- Then write your SQL under each prompt and run this file against inventory.db.
-- The solution file loads the schema and seed itself.

-- Exercise 1
-- In-stock top screens, cheapest first.
-- Columns: id, condition, cost_cents.


-- Exercise 2
-- Total fees_cents and total shipping_cents across every sale.
-- Column names: total_fees_cents, total_shipping_cents.


-- Exercise 3
-- How many units are in each condition, including sold and torn-down units?
-- Columns: condition, unit_count. Order by condition.


-- Exercise 4
-- Tear-down candidates: in_stock units whose condition is broken or for_parts.
-- Columns: id, color, condition, cost_cents. Order by id.


-- Exercise 5
-- For the Onyx unit (id 2), show what that unit cost and the net cents
-- already recovered from parts sold off it.
-- net cents = price_cents - fees_cents - shipping_cents.
-- Columns: unit_cost_cents, recovered_cents.
