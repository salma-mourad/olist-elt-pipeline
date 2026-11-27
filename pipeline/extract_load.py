"""Étape 1 — Extract & Load : CSV bruts -> schéma `raw` (colonnes TEXT, sans transformation)."""
import csv
import logging

from psycopg import sql

from pipeline.config import DATA_DIR, RAW_FILES, RAW_SCHEMA

log = logging.getLogger(__name__)
CHUNK_SIZE = 1 << 20  # 1 Mo


def _read_header(path) -> list[str]:
    # utf-8-sig : enlève le BOM présent dans certains fichiers (ex. translation)
    with open(path, encoding="utf-8-sig", newline="") as f:
        return next(csv.reader(f))


def load_raw(conn) -> dict[str, int]:
    counts = {}
    with conn.cursor() as cur:
        cur.execute(sql.SQL("CREATE SCHEMA IF NOT EXISTS {}").format(sql.Identifier(RAW_SCHEMA)))

        for table, filename in RAW_FILES.items():
            path = DATA_DIR / filename
            if not path.exists():
                raise FileNotFoundError(f"Fichier source introuvable : {path}")

            columns = _read_header(path)
            target = sql.Identifier(RAW_SCHEMA, table)

            cur.execute(sql.SQL("DROP TABLE IF EXISTS {} CASCADE").format(target))
            cur.execute(
                sql.SQL("CREATE TABLE {} ({})").format(
                    target,
                    sql.SQL(", ").join(
                        sql.SQL("{} TEXT").format(sql.Identifier(c)) for c in columns
                    ),
                )
            )

            copy_stmt = sql.SQL("COPY {} FROM STDIN WITH (FORMAT csv, HEADER true)").format(target)
            with cur.copy(copy_stmt) as copy, open(path, "rb") as f:
                while chunk := f.read(CHUNK_SIZE):
                    copy.write(chunk)

            cur.execute(sql.SQL("SELECT COUNT(*) FROM {}").format(target))
            counts[table] = cur.fetchone()[0]
            log.info("raw.%-22s %9d lignes", table, counts[table])

    conn.commit()
    return counts
