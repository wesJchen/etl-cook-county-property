select
    dim_transit_id,
    route_id,
    route_name,
    stop_id,
    stop_name,
    mode_type,
    service_area
from {{ ref('int_dim_transit') }}