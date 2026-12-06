# Lesson 01: What a database is

You are going to store every DS Lite, and every part, in one file. This lesson names the pieces and opens that file with the `sqlite3` program.

## The idea

A **database** is a file that holds data in **tables**.

A table works like an array of structs in C. One DS Lite is one struct. The array is the table. Each struct is a **row**. Each field is a **column**.

```c
struct Unit {
    int id;
    const char *color;
    int cost_cents;
};

struct Unit units[2];
```

In C you would walk that array with a `for` loop. In a database you ask a question in **SQL** (Structured Query Language). The database finds the rows.

**Relational** means the data lives in tables that point at each other by id. Later lessons connect a unit to the purchase it came from. You do not nest one struct inside another.

**SQLite** is the database engine the C++ core of DS Lite Inventory will link in. The whole database is one file, such as `inventory.db`. There is no server to start.

The **sqlite3 shell** is a terminal program that sends SQL to that file. You use it to practice. The app uses the C API in lesson 11.

## Run it

From this directory:

```bash
sqlite3 inventory.db ".read look_around.sql"
```

`sqlite3` is the program. `inventory.db` is the file. The shell creates the file if it is missing. `.read` runs the SQL in `look_around.sql`.

You should see two rows, a table named `units`, and a `CREATE TABLE` statement.

## Look around yourself

```bash
sqlite3 inventory.db
```

The prompt is `sqlite>`. Type these. Lines that start with `.` are shell commands. They are not SQL.

```text
.headers on
.mode column
.tables
.schema
SELECT * FROM units;
.quit
```

`SELECT * FROM units` asks for every column of every row. The `*` means "every column". SQL statements end with `;`.

## What the file did

`CREATE TABLE` defines the columns, the way a struct definition defines fields. `INSERT` appends a row, the way you would write `units[i] = ...`. `SELECT` reads rows back.

`INTEGER PRIMARY KEY` gives each row a unique integer id. SQLite fills it in when you leave it out of the `INSERT`. Lesson 05 spends a whole lesson on that id. For now, treat it as the row's address. Unlike an array index, it stays the same when another row is deleted.

`cost_cents` is an integer. `1500` is $15.00. Lesson 02 explains why the money is cents.

## Exercises

Open `exercises.sql` and write the SQL under each prompt. Run your file when you want to test it:

```bash
sqlite3 practice.db ".read exercises.sql"
```

The prompts are comments, so that command succeeds and changes nothing until you add SQL. When you are done, compare with `solutions/solutions.sql`:

```bash
sqlite3 practice.db ".read solutions/solutions.sql"
```

Use a fresh `practice.db` for the solution (`rm -f practice.db` first) if your exercise file already created the table.
