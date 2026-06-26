with base as (
    select * from {{ ref('stg_cook_county_join') }}
),

noise_agg as (
    select
        township_code,
        round(avg(airport_noise_dnl), 2)    as airport_noise_dnl,
        case
            when avg(airport_noise_dnl) < 53  then 'Low'
            when avg(airport_noise_dnl) <= 55 then 'Medium'
            else 'High'
        end                                 as noise_level_category
    from base
    where airport_noise_dnl > 0
    group by township_code
),

location as (
    select
        {{ generate_surrogate_key(['base.township_code']) }}      as dim_location_id,
        coalesce(zip_code, 'Unknown')                       as zip_code,
        coalesce(neighborhood_code, 'Unknown')              as neighborhood_code,
        base.township_code,
        coalesce(township_name, 'Unknown')                  as township_name,
        coalesce(triad_code, 'Unknown')                     as triad_code,
        coalesce(triad_name, 'Unknown')                     as triad_name,
        coalesce(municipality_name, 'Unknown')              as municipality_name,
        'Cook County'                                       as county_name,
        'Illinois'                                          as state_name,
        coalesce(property_city, 'Unknown')                  as property_city,
        coalesce(try_to_double(latitude), 0)                as latitude,
        coalesce(try_to_double(longitude), 0)               as longitude,
        coalesce(noise_agg.airport_noise_dnl, 0)                    as airport_noise_dnl,
        coalesce(noise_agg.noise_level_category, 'Unknown')         as noise_level_category
    from base
    left join noise_agg
        on base.township_code = noise_agg.township_code
    qualify row_number() over (
        partition by base.township_code
        order by base.sale_date desc
    ) = 1
)

select * from location