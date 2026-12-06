# Lesson 05: Primary keys and foreign keys

A unit row needs a stable id, and it needs to point at the purchase it came from. Otherwise you copy the seller's name onto every console and the copies drift apart.

## The idea

A **primary key** is the column that identifies one row. In this course it is `id INTEGER PRIMARY KEY`.

SQLite treats `INTEGER PRIMARY KEY` as the row's `rowid`, the internal integer address of the row. When you insert a row and leave `id` out, SQLite assigns `max(id) + 1`.

You do not need the `AUTOINCREMENT` keyword. `AUTOINCREMENT` means "never reuse an id, even after the row with the highest id is deleted", and it costs an extra lookup. Plain `INTEGER PRIMARY KEY` is what you want. This is not the `SERIAL` type from PostgreSQL. SQLite will not understand `SERIAL`.

The id is not an array index. If you delete the row with id 2, the row with id 3 keeps id 3.

A **foreign key** is a column that stores another table's primary key. It is a struct member that holds an id, not an embedded copy of the other struct:

```c
struct Purchase {
    int id;
    const char *source;
    int total_cents;
};

struct Unit {
    int id;
    int purchase_id;  /* points at Purchase.id */
    const char *color;
};
```

```text
purchases                         units
id  source  total_cents           id  purchase_id  color
1   ebay    4500                  1   1            Ice Blue
                                  2   1            Onyx
2   garage  1500                  3   2            Coral Pink
```

The Ice Blue and the Onyx came from the same eBay lot. The lot's price lives on one purchase row. Each unit stores `purchase_id = 1`.

SQLite records the foreign key in the table definition, and then ignores it, unless this connection runs:

```sql
PRAGMA foreign_keys = ON;
```

The default is off. The setting lasts for this connection only. Opening the file again starts over at off. `PRAGMA foreign_keys;` prints `1` when enforcement is on and `0` when it is off.

With enforcement on, an insert that points at a missing purchase fails. A delete of a purchase that still has units fails. That second rule is the default action, called `NO ACTION`. You want it. Deleting a purchase should not silently delete the consoles, and it should not leave units pointing at nothing.

`cost_cents` on a unit is your split of `purchases.total_cents`. If one lot was $45.00 for three consoles, you might record `1500` on each unit. SQLite does not check that the split adds up to the lot. That rule lives in the C++ core, or in your own review of the numbers.

`last_insert_rowid()` is the id SQLite just assigned on this connection. Use it for the next insert, then stop. The following insert replaces it. In a list of several units, write the purchase id out (or look it up with a `SELECT`) instead of calling `last_insert_rowid()` on every row. Lesson 11 uses the C function `sqlite3_last_insert_rowid` for the same job.

## Run it

```bash
cd 05-primary-and-foreign-keys
rm -f inventory.db
sqlite3 inventory.db ".read keys.sql"
```

The file turns foreign keys on, inserts a lot, inserts the units that came from that lot, and deletes an empty practice purchase. The last delete works because nothing points at it.

To see a foreign key rejection, run this yourself. It is supposed to fail:

```bash
sqlite3 inventory.db "PRAGMA foreign_keys = ON; INSERT INTO units (purchase_id, color, condition, status, cost_cents) VALUES (999, 'Red', 'good', 'in_stock', 1000);"
```

Purchase 999 does not exist. Without the pragma, that insert would succeed and you would have a unit pointing at nothing. Turn the pragma on in every script that writes, and in the C++ program every time it opens the database.

## Exercises

```bash
rm -f practice.db
sqlite3 practice.db ".read solutions/solutions.sql"
```

The solution creates a `parts` table whose `source_unit_id` points at `units.id`. That is the same kind of pointer a torn-down console will use in lesson 08.
