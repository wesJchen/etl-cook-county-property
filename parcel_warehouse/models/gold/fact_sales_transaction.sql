with facts as (
    select * from {{ ref('int_sales_transaction') }}
),

dim_date as (
    select * from {{ ref('dim_date') }}
),

dim_location as (
    select * from {{ ref('dim_location') }}
),

dim_property as (
    select * from {{ ref('dim_property') }}
),

dim_school_district as (
    select * from {{ ref('dim_school_district') }}
),

dim_transit_cta as (
    select * from {{ ref('dim_transit') }}
    where mode_type = 'CTA'
),

dim_transit_metra as (
    select * from {{ ref('dim_transit') }}
    where mode_type = 'Metra'
),

final as (
    select
        -- surrogate fact key
        {{ generate_surrogate_key(['facts.pin', 'facts.sale_date', 'facts.doc_no']) }} as sales_transaction_fact_id,

        -- foreign keys
        dim_date.dim_date_id,
        dim_location.dim_location_id,
        dim_property.dim_property_id,
        dim_school_district.dim_school_district_id,
        dim_transit_cta.dim_transit_id              as dim_cta_transit_id,
        dim_transit_metra.dim_transit_id            as dim_metra_transit_id,

        -- degenerate dimensions
        facts.pin,
        facts.doc_no,
        facts.sale_date,                            -- add back
        facts.sale_year,                            -- add back
        facts.zip_code,
        facts.most_recent_sale,
        facts.pure_market_filter,
        facts.cta_distance_bucket,
        facts.metra_distance_bucket,
        facts.nearest_cta_stop_dist_ft,
        facts.nearest_metra_stop_dist_ft,

        -- measures
        facts.sale_price,
        facts.total_assessed_value,
        facts.price_per_sqft,
        facts.price_per_land_sqft,
        facts.assessed_to_sale_ratio

    from facts
    left join dim_date
        on facts.sale_date = dim_date.full_date
    left join dim_location
        on facts.township_code = dim_location.township_code
    left join dim_property
        on facts.pin = dim_property.pin
        and cast(facts.sale_year as integer) = cast(dim_property.sale_year as integer)
    left join dim_school_district
        on facts.school_elementary_district_geoid = dim_school_district.elementary_district_geoid
    left join dim_transit_cta
        on facts.nearest_cta_route_id = dim_transit_cta.route_id
        and facts.nearest_cta_stop_id = dim_transit_cta.stop_id
    left join dim_transit_metra
        on facts.nearest_metra_route_id = dim_transit_metra.route_id
        and facts.nearest_metra_stop_id = dim_transit_metra.stop_id
)

select * from final