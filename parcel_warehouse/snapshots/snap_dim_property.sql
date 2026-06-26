{% snapshot snap_dim_property %}

{{
    config(
        target_schema='snapshots',
        unique_key='dim_property_id',
        strategy='check',
        check_cols=[
            'bedrooms',
            'full_baths',
            'half_baths',
            'building_square_feet',
            'basement_label',
            'central_air_label',
            'garage_size_label',
            'effective_end_date'
        ],
        invalidate_hard_deletes=True
    )
}}

select * from {{ ref('int_dim_property') }}

{% endsnapshot %}