1. Data Staging

Extracted raw data from the Zagimore source system into a staging schema
Applied data quality checks, null handling, and type casting
Staging tables act as a buffer between source and warehouse layers

2. Dimension Tables

Designed and created all dimension tables following star schema principles
Applied surrogate key management and referential integrity constraints
Populated dimensions with cleaned, conformed attributes

3. ETL Pipeline

Developed full Extract, Transform, Load (ETL) workflows using SQL
Modular stored procedures for each stage of the pipeline
Error handling and logging built into each procedure

4. Fact Table

Created grain-level transactional fact tables
Linked to dimension tables via surrogate keys
Supports additive, semi-additive, and non-additive measures

5. Aggregation Tables

One-way aggregates — pre-computed summaries for high-frequency query patterns
Monthly aggregates — period-level rollups for trend and time-series analysis
Significantly reduces query execution time for BI and reporting layers

6. Snapshot Tables

Periodic snapshots — captures status of metrics at regular time intervals
Accumulating snapshots — tracks lifecycle stages of business processes end-to-end

7. Slowly Changing Dimensions (SCD)

SCD Type 1 — overwrites old values when a dimension attribute changes (no history retained)
SCD Type 2 — adds a new row with effective date and expiry date to preserve full history
Both strategies implemented with stored procedures and automated triggers

8. Daily Refresh Procedures

Daily fact refresh — loads incremental transactional data into fact tables
Dimension refresh — detects and applies Type 1 and Type 2 changes from source
