-- ==========================================
-- SQL Subqueries & WITH (CTEs) - Parch & Posey Database
-- ==========================================
-- This file covers the Subqueries unit:
-- Subquery formatting, the first subquery,
-- subqueries in WHERE clauses, nested subqueries,
-- and the same solutions rewritten using WITH (CTEs).
--
-- Note: examples use PostgreSQL date functions
-- (DATE_TRUNC, DATE_PART). Other databases differ.
-- ==========================================


-- ==========================================
-- 1. Subquery Formatting
-- ==========================================

-- Subqueries are easy to make unreadable. The important thing is to give
-- the reader (often future-you) a visual cue for which parts of the query
-- execute together. Most people do this by indenting the subquery.

-- ------------------------------------------
-- 1.1 Badly formatted - impossible to decipher
-- ------------------------------------------
SELECT  *FROM (SELECT DATE_TRUNC('day',occurred_at) AS day, channel, COUNT(*) as events FROM web_events GROUP BY 1,2 ORDER BY 3 DESC) sub;

-- ------------------------------------------
-- 1.2 Better - some line breaks, still hard to read
-- ------------------------------------------
SELECT *
FROM (
SELECT DATE_TRUNC('day',occurred_at) AS day,
channel, COUNT(*) as events
FROM web_events 
GROUP BY 1,2
ORDER BY 3 DESC) sub;

-- ------------------------------------------
-- 1.3 Well formatted - indented to the parentheses
-- ------------------------------------------
SELECT *
FROM (SELECT DATE_TRUNC('day',occurred_at) AS day,
                channel, COUNT(*) as events
      FROM web_events 
      GROUP BY 1,2
      ORDER BY 3 DESC) sub;

-- ------------------------------------------
-- 1.4 Outer statements align with the outer query
-- ------------------------------------------
-- If the outer query has its own GROUP BY, ORDER BY, WHERE, or HAVING,
-- indent it at the same level as the outer query. The inner query's
-- GROUP BY / ORDER BY are indented to match the inner table.
SELECT *
FROM (SELECT DATE_TRUNC('day',occurred_at) AS day,
                channel, COUNT(*) as events
      FROM web_events 
      GROUP BY 1,2
      ORDER BY 3 DESC) sub
GROUP BY day, channel, events
ORDER BY 2 DESC;


-- ==========================================
-- 2. Your First Subquery - Solutions
-- ==========================================

-- ------------------------------------------
-- 2.1 Question 1: events per day per channel
-- ------------------------------------------
-- Group by day and channel, then order by the number of events
-- (the third column) to answer the first question quickly.
SELECT DATE_TRUNC('day',occurred_at) AS day,
       channel, COUNT(*) as events
FROM web_events
GROUP BY 1,2
ORDER BY 3 DESC;

-- ------------------------------------------
-- 2.2 Question 2: wrap the query in a subquery
-- ------------------------------------------
-- To get the entire table from question 1 back, include an * in the
-- outer SELECT and alias the subquery table (here: sub).
SELECT *
FROM (SELECT DATE_TRUNC('day',occurred_at) AS day,
                channel, COUNT(*) as events
      FROM web_events 
      GROUP BY 1,2
      ORDER BY 3 DESC) sub;

-- ------------------------------------------
-- 2.3 Question 3: average events per day for each channel
-- ------------------------------------------
SELECT channel, AVG(events) AS average_events
FROM (SELECT DATE_TRUNC('day',occurred_at) AS day,
                channel, COUNT(*) as events
      FROM web_events 
      GROUP BY 1,2) sub
GROUP BY channel
ORDER BY 2 DESC;


-- ==========================================
-- 3. More On Subqueries - Solutions
-- ==========================================

-- ------------------------------------------
-- 3.1 Pull the first month/year combo from orders
-- ------------------------------------------
SELECT DATE_TRUNC('month', MIN(occurred_at)) 
FROM orders;

