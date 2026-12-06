-- Lesson 01 solutions. Fresh database:
--   rm -f practice.db
--   sqlite3 practice.db ".read solutions/solutions.sql"

.headers on
.mode column

CREATE TABLE stylus (
  id INTEGER PRIMARY KEY,
  color TEXT NOT NULL,
  cost_cents INTEGER NOT NULL
);

INSERT INTO stylus (color, cost_cents) VALUES ('black', 200);
INSERT INTO stylus (color, cost_cents) VALUES ('pink', 250);

SELECT * FROM stylus;
