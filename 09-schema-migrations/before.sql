-- Lesson 09, version 1. Run on a fresh database:
--   rm -f practice.db
--   sqlite3 practice.db ".read before.sql"

.headers on
.mode column

PRAGMA foreign_keys = ON;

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
  ('Coral Pink', 'good', 'listed', 1500);

CREATE TABLE schema_migrations (
  version INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  applied_at TEXT NOT NULL
);

INSERT INTO schema_migrations (version, name, applied_at)
VALUES (1, 'create_units', strftime('%Y-%m-%dT%H:%M:%SZ', 'now'));

PRAGMA user_version = 1;

SELECT id, color, condition, status, cost_cents
FROM units
ORDER BY id;

SELECT version, name, applied_at
FROM schema_migrations
ORDER BY version;

PRAGMA user_version;
