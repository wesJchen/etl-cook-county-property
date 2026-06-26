with base as (
    select * from {{ ref('stg_cook_county_join') }}
),

property as (
    select
        {{ generate_surrogate_key(['pin', 'sale_year']) }} as dim_property_id,
        pin,
        cast(sale_year as integer)                      as sale_year,
        bedrooms,
        full_baths,
        half_baths,
        building_square_feet,
        land_square_feet,
        basement_label,
        central_air_label,
        garage_size_label,
        construction_quality,
        repair_condition,
        date_from_parts(sale_year, 1, 1)            as effective_start_date,
        case
            when row_number() over (
                partition by pin
                order by sale_year desc
            ) = 1 then cast(date_from_parts(9999, 12, 31) as date)  -- set the farthest future = current
            else cast(date_from_parts(sale_year, 12, 31) as date)    -- set the historical = end of year
        end                                         as effective_end_date,
        case
            when row_number() over (
                partition by pin
                order by sale_year desc
            ) = 1 then true
            else false
        end                                         as is_current_flag
    from base
    -- qualify clause for getting the distinct columns of property
    qualify row_number() over (partition by pin, sale_year order by sale_date desc) = 1
)
select * from property