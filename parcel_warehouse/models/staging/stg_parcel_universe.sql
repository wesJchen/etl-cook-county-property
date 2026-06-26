with source as (
    select * from {{ source('raw', 'PARCEL_UNIVERSE') }}
),

renamed as (
    select
        -- identifiers
        pin,
        pin10,
        tax_year,
        class                                   as property_class,

        -- neighborhood / administrative
        neighborhood_code,
        township_code,
        township_name,
        triad_code,
        triad_name,
        tax_district_code,
        property_zip                            as zip_code,
        municipality_num,
        municipality_name,

        -- location
        try_to_double(latitude)                 as latitude,
        try_to_double(longitude)                as longitude,
        property_address,
        property_city,
        property_state,

        -- census geography
        census_tract_geoid,
        census_block_geoid,
        census_block_group_geoid,
        census_zcta_geoid,
        census_puma_geoid,
        census_congressional_district_geoid,
        census_state_senate_geoid,
        census_state_representative_geoid,
        census_school_district_unified_geoid,
        census_data_year,

        -- cook county districts
        board_of_review_district_num,
        commissioner_district_num,
        judicial_district_num,

        -- chicago specific
        ward_num,
        chicago_community_area_num,
        chicago_community_area_name,
        chicago_police_district_num,

        -- school
        school_elementary_district_geoid,
        school_elementary_district_name,
        school_secondary_district_geoid,
        school_secondary_district_name,
        school_unified_district_geoid,
        school_unified_district_name,
        school_year,
        school_data_year,

        -- environment
        try_to_double(flood_fs_factor)                          as flood_fs_factor,
        try_to_double(flood_fs_risk_direction)                  as flood_fs_risk_direction,
        try_to_double(airport_noise_dnl)                        as airport_noise_dnl,
        case
            when try_to_double(airport_noise_dnl) < 55  then 'Low'
            when try_to_double(airport_noise_dnl) <= 65 then 'Medium'
            else 'High'
        end                                                     as noise_level_category,

        -- walkability
        try_to_number(cmap_walkability_no_transit_score)        as walkability_no_transit_score,
        try_to_number(cmap_walkability_total_score)             as walkability_total_score,

        -- foreclosure / density
        num_pin_in_half_mile,
        num_bus_stop_in_half_mile,
        try_to_number(num_foreclosure_in_half_mile_past_5_years) as num_foreclosure_in_half_mile,
        try_to_number(num_foreclosure_per_1000_pin_past_5_years) as num_foreclosure_per_1000_pin,

        -- tax districts
        tif_district_num,
        tif_district_name,
        community_college_district_num,
        community_college_district_name,
        library_district_num,
        library_district_name,
        park_district_num,
        park_district_name,
        fire_protection_district_num,
        fire_protection_district_name,

        -- transit (CTA)
        nearest_cta_route_id,
        nearest_cta_route_name,
        try_to_double(nearest_cta_route_dist_ft)                as nearest_cta_route_dist_ft,
        nearest_cta_stop_id,
        nearest_cta_stop_name,
        try_to_double(nearest_cta_stop_dist_ft)                 as nearest_cta_stop_dist_ft,

        -- transit (Metra)
        nearest_metra_route_id,
        nearest_metra_route_name,
        try_to_double(nearest_metra_route_dist_ft)              as nearest_metra_route_dist_ft,
        nearest_metra_stop_id,
        nearest_metra_stop_name,
        try_to_double(nearest_metra_stop_dist_ft)               as nearest_metra_stop_dist_ft

    from source
)

select * from renamed