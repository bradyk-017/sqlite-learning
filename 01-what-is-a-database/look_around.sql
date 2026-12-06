-- Lesson 01. Run from this directory:
--   sqlite3 inventory.db ".read look_around.sql"
--
-- A table is a list of rows. Each row is one DS Lite.
-- Same idea as an array of structs:
--
--   struct Unit { const char *color; int cost_cents; };
--   struct Unit units[2];

.headers on
.mode column

CREATE TABLE units (
  id INTEGER PRIMARY KEY,
  color TEXT NOT NULL,
  cost_cents INTEGER NOT NULL
);

INSERT INTO units (color, cost_cents) VALUES ('Coral Pink', 1500);
INSERT INTO units (color, cost_cents) VALUES ('Onyx', 800);

SELECT * FROM units;

.tables
.schema units
