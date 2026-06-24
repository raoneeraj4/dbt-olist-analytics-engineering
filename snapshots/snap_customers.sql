{% snapshot snap_customers %}

{{
    config(
        target_schema= 'snapshots',
        unique_key= 'customer_id',
        strategy= 'check',
        check_cols= ['city','state','zip_code_prefix'],
    )
}}

select 
customer_id,
city,
state,
zip_code_prefix
from {{ ref('dim_customers') }}

{% endsnapshot %}