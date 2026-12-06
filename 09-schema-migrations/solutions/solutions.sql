-- Lesson 09 solutions. Fresh database:
--   rm -f practice.db
--   sqlite3 practice.db ".read solutions/solutions.sql"

.headers on
.mode column

PRAGMA foreign_keys = ON;

-- Exercise 1
CREATE TABLE units (
  id INTEGER PRIMARY KEY,
  color TEXT NOT NULL,
  condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
  status TEXT NOT NULL CHECK (status IN ('in_stock', 'listed', 'sold', 'torn_down')),
  cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0)
);

CREATE TABLE schema_migrations (
  version INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  applied_at TEXT NOT NULL
);

INSERT INTO units (color, condition, status, cost_cents) VALUES
  ('Ice Blue', 'fair', 'in_stock', 1500),
  ('Onyx', 'broken', 'in_stock', 800),
  ('Coral Pink', 'good', 'listed', 1500);

INSERT INTO schema_migrations (version, name, applied_at)
VALUES (1, 'create_units', strftime('%Y-%m-%dT%H:%M:%SZ', 'now'));

PRAGMA user_version = 1;

-- Exercise 2
ALTER TABLE units ADD COLUMN shelf TEXT;

UPDATE units
SET shelf = 'unsorted'
WHERE shelf IS NULL;

INSERT INTO schema_migrations (version, name, applied_at)
VALUES (2, 'add_units_shelf', strftime('%Y-%m-%dT%H:%M:%SZ', 'now'));

PRAGMA user_version = 2;

-- Exercise 3
UPDATE units
SET shelf = 'bin-a'
WHERE color = 'Ice Blue';

SELECT id, color, shelf
FROM units
WHERE shelf = 'unsorted'
ORDER BY id;
