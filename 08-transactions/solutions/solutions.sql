-- Lesson 08 solutions. Fresh database:
--   rm -f practice.db
--   sqlite3 practice.db ".read solutions/solutions.sql"

.headers on
.mode column

PRAGMA foreign_keys = ON;

CREATE TABLE units (
  id INTEGER PRIMARY KEY,
  color TEXT NOT NULL,
  condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
  status TEXT NOT NULL CHECK (status IN ('in_stock', 'listed', 'sold', 'torn_down')),
  cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0)
);

CREATE TABLE teardowns (
  id INTEGER PRIMARY KEY,
  unit_id INTEGER NOT NULL UNIQUE REFERENCES units(id),
  torn_down_on TEXT NOT NULL,
  notes TEXT
);

CREATE TABLE parts (
  id INTEGER PRIMARY KEY,
  kind TEXT NOT NULL,
  condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
  status TEXT NOT NULL CHECK (status IN ('in_stock', 'listed', 'sold')),
  source_unit_id INTEGER NOT NULL REFERENCES units(id),
  cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0)
);

INSERT INTO units (id, color, condition, status, cost_cents) VALUES
  (1, 'Ice Blue', 'fair', 'in_stock', 1500),
  (2, 'Onyx', 'broken', 'in_stock', 800),
  (3, 'Polar White', 'for_parts', 'in_stock', 1500),
  (4, 'Coral Pink', 'good', 'in_stock', 1500);

-- Exercise 1
BEGIN;

UPDATE units
SET status = 'torn_down'
WHERE id = 3;

INSERT INTO teardowns (unit_id, torn_down_on, notes)
VALUES (3, '2026-03-01', 'Hinge was cracked. Board still good.');

INSERT INTO parts (kind, condition, status, source_unit_id, cost_cents) VALUES
  ('shell', 'fair', 'in_stock', 3, 0),
  ('motherboard', 'good', 'in_stock', 3, 0);

COMMIT;

-- Exercise 2
BEGIN;

UPDATE units
SET status = 'torn_down'
WHERE id = 4;

ROLLBACK;

SELECT id, color, status
FROM units
WHERE id = 4;

-- Exercise 3
SELECT kind, condition
FROM parts
WHERE source_unit_id = 3
ORDER BY kind;
