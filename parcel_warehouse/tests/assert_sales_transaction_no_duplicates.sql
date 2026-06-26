/*
Test: sales_fact_transaction grain
- This test is to check for grain of sales transaction model.
- Rows with duplicates exist against the grain for PIN and sale date.

Run test cmd:
dbt test --select int_sales_transaction
dbt test --select assert_sales_transaction_no_duplicates
*/

SELECT
    pin,
    sale_date,
    COUNT(*) as row_count
FROM {{ ref('int_sales_transaction') }}
GROUP BY pin, sale_date
HAVING COUNT(*) > 1