select
    dbt_scd_id                              as dim_property_id,
    pin,
    sale_year,
    bedrooms,
    full_baths,
    half_baths,
    building_square_feet,
    land_square_feet,
    basement_label,
    central_air_label,
    garage_size_label,
    effective_start_date,
    coalesce(dbt_valid_to, effective_end_date) as effective_end_date,
    case
        when dbt_valid_to is null then true
        else false
    end                                     as is_current_flag
from {{ ref('snap_dim_property') }}