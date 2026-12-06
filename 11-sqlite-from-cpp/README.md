# Lesson 11: SQLite from C++

Lessons 01 through 10 used the `sqlite3` shell. DS Lite Inventory will not. The C++ core links `libsqlite3` and calls the C API. The header is `sqlite3.h`. SwiftUI should call your C++ functions. It should not build SQL strings.

This program opens a database file, turns foreign keys on, inserts one broken Onyx unit, tears it down inside a transaction, and prints the parts. The SQL is the same shape as lesson 08, with `?` where the values go.

The file it creates is a demo database, not the capstone schema. The calls are the ones you will point at the capstone file.

## Build and run

You need CMake 3.16 or newer (`cmake --version`) and a C++ compiler. On a Mac, install CMake with `brew install cmake` if the command is missing. The SQLite library is the system one. Install the Xcode command line tools so `sqlite3.h` is on the machine:

```bash
xcode-select --install
sqlite3 --version
```

From this directory:

```bash
cmake -S . -B build
cmake --build build
./build/inventory_demo
```

You should see the SQLite version, one good top screen, and both harvested parts. The program writes `inventory_demo.db` in the current directory. Pass a path to put it somewhere else:

```bash
./build/inventory_demo /tmp/inventory_demo.db
```

Running it again drops those two tables and reloads the demo. It does not touch a capstone `inventory.db` unless you pass that path. Do not pass the capstone file. This program drops `units` and `parts`.

## What each call does

`sqlite3_open(path, &db)` opens the file, or creates it. On failure it can still hand you a handle. Call `sqlite3_close` on that handle too. `sqlite3_errmsg(db)` is the text of the most recent error on that connection.

`sqlite3_exec(db, sql, ...)` runs one or more SQL statements from a C string. This program uses it for `PRAGMA`, `CREATE TABLE`, `BEGIN`, and `COMMIT`. The fourth argument is an optional callback for result rows. Pass `nullptr` when you do not want the rows. If the call fails, the last argument receives an error string that you must release with `sqlite3_free`.

`sqlite3_prepare_v2` compiles one statement. The third argument is the length of the SQL, or `-1` to read until the terminating `'\0'`. The result is a `sqlite3_stmt*`. Compiling once and reusing the statement is the normal pattern for a tear-down loop.

`sqlite3_bind_text`, `sqlite3_bind_int`, and `sqlite3_bind_int64` fill the `?` placeholders. Indexes start at 1, not 0. The length `-1` on `sqlite3_bind_text` means "read until the null terminator".

`sqlite3_step` runs the statement. `SQLITE_DONE` means a write finished, or a read has no more rows. `SQLITE_ROW` means a row is waiting. `SQLITE_CONSTRAINT` and other codes are failures. Read `sqlite3_errmsg` before you finalize.

`sqlite3_column_int64` and `sqlite3_column_text` read the current row. Column indexes start at 0. `sqlite3_column_text` returns `NULL` when the value is SQL `NULL`. The pointer from `sqlite3_column_text` is only valid until the next `sqlite3_step` or `sqlite3_finalize` on that statement. Copy it if you need to keep it.

`sqlite3_last_insert_rowid` is `last_insert_rowid()` from lesson 05. It is the id this connection just inserted. The next insert on this connection replaces it.

`sqlite3_reset` puts a finished statement back at the start so you can bind new values and step it again. If you skip the reset, the next `sqlite3_step` returns `SQLITE_MISUSE`. `sqlite3_clear_bindings` drops the previous parameters. Reset does not clear bindings. Clear them when you reuse a statement, so a forgotten bind cannot reuse an old value.

`sqlite3_finalize` destroys the statement. Every successful prepare needs a finalize. `sqlite3_close` closes the file. Finalize first. `sqlite3_close` returns `SQLITE_BUSY` if a statement is still open.

`expect` and `fail` in `main.cpp` are not SQLite. They compare a return code and, on a mismatch, roll back an open transaction, finalize, close, and exit. The library will not throw a C++ exception for a bad return code. You have to look at the code.

## Common mistakes

**Forgetting `sqlite3_finalize`.** The statement stays allocated and `sqlite3_close` cannot finish. Every path, including the error path, has to finalize.

**Ignoring return codes.** A failed `sqlite3_step` still returns. If you only check the happy path, a constraint error looks like a successful tear-down that inserted nothing. Compare against `SQLITE_OK`, `SQLITE_DONE`, or `SQLITE_ROW`, whichever that call uses. Those three are different. `SQLITE_OK` is not what `sqlite3_step` returns when a write succeeds. A write that succeeds returns `SQLITE_DONE`.

**Building SQL with string concatenation.** This is the unsafe version of the condition filter:

```cpp
std::string sql = "SELECT id, kind FROM parts WHERE condition = '" + condition + "';";
```

If `condition` is `good' OR '1'='1`, the statement means something else, and a condition that contains a quote breaks the syntax. That is **SQL injection**. A bound parameter cannot change the statement. It can only supply a value. Binding also handles a listing title like `DS Lite (pink)` without you escaping quotes. The SQL string in this program is a fixed literal. The values go through `sqlite3_bind_*`.

**`SQLITE_STATIC` on a temporary string.** `SQLITE_STATIC` tells SQLite "this pointer stays valid until you are done with it". A string literal is fine. This is not:

```cpp
std::string kind = "top_screen";
sqlite3_bind_text(stmt, 1, kind.c_str(), -1, SQLITE_STATIC);
kind = "battery";  // the bound pointer now reads the new contents, or nothing
```

Use `SQLITE_TRANSIENT` as the last argument when SQLite should copy the bytes immediately. `SQLITE_TRANSIENT` is a special destructor pointer, like `SQLITE_STATIC`. It is not an integer flag you invent.

**Forgetting `PRAGMA foreign_keys = ON`.** The capstone schema's pointers are not enforced until you run that pragma on the connection. Put it next to `sqlite3_open` so you cannot skip it.

**Leaving a transaction open.** If `sqlite3_step` fails after `BEGIN`, `ROLLBACK` before you close. `fail` does that when `in_transaction` is set. Closing the connection also rolls an uncommitted transaction back, and an explicit `ROLLBACK` makes that obvious in the code.

## Exercises

The prompts are in `exercises.md`. The answers are in `solutions/answers.md`. Read the answers after you have decided what you would change. You do not have to rebuild to do these. They are small edits on top of `main.cpp`.
