with base as (
    select * from {{ ref('stg_cook_county_join') }}
),

transit_lookup as (
    select * from {{ ref('transit_type_lookup') }}
),

cta as (
    select distinct
        nearest_cta_route_id            as route_id,
        nearest_cta_route_name          as route_name,
        nearest_cta_stop_id             as stop_id,
        nearest_cta_stop_name           as stop_name,
        'CTA'                           as mode_type
    from base
    where nearest_cta_route_id is not null
),

metra as (
    select distinct
        nearest_metra_route_id          as route_id,
        nearest_metra_route_name        as route_name,
        nearest_metra_stop_id           as stop_id,
        nearest_metra_stop_name         as stop_name,
        'Metra'                         as mode_type
    from base
    where nearest_metra_route_id is not null
),

combined as (
    select * from cta
    union all
    select * from metra
)

select
    {{ generate_surrogate_key(['combined.mode_type', 'combined.route_id', 'combined.stop_id']) }} as dim_transit_id,
    combined.route_id,
    combined.route_name,
    combined.stop_id,
    combined.stop_name,
    combined.mode_type,
    coalesce(transit_lookup.transit_type, combined.mode_type)   as transit_type,
    coalesce(transit_lookup.service_area, 'Unknown')     as service_area
from combined
left join transit_lookup
    on combined.route_id = transit_lookup.route_id
qualify row_number() over (
    partition by mode_type, combined.route_id, stop_id
    order by stop_name
) = 1