-- ------------------------------------------
-- 3.2 Average paper quantities for that first month
-- ------------------------------------------
-- Written as two separate queries for readability. The subquery
-- returns the first month, and the outer query filters to it.
SELECT AVG(standard_qty) avg_std, AVG(gloss_qty) avg_gls, AVG(poster_qty) avg_pst
FROM orders
WHERE DATE_TRUNC('month', occurred_at) = 
     (SELECT DATE_TRUNC('month', MIN(occurred_at)) FROM orders);

-- ------------------------------------------
-- 3.3 Total usd spent in that first month
-- ------------------------------------------
SELECT SUM(total_amt_usd)
FROM orders
WHERE DATE_TRUNC('month', occurred_at) = 
      (SELECT DATE_TRUNC('month', MIN(occurred_at)) FROM orders);


-- ==========================================
-- 4. Subquery Mania - Solutions
-- ==========================================

-- ------------------------------------------
-- 4.1 Sales rep in each region with the largest total_amt_usd sales
-- ------------------------------------------
-- Step 1: total sales per rep, along with their region.
SELECT s.name rep_name, r.name region_name, SUM(o.total_amt_usd) total_amt
FROM sales_reps s
JOIN accounts a
ON a.sales_rep_id = s.id
JOIN orders o
ON o.account_id = a.id
JOIN region r
ON r.id = s.region_id
GROUP BY 1,2
ORDER BY 3 DESC;

-- Step 2: max total per region (used in the final query).
SELECT region_name, MAX(total_amt) total_amt
FROM (SELECT s.name rep_name, r.name region_name, SUM(o.total_amt_usd) total_amt
      FROM sales_reps s
      JOIN accounts a
      ON a.sales_rep_id = s.id
      JOIN orders o
      ON o.account_id = a.id
      JOIN region r
      ON r.id = s.region_id
      GROUP BY 1, 2) t1
GROUP BY 1;

-- Step 3: join the two tables on region AND amount matching.
SELECT t3.rep_name, t3.region_name, t3.total_amt
FROM (SELECT region_name, MAX(total_amt) total_amt
      FROM (SELECT s.name rep_name, r.name region_name, SUM(o.total_amt_usd) total_amt
            FROM sales_reps s
            JOIN accounts a
            ON a.sales_rep_id = s.id
            JOIN orders o
            ON o.account_id = a.id
            JOIN region r
            ON r.id = s.region_id
            GROUP BY 1, 2) t1
      GROUP BY 1) t2
JOIN (SELECT s.name rep_name, r.name region_name, SUM(o.total_amt_usd) total_amt
      FROM sales_reps s
      JOIN accounts a
      ON a.sales_rep_id = s.id
      JOIN orders o
      ON o.account_id = a.id
      JOIN region r
      ON r.id = s.region_id
      GROUP BY 1,2
      ORDER BY 3 DESC) t3
ON t3.region_name = t2.region_name AND t3.total_amt = t2.total_amt;

-- ------------------------------------------
-- 4.2 For the region with the largest sales, how many orders?
-- ------------------------------------------
-- Step 1: total usd per region.
SELECT r.name region_name, SUM(o.total_amt_usd) total_amt
FROM sales_reps s
JOIN accounts a
ON a.sales_rep_id = s.id
JOIN orders o
ON o.account_id = a.id
JOIN region r
ON r.id = s.region_id
GROUP BY r.name;

-- Step 2: max amount across regions (via subquery).
-- Alternative: ORDER BY ... DESC LIMIT 1 instead of MAX().
SELECT MAX(total_amt)
FROM (SELECT r.name region_name, SUM(o.total_amt_usd) total_amt
      FROM sales_reps s
      JOIN accounts a
      ON a.sales_rep_id = s.id
      JOIN orders o
      ON o.account_id = a.id
      JOIN region r
      ON r.id = s.region_id
      GROUP BY r.name) sub;

