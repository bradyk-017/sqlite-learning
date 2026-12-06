# Lesson 03: Insert, select, update, delete

You tested a lot of consoles. One of them is ready to list. One of them was refunded and has to leave the table. This lesson is those four operations. People call them **CRUD**: create, read, update, delete. The SQL words are `INSERT`, `SELECT`, `UPDATE`, and `DELETE`.

## The idea

| SQL | C picture | What it changes |
| --- | --- | --- |
| `INSERT` | Write the next struct in the array | Adds a row |
| `SELECT` | Read fields out of the structs | Changes nothing |
| `UPDATE` | Assign a new value to a field | Changes columns that are already there |
| `DELETE` | Remove a struct from the array | Removes the row |

Name the columns in every `INSERT`. If you later add a column, an insert that lists columns still says what you meant.

```sql
INSERT INTO units (color, condition, status, cost_cents)
VALUES ('Ice Blue', 'fair', 'in_stock', 1500);
```

`SELECT *` is fine while you are looking around. In the app, name the columns. The C++ code then knows which index it is reading.

`UPDATE` and `DELETE` apply to every row that matches `WHERE`. Without a `WHERE`, they apply to every row in the table. That is how a "clear this one listing" bug wipes the inventory. The statements in the lesson file always have a `WHERE`.

A `SELECT` can compute a display value without writing it back. `printf` below formats cents as dollars for your eyes. The column in the table is still `cost_cents`.

## Run it

```bash
cd 03-insert-select-update-delete
rm -f inventory.db
sqlite3 inventory.db ".read crud.sql"
```

Read the output from top to bottom. You will see the rows after the insert, after the Coral Pink unit is listed, and after the refunded Silver unit is gone.

The four consoles from lesson 02 are here again, plus Silver, which exists only so you can delete it.

## Exercises

```bash
rm -f practice.db
sqlite3 practice.db ".read exercises.sql"
```

Add your SQL under the prompts, then check a fresh file:

```bash
rm -f practice.db
sqlite3 practice.db ".read solutions/solutions.sql"
```
