# Lesson 07: Aggregates, GROUP BY, and indexes

"How much money is sitting in broken consoles?" is a different kind of question. It does not want the rows. It wants a number computed from the rows. Then, once you ask that kind of question a lot, an index keeps the lookup from rereading the whole table.

## Aggregates

An **aggregate function** takes many values and returns one.

| Function | Result |
| --- | --- |
| `COUNT(*)` | How many rows |
| `COUNT(notes)` | How many rows have a non-NULL `notes` |
| `SUM(cost_cents)` | Total cents |
| `AVG(cost_cents)` | Average. This is a real number, even when the column is integer. |
| `MIN(cost_cents)` | Smallest |
| `MAX(cost_cents)` | Largest |

`SUM` of an empty set is `NULL`, not 0. Wrap it in `COALESCE(SUM(cost_cents), 0)` when you want a zero on an empty shelf. `COALESCE` returns its first argument that is not `NULL`.

`GROUP BY` splits the rows into piles, then runs the aggregate on each pile. `GROUP BY condition` gives you one result row per grade.

`WHERE` throws rows away before the piles are built. `HAVING` throws piles away after the aggregate exists. You filter "only in-stock units" with `WHERE`. You filter "only grades whose total cost is at least $10" with `HAVING`.

When you `GROUP BY` a column, the other selected columns should be that column or an aggregate. SQLite will accept a stray column, and the value it picks is arbitrary. Do not do that.

`AVG` is fine for a quick look. You still store cents as integers. An average of 1325.5 cents is a display value, not a new column.

## Indexes

An **index** is a side structure that maps a column value to the rows that hold it. It is the index in the back of a book. SQLite can jump to `'broken'` instead of reading every unit.

```sql
CREATE INDEX idx_units_condition ON units(condition);
```

The name `idx_units_condition` is yours. The useful part is the table and the column.

A primary key is already an index. You do not add another index on `id`.

Indexes help `WHERE`, `JOIN`, and `ORDER BY` on that column. They slow writes down a little, because every insert and update has to maintain the side structure. Index the columns you actually filter or join on: `condition`, `status`, and foreign keys such as `purchase_id`. Skip indexes on columns you rarely search.

`EXPLAIN QUERY PLAN` prints the plan SQLite would use. It does not run the query. `SCAN units` means "read the table". `SEARCH units USING INDEX ...` means "use the index". On a four-row table the time difference is nothing. The plan is still worth reading so you recognize it on a real inventory.

## Run it

```bash
cd 07-aggregates-and-indexes
rm -f inventory.db
sqlite3 inventory.db ".read summarize.sql"
```

The Coral Pink unit is `sold` in this file, so the in-stock totals leave it out. That is the number you want on the shelf screen.

## Exercises

```bash
rm -f practice.db
sqlite3 practice.db ".read solutions/solutions.sql"
```
