-- Lesson 06 solutions. Fresh database:
--   rm -f practice.db
--   sqlite3 practice.db ".read solutions/solutions.sql"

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

-- Exercise 1
SELECT units.color, purchases.source, purchases.bought_on
FROM units
JOIN purchases ON purchases.id = units.purchase_id
ORDER BY units.id;

-- Exercise 2
SELECT purchases.id, purchases.source, purchases.notes
FROM purchases
LEFT JOIN units ON units.purchase_id = purchases.id
WHERE units.id IS NULL
ORDER BY purchases.id;

-- Exercise 3
SELECT units.color, purchases.seller
FROM units
JOIN purchases ON purchases.id = units.purchase_id
WHERE units.condition = 'good';
