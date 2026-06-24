select 
    order_id,
    payment_sequential as payment_sequence,
    payment_type,
    payment_installments,
    payment_value
from {{source('raw','raw_order_payments')}}