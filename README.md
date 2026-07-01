# SQL Analytics on Northwind (PostgreSQL)

A set of SQL exercises solved against the classic **Northwind** sample database, running locally on **PostgreSQL** via Docker. Covers the core skills data-analyst roles screen for: filtering, aggregation, multi-table joins, subqueries, `HAVING`, set logic, **window functions**, and DML with data-integrity reasoning.

## Contents

```
solutions.sql          # all queries, grouped: initiation → intermediate → advanced → DML
database/
  northwind.sql        # schema + sample data (pthom/northwind_psql)
  docker-compose.yml   # spins up PostgreSQL preloaded with Northwind
  ER.png               # entity-relationship diagram
  NORTHWIND_LICENSE    # license for the Northwind dataset
```

## Skills demonstrated

- **Aggregation & grouping** — `COUNT`, `MIN/MAX/AVG`, `GROUP BY`, `HAVING` (Q4–Q10)
- **Joins across 4+ tables** — customers → orders → order_details → products → categories (Q12–Q13)
- **Subqueries & set logic** — `IN` / `NOT IN` to express "bought X but not Y" (Q9, Q13)
- **Window functions** — `RANK() OVER (PARTITION BY … ORDER BY …)` (Q14)
- **Revenue math** — `SUM(unit_price * quantity * (1 - discount))` (Q12)
- **DML & integrity** — `INSERT` / `DELETE`, and reasoning about a `reports_to` cycle and how relational DBs prevent inconsistency (Section 2)

## Run it

```bash
cd database
docker-compose up        # starts PostgreSQL with Northwind preloaded
# then connect (pgAdmin, DBeaver, or CLI) and run the statements in ../solutions.sql
psql -h localhost -U postgres -d northwind -f ../solutions.sql
```

## Notes

Northwind models a fictional company (products, orders, employees, customers). The base schema has no `salary`/`department` columns, so Q14 first enriches the `employees` table before ranking — demonstrating both schema changes and window functions.

Dataset: [pthom/northwind_psql](https://github.com/pthom/northwind_psql) (see `database/NORTHWIND_LICENSE`).
Author: Kristiyan Ivanov Milanov — MSc Data Analytics & Business Intelligence (UIB).
