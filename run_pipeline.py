"""Pipeline ELT Olist : CSV -> PostgreSQL (raw -> analytics) -> contrôles qualité -> exports d'analyse.

Usage :
    python run_pipeline.py
"""
import logging
import sys
import time

from pipeline.db import get_connection
from pipeline.extract_load import load_raw
from pipeline.quality import run_checks
from pipeline.report import export_analyses, export_tableau_dataset
from pipeline.transform import build_analytics

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)-7s | %(message)s",
    datefmt="%H:%M:%S",
)
log = logging.getLogger("olist")


def main() -> int:
    start = time.perf_counter()
    with get_connection() as conn:
        log.info("=== 1/4 Extract & Load (raw) ===")
        load_raw(conn)

        log.info("=== 2/4 Transform (analytics) ===")
        build_analytics(conn)

        log.info("=== 3/4 Contrôles qualité ===")
        if not run_checks(conn):
            log.error("Pipeline arrêté : contrôles qualité en échec.")
            return 1

        log.info("=== 4/4 Analyses ===")
        export_analyses(conn)
        export_tableau_dataset(conn)

    log.info("Pipeline terminé en %.1f s", time.perf_counter() - start)
    return 0


if __name__ == "__main__":
    sys.exit(main())
