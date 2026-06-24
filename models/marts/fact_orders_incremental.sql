{{
    config(
        materialized='incremental',
        unique_key='order_id'
    )
}}
with source_data as(
    SELECT
        order_id,
        customer_record_id,
        order_status,
        purchase_timestamp,
        approved_timestamp,
        shipping_timestamp,
        delivery_timestamp,
        COALESCE(
            delivery_timestamp,
            shipping_timestamp,
            approved_timestamp,
            purchase_timestamp
        ) as last_known_update
    FROM {{ ref('stg_orders') }}
)
select * from source_data

{% if is_incremental() %}
    where last_known_update>(select max(last_known_update) from {{this}})
{% endif %}    