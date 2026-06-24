SELECT 
    order_id,
    customer_id as customer_record_id,
    lower(order_status) as order_status,
    order_purchase_timestamp as purchase_timestamp,
    order_approved_at as approved_timestamp,
    order_approved_at IS NOT NULL as is_approved,
    order_delivered_carrier_date as shipping_timestamp,
    order_delivered_carrier_date IS NOT NULL as is_shipped,
    order_delivered_customer_date as delivery_timestamp,
    order_delivered_customer_date IS NOT NULL as is_delivered,
    order_estimated_delivery_date as estimated_delivery_timestamp
from {{ source('raw','raw_orders') }}