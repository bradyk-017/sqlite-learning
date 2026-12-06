-- Lesson 10 solutions. From this directory, on a fresh database:
--   rm -f practice.db
--   sqlite3 practice.db ".read solutions/solutions.sql"

.read schema.sql
.read seed.sql

.headers on
.mode column

PRAGMA foreign_keys = ON;

-- Exercise 1
SELECT id, condition, cost_cents
FROM parts
WHERE status = 'in_stock'
  AND kind = 'top_screen'
ORDER BY cost_cents, id;

-- Exercise 2
SELECT
  SUM(fees_cents) AS total_fees_cents,
  SUM(shipping_cents) AS total_shipping_cents
FROM sales;

-- Exercise 3
SELECT condition, COUNT(*) AS unit_count
FROM units
GROUP BY condition
ORDER BY condition;

-- Exercise 4
SELECT id, color, condition, cost_cents
FROM units
WHERE status = 'in_stock'
  AND condition IN ('broken', 'for_parts')
ORDER BY id;

-- Exercise 5
SELECT
  units.cost_cents AS unit_cost_cents,
  COALESCE(SUM(sales.price_cents - sales.fees_cents - sales.shipping_cents), 0)
    AS recovered_cents
FROM units
LEFT JOIN parts ON parts.source_unit_id = units.id
LEFT JOIN sales ON sales.part_id = parts.id
WHERE units.id = 2
GROUP BY units.id;
