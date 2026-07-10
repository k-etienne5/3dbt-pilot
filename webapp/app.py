#!/usr/bin/env python3
"""
Local tagging tool for building the Sotah gold standard.

Talks directly to the local SQLite DB (data/processed/3dbt.db). Lets
Francesco open a memra, review/assign its metadata (sage, language,
discourse type, legal domain, places, quotations, parallels), and save
back to the DB. Local-only for the pilot -- no auth, no deployment.

TODO: implement once daf/sugya/memra rows exist for Sotah
(see scripts/fetch_sefaria.py).
"""
from pathlib import Path

from flask import Flask, render_template

REPO_ROOT = Path(__file__).resolve().parent.parent
DB_PATH = REPO_ROOT / "data" / "processed" / "3dbt.db"

app = Flask(__name__)


@app.route("/")
def index():
    return render_template("index.html")


if __name__ == "__main__":
    app.run(debug=True)
