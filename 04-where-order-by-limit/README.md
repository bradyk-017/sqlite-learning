# Lesson 04: WHERE, ORDER BY, LIMIT

The shelf has more than one DS Lite. The questions you actually ask are narrower than "show me everything". Which broken units are still here? Which two consoles cost the least? This lesson is how you say that.

## The idea

`WHERE` keeps the rows that match. It is the `if` inside the loop you would write in C.

`ORDER BY` sorts the rows that remain. The table itself has no guaranteed order. Without `ORDER BY`, SQLite may hand them back in id order today and in another order after you change the file. If the screen needs a stable order, say so.

`LIMIT` stops after N rows. `LIMIT 2` is the first two rows of the ordered result. It is not "the first two rows that were inserted" unless you also order by something that means first.

A few comparisons you will use constantly:

```sql
WHERE status = 'in_stock'
WHERE cost_cents < 1000
WHERE condition != 'good'
WHERE condition IN ('broken', 'for_parts')
WHERE color LIKE '%Blue%'
WHERE notes IS NULL
```

`LIKE '%Blue%'` means "Blue anywhere in the string". For ASCII letters, SQLite's `LIKE` ignores case, so `%blue%` matches `Ice Blue`.

`NULL` fails every normal comparison. `notes = NULL` is never true. Use `notes IS NULL` or `notes IS NOT NULL`.

`AND` and `OR` combine tests. `AND` binds tighter than `OR`, the way `*` binds tighter than `+`. Use parentheses when you mix them.

`WHERE` filters rows before they are grouped. Lesson 07 introduces `HAVING`, which filters after a group is built. You do not need `HAVING` yet.

This lesson's table is the same shape as lesson 02, plus a `notes` column. Some consoles have a note. Some have `NULL`, which means you did not write one.

## Run it

```bash
cd 04-where-order-by-limit
rm -f inventory.db
sqlite3 inventory.db ".read filter.sql"
```

## Exercises

Put your SQL in `exercises.sql`. Check it against a fresh database when you are ready:

```bash
rm -f practice.db
sqlite3 practice.db ".read solutions/solutions.sql"
```
