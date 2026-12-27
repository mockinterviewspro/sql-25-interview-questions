-- 25 SQL interview questions: every query from the video.
-- Made for PostgreSQL. Run 01_tables.sql first.
-- Some queries show an error or a wrong answer on purpose. That is the point of the question: watch the video for the reason.


-- ============================================================
-- Question 1. What is the difference between WHERE and HAVING?
-- ============================================================

SELECT dept, COUNT(*)
FROM employees
WHERE COUNT(*) > 2
GROUP BY dept;

SELECT dept, COUNT(*) AS people
FROM employees
GROUP BY dept
HAVING COUNT(*) > 2;

SELECT dept, COUNT(*) AS people
FROM employees
WHERE salary >= 60000
GROUP BY dept
HAVING COUNT(*) > 2;


-- ============================================================
-- Question 2. DELETE, TRUNCATE and DROP: what is the difference?
-- ============================================================

BEGIN;
DELETE FROM employees
WHERE dept = 'Sales';
SELECT COUNT(*) FROM employees;

ROLLBACK;
BEGIN;
TRUNCATE TABLE employees;
SELECT COUNT(*) FROM employees;

ROLLBACK;
SELECT COUNT(*) FROM employees;

BEGIN;
DROP TABLE employees;
SELECT * FROM employees;

ROLLBACK;


-- ============================================================
-- Question 3. What is the difference between UNION and UNION ALL?
-- ============================================================

SELECT name FROM online_buyers
UNION
SELECT name FROM store_buyers;

SELECT name FROM online_buyers
UNION ALL
SELECT name FROM store_buyers;


-- ============================================================
-- Question 4. Explain primary key, unique key and foreign key
-- ============================================================

INSERT INTO customers
VALUES (1, 'Esha', 'esha@shop.com');

INSERT INTO customers
VALUES (5, 'Esha', 'asha@shop.com');

INSERT INTO orders
VALUES (105, 99, 400, 'paid');


-- ============================================================
-- Question 5. Are COUNT(*) and COUNT(column) the same?
-- ============================================================

SELECT COUNT(*)          AS all_rows,
       COUNT(manager_id) AS has_manager,
       COUNT(DISTINCT dept) AS depts
FROM employees;


-- ============================================================
-- Question 6. In what order does SQL run a query?
-- ============================================================

SELECT name, salary * 12 AS yearly
FROM employees
WHERE yearly > 1000000;

SELECT name, salary * 12 AS yearly
FROM employees
WHERE salary * 12 > 1000000
ORDER BY yearly;


-- ============================================================
-- Question 7. Explain the joins. How many rows does each one return?
-- ============================================================

SELECT c.name, o.id
FROM customers c
INNER JOIN orders o
  ON o.customer_id = c.id;

SELECT c.name, o.id
FROM customers c
LEFT JOIN orders o
  ON o.customer_id = c.id;

SELECT c.name, o.id
FROM customers c
RIGHT JOIN orders o
  ON o.customer_id = c.id;

SELECT c.name, o.id
FROM customers c
FULL JOIN orders o
  ON o.customer_id = c.id;


-- ============================================================
-- Question 8. Find the customers who have never placed an order
-- ============================================================

SELECT c.name
FROM customers c
LEFT JOIN orders o
  ON o.customer_id = c.id
WHERE o.id IS NULL;


-- ============================================================
-- Question 9. You wrote a LEFT JOIN, but some customers disappeared. Why?
-- ============================================================

SELECT c.name, o.amount
FROM customers c
LEFT JOIN orders o
  ON o.customer_id = c.id
WHERE o.status = 'paid';

SELECT c.name, o.amount
FROM customers c
LEFT JOIN orders o
  ON o.customer_id = c.id
 AND o.status = 'paid';


-- ============================================================
-- Question 10. Find the employees who earn more than their manager
-- ============================================================

SELECT e.name, e.salary,
       m.name AS manager, m.salary AS manager_salary
FROM employees e
JOIN employees m
  ON e.manager_id = m.id
WHERE e.salary > m.salary;


-- ============================================================
-- Question 11. Why does NOT IN return nothing?
-- ============================================================

SELECT name FROM customers
WHERE id NOT IN
  (SELECT customer_id FROM orders);

SELECT name FROM customers c
WHERE NOT EXISTS
  (SELECT 1 FROM orders o
   WHERE o.customer_id = c.id);


-- ============================================================
-- Question 12. After a join, the total became too high. What happened?
-- ============================================================

SELECT SUM(o.amount) AS total
FROM orders o
JOIN order_items i
  ON i.order_id = o.id;

SELECT SUM(o.amount) AS total
FROM orders o
WHERE EXISTS
  (SELECT 1 FROM order_items i
   WHERE i.order_id = o.id);


-- ============================================================
-- Question 13. Find the second highest salary
-- ============================================================

SELECT salary FROM employees
ORDER BY salary DESC
LIMIT 1 OFFSET 1;

SELECT MAX(salary) AS second_highest
FROM employees
WHERE salary <
  (SELECT MAX(salary) FROM employees);

SELECT DISTINCT salary FROM (
  SELECT salary,
    DENSE_RANK() OVER (ORDER BY salary DESC) AS rnk
  FROM employees
) t
WHERE rnk = 2;


-- ============================================================
-- Question 14. ROW_NUMBER, RANK and DENSE_RANK: what is the difference?
-- ============================================================

SELECT name, salary,
  ROW_NUMBER() OVER (ORDER BY salary DESC) AS row_num,
  RANK()       OVER (ORDER BY salary DESC) AS rnk,
  DENSE_RANK() OVER (ORDER BY salary DESC) AS dense
FROM employees;


