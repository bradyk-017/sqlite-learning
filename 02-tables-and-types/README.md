# Lesson 02: Tables and types

A DS Lite row needs more than a color and a price. It needs a condition, a status, and a rule that rejects junk values. This lesson creates that table.

## The idea

When you `CREATE TABLE`, you declare a type for each column. SQLite stores every value as one of five **storage classes**:

| Storage class | What it holds | Inventory use |
| --- | --- | --- |
| `NULL` | No value. Different from `0` and from `''`. | A note you have not written yet |
| `INTEGER` | A whole number, up to 64 bits | Cents, ids, counts |
| `REAL` | A floating-point number | A voltage, if you ever store one |
| `TEXT` | A string | Color, condition, a date |
| `BLOB` | Raw bytes | A photo. Keep photos in files for now, and store a path as `TEXT`. |

SQLite will try to coerce a value into the declared type. That behavior is called **type affinity**. It will not always refuse a mismatch. A `CHECK` constraint is a rule SQLite does enforce. Use `CHECK` for the condition grades so a typo cannot land in the table.

There is no separate `DATE` type. Store dates as `TEXT` in the form `YYYY-MM-DD`. Those strings sort in calendar order. There is no `BOOLEAN` type either. This course uses `TEXT` labels such as `in_stock` instead of `0` and `1`, because the rows are easier to read.

`NOT NULL` means the column must have a value. `NULL` means "unknown" or "does not apply". It is not the same as an empty string, and it is not the same as zero cents.

## Money

Store money as `INTEGER` cents.

```text
1500  ->  $15.00
800   ->   $8.00
6800  ->  $68.00
```

`REAL` dollars look fine until you add them. Binary floating point cannot represent most cent amounts exactly. Integer cents add exactly. Format dollars in SwiftUI, or in a `SELECT` when you only want to look:

```sql
SELECT cost_cents / 100.0 FROM units;
```

`cost_cents / 100` with two integers divides in integer math and drops the remainder. `cost_cents % 100` is the leftover cents. The file prints both.

## Condition and status

**Condition** is the physical grade. The app uses exactly these four:

| Grade | Meaning |
| --- | --- |
| `good` | Works. You would sell it to someone who wants to play. |
| `fair` | Usable, with wear. |
| `for_parts` | The console is not worth selling whole. Useful pieces are still in it. |
| `broken` | Does not work. The piece itself may be unsellable, like a dead board. |

**Status** is where the item is in your workflow:

| Status | Meaning |
| --- | --- |
| `in_stock` | On the shelf |
| `listed` | The eBay listing is up |
| `sold` | Gone |
| `torn_down` | You took the console apart. Lesson 08 records the parts. |

## Run it

```bash
cd 02-tables-and-types
sqlite3 inventory.db ".read create_units.sql"
```

The commented `INSERT` near the bottom of the file uses the grade `mint`, which is not in the list. It is a comment, so the file succeeds. Delete the `--` in front of that line in the shell if you want to see SQLite reject it:

```bash
sqlite3 inventory.db "INSERT INTO units (color, condition, status, cost_cents) VALUES ('Silver', 'mint', 'in_stock', 1000);"
```

That command is supposed to fail. The `CHECK` is doing its job. Your file is unchanged.

## Exercises

```bash
sqlite3 practice.db ".read exercises.sql"
```

Then compare with a fresh database:

```bash
rm -f practice.db
sqlite3 practice.db ".read solutions/solutions.sql"
```
