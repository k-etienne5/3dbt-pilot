# 3DBT — Three-Dimensional Babylonian Talmud (pilot)

Pilot project for a computational tool that lets scholars aggregate non-contiguous
Talmudic passages by querying structured annotation layers — a "tridimensional"
reading that cuts across compositional strata (tannaim/amoraim/stammaim) instead
of following the text linearly. Pilot tractate: **Masechet Sotah** (50-100 sugyot).

Full background and design rationale: [`docs/3DBT_Handoff.md`](docs/3DBT_Handoff.md).

## Repository layout

```
db/            schema.dbml (source of truth) + generated schema.sql + seeds/ for stable lookup tables
data/
  raw/         gitignored - drop rabbi.mdb / Sefaria pulls here locally, never committed
  processed/   committed, reproducible import artifacts (CSVs derived from raw/)
scripts/       build_db.py, import_sages.py, fetch_sefaria.py, ir_to_tei.py
webapp/        local tagging tool (Flask + SQLite) for the Sotah gold-standard pass
annotation/    ANNOTATION_GUIDE.md + versioned JSONL annotation schemas
docs/          handoff notes and other project documentation
notebooks/     exploratory work
tests/
```

## Quickstart (once scripts are implemented)

1. `python scripts/build_db.py` - creates the local SQLite DB from `db/schema.sql` and seeds stable lookup tables from `db/seeds/`.
2. `python scripts/import_sages.py --source /path/to/rabbi.mdb` - imports the sage register (rabbi.mdb is **not** part of this repo; point the script at wherever it lives locally).
3. `python scripts/fetch_sefaria.py --masechet Sotah` - pulls the Sotah text from the Sefaria API and segments it into daf/sugya/memra rows.
4. `python webapp/app.py` - launches the local tagging tool for manual annotation.

## Data sources

- Text: Vilna Shas via [Sefaria](https://www.sefaria.org) (CC0/CC-BY).
- Sage register: *Otzar HaShemot HaShalem BeSifrut Chazal* (Shiluvim Institute), ~3,500 entries, kept outside this repo.
