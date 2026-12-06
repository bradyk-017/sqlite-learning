// Open a SQLite file, tear down one DS Lite, and read the parts back.
// The calls here are the ones the DS Lite Inventory C++ core will make.
// The README in this directory says what each call does.

#include <sqlite3.h>

#include <cstdlib>
#include <iostream>
#include <string>

namespace {

struct App {
  sqlite3* db = nullptr;
  sqlite3_stmt* stmt = nullptr;
  bool in_transaction = false;
};

[[noreturn]] void fail(App& app, const std::string& message) {
  std::cerr << message;
  if (app.db != nullptr) {
    std::cerr << ": " << sqlite3_errmsg(app.db);
  }
  std::cerr << '\n';

  if (app.in_transaction && app.db != nullptr) {
    sqlite3_exec(app.db, "ROLLBACK;", nullptr, nullptr, nullptr);
    app.in_transaction = false;
  }
  if (app.stmt != nullptr) {
    sqlite3_finalize(app.stmt);
    app.stmt = nullptr;
  }
  if (app.db != nullptr) {
    sqlite3_close(app.db);
    app.db = nullptr;
  }
  std::exit(EXIT_FAILURE);
}

void expect(App& app, int rc, int expected, const char* what) {
  if (rc != expected) {
    fail(app, what);
  }
}

void exec_sql(App& app, const char* sql) {
  char* error_message = nullptr;
  int rc = sqlite3_exec(app.db, sql, nullptr, nullptr, &error_message);
  if (rc != SQLITE_OK) {
    std::string message = "sqlite3_exec failed";
    if (error_message != nullptr) {
      message += " (";
      message += error_message;
      message += ")";
      sqlite3_free(error_message);
    }
    fail(app, message);
  }
}

void prepare(App& app, const char* sql) {
  if (app.stmt != nullptr) {
    sqlite3_finalize(app.stmt);
    app.stmt = nullptr;
  }
  int rc = sqlite3_prepare_v2(app.db, sql, -1, &app.stmt, nullptr);
  expect(app, rc, SQLITE_OK, "sqlite3_prepare_v2 failed");
}

void bind_text(App& app, int index, const char* value) {
  // The pointer is a string literal, so SQLITE_STATIC is safe.
  // SQLITE_TRANSIENT would make SQLite copy the bytes. Use that when the
  // pointer is a temporary std::string that will die before sqlite3_step.
  int rc = sqlite3_bind_text(app.stmt, index, value, -1, SQLITE_STATIC);
  expect(app, rc, SQLITE_OK, "sqlite3_bind_text failed");
}

void bind_int(App& app, int index, int value) {
  int rc = sqlite3_bind_int(app.stmt, index, value);
  expect(app, rc, SQLITE_OK, "sqlite3_bind_int failed");
}

void bind_int64(App& app, int index, sqlite3_int64 value) {
  int rc = sqlite3_bind_int64(app.stmt, index, value);
  expect(app, rc, SQLITE_OK, "sqlite3_bind_int64 failed");
}

void step_done(App& app) {
  int rc = sqlite3_step(app.stmt);
  expect(app, rc, SQLITE_DONE, "sqlite3_step expected SQLITE_DONE");
}

const char* column_text(sqlite3_stmt* stmt, int index) {
  const unsigned char* value = sqlite3_column_text(stmt, index);
  if (value == nullptr) {
    return "";
  }
  return reinterpret_cast<const char*>(value);
}

void print_part_row(sqlite3_stmt* stmt) {
  std::cout << "  id=" << sqlite3_column_int64(stmt, 0)
            << " kind=" << column_text(stmt, 1)
            << " condition=" << column_text(stmt, 2)
            << " cost_cents=" << sqlite3_column_int(stmt, 3) << '\n';
}

}  // namespace

