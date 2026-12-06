-- Lesson 06. Run once on a fresh database:
--   rm -f inventory.db
--   sqlite3 inventory.db ".read joins.sql"

.headers on
.mode column

PRAGMA foreign_keys = ON;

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

INSERT INTO purchases (id, bought_on, source, seller, total_cents, notes) VALUES
  (1, '2026-01-12', 'ebay', 'retro_lot_42', 4500, 'Lot of 3, untested'),
  (2, '2026-01-20', 'garage_sale', 'neighbor', 1500, 'Pink DS Lite, tested'),
  (3, '2026-02-02', 'ebay', 'screen_saver_shop', 2800, 'Loose screens, no consoles');

INSERT INTO units (id, purchase_id, color, condition, status, cost_cents) VALUES
  (1, 1, 'Ice Blue', 'fair', 'in_stock', 1500),
  (2, 1, 'Onyx', 'broken', 'in_stock', 1500),
  (3, 1, 'Polar White', 'for_parts', 'in_stock', 1500),
  (4, 2, 'Coral Pink', 'good', 'in_stock', 1500);

-- Inner join: each console, and the lot it came from.
-- Purchase 3 does not appear, because it has no units.
SELECT
  units.id AS unit_id,
  units.color,
  purchases.source,
  purchases.seller,
  purchases.bought_on
FROM units
JOIN purchases ON purchases.id = units.purchase_id
ORDER BY units.id;

-- Left join: every purchase, even the parts lot that has no console yet.
SELECT
  purchases.id AS purchase_id,
  purchases.source,
  purchases.notes,
  units.id AS unit_id,
  units.color
FROM purchases
LEFT JOIN units ON units.purchase_id = purchases.id
ORDER BY purchases.id, units.id;
