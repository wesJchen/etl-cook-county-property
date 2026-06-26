with date_spine as (
    select dateadd(day, seq4(), '2000-01-01'::date) as date_day
    from table(generator(rowcount => 9497))
),
date_dimensions as (
    select
        {{ generate_surrogate_key(['date_day']) }}  as dim_date_id,
        date_day                                    as full_date,
        extract(year from date_day)                 as year,
        extract(quarter from date_day)              as quarter,
        extract(month from date_day)                as month,
        extract(day from date_day)                  as day,
        dayofweek(date_day)                         as day_of_week,
        case extract(quarter from date_day)
            when 1 then 'Q1'
            when 2 then 'Q2'
            when 3 then 'Q3'
            when 4 then 'Q4'
        end                                         as quarter_label
    from date_spine
)
select * from date_dimensions