.PHONY: up down load ingest deps build docs lint all

up:        ## Sobe o Postgres de origem
	docker compose up -d --wait

down:      ## Para o Postgres (os dados ficam no volume)
	docker compose down

load:      ## Carga inicial: CSVs da Olist -> Postgres
	uv run python ingestion/load_source.py

ingest:    ## Ingestão: Postgres -> DuckDB (raw)
	uv run python ingestion/ingest_raw.py

deps:      ## Instala os pacotes do dbt
	uv run dbt deps

build:     ## Roda modelos e testes: bronze -> silver -> gold
	uv run dbt build

docs:      ## Gera e abre a documentação do dbt
	uv run dbt docs generate && uv run dbt docs serve

lint:      ## Confere o padrão do SQL
	uv run sqlfluff lint models tests

all: up load ingest deps build
