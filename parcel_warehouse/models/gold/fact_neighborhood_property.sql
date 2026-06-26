with facts as (
    select * from {{ ref('int_neighborhood_property') }}
),

dim_district as (
    select * from {{ ref('dim_district') }}
),

dim_month as (
    select * from {{ ref('dim_month') }}
),

dim_location as (
    select * from {{ ref('dim_location') }}
),

final as (
    select
        -- surrogate fact key
        facts.neighborhood_property_fact_id,

        -- foreign keys
        dim_month.dim_month_id,
        dim_location.dim_location_id,
        dim_district.dim_district_id,

        -- degenerate dimensions
        facts.township_code,
        facts.sale_year,
        facts.sale_month_of_year,
        facts.sale_quarter,

        -- measures
        facts.total_sales_count,
        facts.avg_sale_price,
        facts.median_sale_price

    from facts
    left join dim_month
        on facts.sale_year = dim_month.year
        and facts.sale_month_of_year = dim_month.month
    left join dim_location
        on facts.township_code = dim_location.township_code
    left join dim_district
        on facts.commissioner_district_num = dim_district.current_commissioner_district_num
        and facts.judicial_district_num = dim_district.judicial_district_num
)

select * from final