-- Step 3: total orders for the region matching that max amount.
SELECT r.name, COUNT(o.total) total_orders
FROM sales_reps s
JOIN accounts a
ON a.sales_rep_id = s.id
JOIN orders o
ON o.account_id = a.id
JOIN region r
ON r.id = s.region_id
GROUP BY r.name
HAVING SUM(o.total_amt_usd) = (
         SELECT MAX(total_amt)
         FROM (SELECT r.name region_name, SUM(o.total_amt_usd) total_amt
               FROM sales_reps s
               JOIN accounts a
               ON a.sales_rep_id = s.id
               JOIN orders o
               ON o.account_id = a.id
               JOIN region r
               ON r.id = s.region_id
               GROUP BY r.name) sub);
-- Result: Northeast with 2357 orders.

-- ------------------------------------------
-- 4.3 Accounts with more total purchases than the top standard_qty account
-- ------------------------------------------
-- Step 1: account with the most standard_qty paper (plus totals).
SELECT a.name account_name, SUM(o.standard_qty) total_std, SUM(o.total) total
FROM accounts a
JOIN orders o
ON o.account_id = a.id
GROUP BY 1
ORDER BY 2 DESC
LIMIT 1;

-- Step 2: all accounts with more total purchases than that account.
SELECT a.name
FROM orders o
JOIN accounts a
ON a.id = o.account_id
GROUP BY 1
HAVING SUM(o.total) > (SELECT total 
                       FROM (SELECT a.name act_name, SUM(o.standard_qty) tot_std, SUM(o.total) total
                             FROM accounts a
                             JOIN orders o
                             ON o.account_id = a.id
                             GROUP BY 1
                             ORDER BY 2 DESC
                             LIMIT 1) sub);

-- Step 3: count them with another simple subquery.
SELECT COUNT(*)
FROM (SELECT a.name
      FROM orders o
      JOIN accounts a
      ON a.id = o.account_id
      GROUP BY 1
      HAVING SUM(o.total) > (SELECT total 
                             FROM (SELECT a.name act_name, SUM(o.standard_qty) tot_std, SUM(o.total) total
                                   FROM accounts a
                                   JOIN orders o
                                   ON o.account_id = a.id
                                   GROUP BY 1
                                   ORDER BY 2 DESC
                                   LIMIT 1) inner_tab)
     ) counter_tab;

-- ------------------------------------------
-- 4.4 Web events per channel for the biggest lifetime spender
-- ------------------------------------------
-- Step 1: customer with the largest lifetime total_amt_usd.
SELECT a.id, a.name, SUM(o.total_amt_usd) tot_spent
FROM orders o
JOIN accounts a
ON a.id = o.account_id
GROUP BY a.id, a.name
ORDER BY 3 DESC
LIMIT 1;

-- Step 2: event counts per channel for that customer (matched on id).
SELECT a.name, w.channel, COUNT(*)
FROM accounts a
JOIN web_events w
ON a.id = w.account_id AND a.id =  (SELECT id
                                    FROM (SELECT a.id, a.name, SUM(o.total_amt_usd) tot_spent
                                          FROM orders o
                                          JOIN accounts a
                                          ON a.id = o.account_id
                                          GROUP BY a.id, a.name
                                          ORDER BY 3 DESC
                                          LIMIT 1) inner_table)
GROUP BY 1, 2
ORDER BY 3 DESC;

-- ------------------------------------------
-- 4.5 Lifetime average spend of the top 10 spending accounts
-- ------------------------------------------
-- Step 1: the top 10 accounts by total_amt_usd.
SELECT a.id, a.name, SUM(o.total_amt_usd) tot_spent
FROM orders o
JOIN accounts a
ON a.id = o.account_id
GROUP BY a.id, a.name
ORDER BY 3 DESC
LIMIT 10;

-- Step 2: average of those 10 amounts.
SELECT AVG(tot_spent)
FROM (SELECT a.id, a.name, SUM(o.total_amt_usd) tot_spent
      FROM orders o
      JOIN accounts a
      ON a.id = o.account_id
      GROUP BY a.id, a.name
      ORDER BY 3 DESC
      LIMIT 10) temp;

