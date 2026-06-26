# README
Ongoing Data Warehouse Implementation Project from Boston University.

### Overview
This repository contains data warehousing code for the Cook County Assessor's Parcel Warehouse project.

The ETL scripts pull data into the designated data warehouse in Snowflake. Dbt models are used to transform and model the data into staging for initial cleanup and reference tables. Intermediate tables for transforms using dbt ready for gold layer table views.

Set up dbt profiles to match data warehouse environments and passwords.

This project contains the following components:

- ETL scripts for extracting and loading data from various sources.
- dbt models for transforming and modeling the data in `parcel_warehouse` folder.

### Prerequisites

You will need the following tools installed on your local machine:

- Python 3.11 or higher for running ETL scripts
- dbt 1.9 or higher for running dbt models

### Dependencies

This project uses `uv` for dependency management.

To install dependencies, run:

```bash
uv init
uv sync
```

Set up virtual environemnt
```bash
uv venv
source .venv/bin/activate
```

### Usage for dbt

To run dbt models, you can use the following command for each phase in the medallion pipeline. For more information. Traverse into the `parcel_warehouse` folder for readme specific to the dbt models building.

```bash
dbt run --select staging
dbt run --select intermediate
dbt run --select gold
```

- Seed data:

```bash
dbt seed --select staging
```

- Test data:

```bash
dbt test --select staging
dbt test --select intermediate
dbt test --select gold
```

### Data lineage generation

You can view the data lineage by running:

```bash
dbt docs generate
dbt docs serve
```


### Follow up

- Migrate dbt models to local postgres database
- Refactor SQL queries from Snowflake to PostgreSQL syntax
- Create test framework using great expectations
- Implement pytest for test runner
- Implement CI/CD pipeline for dbt models and test results

