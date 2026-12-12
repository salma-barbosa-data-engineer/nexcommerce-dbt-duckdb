-- Itens de pedido enriquecidos com a categoria do produto (em português e inglês).
with items as (
    select * from {{ ref('brz_order_items') }}
),

products as (
    select * from {{ ref('brz_products') }}
),

translation as (
    select * from {{ ref('brz_product_category_translation') }}
)

select
    i.order_item_key,
    i.order_id,
    i.order_item_number,
    i.product_id,
    i.seller_id,
    p.category_name,
    coalesce(t.category_name_en, p.category_name, 'unknown') as category_name_en,
    i.price,
    i.freight_value,
    i.price + i.freight_value as total_value
from items as i
left join products as p on i.product_id = p.product_id
left join translation as t on p.category_name = t.category_name
