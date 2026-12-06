-- Lesson 03. Run once on a fresh database:
--   rm -f inventory.db
--   sqlite3 inventory.db ".read crud.sql"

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
  ('Onyx', 'broken', 'in_stock', 800),
  ('Polar White', 'for_parts', 'in_stock', 1500),
  ('Coral Pink', 'good', 'in_stock', 1500),
  ('Silver', 'fair', 'in_stock', 3000);

SELECT 'after insert' AS step, id, color, condition, status, cost_cents
FROM units
ORDER BY id;

-- The Coral Pink unit tested clean. The eBay listing is up.
UPDATE units
SET status = 'listed'
WHERE color = 'Coral Pink';

SELECT 'after update' AS step, id, color, status
FROM units
WHERE color = 'Coral Pink';

-- The seller refunded the Silver unit. It should not stay in the inventory.
DELETE FROM units
WHERE color = 'Silver';

SELECT 'after delete' AS step, id, color, status, cost_cents
FROM units
ORDER BY id;

-- Display dollars. This does not change the stored integer.
SELECT
  color,
  cost_cents,
  printf('$%d.%02d', cost_cents / 100, cost_cents % 100) AS cost_display
FROM units
ORDER BY id;
