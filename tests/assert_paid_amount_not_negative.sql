-- Teste singular: nenhum pedido pode ter valor pago negativo.
-- O teste falha se esta consulta retornar alguma linha.
select
    order_id,
    paid_amount
from {{ ref('fct_orders') }}
where paid_amount < 0
