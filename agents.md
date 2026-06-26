# Data Pipeline Implementation Standards


## 1. System Architecture Overview
The pipeline follows a strict ELT (Extract, Load, Transform) pattern to ensure modularity and ease of debugging.

Orchestrator: Airflow (managed via Astro CLI).
Transformation Engine: dbt-postgres.
Storage: PostgreSQL (hosted or local container).
Interface: Python (for DAGs/Loaders)
SQL (for dbt models)

## 2. Layered Data Strategy

To maintain a clean Snowflake instance, all data must pass through these specific schemas

### A. The Ingestion Layer (Schema: raw_data)
Ownership: Airflow (Python/Astro SDK).
The Rule: This is a "Landing Zone." Data is loaded here exactly as it exists in the source (API, CSV, or external DB).
Action: No SQL logic, no dbt, and no manual edits. If the source data is "dirty," it stays dirty here. This ensures you always have an untampered audit trail.

### B. The Cleaning Layer (Schema: staging)
Ownership: dbt (SQL)
The Rule: This layer has a 1-to-1 relationship with your raw tables. If you have raw_data.orders, you create staging.stg_orders.
Action: Perform "light" transformations: renaming cryptic columns (e.g., c_id to customer_id), casting data types (e.g., string to timestamp), and basic filtering (e.g., removing test records).

### C. The Logic Layer (Schema: intermediate)
Ownership: dbt (SQL).
The Rule: This is the "Engine Room" where complex business rules live. These models are built by referencing multiple staging models.
Action: Perform heavy joins, aggregations, and window functions. For example, joining stg_orders with stg_payments to calculate a total_paid_amount. These tables are for internal dbt use and usually aren't exposed to BI tools.

### D. The Presentation Layer (Schema: analytics)
Ownership: dbt (SQL).
The Rule: This is the final "Source of Truth" for your end-users. These are typically modeled as Dimensions (who/what) and Facts (quantitative actions).
Action: Create clean, wide tables like fct_orders or dim_customers. These are the only tables your BI tool (Tableau, Looker, etc.) should ever query.

## 3. Implementation Protocols

### A. The "Load" Protocol (Python/Airflow)
Tooling: Use Astro SDK or standard PostgresOperator.
Constraint: Python scripts must only move data from Source → raw_data.
No Transformations: Do not perform pandas cleaning in the Airflow task. Load it "ugly" into Postgres and let dbt clean it.

### B. The "Transform" Protocol (dbt)
File Naming: File names must be lowercase and match the intended table name (e.g., stg_orders.sql).
Idempotency: Every model must be re-runnable. Use CREATE OR REPLACE logic (default dbt behavior).
References: Never hardcode table names. Always use {{ source() }} for raw data and {{ ref() }} for downstream models.
One Model, One File: Do not append new versions of logic to new files. Update the existing file to maintain lineage.

### C. The "Orchestration" Protocol (Cosmos)
Visibility: Use astronomer-cosmos to parse the dbt project into the Airflow Graph.
Connection: Do not use profiles.yml. Use the Airflow Connection ID postgres_default.


## 4. Development Workflow
When adding a new data source, follow these steps in order:
Ingest: Create an Airflow DAG task to load the new data into raw_data.new_table.
Declare: Add the table to models/staging/sources.yml.
Stage: Create models/staging/stg_new_table.sql with basic casting/renaming.
Test: Run dbt test to ensure primary keys are unique and non-null.
Build: Create the final Mart in models/marts/ for the end-user.

## 5. Maintenance & TroubleshootingSchema 
Changes: If a source column changes, update the stg_ model immediately.
Failure: If a dbt task fails in Airflow, check the dbt logs inside the Airflow UI.
Cleanup: Use astro dev restart to refresh the local Docker environment if Postgres locks occur.