with base as (
    select * from {{ ref('int_sales_transaction') }}
),

-- rank each sale per pin chronologically
ranked as (
    select
        pin,
        township_code,
        sale_date,
        sale_price,
        row_number() over (partition by pin order by sale_date asc) as sale_rank
    from base
),

-- isolate second sale milestone
second_sale as (
    select
        pin,
        sale_date                               as second_sale_date,
        sale_price                              as second_sale_price
    from ranked
    where sale_rank = 2
),

-- most recent township per pin
most_recent_township as (
    select
        pin,
        township_code
    from base
    qualify row_number() over (partition by pin order by sale_date desc) = 1
),

-- aggregate all milestones by the pin only
aggregated as (
    select
        pin,
        count(sale_date)                                as total_sales_count,
        avg(sale_price)                                 as avg_sale_price_over_time,
        min(sale_date)                                  as first_sale_date,
        min_by(sale_price, sale_date)                   as first_sale_price,
        max(sale_date)                                  as latest_sale_date,
        max_by(sale_price, sale_date)                   as latest_sale_price,
        datediff('day', min(sale_date),max(sale_date))  as days_between_first_and_latest
    from base
    group by pin
),

-- join everything + finalize measures
final as (
    select
        aggregated.pin,
        most_recent_township.township_code,

        -- creating bitemporal dimensions here
        try_to_date(aggregated.first_sale_date)          as first_sale_date,
        aggregated.first_sale_price,
        try_to_date(second_sale.second_sale_date)        as second_sale_date,
        second_sale.second_sale_price,
        try_to_date(aggregated.latest_sale_date)         as latest_sale_date,
        aggregated.latest_sale_price,

        -- cumulative measures
        aggregated.total_sales_count,
        aggregated.avg_sale_price_over_time,
        aggregated.days_between_first_and_latest,

        -- derived measures
        aggregated.latest_sale_price - aggregated.first_sale_price                                                         as cumulative_appreciation,
        div0(aggregated.latest_sale_price - aggregated.first_sale_price, nullif(aggregated.first_sale_price, 0)) * 100     as appreciation_pct,
        div0(aggregated.days_between_first_and_latest,nullif(aggregated.total_sales_count - 1, 0)) / 365.0                 as avg_years_between_sales

    from aggregated
    left join most_recent_township on aggregated.pin = most_recent_township.pin
    left join second_sale on aggregated.pin = second_sale.pin
)

select * from final