-- ============================================================
-- Question 15. Show the top two earners in each department
-- ============================================================

WITH ranked AS (
  SELECT name, dept, salary,
    ROW_NUMBER() OVER (PARTITION BY dept
                       ORDER BY salary DESC) AS rn
  FROM employees
)
SELECT name, dept, salary
FROM ranked
WHERE rn <= 2;


-- ============================================================
-- Question 16. Find the duplicates and delete them, but keep one copy
-- ============================================================

SELECT email, COUNT(*) AS times
FROM contacts
GROUP BY email
HAVING COUNT(*) > 1;

DELETE FROM contacts
WHERE id NOT IN (
  SELECT MIN(id)
  FROM contacts
  GROUP BY email
);

SELECT * FROM contacts;


-- ============================================================
-- Question 17. Find the employees who earn more than their department average
-- ============================================================

SELECT name, dept, salary
FROM employees e
WHERE salary >
  (SELECT AVG(salary)
   FROM employees
   WHERE dept = e.dept);

SELECT name, dept, salary FROM (
  SELECT *, AVG(salary)
    OVER (PARTITION BY dept) AS dept_avg
  FROM employees
) t
WHERE salary > dept_avg;


-- ============================================================
-- Question 18. Subquery, CTE or temp table: when do you use which?
-- ============================================================

WITH dept_pay AS (
  SELECT dept, AVG(salary) AS avg_pay
  FROM employees
  GROUP BY dept
)
SELECT dept, avg_pay
FROM dept_pay
WHERE avg_pay > 60000;

SELECT dept, avg_pay
FROM (
  SELECT dept, AVG(salary) AS avg_pay
  FROM employees
  GROUP BY dept
) t
WHERE avg_pay > 60000;

CREATE TEMP TABLE dept_pay AS
SELECT dept, AVG(salary) AS avg_pay
FROM employees
GROUP BY dept;
SELECT * FROM dept_pay;


-- ============================================================
-- Question 19. What is the difference between a view and a materialized view?
-- ============================================================

CREATE VIEW paid_view AS
SELECT SUM(amount) AS total
FROM orders WHERE status = 'paid';

CREATE MATERIALIZED VIEW paid_saved AS
SELECT SUM(amount) AS total
FROM orders WHERE status = 'paid';

SELECT v.total AS view, m.total AS materialized FROM paid_view v, paid_saved m;

INSERT INTO orders
VALUES (106, 4, 600, 'paid');
SELECT v.total AS view, m.total AS materialized FROM paid_view v, paid_saved m;

REFRESH MATERIALIZED VIEW paid_saved;
SELECT v.total AS view, m.total AS materialized FROM paid_view v, paid_saved m;


-- ============================================================
-- Question 20. Calculate a running total
-- ============================================================

SELECT day_no, amount,
  SUM(amount) OVER (ORDER BY day_no) AS running_total
FROM daily_sales;

INSERT INTO daily_sales VALUES(3,70);

SELECT day_no, amount,
  SUM(amount) OVER (ORDER BY day_no) AS running_total
FROM daily_sales;

SELECT day_no, amount,
  SUM(amount) OVER (ORDER BY day_no
    ROWS UNBOUNDED PRECEDING) AS running_total
FROM daily_sales;


-- ============================================================
-- Question 21. Compare each month with the month before
-- ============================================================

SELECT month_no, amount,
  LAG(amount) OVER (ORDER BY month_no) AS last_month
FROM monthly_sales;

SELECT month_no, amount, last_month,
  100.0 * (amount - last_month)
        / last_month AS growth_pct
FROM (
  SELECT month_no, amount,
    LAG(amount) OVER (ORDER BY month_no) AS last_month
  FROM monthly_sales
) t;


-- ============================================================
-- Question 22. Turn rows into columns
-- ============================================================

SELECT city,
  SUM(CASE WHEN month = 'Jan'
      THEN amount END) AS jan,
  SUM(CASE WHEN month = 'Feb'
      THEN amount END) AS feb
FROM city_sales
GROUP BY city;


-- ============================================================
-- Question 23. Find the longest login streak
-- ============================================================

WITH g AS (
  SELECT user_name, day_no,
    day_no - ROW_NUMBER() OVER (
      PARTITION BY user_name
      ORDER BY day_no) AS grp
  FROM logins
)
SELECT user_name, MIN(day_no) AS from_day,
       COUNT(*) AS streak
FROM g
GROUP BY user_name, grp
ORDER BY streak DESC;


-- ============================================================
-- Question 24. Your query is slow. What do you do?
-- ============================================================

CREATE TABLE users(id INT, email TEXT);
INSERT INTO users SELECT i,'user'||i||'@shop.com' FROM generate_series(1,200000) i;
ANALYZE users;

EXPLAIN ANALYZE SELECT * FROM users WHERE email = 'user777@shop.com';

CREATE INDEX idx_users_email ON users(email);ANALYZE users;

EXPLAIN ANALYZE SELECT * FROM users WHERE email = 'user777@shop.com';

EXPLAIN ANALYZE SELECT * FROM users WHERE UPPER(email) = 'USER777@SHOP.COM';


-- ============================================================
-- Question 25. What is a transaction, and what is ACID?
-- ============================================================

BEGIN;
UPDATE accounts SET balance = balance + 5000
WHERE name = 'Bilal';
UPDATE accounts SET balance = balance - 5000
WHERE name = 'Asha';
COMMIT;

ROLLBACK;

SELECT * FROM accounts;

BEGIN;
UPDATE accounts SET balance = balance - 300
WHERE name = 'Asha';
UPDATE accounts SET balance = balance + 300
WHERE name = 'Bilal';
COMMIT;
SELECT * FROM accounts ORDER BY name;
