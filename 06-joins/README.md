# Lesson 06: JOINs

The purchase row knows the seller. The unit row knows the color. A question like "who did this Ice Blue come from?" needs both. A **join** builds that wider row for the query. It does not copy the seller onto the unit.

## The idea

In C you would loop the units and look up each `purchase_id` in the purchases array. A join is that lookup, written as one question.

```sql
SELECT units.color, purchases.source, purchases.bought_on
FROM units
JOIN purchases ON purchases.id = units.purchase_id;
```

`JOIN` here is an **inner join**. The result keeps a unit only when a purchase matches. `INNER JOIN` is the same word. `ON` says which columns have to be equal. That test is usually "this foreign key equals that primary key".

A **left join** keeps every row from the left table. If the right table has no match, the right-hand columns are `NULL`.

```sql
SELECT purchases.id, purchases.source, units.color
FROM purchases
LEFT JOIN units ON units.purchase_id = purchases.id;
```

Use that when the question is "show every purchase, including a lot I have not split into units yet". An inner join would hide that lot.

If you forget `ON`, SQLite can build a **cross join**: every unit paired with every purchase. Four units and three purchases would return twelve rows, most of them meaningless. Always write the `ON`.

`LEFT JOIN` is "left" because it keeps the table written first, the one to the left of the word `JOIN`. The matching table is on the right.

This lesson's tables are a smaller copy of lesson 05, plus one eBay parts lot that has no units yet. That lot is what makes the left join visible.

## Run it

```bash
cd 06-joins
rm -f inventory.db
sqlite3 inventory.db ".read joins.sql"
```

Compare the two result sets. The inner join lists consoles. The left join lists purchases, and the parts lot has an empty `unit_id`.

## Exercises

```bash
rm -f practice.db
sqlite3 practice.db ".read solutions/solutions.sql"
```
