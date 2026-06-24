select 
    customer_id as customer_order_record_id,
    customer_unique_id as customer_id,
    customer_zip_code_prefix as zip_code_prefix,
    initcap(customer_city) as city,
    UPPER(customer_state) as state
from {{ source('raw','raw_customers') }}