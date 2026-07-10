#!/usr/bin/env python3
"""
Fetch a masechet's text from the Sefaria API (Vilna pagination) and write
the raw JSON to data/raw/. This is the first stage of the
Sefaria -> Intermediate Representation (IR) -> TEI pipeline.

TODO: implement. Deterministic segment IDs (e.g. "Sotah_2a_mishnah_seg0")
are generated at the IR stage, not here.
"""
import argparse


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--masechet", required=True, help='e.g. "Sotah"')
    parser.add_argument("--out-dir", default="data/raw")
    args = parser.parse_args()
    raise NotImplementedError("fetch_sefaria.py is a stub")


if __name__ == "__main__":
    main()
