# HR Data Lake on Snowflake

A single source of truth for HR data, built on Snowflake. This project unifies
people data from multiple HR systems (HRIS, ATS, compensation, learning) into
one governed warehouse with three layers:

```
Sources (HRIS / ATS / Comp / LMS)
        │
        ▼
RAW        – landing zone, data as-is from each source system
        │
        ▼
STAGING    – cleaned, typed, deduplicated, conformed keys
        │
        ▼
MARTS      – business-ready models: headcount, attrition, hiring funnel,
             compensation bands, learning completion
        │
        ▼
BI / AI    – Power BI, Tableau, or natural-language queries on governed marts
```

## Why

HR teams typically pull the same numbers from three or more systems by hand,
producing inconsistent headcount, turnover, and compensation figures. This
project shows the modern alternative: land everything once in Snowflake,
model it in SQL, and let every report read from the same marts.

## Layout

- `sql/01_setup.sql` — warehouse, database, schemas, roles
- `sql/02_raw_tables.sql` — raw landing tables + synthetic seed data
- `sql/03_staging.sql` — staging views (cleaning, conformed employee key)
- `sql/04_marts.sql` — mart tables (headcount snapshot, attrition, funnel)
- `sql/05_analytics_queries.sql` — example business questions answered in SQL
- `python/generate_synthetic_hr_data.py` — generate realistic fake HR CSVs
- `python/load_to_snowflake.py` — load CSVs into Snowflake RAW via connector

## Quick start

1. Create a free Snowflake trial account (30 days, $400 credits):
   https://signup.snowflake.com/
2. In Snowsight, open a worksheet and run `sql/01_setup.sql` through
   `sql/04_marts.sql` in order. The seed data in `02` is synthetic, so the
   whole pipeline runs with no external files.
3. Run the queries in `sql/05_analytics_queries.sql` to see headcount,
   attrition rate, time-to-fill, and compa-ratio outputs.
4. Optional: generate larger synthetic data with the Python scripts and load
   it through `python/load_to_snowflake.py` (credentials via environment
   variables, never committed).

## Governance notes

- PII stays in RAW/STAGING; MARTS expose aggregated or masked fields only.
- Use Snowflake masking policies and row-access policies before connecting BI.
- Every mart documents its grain and metric definitions in comments — one
  definition of "headcount" and "attrition" for the whole company.

## Roadmap

- [ ] dbt models replacing hand-run SQL
- [ ] Incremental loads with Snowflake Streams + Tasks
- [ ] Data quality checks (freshness, uniqueness, referential integrity)
- [ ] Power BI semantic model on MARTS
- [ ] Cortex / natural-language querying on governed marts
