-- Lesson 10 schema. Version 1 of the DS Lite Inventory database.
-- Fresh file, from this directory:
--   rm -f inventory.db
--   sqlite3 inventory.db ".read schema.sql"
--   sqlite3 inventory.db ".read seed.sql"

PRAGMA foreign_keys = ON;

CREATE TABLE schema_migrations (
  version INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  applied_at TEXT NOT NULL
);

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
  cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0),
  notes TEXT
);

CREATE TABLE teardowns (
  id INTEGER PRIMARY KEY,
  unit_id INTEGER NOT NULL UNIQUE REFERENCES units(id),
  torn_down_on TEXT NOT NULL,
  notes TEXT
);

CREATE TABLE parts (
  id INTEGER PRIMARY KEY,
  kind TEXT NOT NULL CHECK (kind IN (
    'top_screen',
    'bottom_screen',
    'shell',
    'motherboard',
    'battery',
    'stylus',
    'hinge',
    'speaker',
    'buttons',
    'digitizer'
  )),
  condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
  status TEXT NOT NULL CHECK (status IN ('in_stock', 'listed', 'sold', 'used')),
  source_unit_id INTEGER REFERENCES units(id),
  purchase_id INTEGER REFERENCES purchases(id),
  cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0),
  notes TEXT,
  CHECK (source_unit_id IS NOT NULL OR purchase_id IS NOT NULL)
);

CREATE TABLE sales (
  id INTEGER PRIMARY KEY,
  sold_on TEXT NOT NULL,
  channel TEXT NOT NULL CHECK (channel IN ('ebay', 'other')),
  title TEXT NOT NULL,
  price_cents INTEGER NOT NULL CHECK (price_cents >= 0),
  fees_cents INTEGER NOT NULL DEFAULT 0 CHECK (fees_cents >= 0),
  shipping_cents INTEGER NOT NULL DEFAULT 0 CHECK (shipping_cents >= 0),
  unit_id INTEGER REFERENCES units(id),
  part_id INTEGER REFERENCES parts(id),
  CHECK (
    (unit_id IS NOT NULL AND part_id IS NULL)
    OR (unit_id IS NULL AND part_id IS NOT NULL)
  )
);

-- One sale per unit, and one sale per part.
CREATE UNIQUE INDEX idx_sales_one_unit ON sales(unit_id) WHERE unit_id IS NOT NULL;
CREATE UNIQUE INDEX idx_sales_one_part ON sales(part_id) WHERE part_id IS NOT NULL;

CREATE INDEX idx_units_status ON units(status);
CREATE INDEX idx_units_purchase ON units(purchase_id);
CREATE INDEX idx_units_condition ON units(condition);
CREATE INDEX idx_parts_status ON parts(status);
CREATE INDEX idx_parts_kind ON parts(kind);
CREATE INDEX idx_parts_source_unit ON parts(source_unit_id);
CREATE INDEX idx_parts_purchase ON parts(purchase_id);

INSERT INTO schema_migrations (version, name, applied_at)
VALUES (1, 'capstone_inventory', strftime('%Y-%m-%dT%H:%M:%SZ', 'now'));

PRAGMA user_version = 1;
