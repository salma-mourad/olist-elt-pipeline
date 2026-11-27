"""Connexion à PostgreSQL."""
import psycopg

from pipeline.config import DATABASE_URL


def get_connection() -> psycopg.Connection:
    return psycopg.connect(DATABASE_URL)
