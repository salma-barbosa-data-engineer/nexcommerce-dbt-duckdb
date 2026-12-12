with source as (
    select * from {{ source('raw', 'product_category_translation') }}
)

select
    lower(trim(product_category_name)) as category_name,
    lower(trim(product_category_name_english)) as category_name_en,
    _ingested_at
from source
