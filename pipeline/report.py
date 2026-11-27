"""Étape 4 — Analyses : exécute les requêtes de sql/analyses/ et exporte les résultats en CSV dans outputs/."""
import logging

from pipeline.config import OUTPUT_DIR, SQL_DIR

log = logging.getLogger(__name__)


def export_analyses(conn) -> None:
    OUTPUT_DIR.mkdir(exist_ok=True)
    with conn.cursor() as cur:
        for query_file in sorted((SQL_DIR / "analyses").glob("*.sql")):
            query = query_file.read_text(encoding="utf-8").strip().rstrip(";")
            out_path = OUTPUT_DIR / f"{query_file.stem}.csv"
            with cur.copy(f"COPY (\n{query}\n) TO STDOUT WITH (FORMAT csv, HEADER true)") as copy, \
                    open(out_path, "wb") as f:
                for data in copy:
                    f.write(data)
            log.info("export     outputs/%s", out_path.name)


def export_tableau_dataset(conn) -> None:
    """Exporte la vue à plat (commandes livrées) pour Tableau Public, qui ne se connecte pas à PostgreSQL."""
    OUTPUT_DIR.mkdir(exist_ok=True)
    out_path = OUTPUT_DIR / "tableau_order_items.csv"
    query = "SELECT * FROM analytics.v_order_items WHERE order_status = 'delivered' ORDER BY purchased_at"
    with conn.cursor() as cur:
        with cur.copy(f"COPY ({query}) TO STDOUT WITH (FORMAT csv, HEADER true)") as copy, \
                open(out_path, "wb") as f:
            for data in copy:
                f.write(data)
    log.info("export     outputs/%s (dataset Tableau)", out_path.name)
