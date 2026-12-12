"""Carga inicial: CSVs da Olist -> Postgres (sistema de origem simulado).

Roda uma vez para "popular" o sistema transacional. Pode ser executado de novo:
o schema olist é recriado do zero.
"""

import sys

import psycopg

from config import DATA_DIR, ROOT, TABLES, postgres_conninfo


def main() -> None:
    missing = [name for name in TABLES.values() if not (DATA_DIR / name).exists()]
    if missing:
        print(f"Arquivos não encontrados em {DATA_DIR}:")
        for name in missing:
            print(f"  - {name}")
        sys.exit(1)

    ddl = (ROOT / "ingestion" / "source_schema.sql").read_text(encoding="utf-8")

    with psycopg.connect(postgres_conninfo()) as conn, conn.cursor() as cur:
        cur.execute(ddl)
        for table, filename in TABLES.items():
            copy_sql = f"COPY olist.{table} FROM STDIN WITH (FORMAT csv, HEADER true)"
            with cur.copy(copy_sql) as copy, open(DATA_DIR / filename, "rb") as file:
                while chunk := file.read(1024 * 1024):
                    copy.write(chunk)
            cur.execute(f"SELECT count(*) FROM olist.{table}")
            print(f"olist.{table:<30} {cur.fetchone()[0]:>10,} linhas")
        conn.commit()

    print("Carga do Postgres concluída.")


if __name__ == "__main__":
    main()
