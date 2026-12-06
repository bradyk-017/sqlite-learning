-- Lesson 04 solutions. Fresh database:
--   rm -f practice.db
--   sqlite3 practice.db ".read solutions/solutions.sql"

.headers on
.mode column

CREATE TABLE units (
  id INTEGER PRIMARY KEY,
  color TEXT NOT NULL,
  condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
  status TEXT NOT NULL CHECK (status IN ('in_stock', 'listed', 'sold', 'torn_down')),
  cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0),
  notes TEXT
);

INSERT INTO units (color, condition, status, cost_cents, notes) VALUES
  ('Ice Blue', 'fair', 'in_stock', 1500, NULL),
  ('Onyx', 'broken', 'in_stock', 800, 'No power'),
  ('Polar White', 'for_parts', 'in_stock', 1500, 'Broken hinge'),
  ('Coral Pink', 'good', 'listed', 1500, NULL),
  ('Crimson/Black', 'broken', 'in_stock', 800, 'Not torn down yet');

-- Exercise 1
SELECT color
FROM units
WHERE condition = 'broken' OR condition = 'for_parts'
ORDER BY color;

-- Exercise 2
SELECT id, color, cost_cents
FROM units
ORDER BY cost_cents, id
LIMIT 2;

-- Exercise 3
SELECT id, color
FROM units
WHERE notes IS NULL
  AND status = 'in_stock'
ORDER BY id;
