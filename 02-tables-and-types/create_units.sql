-- Lesson 02. Run from this directory:
--   sqlite3 inventory.db ".read create_units.sql"

.headers on
.mode column

CREATE TABLE units (
  id INTEGER PRIMARY KEY,
  color TEXT NOT NULL,
  condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
  status TEXT NOT NULL CHECK (status IN ('in_stock', 'listed', 'sold', 'torn_down')),
  cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0)
);

-- Same four consoles show up through the rest of the course.
-- 1500 cents is $15.00. 800 cents is $8.00.
INSERT INTO units (color, condition, status, cost_cents) VALUES
  ('Ice Blue', 'fair', 'in_stock', 1500),
  ('Onyx', 'broken', 'in_stock', 800),
  ('Polar White', 'for_parts', 'in_stock', 1500),
  ('Coral Pink', 'good', 'in_stock', 1500);

SELECT
  id,
  color,
  condition,
  status,
  cost_cents,
  cost_cents / 100 AS whole_dollars,
  cost_cents % 100 AS leftover_cents
FROM units;

-- The next statement is commented out on purpose.
-- 'mint' is not one of the four grades, so the CHECK would reject the row.
-- INSERT INTO units (color, condition, status, cost_cents)
-- VALUES ('Silver', 'mint', 'in_stock', 1000);
