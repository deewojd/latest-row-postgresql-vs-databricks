# Keep the Latest Row: PostgreSQL vs. Databricks SQL

A small example inspired by Chapter 5 of *Fundamentals of Data Engineering* by Joe Reis and Matt Housley, "Data Generation in Source Systems."

**The idea:** how a source saves changes informs the SQL you need.

## The problem

Some sources add a new row for every change instead of overwriting the old one. One order can show up three times:

| event_id | order_id | status | updated_at |
|---|---|---|---|
| 1 | 1042 | placed | 2026-12-01 09:00 |
| 3 | 1042 | shipped | 2026-12-02 14:00 |
| 6 | 1042 | delivered | 2026-12-04 11:20 |

The full sample data has 6 rows but only 3 orders. To get each order's current status, keep only its latest row.

## Two ways to do it

| Tool | Typical use | Approach | Script |
|---|---|---|---|
| PostgreSQL | OLTP, often runs the app | `ROW_NUMBER()` in a CTE, then filter | [postgresql_latest_row.sql](postgresql_latest_row.sql) |
| Databricks SQL | OLAP, built for analytics | `QUALIFY` to filter directly | [databricks_latest_row.sql](databricks_latest_row.sql) |

The CTE approach works in both tools. `QUALIFY` is shorter where it is supported.

## Result

Both scripts return the same rows:

| order_id | status | updated_at |
|---|---|---|
| 1042 | delivered | 2026-12-04 11:20 |
| 1043 | shipped | 2026-12-03 16:45 |
| 1044 | placed | 2026-12-03 08:15 |

## How to run

**PostgreSQL**

```bash
psql -d your_database -f postgresql_latest_row.sql
```

**Databricks SQL:** paste `databricks_latest_row.sql` into the SQL editor and run all statements.

Both scripts use temporary objects, so they don't leave tables behind.

## Before building a pipeline, ask

1. What kind of source is it?
2. How does it save changes?
3. How much data does it produce?
4. How fast does it arrive?
