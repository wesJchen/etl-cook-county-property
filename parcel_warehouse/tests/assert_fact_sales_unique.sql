SELECT
        pin,
        sale_date,
        doc_no,
        COUNT(*) as row_count
FROM {{ ref('fact_sales_transaction') }}
GROUP BY pin, sale_date, doc_no
HAVING COUNT(*) > 2