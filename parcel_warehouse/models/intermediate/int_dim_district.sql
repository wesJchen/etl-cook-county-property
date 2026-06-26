with base as (
    select * from {{ ref('stg_cook_county_join') }}
),

-- seed table1
commissioner_lookup as (
    select * from {{ ref('commissioner_district_lookup') }}
),
-- seed table2
judicial_lookup as (
    select * from {{ ref('judicial_district_lookup') }}
),

district as (
    select
        {{ generate_surrogate_key(['base.commissioner_district_num', 'base.judicial_district_num']) }} as dim_district_id,
        
        base.commissioner_district_num                                       as current_commissioner_district_num,
        coalesce(commissioner_lookup.commissioner_district_name,'Unknown')   as current_commissioner_district_name,
        coalesce(commissioner_lookup.commissioner_name,'Unknown')            as current_commissioner_name,
        cast(null as varchar)                                                as previous_commissioner_district_num,
        cast(null as varchar)                                                as previous_commissioner_district_name,
        cast(null as date)                                                   as change_date,
        base.judicial_district_num                                           as judicial_district_num,
        coalesce(judicial_lookup.judicial_district_name,'Unknown')           as judicial_district_name,
        coalesce(library_district_name,'Unknown')                            as library_district_name
    from base
    left join commissioner_lookup on base.commissioner_district_num = commissioner_lookup.commissioner_district_num
    left join judicial_lookup on base.judicial_district_num = judicial_lookup.judicial_district_num
    
    -- qualify clause for distinct first record on the surrogate keys
    qualify row_number() over (partition by base.commissioner_district_num, base.judicial_district_num order by base.sale_date desc) = 1
)

select * from district