int main(int argc, char** argv) {
  const char* path = "inventory_demo.db";
  if (argc > 1) {
    path = argv[1];
  }

  App app;
  int rc = sqlite3_open(path, &app.db);
  if (rc != SQLITE_OK) {
    fail(app, "sqlite3_open failed");
  }

  std::cout << "SQLite library " << sqlite3_libversion() << '\n';
  std::cout << "Opened " << path << '\n';

  // Foreign keys are off until this connection turns them on.
  // The setting is not stored in the file.
  exec_sql(app, "PRAGMA foreign_keys = ON;");

  exec_sql(app, R"SQL(
    DROP TABLE IF EXISTS parts;
    DROP TABLE IF EXISTS units;
    CREATE TABLE units (
      id INTEGER PRIMARY KEY,
      color TEXT NOT NULL,
      condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
      status TEXT NOT NULL CHECK (status IN ('in_stock', 'listed', 'sold', 'torn_down')),
      cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0)
    );
    CREATE TABLE parts (
      id INTEGER PRIMARY KEY,
      kind TEXT NOT NULL,
      condition TEXT NOT NULL CHECK (condition IN ('good', 'fair', 'for_parts', 'broken')),
      status TEXT NOT NULL CHECK (status IN ('in_stock', 'listed', 'sold')),
      source_unit_id INTEGER NOT NULL REFERENCES units(id),
      cost_cents INTEGER NOT NULL CHECK (cost_cents >= 0)
    );
  )SQL");

  prepare(app,
          "INSERT INTO units (color, condition, status, cost_cents) "
          "VALUES (?, ?, ?, ?);");
  bind_text(app, 1, "Onyx");
  bind_text(app, 2, "broken");
  bind_text(app, 3, "in_stock");
  bind_int(app, 4, 800);
  step_done(app);

  sqlite3_int64 unit_id = sqlite3_last_insert_rowid(app.db);
  sqlite3_finalize(app.stmt);
  app.stmt = nullptr;

  // Tear-down: one transaction, same idea as lesson 08.
  exec_sql(app, "BEGIN;");
  app.in_transaction = true;

  prepare(app, "UPDATE units SET status = 'torn_down' WHERE id = ?;");
  bind_int64(app, 1, unit_id);
  step_done(app);

  prepare(app,
          "INSERT INTO parts (kind, condition, status, source_unit_id, cost_cents) "
          "VALUES (?, ?, 'in_stock', ?, ?);");

  struct PartRow {
    const char* kind;
    const char* condition;
    int cost_cents;
  };
  const PartRow harvested[] = {
      {"top_screen", "good", 0},
      {"motherboard", "broken", 0},
  };

  for (const PartRow& part : harvested) {
    rc = sqlite3_reset(app.stmt);
    expect(app, rc, SQLITE_OK, "sqlite3_reset failed");
    rc = sqlite3_clear_bindings(app.stmt);
    expect(app, rc, SQLITE_OK, "sqlite3_clear_bindings failed");
    bind_text(app, 1, part.kind);
    bind_text(app, 2, part.condition);
    bind_int64(app, 3, unit_id);
    bind_int(app, 4, part.cost_cents);
    step_done(app);
  }

  // Finish the statement before COMMIT. An open statement can keep the write lock.
  sqlite3_finalize(app.stmt);
  app.stmt = nullptr;

  exec_sql(app, "COMMIT;");
  app.in_transaction = false;

  std::cout << "Tore down unit " << unit_id << " and stored its parts.\n";

  prepare(app,
          "SELECT id, kind, condition, cost_cents "
          "FROM parts WHERE condition = ? ORDER BY id;");
  bind_text(app, 1, "good");

  std::cout << "Parts with condition 'good':\n";
  while ((rc = sqlite3_step(app.stmt)) == SQLITE_ROW) {
    print_part_row(app.stmt);
  }
  expect(app, rc, SQLITE_DONE, "sqlite3_step expected SQLITE_DONE while reading");
  sqlite3_finalize(app.stmt);
  app.stmt = nullptr;

  prepare(app, "SELECT id, kind, condition, cost_cents FROM parts ORDER BY id;");
  std::cout << "All harvested parts:\n";
  while ((rc = sqlite3_step(app.stmt)) == SQLITE_ROW) {
    print_part_row(app.stmt);
  }
  expect(app, rc, SQLITE_DONE, "sqlite3_step expected SQLITE_DONE while reading all parts");
  sqlite3_finalize(app.stmt);
  app.stmt = nullptr;

  rc = sqlite3_close(app.db);
  app.db = nullptr;
  if (rc != SQLITE_OK) {
    std::cerr << "sqlite3_close failed\n";
    return EXIT_FAILURE;
  }

  std::cout << "Closed the database.\n";
  return EXIT_SUCCESS;
}
