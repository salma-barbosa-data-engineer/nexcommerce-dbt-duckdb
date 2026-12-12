-- Os nomes "lenght" com erro de digitação vêm do dataset original; aqui são corrigidos.
with source as (
    select * from {{ source('raw', 'products') }}
)

select
    product_id,
    lower(trim(product_category_name)) as category_name,
    try_cast(try_cast(product_name_lenght as double) as integer) as name_length,
    try_cast(try_cast(product_description_lenght as double) as integer) as description_length,
    try_cast(try_cast(product_photos_qty as double) as integer) as photos_qty,
    try_cast(product_weight_g as double) as weight_g,
    try_cast(product_length_cm as double) as length_cm,
    try_cast(product_height_cm as double) as height_cm,
    try_cast(product_width_cm as double) as width_cm,
    _ingested_at
from source
