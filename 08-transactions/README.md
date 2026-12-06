# Lesson 08: Transactions

You tear down the Onyx DS Lite. That is not one change. You mark the console torn down, you record that the tear-down happened, and you insert the parts you pulled out. If the program stops halfway, you either have a console marked gone with no parts, or parts that claim they came from a console that is still "in stock". Both are wrong.

A **transaction** makes those writes one change. They all stay, or none of them stay.

## The idea

```sql
BEGIN;
-- several INSERT and UPDATE statements
COMMIT;
```

`BEGIN` starts the transaction. `COMMIT` saves it. `ROLLBACK` throws away every change since `BEGIN`.

Outside of `BEGIN`, each statement is its own transaction. SQLite commits it before the next statement starts. That mode is called **autocommit**. Two separate statements can leave the file half-updated if the second one never runs.

Inside a transaction, a crash, a closed connection, or an explicit `ROLLBACK` drops the uncommitted work. The file returns to the last `COMMIT`.

The word people use for "all of it or none of it" is **atomic**. You will also hear **ACID**. The other three letters mean the data stays consistent, concurrent connections do not see half of your write, and a commit is still there after a power loss. Atomic is the one that matters for a tear-down. SQLite gives you the rest as part of the same mechanism.

Run the tear-down as one transaction in the C++ core:

1. `UPDATE` the unit to `torn_down`.
2. `INSERT` one `teardowns` row. `UNIQUE` on `unit_id` means a console is torn down once.
3. `INSERT` one `parts` row per piece you pulled.
4. `COMMIT`.

Harvested parts use `cost_cents = 0`. The money you paid is still on the unit row. Lesson 10 shows how to count that so you do not double-count the same dollars as both a console and a screen.

If you `COMMIT` and then wish you had not, `ROLLBACK` cannot help. You write a new transaction that undoes the work. `ROLLBACK` is for "I have not committed yet".

SQLite allows one writer on the file at a time. A `BEGIN` that needs to write will wait, or return `database is locked`, if DB Browser or another process is already writing. Close the other program.

This lesson turns foreign keys on, same as lesson 05. The part rows point at the unit. The teardown row points at the unit.

## Run it

```bash
cd 08-transactions
rm -f inventory.db
sqlite3 inventory.db ".read teardown.sql"
```

The first transaction tears down the Onyx unit and commits. The second transaction starts to tear down the Ice Blue, then rolls back. The final selects show the Ice Blue still `in_stock`, with no teardown row and no parts.

The file does not cause an error on purpose. If an `INSERT` inside the transaction had failed (a bad condition grade, a missing unit id), you would `ROLLBACK` so the earlier `UPDATE` in that same transaction would not stick either. Closing the shell without `COMMIT` rolls the open transaction back too.

## Exercises

```bash
rm -f practice.db
sqlite3 practice.db ".read solutions/solutions.sql"
```

The solution tears down the Polar White unit and rolls back a mistaken change to the Coral Pink unit.
