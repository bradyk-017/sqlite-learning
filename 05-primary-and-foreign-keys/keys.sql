-- Lesson 05. Run once on a fresh database:
--   rm -f inventory.db
--   sqlite3 inventory.db ".read keys.sql"

.headers on
.mode column

-- Off by default. This connection has to opt in.
PRAGMA foreign_keys;
PRAGMA foreign_keys = ON;
PRAGMA foreign_keys;

CREATE TABLE purchases (
  id INTEGER PRIMARY KEY,
  bought_on TEXT NOT NULL,
  source TEXT NOT NULL CHECK (source IN ('ebay', 'offerup', 'garage_sale', 'other')),
  seller TEXT,
  total_cents INTEGER NOT NULL CHECK (total_cents >= 0),
  notes TEXT
);

CREATE TABLE units (
  id INTEGER PRIMARY KEY,
  purchase_id INTEGER NOT NULL REFERENCES purchases(id),
  color TEXT NOT NULL,
  condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
  status TEXT NOT NULL CHECK (status IN ('in_stock', 'listed', 'sold', 'torn_down')),
  cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0)
);

-- Parent row first. The units store that row's id in purchase_id.
-- The ids are written out so you can see the pointer: three units, one purchase.
INSERT INTO purchases (id, bought_on, source, seller, total_cents, notes)
VALUES (1, '2026-01-12', 'ebay', 'retro_lot_42', 4500, 'Lot of 3, untested');

INSERT INTO units (id, purchase_id, color, condition, status, cost_cents) VALUES
  (1, 1, 'Ice Blue', 'fair', 'in_stock', 1500),
  (2, 1, 'Onyx', 'broken', 'in_stock', 1500),
  (3, 1, 'Polar White', 'for_parts', 'in_stock', 1500);

-- One unit from a second lot. last_insert_rowid() is the id of the row
-- this connection inserted most recently. Read it before you insert anything else.
-- A second insert overwrites it, so do not call it once per unit in a multi-row insert.
INSERT INTO purchases (bought_on, source, seller, total_cents, notes)
VALUES ('2026-01-20', 'garage_sale', NULL, 1500, 'Pink DS Lite, tested');

INSERT INTO units (purchase_id, color, condition, status, cost_cents)
VALUES (last_insert_rowid(), 'Coral Pink', 'good', 'in_stock', 1500);

SELECT id, color, purchase_id, cost_cents
FROM units
ORDER BY id;

SELECT id, bought_on, source, seller, total_cents
FROM purchases
ORDER BY id;

-- This purchase has no units, so deleting it is allowed.
INSERT INTO purchases (bought_on, source, total_cents, notes)
VALUES ('2026-02-18', 'other', 0, 'Empty practice lot');

DELETE FROM purchases
WHERE notes = 'Empty practice lot';

-- Deleting purchase 1 would fail while units still point at it:
-- DELETE FROM purchases WHERE id = 1;

SELECT id, source, total_cents
FROM purchases
ORDER BY id;
