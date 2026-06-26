with parcel as (
    select * from {{ ref('stg_parcel_universe') }}
),

sales as (
    select * from {{ ref('stg_residential_sales') }}
),

basement_type_lookup as (
    select * from {{ ref('basement_type_lookup') }}
),

central_air_lookup as (
    select * from {{ ref('central_air_lookup') }}
),

garage_lookup as (
    select * from {{ ref('garage_size_lookup') }}
),

joined as (
    select
        -- identifiers
        sales.pin,
        parcel.pin10,
        sales.doc_no,
        parcel.tax_year,
        sales.sale_year,
        sales.sale_date,
        sales.sale_quarter,
        sales.sale_month_of_year,
        sales.sale_half_of_year,
        sales.sale_price,
        sales.most_recent_sale,
        sales.pure_market_filter,

        -- property physical
        sales.bedrooms,
        sales.full_baths,
        sales.half_baths,
        sales.building_square_feet,
        sales.land_square_feet,
        sales.basement_code,
        sales.central_air_code,
        sales.garage_1_size_code,
        sales.use_code,
        sales.construction_quality,
        sales.repair_condition,
        sales.estimate_land,
        sales.estimate_building,

        -- neighborhood / administrative
        parcel.property_class,
        coalesce(parcel.neighborhood_code, 'Unknown') as neighborhood_code,
        coalesce(parcel.township_code, 'Unknown') as township_code,
        coalesce(parcel.township_name, 'Unknown') as township_name,
        parcel.triad_code,
        parcel.triad_name,
        coalesce(parcel.municipality_num, 'Unknown') as municipality_num,
        coalesce(parcel.municipality_name, 'Unknown') as municipality_name,
        coalesce(parcel.zip_code, 'Unknown') as zip_code,

        -- geography
        parcel.latitude,
        parcel.longitude,
        parcel.property_address,
        parcel.property_city,
        parcel.property_state,
        parcel.census_tract_geoid,
        parcel.census_block_geoid,
        parcel.census_block_group_geoid,
        parcel.census_zcta_geoid,
        parcel.census_congressional_district_geoid,
        parcel.census_state_senate_geoid,
        parcel.census_state_representative_geoid,
        parcel.board_of_review_district_num,
        parcel.commissioner_district_num,
        parcel.judicial_district_num,
        parcel.ward_num,
        parcel.chicago_community_area_num,
        parcel.chicago_community_area_name,

        -- school
        parcel.school_elementary_district_geoid,
        parcel.school_elementary_district_name,
        parcel.school_secondary_district_geoid,
        parcel.school_secondary_district_name,
        parcel.school_unified_district_geoid,
        parcel.school_unified_district_name,
        parcel.school_year,

        -- environment
        coalesce(parcel.airport_noise_dnl, 0) as airport_noise_dnl,
        parcel.noise_level_category,

        -- walkability
        coalesce(parcel.walkability_no_transit_score, 0) as walkability_no_transit_score,
        parcel.walkability_total_score,

        -- foreclosure / density
        parcel.num_pin_in_half_mile,
        parcel.num_bus_stop_in_half_mile,
        parcel.num_foreclosure_in_half_mile,
        parcel.num_foreclosure_per_1000_pin,

        -- tax districts
        parcel.tif_district_num,
        parcel.tif_district_name,
        parcel.community_college_district_num,
        parcel.community_college_district_name,
        parcel.library_district_num,
        parcel.library_district_name,
        parcel.park_district_num,
        parcel.park_district_name,

        -- transit CTA
        parcel.nearest_cta_route_id,
        parcel.nearest_cta_route_name,
        parcel.nearest_cta_route_dist_ft,
        parcel.nearest_cta_stop_id,
        parcel.nearest_cta_stop_name,
        parcel.nearest_cta_stop_dist_ft,

        -- transit Metra
        parcel.nearest_metra_route_id,
        parcel.nearest_metra_route_name,
        parcel.nearest_metra_route_dist_ft,
        parcel.nearest_metra_stop_id,
        parcel.nearest_metra_stop_name,
        parcel.nearest_metra_stop_dist_ft

    from sales
    left join parcel
        on sales.pin = parcel.pin
        and sales.sale_year = parcel.tax_year
),

lookups_joined as (
    select
        joined.*,
        basement_type_lookup.basement_label,
        central_air_lookup.central_air_label,
        garage_lookup.garage_size_label
    from joined
    left join basement_type_lookup
        on joined.basement_code = basement_type_lookup.basement_code
    left join central_air_lookup
        on joined.central_air_code = central_air_lookup.central_air_code
    left join garage_lookup
        on joined.garage_1_size_code = garage_lookup.garage_size_code
)

select * from lookups_joined