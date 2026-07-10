#!/usr/bin/env python3
"""
Import the sage register from rabbi.mdb (mainlist table, ~3,498 rows) into
the `sage` table, resolving title/sage_type/generation_track/place FKs
against the lookup tables seeded by build_db.py.

rabbi.mdb is NOT part of this repo -- pass its path explicitly with --source.

Open questions, deliberately deferred (see project notes, not resolved yet):
  - whether to add a sage_relation table for the mdb's `relations` table
    (2,368 teacher/student/colleague links between sages)
  - where the mdb's citation fields (Literature, UniqueSource, Amod) land
    (attribution_notes vs. a normalized bibliography table)
  - how generation_track_id gets derived (Type + Location combination;
    the mdb has no clean single field for it)

TODO: implement using access_parser once those are settled.
"""
import argparse
from pathlib import Path


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", type=Path, required=True, help="Path to rabbi.mdb")
    parser.add_argument("--db-path", type=Path, default=Path("data/processed/3dbt.db"))
    args = parser.parse_args()
    raise NotImplementedError("import_sages.py is a stub -- see docstring for open questions")


if __name__ == "__main__":
    main()
