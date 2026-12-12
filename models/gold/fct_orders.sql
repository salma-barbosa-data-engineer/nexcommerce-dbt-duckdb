-- Fato de pedidos: base para receita, ticket médio e indicadores de entrega.
with orders as (
    select * from {{ ref('slv_orders') }}
),

customers as (
    select
        customer_id,
        customer_unique_id,
        state
    from {{ ref('brz_customers') }}
)

select
    o.order_id,
    c.customer_unique_id,
    c.state as customer_state,
    o.order_status,
    o.purchase_date,
    o.item_count,
    o.items_amount,
    o.freight_amount,
    o.items_amount + o.freight_amount as gross_amount,
    o.paid_amount,
    o.main_payment_type,
    o.delivery_days,
    o.is_late
from orders as o
left join customers as c on o.customer_id = c.customer_id
