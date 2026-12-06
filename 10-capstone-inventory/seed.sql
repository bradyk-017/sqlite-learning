-- Lesson 10 seed. Run once, after schema.sql, on that same database:
--   sqlite3 inventory.db ".read seed.sql"
--
-- Cents:
--   purchase 1 = 1500 + 1500 + 1500 = 4500
--   purchase 2 = 1500
--   purchase 3 = 1200 + 700 + 600 + 300 = 2800
--   purchase 4 = 800
-- Coral Pink sale net = 6800 - 931 - 450 = 5419, profit = 5419 - 1500 = 3919
-- Top screen sale net = 1899 - 282 - 399 = 1218, part cost = 0

PRAGMA foreign_keys = ON;

INSERT INTO purchases (id, bought_on, source, seller, total_cents, notes) VALUES
  (1, '2026-01-12', 'ebay', 'retro_lot_42', 4500, 'Lot of 3 DS Lites, untested'),
  (2, '2026-01-20', 'garage_sale', NULL, 1500, 'Pink DS Lite, tested'),
  (3, '2026-02-02', 'ebay', 'screen_saver_shop', 2800, 'Loose screens and a shell'),
  (4, '2026-02-11', 'offerup', 'Mike', 800, 'Crimson/Black DS Lite, no power');

INSERT INTO units (id, purchase_id, color, condition, status, cost_cents, notes) VALUES
  (1, 1, 'Ice Blue', 'fair', 'in_stock', 1500, 'Yellowed shell, plays carts'),
  (2, 1, 'Onyx', 'broken', 'torn_down', 1500, 'No power, battery leak'),
  (3, 1, 'Polar White', 'for_parts', 'in_stock', 1500, 'Broken hinge, board looks fine'),
  (4, 2, 'Coral Pink', 'good', 'sold', 1500, 'Clean, came with a stylus'),
  (5, 4, 'Crimson/Black', 'broken', 'in_stock', 800, 'Not torn down yet');

INSERT INTO teardowns (id, unit_id, torn_down_on, notes) VALUES
  (1, 2, '2026-02-15', 'Battery leak. Top screen still good.');

INSERT INTO parts (
  id, kind, condition, status, source_unit_id, purchase_id, cost_cents, notes
) VALUES
  (1, 'top_screen', 'good', 'sold', 2, NULL, 0, 'Harvested from the Onyx unit'),
  (2, 'bottom_screen', 'fair', 'in_stock', 2, NULL, 0, 'Light scratches'),
  (3, 'shell', 'broken', 'in_stock', 2, NULL, 0, 'Battery leak stains'),
  (4, 'motherboard', 'broken', 'in_stock', 2, NULL, 0, 'Corroded contacts'),
  (5, 'battery', 'broken', 'in_stock', 2, NULL, 0, 'Swollen, do not reuse'),
  (6, 'stylus', 'good', 'in_stock', 2, NULL, 0, NULL),
  (7, 'hinge', 'broken', 'in_stock', 2, NULL, 0, NULL),
  (8, 'top_screen', 'good', 'in_stock', NULL, 3, 1200, 'Bought loose'),
  (9, 'top_screen', 'fair', 'in_stock', NULL, 3, 700, 'Bought loose, scuffed'),
  (10, 'bottom_screen', 'good', 'in_stock', NULL, 3, 600, 'Bought loose'),
  (11, 'shell', 'fair', 'in_stock', NULL, 3, 300, 'Bought loose');

INSERT INTO sales (
  id, sold_on, channel, title, price_cents, fees_cents, shipping_cents, unit_id, part_id
) VALUES
  (1, '2026-02-01', 'ebay', 'DS Lite Coral Pink, tested', 6800, 931, 450, 4, NULL),
  (2, '2026-02-20', 'ebay', 'DS Lite top screen, tested', 1899, 282, 399, NULL, 1);