-- ------------------------------------------
-- 4.6 Lifetime average spend, only accounts above the overall per-order average
-- ------------------------------------------
-- Step 1: the average of all orders.
SELECT AVG(o.total_amt_usd) avg_all
FROM orders o;

-- Step 2: accounts whose average per-order spend beats that overall average.
SELECT o.account_id, AVG(o.total_amt_usd)
FROM orders o
GROUP BY 1
HAVING AVG(o.total_amt_usd) > (SELECT AVG(o.total_amt_usd) avg_all FROM orders o);

-- Step 3: average of those values.
SELECT AVG(avg_amt)
FROM (SELECT o.account_id, AVG(o.total_amt_usd) avg_amt
      FROM orders o
      GROUP BY 1
      HAVING AVG(o.total_amt_usd) > (SELECT AVG(o.total_amt_usd) avg_all FROM orders o)) temp_table;


-- ==========================================
-- 5. WITH (CTE) Solutions
-- ==========================================
-- The same six solutions, restructured with WITH.
-- A CTE is defined once up front and then used like any table,
-- which usually reads much more naturally than deep nesting.

-- ------------------------------------------
-- 5.1 First WITH: average events per day for each channel
-- ------------------------------------------
-- The inner query becomes the CTE "events".
WITH events AS (
          SELECT DATE_TRUNC('day',occurred_at) AS day, 
                 channel, COUNT(*) as events
          FROM web_events 
          GROUP BY 1,2)

SELECT channel, AVG(events) AS average_events
FROM events
GROUP BY channel
ORDER BY 2 DESC;

-- ------------------------------------------
-- 5.2 Multiple CTEs chained together
-- ------------------------------------------
-- You can add more and more tables with WITH, comma-separated.
WITH table1 AS (
          SELECT *
          FROM web_events),

     table2 AS (
          SELECT *
          FROM accounts)

SELECT *
FROM table1
JOIN table2
ON table1.account_id = table2.id;

-- ------------------------------------------
-- 5.3 Sales rep in each region with the largest total_amt_usd sales
-- ------------------------------------------
WITH t1 AS (
     SELECT s.name rep_name, r.name region_name, SUM(o.total_amt_usd) total_amt
     FROM sales_reps s
     JOIN accounts a
     ON a.sales_rep_id = s.id
     JOIN orders o
     ON o.account_id = a.id
     JOIN region r
     ON r.id = s.region_id
     GROUP BY 1,2
     ORDER BY 3 DESC), 
t2 AS (
     SELECT region_name, MAX(total_amt) total_amt
     FROM t1
     GROUP BY 1)
SELECT t1.rep_name, t1.region_name, t1.total_amt
FROM t1
JOIN t2
ON t1.region_name = t2.region_name AND t1.total_amt = t2.total_amt;

-- ------------------------------------------
-- 5.4 For the region with the largest sales, how many orders?
-- ------------------------------------------
WITH t1 AS (
     SELECT r.name region_name, SUM(o.total_amt_usd) total_amt
     FROM sales_reps s
     JOIN accounts a
     ON a.sales_rep_id = s.id
     JOIN orders o
     ON o.account_id = a.id
     JOIN region r
     ON r.id = s.region_id
     GROUP BY r.name), 
t2 AS (
     SELECT MAX(total_amt)
     FROM t1)
SELECT r.name, COUNT(o.total) total_orders
FROM sales_reps s
JOIN accounts a
ON a.sales_rep_id = s.id
JOIN orders o
ON o.account_id = a.id
JOIN region r
ON r.id = s.region_id
GROUP BY r.name
HAVING SUM(o.total_amt_usd) = (SELECT * FROM t2);

