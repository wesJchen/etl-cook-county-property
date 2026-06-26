with base as (
    select * from {{ ref('int_sales_transaction') }}
),

neighborhood_metrics as (
    select
        {{ generate_surrogate_key(['township_code', 'sale_year', 'sale_month_of_year']) }} as neighborhood_property_fact_id,
        township_code,
        commissioner_district_num,
        judicial_district_num,
        cast(sale_year as integer)          as sale_year,
        cast(sale_month_of_year as integer) as sale_month_of_year,
        cast(sale_quarter as integer)       as sale_quarter,
        count(pin)                          as total_sales_count,
        avg(sale_price)                     as avg_sale_price,
        median(sale_price)                  as median_sale_price
    from base
    where sale_price > 0
    group by
        township_code,
        sale_year,
        sale_month_of_year,
        sale_quarter,
        commissioner_district_num,
        judicial_district_num
)

select * from neighborhood_metrics