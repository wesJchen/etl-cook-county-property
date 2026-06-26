with base as (
    select * from {{ ref('int_dim_date') }}
),

month_dim as (
    select distinct
        {{ generate_surrogate_key(['year', 'month']) }}  as dim_month_id,
        year,
        month,
        quarter,
        quarter_label,
        case month
            when 1  then 'January'
            when 2  then 'February'
            when 3  then 'March'
            when 4  then 'April'
            when 5  then 'May'
            when 6  then 'June'
            when 7  then 'July'
            when 8  then 'August'
            when 9  then 'September'
            when 10 then 'October'
            when 11 then 'November'
            when 12 then 'December'
        end                                             as month_name,
        case month
            when 1  then 'Jan'
            when 2  then 'Feb'
            when 3  then 'Mar'
            when 4  then 'Apr'
            when 5  then 'May'
            when 6  then 'Jun'
            when 7  then 'Jul'
            when 8  then 'Aug'
            when 9  then 'Sep'
            when 10 then 'Oct'
            when 11 then 'Nov'
            when 12 then 'Dec'
        end                                             as month_abbr
    from base
)

select * from month_dim