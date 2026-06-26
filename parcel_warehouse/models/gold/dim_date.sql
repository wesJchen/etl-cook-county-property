select
    dim_date_id,
    full_date,
    year,
    quarter,
    quarter_label,
    month,
    day,
    day_of_week
from {{ ref('int_dim_date') }}