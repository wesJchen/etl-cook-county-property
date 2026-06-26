with base as (
    select * from {{ ref('stg_cook_county_join') }}
),

school_district as (
    select
        {{ generate_surrogate_key(['school_elementary_district_geoid']) }} as dim_school_district_id,
        coalesce(school_elementary_district_geoid, 'Unknown') as elementary_district_geoid,
        coalesce(school_elementary_district_name, 'Unknown') as elementary_district_name,
        coalesce(school_secondary_district_geoid, 'Unknown') as secondary_district_geoid,
        coalesce(school_secondary_district_name, 'Unknown')  as secondary_district_name,
        school_year,

        -- parse out CPS vs Non-CPS
        case
            when school_elementary_district_name ilike 'CPS%' then 'CPS'
            else 'Non-CPS'
        end                                                  as school_type,

        -- clean school name without CPS prefix
        case
            when school_elementary_district_name ilike 'CPS%'
            then trim(replace(school_elementary_district_name, 'CPS ELEMENTARY -', ''))
            else school_elementary_district_name
        end                                                  as school_short_name

    from base
    qualify row_number() over (
        partition by school_elementary_district_geoid
        order by sale_date desc
    ) = 1
)

select * from school_district