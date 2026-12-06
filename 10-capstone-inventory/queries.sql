-- Lesson 10 queries. Read-only. Run after schema.sql and seed.sql:
--   sqlite3 inventory.db ".read queries.sql"
--
-- You can run this file more than once. It does not change rows.

.headers on
.mode column

PRAGMA foreign_keys = ON;

-- 1. Consoles still on the shelf.
SELECT id, color, condition, cost_cents
FROM units
WHERE status = 'in_stock'
ORDER BY condition, cost_cents;

-- 2. Parts still on the shelf.
SELECT id, kind, condition, cost_cents
FROM parts
WHERE status = 'in_stock'
ORDER BY kind, cost_cents;

-- 3. Cash tied up in that shelf.
-- Skip sold units, torn-down units, and sold parts.
-- A torn-down unit's cost stays on the unit for history. Its parts are the inventory.
SELECT
  inventory_cents,
  printf('$%d.%02d', inventory_cents / 100, inventory_cents % 100) AS inventory_dollars
FROM (
  SELECT
    (SELECT COALESCE(SUM(cost_cents), 0) FROM units WHERE status = 'in_stock')
    + (SELECT COALESCE(SUM(cost_cents), 0) FROM parts WHERE status = 'in_stock')
    AS inventory_cents
);

-- 4. Every console you have logged, by condition.
SELECT condition, COUNT(*) AS unit_count
FROM units
GROUP BY condition
ORDER BY unit_count DESC, condition;

-- 5. Each console and the purchase it came from.
SELECT
  units.id AS unit_id,
  units.color,
  units.condition,
  units.status,
  purchases.bought_on,
  purchases.source,
  purchases.seller
FROM units
JOIN purchases ON purchases.id = units.purchase_id
ORDER BY units.id;

-- 6. Profit on every sale, in cents.
-- net = price - fees - shipping. profit = net - the item's cost.
SELECT
  sales.id AS sale_id,
  sales.sold_on,
  sales.title,
  sales.price_cents - sales.fees_cents - sales.shipping_cents AS net_cents,
  COALESCE(units.cost_cents, parts.cost_cents) AS cost_cents,
  sales.price_cents - sales.fees_cents - sales.shipping_cents
    - COALESCE(units.cost_cents, parts.cost_cents) AS profit_cents
FROM sales
LEFT JOIN units ON units.id = sales.unit_id
LEFT JOIN parts ON parts.id = sales.part_id
ORDER BY sales.id;

-- 7. Onyx tear-down: what the unit cost, and what its sold parts have returned.
-- Grouping by the primary key means color and cost_cents are that one row's values.
SELECT
  units.id AS unit_id,
  units.color,
  units.cost_cents AS unit_cost_cents,
  COALESCE(SUM(sales.price_cents - sales.fees_cents - sales.shipping_cents), 0)
    AS recovered_cents
FROM units
JOIN teardowns ON teardowns.unit_id = units.id
LEFT JOIN parts ON parts.source_unit_id = units.id
LEFT JOIN sales ON sales.part_id = parts.id
WHERE units.id = 2
GROUP BY units.id;

-- 8. Each lot, with a separate count for consoles and for loose parts.
-- Two counts, two subqueries. One join of both child tables would multiply rows.
SELECT
  purchases.id,
  purchases.bought_on,
  purchases.source,
  purchases.total_cents,
  (SELECT COUNT(*) FROM units WHERE units.purchase_id = purchases.id) AS unit_count,
  (SELECT COUNT(*) FROM parts WHERE parts.purchase_id = purchases.id) AS loose_part_count
FROM purchases
ORDER BY purchases.id;

-- 9. Purchases since the start of February. YYYY-MM-DD text sorts in date order.
SELECT id, bought_on, source, total_cents
FROM purchases
WHERE bought_on >= '2026-02-01'
ORDER BY bought_on;

-- 10. Torn-down consoles with no teardown row.
-- No rows means every tear-down was recorded.
SELECT units.id, units.color
FROM units
LEFT JOIN teardowns ON teardowns.unit_id = units.id
WHERE units.status = 'torn_down'
  AND teardowns.id IS NULL;

-- 11. No rows means every foreign key points at a real row.
PRAGMA foreign_key_check;

-- 12. "ok" means the file structure is healthy.
PRAGMA integrity_check;
