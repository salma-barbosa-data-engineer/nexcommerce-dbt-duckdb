-- Um registro por pedido, com valores somados e métricas de entrega.
with orders as (
    select * from {{ ref('brz_orders') }}
),

items as (
    select
        order_id,
        count(*) as item_count,
        sum(price) as items_amount,
        sum(freight_value) as freight_amount
    from {{ ref('brz_order_items') }}
    group by order_id
),

payments as (
    select
        order_id,
        sum(payment_value) as paid_amount,
        count(*) as payment_count,
        arg_max(payment_type, payment_value) as main_payment_type
    from {{ ref('brz_order_payments') }}
    group by order_id
)

select
    o.order_id,
    o.customer_id,
    o.order_status,
    o.purchased_at,
    cast(o.purchased_at as date) as purchase_date,
    o.approved_at,
    o.delivered_to_customer_at,
    o.estimated_delivery_at,
    coalesce(i.item_count, 0) as item_count,
    coalesce(i.items_amount, 0) as items_amount,
    coalesce(i.freight_amount, 0) as freight_amount,
    coalesce(p.paid_amount, 0) as paid_amount,
    p.main_payment_type,
    date_diff('day', o.purchased_at, o.delivered_to_customer_at) as delivery_days,
    case
        when o.delivered_to_customer_at is null then null
        else cast(o.delivered_to_customer_at as date) > cast(o.estimated_delivery_at as date)
    end as is_late
from orders as o
left join items as i on o.order_id = i.order_id
left join payments as p on o.order_id = p.order_id
