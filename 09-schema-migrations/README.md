# Lesson 09: Schema migrations

The app is already storing consoles. You want a new fact on each unit: which shelf it sits on. You cannot throw the file away and recreate the table. The rows are the inventory. A **migration** is a planned change to the schema that keeps the rows.

## The idea

Give every change a version number and write it down inside the database.

```text
schema_migrations
version | name              | applied_at
1       | create_units      | 2026-03-01T18:04:11Z
2       | add_units_shelf   | 2026-03-02T15:10:44Z
```

`schema_migrations` is an ordinary table. Its only job is to remember which changes you have already applied. Before you run a change, look at the table. If version 2 is already there, do not run it again.

SQLite also has a single integer stored in the file header:

```sql
PRAGMA user_version;      -- read it
PRAGMA user_version = 2;  -- set it
```

`user_version` starts at 0. It is a good cross-check. The table is the one you will actually read, because it can store a name for each version. This lesson writes both.

The change itself is one new column:

```sql
ALTER TABLE units ADD COLUMN shelf TEXT;
```

`ALTER TABLE ... ADD COLUMN` adds the column to every existing row. New cells are `NULL` until you set them. Adding a column is the change SQLite does directly. Replacing a `CHECK`, or removing a column, means creating a new table, copying the rows, dropping the old table, and renaming. A shelf name does not need that. Add the column.

Then backfill a default for the rows you already have:

```sql
UPDATE units SET shelf = 'unsorted' WHERE shelf IS NULL;
```

`shelf` is `TEXT`, not a foreign key. A later version of the app might grow a `shelves` table. Today a string is enough, and it matches how you talk about the bench: `bin-a`, `tear-down-tray`.

Run a migration on a **copy** of the database. If the script is wrong, the copy is what you throw away.

```bash
cp inventory.db inventory-copy.db
sqlite3 inventory-copy.db ".read migrate.sql"
```

This lesson gives you two copies you can migrate:

1. `before.sql` builds a small version-1 database in this directory.
2. The capstone database from lesson 10 is the real schema. It is also version 1, and it has no `shelf` column. `migrate.sql` adds `shelf` there too, because that database also has a `units` table and a `schema_migrations` table.

`migrate.sql` is written to run once. A second run fails on `ADD COLUMN`, because the column already exists. That failure is the signal that this version is already applied.

## Run the small database

```bash
cd 09-schema-migrations
rm -f practice.db
sqlite3 practice.db ".read before.sql"
sqlite3 practice.db ".read migrate.sql"
sqlite3 practice.db ".read after.sql"
```

`before.sql` is version 1. `migrate.sql` is version 2. `after.sql` reads the new column and the version rows.

## Run it on a copy of the capstone database

Build the capstone file first (lesson 10), then copy it. From the repository root:

```bash
cd 10-capstone-inventory
rm -f inventory.db
sqlite3 inventory.db ".read schema.sql"
sqlite3 inventory.db ".read seed.sql"
cp inventory.db ../09-schema-migrations/capstone-copy.db

cd ../09-schema-migrations
sqlite3 capstone-copy.db ".read migrate.sql"
sqlite3 capstone-copy.db ".read after.sql"
```

The capstone rows keep their colors, costs, and statuses. Each unit gains `shelf = 'unsorted'`. `schema_migrations` gains version 2. The original `10-capstone-inventory/inventory.db` is untouched.

## Exercises

```bash
rm -f practice.db
sqlite3 practice.db ".read solutions/solutions.sql"
```

The solution repeats the version-1 table, the migration, and a shelf assignment, on its own fresh database.
