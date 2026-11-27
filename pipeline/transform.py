"""Étape 2 — Transform : exécute les scripts SQL qui construisent le modèle en étoile (schéma `analytics`)."""
import logging

from pipeline.config import SQL_DIR

log = logging.getLogger(__name__)


def build_analytics(conn) -> None:
    scripts = sorted((SQL_DIR / "transform").glob("*.sql"))
    with conn.cursor() as cur:
        for script in scripts:
            cur.execute(script.read_text(encoding="utf-8"))
            log.info("transform  %s", script.name)
    conn.commit()
