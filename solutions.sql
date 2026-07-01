-- ============================================================
-- Northwind (PostgreSQL) — SQL exercises
-- Author: Kristiyan Ivanov Milanov
-- Database: pthom/northwind_psql
-- Concepts: filtering, aggregation, joins, subqueries,
--           HAVING, set logic, window functions, DML + integrity
-- ============================================================


-- =======================  1.1  INITIATION  =======================

-- 1. Names and contact titles of all customers.
SELECT company_name, contact_name, contact_title
FROM customers;

-- 2. All employees, ordered alphabetically by last name.
SELECT employee_id, last_name, first_name
FROM employees
ORDER BY last_name ASC;

-- 3. All products priced above $20.
SELECT product_id, product_name, unit_price
FROM products
WHERE unit_price > 20
ORDER BY unit_price DESC;

-- 4. How many products are in the catalogue? Min, max and average price.
SELECT COUNT(*)              AS n_products,
       MIN(unit_price)       AS min_price,
       MAX(unit_price)       AS max_price,
       ROUND(AVG(unit_price), 2) AS avg_price
FROM products;

-- 5. How many products are priced between $20 and $50, and their average price?
SELECT COUNT(*)                  AS n_products,
       ROUND(AVG(unit_price), 2) AS avg_price
FROM products
WHERE unit_price BETWEEN 20 AND 50;

-- 6. How many orders were placed by customers located in the USA
--    (based on the customer's country, not the order).
SELECT COUNT(*) AS n_orders_from_us_customers
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE c.country = 'USA';

-- 7. Total number of products per category.
SELECT c.category_name,
       COUNT(p.product_id) AS n_products
FROM categories c
LEFT JOIN products p ON p.category_id = c.category_id
GROUP BY c.category_name
ORDER BY n_products DESC;

-- 8. In which countries do we have customers? Unique list.
SELECT DISTINCT country
FROM customers
ORDER BY country;


-- =======================  1.2  INTERMEDIATE  =====================

-- 9. Order details (product name, quantity, order id) for every order
--    that contains at least one product priced above $20.
SELECT p.product_name, od.quantity, od.order_id
FROM order_details od
JOIN products p ON od.product_id = p.product_id
WHERE od.order_id IN (
    SELECT od2.order_id
    FROM order_details od2
    JOIN products p2 ON od2.product_id = p2.product_id
    WHERE p2.unit_price > 20
)
ORDER BY od.order_id;

-- 10. Number of orders per customer, only for customers with more than 5 orders.
SELECT c.company_name,
       COUNT(o.order_id) AS n_orders
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
GROUP BY c.company_name
HAVING COUNT(o.order_id) > 5
ORDER BY n_orders DESC;

-- 11. Employees who supported (handled) at least one order.
SELECT DISTINCT e.employee_id, e.last_name, e.first_name
FROM employees e
JOIN orders o ON o.employee_id = e.employee_id
ORDER BY e.last_name;

-- 12. Customers (name + company) with number of orders and total spent.
SELECT c.contact_name,
       c.company_name,
       COUNT(DISTINCT o.order_id)                                  AS n_orders,
       ROUND(SUM(od.unit_price * od.quantity * (1 - od.discount))::numeric, 2) AS total_spent
FROM customers c
JOIN orders o        ON o.customer_id = c.customer_id
JOIN order_details od ON od.order_id  = o.order_id
GROUP BY c.contact_name, c.company_name
ORDER BY total_spent DESC;


-- =======================  1.3  ADVANCED  =========================

-- 13. Customers who bought a product from category "Beverages"
--     but never from "Condiments".
SELECT DISTINCT c.company_name
FROM customers c
JOIN orders o         ON o.customer_id  = c.customer_id
JOIN order_details od ON od.order_id    = o.order_id
JOIN products p       ON p.product_id   = od.product_id
JOIN categories cat   ON cat.category_id = p.category_id
WHERE cat.category_name = 'Beverages'
  AND c.customer_id NOT IN (
      SELECT c2.customer_id
      FROM customers c2
      JOIN orders o2         ON o2.customer_id  = c2.customer_id
      JOIN order_details od2 ON od2.order_id    = o2.order_id
      JOIN products p2       ON p2.product_id   = od2.product_id
      JOIN categories cat2   ON cat2.category_id = p2.category_id
      WHERE cat2.category_name = 'Condiments'
  )
ORDER BY c.company_name;

-- 14. Every employee with their salary and their rank (by salary) within
--     their department, using a window function.
--     NOTE: base Northwind has no salary/department columns, so the exercise
--     requires enriching the schema first (see below), then ranking.
ALTER TABLE employees ADD COLUMN IF NOT EXISTS department TEXT;
ALTER TABLE employees ADD COLUMN IF NOT EXISTS salary NUMERIC;

SELECT employee_id,
       last_name,
       department,
       salary,
       RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS salary_rank
FROM employees
WHERE salary IS NOT NULL
ORDER BY department, salary_rank;


-- =======================================================================
-- 2. RELATIONAL DB MANAGEMENT — INSERT / DELETE & DATA INTEGRITY
-- =======================================================================

-- 2.1  Insert data so a query above returns a different result.
--      Example: add a US customer so query 6 increases.
INSERT INTO customers (customer_id, company_name, contact_name, contact_title, country)
VALUES ('ZZZTL', 'Demo Analytics LLC', 'Test Contact', 'Owner', 'USA');

-- 2.2  Force a data inconsistency: a reports_to loop (A reports to B, B reports to A).
--      This models a real-world hierarchy error.
INSERT INTO employees (employee_id, last_name, first_name, reports_to)
VALUES (9001, 'Loop', 'Ana',   9002),
       (9002, 'Loop', 'Bruno', 9001);
-- In production, such cycles cause infinite recursion in org-chart queries and
-- are prevented with FK constraints, CHECK constraints, triggers, or app-level
-- validation. Northwind's reports_to is a self-referencing FK but does not
-- block cycles by itself.

-- 2.3  Clean up: remove the rows inserted above to restore a consistent state.
DELETE FROM employees WHERE employee_id IN (9001, 9002);
DELETE FROM customers WHERE customer_id = 'ZZZTL';