-- ------------------------------------------
-- 5.5 Accounts with more total purchases than the top standard_qty account
-- ------------------------------------------
WITH t1 AS (
     SELECT a.name account_name, SUM(o.standard_qty) total_std, SUM(o.total) total
     FROM accounts a
     JOIN orders o
     ON o.account_id = a.id
     GROUP BY 1
     ORDER BY 2 DESC
     LIMIT 1), 
t2 AS (
     SELECT a.name
     FROM orders o
     JOIN accounts a
     ON a.id = o.account_id
     GROUP BY 1
     HAVING SUM(o.total) > (SELECT total FROM t1))
SELECT COUNT(*)
FROM t2;

-- ------------------------------------------
-- 5.6 Web events per channel for the biggest lifetime spender
-- ------------------------------------------
WITH t1 AS (
     SELECT a.id, a.name, SUM(o.total_amt_usd) tot_spent
     FROM orders o
     JOIN accounts a
     ON a.id = o.account_id
     GROUP BY a.id, a.name
     ORDER BY 3 DESC
     LIMIT 1)
SELECT a.name, w.channel, COUNT(*)
FROM accounts a
JOIN web_events w
ON a.id = w.account_id AND a.id =  (SELECT id FROM t1)
GROUP BY 1, 2
ORDER BY 3 DESC;

-- ------------------------------------------
-- 5.7 Lifetime average spend of the top 10 spending accounts
-- ------------------------------------------
WITH t1 AS (
     SELECT a.id, a.name, SUM(o.total_amt_usd) tot_spent
     FROM orders o
     JOIN accounts a
     ON a.id = o.account_id
     GROUP BY a.id, a.name
     ORDER BY 3 DESC
     LIMIT 10)
SELECT AVG(tot_spent)
FROM t1;

-- ------------------------------------------
-- 5.8 Lifetime average spend, only accounts above the overall per-order average
-- ------------------------------------------
WITH t1 AS (
     SELECT AVG(o.total_amt_usd) avg_all
     FROM orders o
     JOIN accounts a
     ON a.id = o.account_id),
t2 AS (
     SELECT o.account_id, AVG(o.total_amt_usd) avg_amt
     FROM orders o
     GROUP BY 1
     HAVING AVG(o.total_amt_usd) > (SELECT * FROM t1))
SELECT AVG(avg_amt)
FROM t2;


-- ==========================================
-- 6. Additional Notes: Subqueries vs. WITH
-- ==========================================

-- 6.1 Subquery in FROM (derived table)
-- The subquery must be aliased; it behaves like a temporary table.
SELECT sub.channel, sub.events
FROM (SELECT channel, COUNT(*) AS events
      FROM web_events
      GROUP BY channel) sub
WHERE sub.events > 100;

-- 6.2 Subquery in WHERE (scalar subquery)
-- Must return a single value; runs once against the outer rows.
SELECT a.name
FROM accounts a
WHERE a.id IN (SELECT account_id
               FROM orders
               WHERE total_amt_usd > 5000);

-- 6.3 Subquery in SELECT
-- Also must be scalar; useful for pulling a single comparison value.
SELECT a.name,
       (SELECT MAX(total_amt_usd)
        FROM orders o
        WHERE o.account_id = a.id) AS biggest_order
FROM accounts a;

-- 6.4 Correlated subquery
-- References the outer query, so it is re-evaluated per row.
-- Powerful, but slower than a JOIN on large tables.
SELECT a.name
FROM accounts a
WHERE EXISTS (SELECT 1
              FROM orders o
              WHERE o.account_id = a.id
              AND o.total_amt_usd > 10000);

-- 6.5 The same idea as a CTE
-- Readability win: name the intermediate result once,
-- then reuse it without repeating the whole block.
WITH big_orders AS (
     SELECT account_id
     FROM orders
     WHERE total_amt_usd > 10000)

SELECT a.name
FROM accounts a
JOIN big_orders bo
ON a.id = bo.account_id;

-- ==========================================
-- End of SQL Subqueries & WITH
-- ==========================================