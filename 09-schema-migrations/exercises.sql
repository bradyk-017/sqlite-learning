-- Exercises for lesson 09.
-- Do this on a fresh database. The solution file is a full script.
-- It does not read before.sql, so you can run it on its own.

-- Exercise 1
-- Create the version 1 units table from before.sql
-- (id, color, condition, status, cost_cents) and the schema_migrations table.
-- Insert Ice Blue (fair, in_stock, 1500), Onyx (broken, in_stock, 800),
-- and Coral Pink (good, listed, 1500).
-- Record migration version 1, name create_units, and set PRAGMA user_version = 1.


-- Exercise 2
-- Migrate to version 2:
--   ALTER TABLE units ADD COLUMN shelf TEXT;
--   set shelf to unsorted where it is NULL
--   record version 2, name add_units_shelf
--   set PRAGMA user_version = 2


-- Exercise 3
-- Set the Ice Blue unit's shelf to bin-a.
-- Select id, color, and shelf for units that are still on the unsorted shelf.
-- Order by id.
