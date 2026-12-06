-- Exercises for lesson 08.
-- The solution builds a fresh units table with ids 1 through 4:
--   1 Ice Blue, 2 Onyx, 3 Polar White, 4 Coral Pink
-- All four start in_stock. It also creates teardowns and parts.

-- Exercise 1
-- In one transaction, tear down unit 3 (Polar White):
--   set its status to torn_down
--   insert a teardowns row dated 2026-03-01
--   insert two parts from that unit, both cost_cents 0 and status in_stock:
--     shell, fair
--     motherboard, good
-- COMMIT.


-- Exercise 2
-- In a second transaction, set unit 4 (Coral Pink) to torn_down, then ROLLBACK.
-- Select id, color, and status for unit 4. It should still be in_stock.


-- Exercise 3
-- Select kind and condition for the parts whose source_unit_id is 3.
-- Order by kind.
