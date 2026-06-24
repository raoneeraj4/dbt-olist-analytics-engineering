select order_id
from {{ref('fact_orders')}}
where total_price<0