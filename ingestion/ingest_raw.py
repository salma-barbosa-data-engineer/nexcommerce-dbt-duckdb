"""Ingestão: Postgres (origem) -> DuckDB, schema raw.

Carga full: cada tabela da origem é exportada com COPY e regravada na raw
como texto (all_varchar), do jeito que chegou. A tipagem acontece na bronze (dbt).
"""

import tempfile
from pathlib import Path

import duckdb
import psycopg

from config import DUCKDB_PATH, TABLES, postgres_conninfo


def main() -> None:
    with (
        psycopg.connect(postgres_conninfo()) as pg,
        duckdb.connect(str(DUCKDB_PATH)) as duck,
        tempfile.TemporaryDirectory() as tmp,
    ):
        duck.execute("CREATE SCHEMA IF NOT EXISTS raw")

        for table in TABLES:
            csv_path = Path(tmp) / f"{table}.csv"
            export_sql = (
                f"COPY (SELECT * FROM olist.{table}) TO STDOUT WITH (FORMAT csv, HEADER true)"
            )
            with pg.cursor() as cur, open(csv_path, "wb") as file:
                with cur.copy(export_sql) as copy:
                    for data in copy:
                        file.write(data)

            safe_path = str(csv_path).replace("'", "''")
            duck.execute(f"""
                CREATE OR REPLACE TABLE raw.{table} AS
                SELECT *, current_timestamp AS _ingested_at
                FROM read_csv('{safe_path}', header = true, all_varchar = true,
                              quote = '"', escape = '"')
            """)
            rows = duck.execute(f"SELECT count(*) FROM raw.{table}").fetchall()[0][0]
            print(f"raw.{table:<30} {rows:>10,} linhas")

    print(f"Ingestão concluída em {DUCKDB_PATH}")


if __name__ == "__main__":
    main()
