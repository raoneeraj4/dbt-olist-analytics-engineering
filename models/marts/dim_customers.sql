select
customer_id, city, state, zip_code_prefix,
total_orders, lifetime_value, total_freight_paid,
avg_order_value, delivered_orders,
first_order_date, last_order_date,
{{ safe_divide('delivered_orders', 'total_orders') }} as delivery_rate
from {{ ref('int_customer_orders') }}