### Quickstart on how to use the DBT models in this project

Try running the following commands:
```
- dbt run
- dbt test

- dbt run --select staging
- dbt run --select intermediate
- dbt run --select gold

- dbt test --select staging
- dbt test --select intermediate
- dbt test --select gold
```
# Generate interactive models to dive into the data models
- These can be hosted as well if needed

```
dbt docs generate
dbt docs serve
```