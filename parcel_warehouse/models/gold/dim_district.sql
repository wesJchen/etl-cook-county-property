select
    dim_district_id,
    current_commissioner_district_num,
    current_commissioner_district_name,
    current_commissioner_name,
    previous_commissioner_district_num,
    previous_commissioner_district_name,
    change_date,
    judicial_district_num,
    judicial_district_name,
    library_district_name
from {{ ref('int_dim_district') }}