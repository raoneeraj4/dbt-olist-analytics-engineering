with customers as(
select 
customer_id,
customer_order_record_id,
city,
state,
zip_code_prefix
from {{ref('stg_customers')}}
),
enriched_orders as (
    SELECT
        customer_record_id,
        order_id,
        total_price,
        total_freight,
        total_payment_value,
        is_delivered,
        purchase_timestamp
    FROM {{ ref('int_orders_enriched') }}
),
customer_orders_ranked as (
    SELECT
        c.customer_id,
        c.customer_order_record_id,
        c.city,
        c.state,
        c.zip_code_prefix,
        eo.purchase_timestamp,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_id 
            ORDER BY eo.purchase_timestamp DESC
        ) as recency_rank
    FROM customers c
    LEFT JOIN enriched_orders eo
        ON c.customer_order_record_id = eo.customer_record_id
),
latest_address as (
    SELECT customer_id, customer_order_record_id, city, state, zip_code_prefix
    FROM customer_orders_ranked
    WHERE recency_rank = 1
),
final as (
    SELECT
        la.customer_id,
        la.city,
        la.state,
        la.zip_code_prefix,
        COUNT(eo.order_id)              as total_orders,
        SUM(eo.total_price)             as lifetime_value,
        SUM(eo.total_freight)           as total_freight_paid,
        AVG(eo.total_payment_value)     as avg_order_value,
        SUM(eo.is_delivered::int)       as delivered_orders,
        MAX(eo.purchase_timestamp)      as last_order_date,
        MIN(eo.purchase_timestamp)      as first_order_date
    FROM latest_address la
    LEFT JOIN enriched_orders eo
        ON la.customer_order_record_id = eo.customer_record_id
    GROUP BY
        la.customer_id, la.city, la.state, la.zip_code_prefix
)

select * from final

