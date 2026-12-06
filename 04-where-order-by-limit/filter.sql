-- Lesson 04. Run once on a fresh database:
--   rm -f inventory.db
--   sqlite3 inventory.db ".read filter.sql"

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

-- Consoles that still need a decision: broken, or only worth parts.
SELECT id, color, condition, cost_cents
FROM units
WHERE condition = 'broken' OR condition = 'for_parts'
ORDER BY cost_cents, color;

-- Same filter, written with IN.
SELECT id, color, condition
FROM units
WHERE condition IN ('broken', 'for_parts')
  AND status = 'in_stock'
ORDER BY id;

-- LIKE finds a color by a piece of the name.
SELECT id, color, condition
FROM units
WHERE color LIKE '%Blue%';

-- IS NULL finds the consoles you have not written a note for.
SELECT id, color, notes
FROM units
WHERE notes IS NULL
ORDER BY id;

-- Cheapest two consoles. ORDER BY decides which two LIMIT keeps.
SELECT id, color, cost_cents
FROM units
ORDER BY cost_cents, id
LIMIT 2;

-- Skip the cheapest one, then take the next two.
-- You will rarely need OFFSET. It is here so the keyword is not a surprise.
SELECT id, color, cost_cents
FROM units
ORDER BY cost_cents, id
LIMIT 2 OFFSET 1;
