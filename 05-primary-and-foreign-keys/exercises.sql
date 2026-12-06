-- Exercises for lesson 05.
-- Turn foreign keys on before you insert. The solution file is a full script.

-- Exercise 1
-- Create purchases (id, bought_on, source, total_cents)
-- and units (id, purchase_id, color, condition, status, cost_cents).
-- purchase_id is a foreign key to purchases.id.
-- Use the same CHECK lists as the lesson for source, condition, and status.


-- Exercise 2
-- Insert one eBay purchase: bought_on 2026-01-12, source ebay, total 3000 cents.
-- Insert two units that point at that purchase:
--   Ice Blue, fair, in_stock, cost 1500
--   Onyx, broken, in_stock, cost 1500
-- Insert the purchase first.


-- Exercise 3
-- Create parts with:
--   id, kind TEXT NOT NULL, condition TEXT NOT NULL (the four grades),
--   source_unit_id INTEGER REFERENCES units(id),
--   cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0)
-- Insert a motherboard, condition broken, cost 0, whose source_unit_id
-- is the Onyx unit. Cost is 0 because the money is already on the unit.
