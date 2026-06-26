with facts as (
    select * from {{ ref('int_property_life') }}
),

dim_property as (
    select * from {{ ref('dim_property') }}
    qualify row_number() over (
        partition by pin
        order by sale_year desc
    ) = 1
),

dim_location as (
    select * from {{ ref('dim_location') }}
),

dim_month_first as (
    select * from {{ ref('dim_month') }}
),

dim_month_second as (
    select * from {{ ref('dim_month') }}
),

dim_month_latest as (
    select * from {{ ref('dim_month') }}
),

final as (
    select
        -- surrogate fact key
        {{ generate_surrogate_key(['facts.pin']) }}  as property_life_fact_id,

        -- foreign keys
        dim_property.dim_property_id,
        dim_location.dim_location_id,
        dim_month_first.dim_month_id            as dim_first_sale_month_id,
        dim_month_second.dim_month_id           as dim_second_sale_month_id,
        dim_month_latest.dim_month_id           as dim_latest_sale_month_id,

        -- degenerate dimensions
        facts.pin,

        -- milestone dates
        facts.first_sale_date,
        facts.second_sale_date,
        facts.latest_sale_date,

        -- milestone prices
        facts.first_sale_price,
        facts.second_sale_price,
        facts.latest_sale_price,

        -- cumulative measures
        facts.total_sales_count,
        facts.cumulative_appreciation,
        facts.appreciation_pct,
        facts.avg_sale_price_over_time,
        facts.days_between_first_and_latest,
        facts.avg_years_between_sales

    from facts
    left join dim_property
        on facts.pin = dim_property.pin
    left join dim_location
        on facts.township_code = dim_location.township_code
    left join dim_month_first
        on year(try_to_date(facts.first_sale_date)) = dim_month_first.year
        and month(try_to_date(facts.first_sale_date)) = dim_month_first.month
    left join dim_month_second
        on year(try_to_date(facts.second_sale_date)) = dim_month_second.year
        and month(try_to_date(facts.second_sale_date)) = dim_month_second.month
    left join dim_month_latest
        on year(try_to_date(facts.latest_sale_date)) = dim_month_latest.year
        and month(try_to_date(facts.latest_sale_date)) = dim_month_latest.month
)

select * from final