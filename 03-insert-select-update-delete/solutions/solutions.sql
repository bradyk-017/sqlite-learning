-- Lesson 03 solutions. Fresh database:
--   rm -f practice.db
--   sqlite3 practice.db ".read solutions/solutions.sql"

.headers on
.mode column

CREATE TABLE units (
  id INTEGER PRIMARY KEY,
  color TEXT NOT NULL,
  condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
  status TEXT NOT NULL CHECK (status IN ('in_stock', 'listed', 'sold', 'torn_down')),
  cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0)
);

INSERT INTO units (color, condition, status, cost_cents) VALUES
  ('Ice Blue', 'fair', 'in_stock', 1500),
  ('Onyx', 'broken', 'in_stock', 800);

-- Exercise 1
INSERT INTO units (color, condition, status, cost_cents)
VALUES ('Polar White', 'for_parts', 'in_stock', 1500);

-- Exercise 2
UPDATE units
SET status = 'listed'
WHERE color = 'Polar White';

-- Exercise 3
DELETE FROM units
WHERE color = 'Onyx';

SELECT id, color, status
FROM units
ORDER BY id;
