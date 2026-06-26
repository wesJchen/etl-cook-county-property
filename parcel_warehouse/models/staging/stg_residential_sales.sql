with source as (
    select * from {{ source('raw', 'RESIDENTIAL_SALES') }}
),
column_type_recast as (
    select
        -- keys
        pin,
        "DEED_NO." as doc_no,
        -- sale attributes
        sale_date,
        sale_year,
        sale_quarter,
        sale_month_of_year,
        sale_half_of_year,
        TRY_TO_NUMBER(REPLACE(REPLACE(sale_price, '$', ''), ',', ''))  AS sale_price,
        most_recent_sale,
        pure_market_filter,
        -- property physical attributes
        TRY_TO_NUMBER(REPLACE(bedrooms, ',', ''))               AS bedrooms,
        TRY_TO_NUMBER(REPLACE(full_baths, ',', ''))             AS full_baths,
        TRY_TO_NUMBER(REPLACE(half_baths, ',', ''))             AS half_baths,
        TRY_TO_NUMBER(REPLACE(building_square_feet, ',', ''))   AS building_square_feet,
        TRY_TO_NUMBER(REPLACE(land_square_feet, ',', ''))       AS land_square_feet,
        TRY_TO_NUMBER(REPLACE(basement, ',', ''))               AS basement_code,
        TRY_TO_NUMBER(REPLACE(central_air, ',', ''))            AS central_air_code,
        TRY_TO_NUMBER(REPLACE(garage_1_size, ',', ''))          AS garage_1_size_code,
        TRY_TO_NUMBER(REPLACE(use, ',', ''))                    AS use_code,
        construction_quality,
        repair_condition,
        -- assessed values
        TRY_TO_NUMBER(REPLACE(REPLACE("ESTIMATE_(LAND)", '$', ''), ',', ''))        AS estimate_land,
        TRY_TO_NUMBER(REPLACE(REPLACE("ESTIMATE_(BUILDING)", '$', ''), ',', ''))    AS estimate_building,
        -- location
        latitude,
        longitude,
        census_tract,
        neighborhood_code,
        town_code,
        -- noise and environment
        "O'HARE_NOISE"  AS o_hare_noise,
        floodplain,
        road_proximity
    from source
)
select * from column_type_recast