# NexCommerce — Pipeline medalhão com dbt + DuckDB

Pipeline de dados de ponta a ponta que roda 100% local: um sistema de origem em Postgres,
ingestão em Python para um data warehouse DuckDB e transformações com dbt nas camadas
bronze, silver e gold.

> Cenário fictício (NexCommerce) com dados públicos do e-commerce brasileiro da Olist.

## Arquitetura

```
CSVs da Olist ──(carga inicial)──► Postgres (Docker, origem)
Postgres ──(ingestion/ingest_raw.py)──► DuckDB: raw
DuckDB: raw ──(dbt)──► bronze ──► silver ──► gold
```

| Camada | O que tem | Materialização |
|---|---|---|
| raw | Dados como chegaram da origem, tudo em texto | tabela (Python) |
| bronze | Tipos corrigidos, nomes padronizados, chaves substitutas | view |
| silver | Regras de negócio: totais por pedido, métricas de entrega, categorias traduzidas | tabela |
| gold | Modelo para análise: `fct_orders` e `dim_customers` | tabela |

## Stack

Python 3.12 · uv · Docker · PostgreSQL 17 · DuckDB · dbt Core 1.x (dbt-duckdb) · dbt_utils · SQLFluff

## Como rodar

1. Baixe o dataset [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
   e extraia os 9 CSVs em `data/olist/`.
2. Configure e rode:

```bash
cp .env.example .env
uv sync
make all        # sobe o Postgres, carrega a origem, ingere na raw e roda o dbt
make docs       # documentação e linhagem em http://localhost:8080
```

## Testes de qualidade

- Genéricos: `unique`, `not_null`, `accepted_values`, `relationships`
- `dbt_utils.unique_combination_of_columns` para chaves compostas
- Teste singular: nenhum pedido com valor pago negativo

## Próximos passos

- [ ] Carga incremental na ingestão e modelos incrementais no dbt
- [ ] Snapshot (SCD tipo 2) de clientes e produtos
- [ ] CI no GitHub Actions rodando `dbt build`
- [ ] Documentação do dbt publicada no GitHub Pages
- [ ] Dashboard sobre a camada gold
