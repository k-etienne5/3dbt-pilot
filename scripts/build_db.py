#!/usr/bin/env python3
"""
Build the local SQLite database.

Runs db/schema.sql to create an empty DB, then seeds the stable reference
tables (seder, masechet, textual_stratum, discourse_type, title, sage_type,
generation_track, place, language, function_of_speech) from db/seeds/.

Dynamic tables (sugya, memra, and anything that grows organically during
annotation) are NOT seeded here -- see import_sages.py and fetch_sefaria.py.

TODO: implement once db/seeds/ is populated.
"""
import argparse
import sqlite3
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_SCHEMA = REPO_ROOT / "db" / "schema.sql"
DEFAULT_SEEDS_DIR = REPO_ROOT / "db" / "seeds"
DEFAULT_DB_PATH = REPO_ROOT / "data" / "processed" / "3dbt.db"


def build_db(db_path: Path, schema_path: Path, seeds_dir: Path) -> None:
    db_path.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(db_path)
    conn.executescript(schema_path.read_text())
    # TODO: load each *.sql / *.csv in seeds_dir into its matching table.
    conn.commit()
    conn.close()
    print(f"Database created at {db_path}")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--db-path", type=Path, default=DEFAULT_DB_PATH)
    parser.add_argument("--schema", type=Path, default=DEFAULT_SCHEMA)
    parser.add_argument("--seeds-dir", type=Path, default=DEFAULT_SEEDS_DIR)
    args = parser.parse_args()
    build_db(args.db_path, args.schema, args.seeds_dir)


if __name__ == "__main__":
    main()
