select
    dim_month_id,
    year,
    month,
    month_name,
    month_abbr,
    quarter,
    quarter_label
from {{ ref('int_dim_month') }}