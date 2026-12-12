-- Dimensão de clientes: uma linha por pessoa (customer_unique_id), com histórico de compras.
with customers as (
    select * from {{ ref('brz_customers') }}
),

orders as (
    select * from {{ ref('slv_orders') }}
    where order_status not in ('canceled', 'unavailable')
),

customer_orders as (
    select
        c.customer_unique_id,
        arg_max(c.city, o.purchased_at) as city,
        arg_max(c.state, o.purchased_at) as state,
        min(o.purchase_date) as first_purchase_date,
        max(o.purchase_date) as last_purchase_date,
        count(distinct o.order_id) as order_count,
        sum(o.paid_amount) as lifetime_value
    from customers as c
    inner join orders as o on c.customer_id = o.customer_id
    group by c.customer_unique_id
)

select
    customer_unique_id,
    city,
    state,
    first_purchase_date,
    last_purchase_date,
    order_count,
    lifetime_value,
    order_count > 1 as is_repeat_customer
from customer_orders
