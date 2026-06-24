select 
    {{dbt_utils.generate_surrogate_key(['order_id','order_item_id'])}} as order_item_pk,
    order_id,
    order_item_id,
    product_id,
    seller_id,
    shipping_limit_date as shipping_limit_timestamp,
    price,
    freight_value
from {{source('raw','raw_order_items')}}