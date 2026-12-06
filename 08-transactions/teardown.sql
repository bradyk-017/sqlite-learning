-- Lesson 08. Run once on a fresh database:
--   rm -f inventory.db
--   sqlite3 inventory.db ".read teardown.sql"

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

SELECT 'before' AS step, id, color, status FROM units ORDER BY id;

-- Tear the Onyx unit down. All three writes commit together.
BEGIN;

UPDATE units
SET status = 'torn_down'
WHERE id = 2;

INSERT INTO teardowns (unit_id, torn_down_on, notes)
VALUES (2, '2026-02-15', 'Battery leak. Top screen still good.');

INSERT INTO parts (kind, condition, status, source_unit_id, cost_cents) VALUES
  ('top_screen', 'good', 'in_stock', 2, 0),
  ('bottom_screen', 'fair', 'in_stock', 2, 0),
  ('shell', 'broken', 'in_stock', 2, 0),
  ('motherboard', 'broken', 'in_stock', 2, 0),
  ('battery', 'broken', 'in_stock', 2, 0);

COMMIT;

SELECT 'after commit' AS step, id, color, status
FROM units
WHERE id = 2;

SELECT id, kind, condition, source_unit_id, cost_cents
FROM parts
WHERE source_unit_id = 2
ORDER BY id;

-- Wrong console. Roll the whole attempt back.
BEGIN;

UPDATE units
SET status = 'torn_down'
WHERE id = 1;

INSERT INTO teardowns (unit_id, torn_down_on, notes)
VALUES (1, '2026-02-16', 'Started parting out the Ice Blue by mistake.');

ROLLBACK;

SELECT 'after rollback' AS step, id, color, status
FROM units
WHERE id = 1;

-- The mistaken teardown row should be gone. This select returns no rows.
SELECT id, unit_id, notes
FROM teardowns
WHERE unit_id = 1;
