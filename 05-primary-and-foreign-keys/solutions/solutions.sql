-- Lesson 05 solutions. Fresh database:
--   rm -f practice.db
--   sqlite3 practice.db ".read solutions/solutions.sql"

.headers on
.mode column

PRAGMA foreign_keys = ON;

CREATE TABLE purchases (
  id INTEGER PRIMARY KEY,
  bought_on TEXT NOT NULL,
  source TEXT NOT NULL CHECK (source IN ('ebay', 'offerup', 'garage_sale', 'other')),
  total_cents INTEGER NOT NULL CHECK (total_cents >= 0)
);

CREATE TABLE units (
  id INTEGER PRIMARY KEY,
  purchase_id INTEGER NOT NULL REFERENCES purchases(id),
  color TEXT NOT NULL,
  condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
  status TEXT NOT NULL CHECK (status IN ('in_stock', 'listed', 'sold', 'torn_down')),
  cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0)
);

INSERT INTO purchases (id, bought_on, source, total_cents)
VALUES (1, '2026-01-12', 'ebay', 3000);

INSERT INTO units (id, purchase_id, color, condition, status, cost_cents) VALUES
  (1, 1, 'Ice Blue', 'fair', 'in_stock', 1500),
  (2, 1, 'Onyx', 'broken', 'in_stock', 1500);

CREATE TABLE parts (
  id INTEGER PRIMARY KEY,
  kind TEXT NOT NULL,
  condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
  source_unit_id INTEGER REFERENCES units(id),
  cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0)
);

INSERT INTO parts (kind, condition, source_unit_id, cost_cents)
VALUES (
  'motherboard',
  'broken',
  (SELECT id FROM units WHERE color = 'Onyx'),
  0
);

SELECT id, kind, condition, source_unit_id, cost_cents
FROM parts;
