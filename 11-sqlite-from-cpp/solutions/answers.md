# Answers for lesson 11

## Exercise 1

Bind `"broken"` instead of `"good"`:

```cpp
bind_text(app, 1, "broken");
std::cout << "Parts with condition 'broken':\n";
```

The list prints the motherboard. The top screen is `good`, so it drops out of this result. Both rows still appear under "All harvested parts".

## Exercise 2

When you insert the harvested parts, pass 1400 for the top screen:

```cpp
const PartRow harvested[] = {
    {"top_screen", "good", 1400},
    {"motherboard", "broken", 0},
};
```

After the condition query is finalized, prepare and step this statement. There is no placeholder, because the statement does not take a user value. If the cost came from input, you would write `WHERE cost_cents >= ?` and bind the number.

```cpp
prepare(app,
        "SELECT id, kind, condition, cost_cents "
        "FROM parts ORDER BY cost_cents DESC LIMIT 1;");
std::cout << "Highest cost part:\n";
rc = sqlite3_step(app.stmt);
if (rc == SQLITE_ROW) {
  print_part_row(app.stmt);
  rc = sqlite3_step(app.stmt);
}
expect(app, rc, SQLITE_DONE, "sqlite3_step expected SQLITE_DONE for highest cost");
sqlite3_finalize(app.stmt);
app.stmt = nullptr;
```

The row is the top screen at 1400 cents. `print_part_row` is the helper already in `main.cpp`.

## Exercise 3

```cpp
// Unsafe. Do not run this.
// std::string sql =
//     "SELECT id, kind, condition, cost_cents FROM parts WHERE condition = '"
//     + condition + "';";
//
// If condition is: good' OR '1'='1
// the statement becomes a filter that is always true, and every part comes back.
// A condition that contains a single quote also breaks the quotes in the SQL.
// sqlite3_bind_text keeps the value out of the SQL text, so neither case works.
```

The prepared statement in `main.cpp` stays as it is, with `WHERE condition = ?`.
