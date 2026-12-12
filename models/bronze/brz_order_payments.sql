with source as (
    select * from {{ source('raw', 'order_payments') }}
)

select
    order_id,
    try_cast(payment_sequential as integer) as payment_sequential,
    lower(trim(payment_type)) as payment_type,
    try_cast(payment_installments as integer) as payment_installments,
    try_cast(payment_value as decimal(12, 2)) as payment_value,
    _ingested_at
from source
