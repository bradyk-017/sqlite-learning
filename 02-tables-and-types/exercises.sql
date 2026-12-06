-- Exercises for lesson 02.
-- Write your SQL under each prompt.

-- Exercise 1
-- Create a table named units with:
--   id           INTEGER PRIMARY KEY
--   color        TEXT NOT NULL
--   condition    TEXT NOT NULL, limited to good, fair, for_parts, broken
--   status       TEXT NOT NULL, limited to in_stock, listed, sold, torn_down
--   cost_cents   INTEGER NOT NULL, and cost_cents must be >= 0
-- Use CHECK for the limits.


-- Exercise 2
-- Insert a Crimson/Black DS Lite.
-- condition broken, status in_stock, cost 800 cents.


-- Exercise 3
-- Create a table named parts with:
--   id           INTEGER PRIMARY KEY
--   kind         TEXT NOT NULL
--   condition    TEXT NOT NULL, same four grades as units
--   cost_cents   INTEGER NOT NULL CHECK (cost_cents >= 0)
-- Insert a top_screen in good condition that cost 1400 cents.
