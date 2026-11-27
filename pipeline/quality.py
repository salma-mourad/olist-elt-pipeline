"""Étape 3 — Contrôles qualité.

Chaque fichier de sql/quality/ renvoie un seul nombre : le nombre de lignes en anomalie.
Préfixe du fichier : `error_` (bloque le pipeline si > 0) ou `warn_` (simple avertissement).
"""
import logging

from pipeline.config import SQL_DIR

log = logging.getLogger(__name__)


def run_checks(conn) -> bool:
    ok = True
    with conn.cursor() as cur:
        for check in sorted((SQL_DIR / "quality").glob("*.sql")):
            cur.execute(check.read_text(encoding="utf-8"))
            anomalies = cur.fetchone()[0]
            name = check.stem
            if anomalies == 0:
                log.info("OK      %s", name)
            elif name.startswith("warn_"):
                log.warning("WARNING %s : %d ligne(s)", name, anomalies)
            else:
                log.error("ERREUR  %s : %d ligne(s)", name, anomalies)
                ok = False
    return ok
