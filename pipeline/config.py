"""Configuration du pipeline Olist."""
import os
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
DATA_DIR = PROJECT_ROOT / "Data"
SQL_DIR = PROJECT_ROOT / "sql"
OUTPUT_DIR = PROJECT_ROOT / "outputs"

# Connexion PostgreSQL (surchargeable par la variable d'environnement OLIST_DB_URL)
DATABASE_URL = os.getenv(
    "OLIST_DB_URL",
    "postgresql://salmamourad@localhost:5432/postgres",
)

RAW_SCHEMA = "raw"
ANALYTICS_SCHEMA = "analytics"

# Fichier CSV source -> table du schéma raw
RAW_FILES = {
    "orders": "olist_orders_dataset.csv",
    "order_items": "olist_order_items_dataset.csv",
    "order_reviews": "olist_order_reviews_dataset.csv",
    "order_payments": "olist_order_payments_dataset.csv",
    "customers": "olist_customers_dataset.csv",
    "products": "olist_products_dataset.csv",
    "sellers": "olist_sellers_dataset.csv",
    "category_translation": "product_category_name_translation.csv",
}
