with base as (
    select * from {{ ref('stg_cook_county_join') }}
),

sales_metrics as (
    select
        -- natural keys
        pin,
        doc_no,
        sale_date,
        sale_year,
        sale_quarter,
        sale_month_of_year,
        sale_half_of_year,
        cast(most_recent_sale as boolean) as most_recent_sale,
        try_to_number(pure_market_filter)  as pure_market_filter,

        -- measures
        sale_price,
        estimate_land,
        estimate_building,
        estimate_land + estimate_building                               as total_assessed_value,
        building_square_feet,
        land_square_feet,
        div0(sale_price, building_square_feet)                         as price_per_sqft,
        div0(sale_price, land_square_feet)                             as price_per_land_sqft,
        div0(estimate_land + estimate_building, nullif(sale_price, 0)) as assessed_to_sale_ratio,

        -- dimension bridge keys used for joining to the dimensions later
        township_code,
        school_elementary_district_geoid,
        nearest_cta_route_id,
        nearest_cta_stop_id,
        nearest_metra_route_id,
        nearest_metra_stop_id,
        coalesce(commissioner_district_num, 'Unknown')                  as commissioner_district_num,
        coalesce(judicial_district_num, 'Unknown')                      as judicial_district_num,
        
        -- degenerate dimensions
        coalesce(zip_code, 'Unknown')                                  as zip_code,

        -- transit degenerate dimensions
        nearest_cta_stop_dist_ft,
        nearest_metra_stop_dist_ft,
        case
            when nearest_cta_stop_dist_ft < 100 then 'Under 100ft'
            when nearest_cta_stop_dist_ft between 100 and 250 then '100-250ft'
            when nearest_cta_stop_dist_ft between 250 and 500 then '250-500ft'
            else 'Over 500ft'
        end                                                            as cta_distance_bucket,
        case
            when nearest_metra_stop_dist_ft < 100 then 'Under 100ft'
            when nearest_metra_stop_dist_ft between 100 and 250 then '100-250ft'
            when nearest_metra_stop_dist_ft between 250 and 500 then '250-500ft'
            else 'Over 500ft'
        end                                                            as metra_distance_bucket
    
    from base
    where sale_price > 0
    qualify row_number() over (partition by pin, sale_date, doc_no order by sale_date desc) = 1
)

select * from sales_metrics