select
    dim_school_district_id,
    elementary_district_geoid,
    elementary_district_name,
    school_short_name,
    school_type,
    secondary_district_name,
    school_year
from {{ ref('int_dim_school_district') }}