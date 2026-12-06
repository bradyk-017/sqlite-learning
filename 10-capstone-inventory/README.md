# Lesson 10: Capstone inventory

This is the database DS Lite Inventory would open. The earlier lessons used small standalone tables so each idea was easy to see. Those files are practice. This directory is the schema to keep.

Same consoles as the rest of the course. The costs here are a split of what each lot actually cost, so they will not always match the round numbers from a one-table lesson. The Onyx unit is `1500` cents here because the eBay lot was $45.00 split three ways, not because the console was an $8 guess.

## The tables

A **purchase** is one buy. An eBay lot, a garage sale, a person on OfferUp.

A **unit** is one DS Lite. It always points at the purchase it came from.

A **teardown** says you took that unit apart, and when. `unit_id` is `UNIQUE`, so a console is torn down once.

A **part** is one piece you can sell or use. It was pulled out of a unit (`source_unit_id`), or you bought it loose (`purchase_id`). One of those pointers is required. Harvested parts store `cost_cents = 0`, because the money is already on the unit. Loose parts store the cents you assigned from that purchase.

A **sale** is one eBay sale of one unit or one part, never both, and never neither. `price_cents` is what the buyer paid. `fees_cents` is what eBay took. `shipping_cents` is what you paid for the label. If the buyer reimbursed shipping and that money is already inside `price_cents`, still subtract the label cost.

`schema_migrations` records that this file is version 1, named `capstone_inventory`. Lesson 09 adds version 2 (`shelf`) on a copy. This schema does not have `shelf` yet.

Grades and statuses are the same words as lesson 02. Parts may also use status `used` when you install a piece into another console. The seed data does not have a `used` row yet. The `CHECK` allows it so the app can write one later.

Money is integer cents everywhere.

SQLite does not check that the unit costs on a purchase add up to `purchases.total_cents`. The seed does add up. The C++ core, or you, should keep it that way when you log a new lot.

## How a tear-down and a sale get recorded

The seed is the inventory as it stands after those events. The app would have written them inside transactions (lesson 08):

```sql
BEGIN;
UPDATE units SET status = 'torn_down' WHERE id = ?;
INSERT INTO teardowns (unit_id, torn_down_on, notes) VALUES (?, ?, ?);
INSERT INTO parts (kind, condition, status, source_unit_id, cost_cents)
VALUES (?, ?, 'in_stock', ?, 0);
COMMIT;
```

```sql
BEGIN;
INSERT INTO sales (
  sold_on, channel, title, price_cents, fees_cents, shipping_cents, unit_id
) VALUES (?, 'ebay', ?, ?, ?, ?, ?);
UPDATE units SET status = 'sold' WHERE id = ?;
COMMIT;
```

The `?` placeholders are bound parameters. Lesson 11 shows them from C++. Do not paste a listing title into the SQL string.

Two unique indexes on `sales` mean one unit is sold once, and one part is sold once. A primary key is already an index. The other indexes match the filters this file runs: status, kind, and the foreign keys.

Turn foreign keys on for every connection:

```sql
PRAGMA foreign_keys = ON;
```

## The story in the seed

| Purchase | What you bought | Total |
| --- | --- | --- |
| 1. eBay, retro_lot_42, 2026-01-12 | Ice Blue (fair), Onyx (broken, later torn down), Polar White (for parts). 1500 cents each. | 4500 |
| 2. Garage sale, 2026-01-20 | Coral Pink, good, later sold. | 1500 |
| 3. eBay, screen_saver_shop, 2026-02-02 | Two top screens, a bottom screen, a shell. No console. | 2800 |
| 4. OfferUp, Mike, 2026-02-11 | Crimson/Black, broken, still on the shelf. | 800 |

The Onyx tear-down on 2026-02-15 pulled a top screen, bottom screen, shell, motherboard, battery, stylus, and hinge. The top screen sold. The other pieces are still in stock at `cost_cents = 0`.

The Coral Pink unit sold on eBay for 6800 cents. Fees were 931 cents (about 13.25% plus 30 cents). The label was 450 cents. Profit on that row is `6800 - 931 - 450 - 1500` = 3919 cents.

The harvested top screen sold for 1899 cents, fees 282, shipping 399. Its own `cost_cents` is 0, so the sale row looks like 1218 cents of profit. The Onyx unit still carries the 1500 cents you paid. Query 7 compares those two numbers. The screen alone has not paid the console back. The other parts are still on the shelf.

In-stock value ignores `sold` and `torn_down` units, and ignores sold parts. It is the in-stock unit costs plus the in-stock part costs: 3800 + 2800 = 6600 cents ($66.00).

## Run it

From this directory, on a fresh file:

```bash
cd 10-capstone-inventory
rm -f inventory.db
sqlite3 inventory.db ".read schema.sql"
sqlite3 inventory.db ".read seed.sql"
sqlite3 inventory.db ".read queries.sql"
```

`queries.sql` is read-only, so you can run it again. `schema.sql` and `seed.sql` are for an empty file. `rm -f inventory.db` starts over.

`queries.sql` answers these:

1. Consoles still on the shelf.
2. Parts still on the shelf.
3. Cash tied up in that shelf, in cents and as a dollar string.
4. How many consoles you have ever logged, by condition.
5. Each console and the purchase it came from. The garage-sale seller is blank because that column is `NULL`. Nobody wrote a name down.
6. Profit on every sale, in cents.
7. What the Onyx tear-down has returned so far, compared with what that unit cost.
8. Each purchase, with how many consoles and loose parts were in it.
9. Purchases since 2026-02-01. ISO dates sort as text.
10. Torn-down consoles that are missing a teardown row. No rows means the check passed.
11. `PRAGMA foreign_key_check`. No rows means every pointer lands on a real row.
12. `PRAGMA integrity_check`. The string `ok` means the file structure is healthy.

Query 8 counts children with two small `SELECT`s, one per table. Joining both `units` and `parts` in one `FROM` multiplies rows: three units and four parts become twelve rows, and a `COUNT(*)` would lie. A separate count for each child table stays honest.

Open `exercises.sql`, try the questions, then:

```bash
rm -f practice.db
sqlite3 practice.db ".read solutions/solutions.sql"
```

That command has to be run from this directory. The solution file loads `schema.sql` and `seed.sql`, then runs the answers.

## Where this lands in the app

SwiftUI asks the C++ core for "the shelf" or "profit on this sale". The core runs these statements with bound parameters, inside a transaction when it writes. Lesson 11 is those calls. Lesson 09 is how you add a column later without losing this seed.
