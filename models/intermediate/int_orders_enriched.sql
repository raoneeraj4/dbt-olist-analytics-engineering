with orders as(
select 
order_id,
customer_record_id,
order_status,
purchase_timestamp,
estimated_delivery_timestamp,
delivery_timestamp,
is_delivered,
is_approved
from {{ref('stg_orders')}}
),
order_items_agg as (
select 
order_id,
count(order_item_id) as item_count,
sum(price) as total_price,
sum(freight_value) as total_freight
from {{ref('stg_order_items')}}
group by order_id
),
order_payments_agg as (
select 
order_id,
sum(payment_value) as total_payment_value,
count(payment_sequence) as payment_count
from {{ref('stg_order_payments')}}
group by order_id
),final as(
select
o.order_id,
o.customer_record_id,
o.order_status,
o.purchase_timestamp,
o.estimated_delivery_timestamp,
o.delivery_timestamp,
o.is_delivered,
o.is_approved,
oi.item_count, 
oi.total_price,
oi.total_freight,
op.total_payment_value,
op.payment_count
from orders o 
join order_items_agg oi  
on o.order_id=oi.order_id
left join order_payments_agg op 
on o.order_id=op.order_id
)
select * from final