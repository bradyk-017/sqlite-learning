# SQLite for DS Lite Inventory

This repo is for Brady Kirchberg. You are an electrical and computer engineering senior. You know C, C++, and some Python. You have not used SQL or SQLite before.

You are about to build a Mac app called **DS Lite Inventory**. It tracks Nintendo DS Lite units and parts you buy, tear down, and resell on eBay.

The app has three layers:

| Layer | Job |
| --- | --- |
| SwiftUI | Screens, buttons, and lists |
| C++ domain core | The rules. A tear-down is one change. A unit is not sold twice. |
| SQLite database | The file that remembers units, parts, purchases, and sales |

This repo teaches the database layer, and the SQL the C++ core will run. SwiftUI is out of scope. The screens should call C++. They should not build SQL strings.

Lessons 01 through 10 are the SQL series. Lesson 11 is the same ideas from C++, using the `sqlite3` C API. That is the API your domain core will call.

## Money is integer cents

Every price in this course is an integer number of cents. `1500` means $15.00. A `REAL` column (a floating-point number) cannot store most cent amounts exactly. The database stores cents. The SwiftUI layer can format them as dollars.

## Set up on macOS

The `sqlite3` shell ships with macOS. Check it:

```bash
sqlite3 --version
```

If the command is missing, install the Xcode command line tools, then try again:

```bash
xcode-select --install
```

You do not need Homebrew for this course.

Optional GUI: [DB Browser for SQLite](https://sqlitebrowser.org/). It opens the same `.db` file the shell creates. Close the GUI before the shell or the C++ program writes that file. SQLite allows one writer at a time. If you see `database is locked`, something else still has the file open.

## How to run a lesson

Each lesson is a numbered directory. From the lesson directory, the README gives the exact command. The usual shape is:

```bash
cd 01-what-is-a-database
sqlite3 inventory.db ".read look_around.sql"
```

That creates `inventory.db` in the current directory if it does not exist, then runs the file. Open the same file in the shell when you want to type SQL yourself:

```bash
sqlite3 inventory.db
```

Useful shell commands (these start with a dot, and they are not SQL):

```text
.headers on
.mode column
.tables
.schema
.quit
```

`.headers on` prints column names. `.mode column` lines the values up. `.tables` lists tables. `.schema` prints the `CREATE TABLE` statements. `.quit` leaves the shell.

Lesson files that change data are meant to run once on a fresh database. If you want to start over:

```bash
rm -f inventory.db
```

`*.db` files are gitignored. Your practice data stays on your machine.

Try each lesson's `exercises.sql` before you open `solutions/solutions.sql`. The exercise file is comments only, so running it does nothing harmful.

## Foreign keys are off until you turn them on

A foreign key is an id in one table that points at a row in another table. SQLite does **not** enforce those pointers unless this connection turns them on:

```sql
PRAGMA foreign_keys = ON;
```

That setting is per connection. It is not saved in the file. The shell needs it. The C++ program needs it every time it opens the database. Lesson 05 explains why.

## Suggested order

Do these in order. Each one uses the DS Lite inventory.

| Lesson | What it teaches |
| --- | --- |
| [01-what-is-a-database](01-what-is-a-database/README.md) | A database is a file of tables. Open it with the `sqlite3` shell. |
| [02-tables-and-types](02-tables-and-types/README.md) | Create a units table. Store money as integer cents. |
| [03-insert-select-update-delete](03-insert-select-update-delete/README.md) | Add consoles, read them back, change a row, and delete a row. |
| [04-where-order-by-limit](04-where-order-by-limit/README.md) | Filter rows, sort them, and take the first few. |
| [05-primary-and-foreign-keys](05-primary-and-foreign-keys/README.md) | Give every row a stable id, and point rows at other rows. |
| [06-joins](06-joins/README.md) | Match each unit to the purchase it came from. |
| [07-aggregates-and-indexes](07-aggregates-and-indexes/README.md) | Count and sum groups of rows, then speed up repeated lookups. |
| [08-transactions](08-transactions/README.md) | Make a tear-down all-or-nothing. |
| [09-schema-migrations](09-schema-migrations/README.md) | Add a column to a database that already has data. |
| [10-capstone-inventory](10-capstone-inventory/README.md) | The full schema, seed data, and queries the app will run. |
| [11-sqlite-from-cpp](11-sqlite-from-cpp/README.md) | Open the database from C++ and run prepared statements. |

Lessons 01 and 07 each cover two close topics so the SQL series stays at ten lessons. Nothing from the list above is skipped.

## Build and run the C++ lesson

Lesson 11 links the system `libsqlite3`. On macOS that library comes with the Xcode command line tools. From the repository root:

```bash
cd 11-sqlite-from-cpp
cmake -S . -B build
cmake --build build
./build/inventory_demo
```

The program creates `inventory_demo.db` in the directory you run it from. Pass another path if you want the file somewhere else:

```bash
./build/inventory_demo /tmp/inventory_demo.db
```

## First commands

```bash
sqlite3 --version
cd 01-what-is-a-database
sqlite3 inventory.db ".read look_around.sql"
```

Then read that lesson's README and open `inventory.db` in the shell.
