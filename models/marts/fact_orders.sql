select 
order_id, customer_record_id, order_status,
purchase_timestamp, estimated_delivery_timestamp,
delivery_timestamp, is_delivered, is_approved,
item_count, total_price, total_freight,
total_payment_value, payment_count,
total_price+total_freight as gross_order_value,
datediff('day',purchase_timestamp,delivery_timestamp) as delivery_duration_days
from {{ref('int_orders_enriched')}}