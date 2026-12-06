-- Lesson 07 solutions. Fresh database:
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
  ('Coral Pink', 'good', 'sold', 1500, 'Sold on eBay');

-- Exercise 1
SELECT condition, COUNT(*) AS unit_count
FROM units
GROUP BY condition
ORDER BY condition;

-- Exercise 2
SELECT COALESCE(SUM(cost_cents), 0) AS total_cents
FROM units
WHERE status = 'in_stock';

-- Exercise 3
CREATE INDEX idx_units_status ON units(status);

EXPLAIN QUERY PLAN
SELECT id, color
FROM units
WHERE status = 'in_stock';
