select
    dim_location_id,
    
    -- hierarchy (most granular to broadest)
    zip_code,
    neighborhood_code,
    township_code,
    township_name,
    triad_code,
    triad_name,
    municipality_name,
    county_name,
    state_name,

    -- environmental attributes
    airport_noise_dnl,
    noise_level_category,
    
from {{ ref('int_dim_location') }}