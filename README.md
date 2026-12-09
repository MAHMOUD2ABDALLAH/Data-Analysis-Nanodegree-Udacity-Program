<<<<<<< Updated upstream
# Data Analysis SQL Nanodegree Udacity Program
Learn how to execute core SQL commands to define, select, manipulate, control access, aggregate, and join data and data tables. Understand when and how to use subqueries, several window functions, and partitions to complete complex tasks. Clean data, optimize SQL queries and write select advanced JOINs to enhance analysis performance.

## Visual Proof of Progress

### 1. Entity Relationship Diagram (ERD)
The diagram below shows how data is structured in the Parch & Posey database. 

<img width="812" height="560" alt="Parch & Posey ERD" src="https://github.com/user-attachments/assets/8a872786-9c3b-4735-bf28-f9a0e5fc6902" />


## Progress Tracker

* [x] Basic SQL
* [x] SQL Joins
* [x] SQL Aggregations 
* [ ] SQL Subqueries & Temporary Tables **IN PROGRESS**
* [ ] SQL Data Cleaning
* [ ] [Advanced] SQL Window Functions
* [ ] [Advanced] SQL Advanced JOINs & Performance Tuning
* [ ] Congratulations!
* [ ] What's Next for NanoDegree
=======
# Data Analysis SQL Nanodegree Udacity Program - SQL Subqueries & Temporary Tables

Learn how to execute core SQL commands to define, select, manipulate, control access, aggregate, and join data and data tables. Understand when and how to use subqueries, several window functions, and partitions to complete complex tasks. Clean data, optimize SQL queries and write select advanced JOINs to enhance analysis performance.

This branch focuses on breaking complex questions into smaller, readable pieces using subqueries and `WITH` (CTE) temporary tables. All practice queries and solutions for this section can be found in the `sql_subqueries_with_queries.sql` file.

## SQL Subqueries & Temporary Tables Recap

### Subquery Types
| Statement | How to Use It | Other Details |
| :--- | :--- | :--- |
| Subquery in `FROM` | `FROM (SELECT ...) sub` | Also called a derived table. Must be **aliased**; behaves like a temporary table for the outer query. |
| Subquery in `WHERE` (scalar) | `WHERE col = (SELECT ...)` | Must return a single value. Runs once and is compared against each outer row. |
| Subquery in `WHERE` (`IN`) | `WHERE id IN (SELECT ...)` | Returns a list of values, so the outer query can match against many results at once. |
| Subquery in `SELECT` | `SELECT (SELECT ...) AS col` | Must be scalar. Useful for pulling one comparison value (e.g. a max) alongside each row. |
| Correlated subquery | `WHERE EXISTS (SELECT 1 ... WHERE o.account_id = a.id)` | References the outer query, so it is re-evaluated for every row. Powerful but slower than a `JOIN`. |
| Nested subqueries | `FROM (SELECT ... FROM (SELECT ...) t1) t2` | Subqueries inside subqueries. Keep nesting shallow — beyond two levels readability drops fast. |

### Temporary Tables with `WITH` (CTEs)
| Statement | How to Use It | Other Details |
| :--- | :--- | :--- |
| `WITH` (CTE) | `WITH t1 AS (SELECT ...) SELECT * FROM t1;` | Defines a named temporary result set that is used like any other table in the main query. |
| Multiple CTEs | `WITH t1 AS (...), t2 AS (...) SELECT ...` | Comma-separated definitions. Each CTE can reference the ones defined before it. |
| Chaining CTEs | `t2 AS (SELECT ... FROM t1)` | Build a complex answer step by step: aggregate → find the max → join back. |
| CTE inside a subquery | `HAVING SUM(o.total_amt_usd) = (SELECT * FROM t2)` | A CTE can be referenced inside a `WHERE`/`HAVING` subquery just like a normal table. |

### Formatting & Readability
| Rule | How to Use It | Other Details |
| :--- | :--- | :--- |
| Indent the subquery | Indent inner columns all the way to the parentheses | Gives the reader a visual cue for which parts execute together. |
| Align outer clauses | Put outer `GROUP BY` / `ORDER BY` / `WHERE` at the outer query's level | The inner query's `GROUP BY` / `ORDER BY` stay indented to match the inner table. |
| Alias the subquery table | `... ) sub` / `... ) t1` | Required for `FROM` subqueries; meaningful names (`t1`, `t2`) make multi-step logic easier to follow. |
| Prefer `WITH` for multi-step logic | `WITH t1 AS (...), t2 AS (...)` | Reads top-to-bottom and avoids repeating the same inner query twice. |

*Note: a `FROM` subquery **must** have an alias, and column aliases defined inside a subquery carry into the outer query (e.g. `total_amt`). Aggregates cannot appear in a `WHERE` clause — to filter on an aggregate, use `HAVING` or wrap the aggregate in a subquery. A CTE is scoped to the single query that defines it; it is not a persistent table.*

### Query Structure Best Practices
When writing subquery or CTE queries, build the result in stages and keep each stage readable: indent nested queries, alias every derived table, and use `WITH` when the same intermediate result is needed more than once. The standard structure is:

```sql
WITH t1 AS (
    SELECT column, AGG(column) AS metric
    FROM table
    JOIN other_table ON table.id = other_table.id
    GROUP BY column
    ORDER BY metric DESC),

t2 AS (
    SELECT column, MAX(metric) AS max_metric
    FROM t1
    GROUP BY column)

SELECT t1.column, t1.metric
FROM t1
JOIN t2
ON t1.column = t2.column AND t1.metric = t2.max_metric
ORDER BY t1.metric DESC;
>>>>>>> Stashed changes
