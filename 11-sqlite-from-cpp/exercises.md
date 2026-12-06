# Exercises for lesson 11

`main.cpp` already builds and runs. These are the edits to try after that. Answers are in `solutions/answers.md`.

## Exercise 1

The program binds the condition `"good"` and prints matching parts. Change that bound value to `"broken"`. Which harvested part should print? Which part should disappear from that list? The "all harvested parts" list should be unchanged.

## Exercise 2

Add a third query, still with a prepared statement, that prints the part with the highest `cost_cents`. In this demo every harvested part costs 0, so also change the top screen's cost to 1400 before you run it, and confirm the query returns that screen. Use `ORDER BY cost_cents DESC LIMIT 1`. Keep the cost in a bound parameter or a bound comparison if you filter. The `LIMIT` can stay in the SQL text because it is part of the statement, not a user value.

## Exercise 3

In a comment above the condition query, write the unsafe version that concatenates a condition into the SQL string. Then write one condition value that would change the meaning of that string. Leave the real query bound. Do not compile the unsafe version into the program you run.
