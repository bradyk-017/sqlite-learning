-- Lesson 07. Run once on a fresh database:
--   rm -f inventory.db
--   sqlite3 inventory.db ".read summarize.sql"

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

-- One number for the whole in-stock shelf.
SELECT
  COUNT(*) AS unit_count,
  COALESCE(SUM(cost_cents), 0) AS total_cents,
  MIN(cost_cents) AS cheapest_cents,
  MAX(cost_cents) AS dearest_cents
FROM units
WHERE status = 'in_stock';

-- COUNT(notes) skips the Ice Blue row, because its note is NULL.
-- COUNT(*) counts that row.
SELECT COUNT(*) AS all_rows, COUNT(notes) AS rows_with_notes
FROM units;

-- One pile per condition. The sold Coral Pink is included here on purpose:
-- this question is "what have I ever logged?", not "what is on the shelf?"
SELECT
  condition,
  COUNT(*) AS unit_count,
  SUM(cost_cents) AS total_cents
FROM units
GROUP BY condition
ORDER BY total_cents DESC;

-- WHERE drops the sold unit first. HAVING then drops grades whose
-- remaining consoles total less than 1000 cents. The broken Onyx is out.
SELECT
  condition,
  COUNT(*) AS unit_count,
  SUM(cost_cents) AS total_cents
FROM units
WHERE status = 'in_stock'
GROUP BY condition
HAVING SUM(cost_cents) >= 1000
ORDER BY condition;

-- Plan before the index, then after. SCAN reads the table.
-- SEARCH USING INDEX jumps through idx_units_condition.
EXPLAIN QUERY PLAN
SELECT id, color, cost_cents
FROM units
WHERE condition = 'broken';

CREATE INDEX idx_units_condition ON units(condition);
CREATE INDEX idx_units_status ON units(status);

EXPLAIN QUERY PLAN
SELECT id, color, cost_cents
FROM units
WHERE condition = 'broken';
