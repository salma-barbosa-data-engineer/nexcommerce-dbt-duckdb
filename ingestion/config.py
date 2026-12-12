"""Configuração compartilhada pelos scripts de ingestão."""

import os
from pathlib import Path

from dotenv import load_dotenv

ROOT = Path(__file__).resolve().parents[1]
load_dotenv(ROOT / ".env")

# Tabela de origem -> arquivo CSV da Olist (Kaggle: olistbr/brazilian-ecommerce)
TABLES = {
    "customers": "olist_customers_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "products": "olist_products_dataset.csv",
    "product_category_translation": "product_category_name_translation.csv",
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "order_payments": "olist_order_payments_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "geolocation": "olist_geolocation_dataset.csv",
}


def _path(env_var: str, default: str) -> Path:
    path = Path(os.getenv(env_var, default))
    return path if path.is_absolute() else ROOT / path


DATA_DIR = _path("OLIST_DATA_DIR", "data/olist")
DUCKDB_PATH = _path("DUCKDB_PATH", "nexcommerce.duckdb")


def postgres_conninfo() -> str:
    return (
        f"host={os.getenv('POSTGRES_HOST', 'localhost')} "
        f"port={os.getenv('POSTGRES_PORT', '5432')} "
        f"dbname={os.getenv('POSTGRES_DB', 'nexcommerce')} "
        f"user={os.getenv('POSTGRES_USER', 'nexcommerce')} "
        f"password={os.getenv('POSTGRES_PASSWORD', 'nexcommerce')}"
    )
