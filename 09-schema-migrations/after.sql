-- Lesson 09, after the migration. Read-only.
--   sqlite3 practice.db ".read after.sql"

.headers on
.mode column

SELECT id, color, shelf
FROM units
ORDER BY id;

SELECT version, name, applied_at
FROM schema_migrations
ORDER BY version;

PRAGMA user_version;
