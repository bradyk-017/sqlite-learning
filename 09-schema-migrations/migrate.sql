-- Lesson 09, version 2. Run once, after before.sql or on a copy of the
-- lesson 10 capstone database (that file is also version 1 and has no shelf):
--   sqlite3 practice.db ".read migrate.sql"
--   sqlite3 capstone-copy.db ".read migrate.sql"
--
-- Running this a second time fails, because shelf already exists.
-- That failure means version 2 is already applied. Keep the failed copy
-- out of the way and migrate a fresh copy if you need to rehearse.

PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS schema_migrations (
  version INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  applied_at TEXT NOT NULL
);

ALTER TABLE units ADD COLUMN shelf TEXT;

UPDATE units
SET shelf = 'unsorted'
WHERE shelf IS NULL;

INSERT INTO schema_migrations (version, name, applied_at)
VALUES (2, 'add_units_shelf', strftime('%Y-%m-%dT%H:%M:%SZ', 'now'));

PRAGMA user_version = 2;
