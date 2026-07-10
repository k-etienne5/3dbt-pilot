-- =====================================================================
-- 3DBT -- Talmudic Text Database -- SQLite DDL
-- Generated from db/schema.dbml. Keep both in sync; dbml is the source
-- of truth for diagramming (paste into dbdiagram.io), this file is what
-- scripts/build_db.py actually executes.
-- Updated: 2026-07-10
-- =====================================================================

PRAGMA foreign_keys = ON;

-- ---------------------------------------------------------------------
-- Witness / provenance metadata (single witness for the pilot: Vilna via Sefaria)
-- ---------------------------------------------------------------------
CREATE TABLE digital_text (
  id                  INTEGER PRIMARY KEY AUTOINCREMENT,
  name                TEXT NOT NULL,               -- e.g. "Vilna Edition"
  witness_type        TEXT,                        -- print edition / manuscript / genizah fragment
  source              TEXT,
  digitization_date   TEXT,
  notes               TEXT
);

CREATE TABLE seder (
  id        INTEGER PRIMARY KEY AUTOINCREMENT,
  name      TEXT NOT NULL UNIQUE,                   -- e.g. "Nezikin"
  sequence  INTEGER
);

CREATE TABLE masechet (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  digital_text_id   INTEGER NOT NULL REFERENCES digital_text(id),
  seder_id          INTEGER NOT NULL REFERENCES seder(id),
  name              TEXT NOT NULL,                  -- e.g. "Bava Kamma"
  sequence          INTEGER,
  UNIQUE (digital_text_id, seder_id, name)
);

CREATE TABLE daf (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  masechet_id   INTEGER NOT NULL REFERENCES masechet(id),
  daf_number    INTEGER NOT NULL,
  amud          TEXT NOT NULL,                      -- 'a' or 'b'
  image_url     TEXT,                                -- Vilna Shas page scan for this amud
  UNIQUE (masechet_id, daf_number, amud)
);

-- ---------------------------------------------------------------------
-- Controlled vocabularies (bilingual name_he/name_en is the standing rule)
-- ---------------------------------------------------------------------

-- Flat, page-independent ontology of the redactional/typographic layers of
-- the Vilna page. Page position lives on memra (daf_start_id/daf_end_id), not here.
CREATE TABLE textual_stratum (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  name_he        TEXT NOT NULL UNIQUE,               -- e.g. "משנה", "גמרא", "רש״י", "תוספות"
  name_en        TEXT NOT NULL,                       -- e.g. "Mishnah", "Gemara/Stam", "Rashi", "Tosafot"
  stratum_order  INTEGER,                             -- canonical display order
  description    TEXT
);

CREATE TABLE discourse_type (
  id      INTEGER PRIMARY KEY AUTOINCREMENT,
  name_he TEXT NOT NULL UNIQUE,                       -- e.g. "הלכה"
  name_en TEXT NOT NULL                                -- e.g. "Halakha", "Aggada"
);

-- Ontology deliberately left partially unstructured -- built out during the
-- Sotah tagging pass. parent_id allows a hierarchy later without a schema change.
CREATE TABLE legal_domain (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  name_he     TEXT NOT NULL UNIQUE,
  name_en     TEXT,
  parent_id   INTEGER REFERENCES legal_domain(id),     -- NULL = flat/top-level entry
  description TEXT
);

CREATE TABLE title (
  id      INTEGER PRIMARY KEY AUTOINCREMENT,
  name_he TEXT NOT NULL UNIQUE,                       -- e.g. "רבי"
  name_en TEXT NOT NULL                                -- e.g. "Rabbi"
);

CREATE TABLE sage_type (
  id      INTEGER PRIMARY KEY AUTOINCREMENT,
  name_he TEXT NOT NULL UNIQUE,                       -- e.g. "תנא"
  name_en TEXT NOT NULL                                -- e.g. "Tanna"
);

CREATE TABLE generation_track (
  id      INTEGER PRIMARY KEY AUTOINCREMENT,
  name_he TEXT NOT NULL UNIQUE,                       -- e.g. "אמוראים בבל"
  name_en TEXT NOT NULL                                -- e.g. "Amoraim (Babylonia)"
);

-- Merged place registry: one entity for both sage's canonical location and
-- memra-level gazetteer references. region reproduces the coarse/fine
-- distinction as an attribute (e.g. Pumbedita -> region "Babylonia").
CREATE TABLE place (
  id                      INTEGER PRIMARY KEY AUTOINCREMENT,
  name_he                 TEXT NOT NULL UNIQUE,
  name_en                 TEXT,                        -- transliteration; not yet populated
  region                  TEXT,                         -- coarser containing region
  modern_identification   TEXT
);

CREATE TABLE language (
  id        INTEGER PRIMARY KEY AUTOINCREMENT,
  code      TEXT UNIQUE,                               -- e.g. "BH", "MH", "WA", "EA"
  name_he   TEXT,
  name_en   TEXT NOT NULL,                              -- e.g. "Biblical Hebrew", "Mishnaic Hebrew"
  notes     TEXT
);

CREATE TABLE function_of_speech (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  name_he      TEXT,
  name_en      TEXT NOT NULL,
  description  TEXT
);

-- ---------------------------------------------------------------------
-- Sages (populated from rabbi.mdb / mainlist -- see scripts/import_sages.py)
-- ---------------------------------------------------------------------
CREATE TABLE sage (
  id                            INTEGER PRIMARY KEY,   -- preserved from source register for traceability
  title_id                      INTEGER REFERENCES title(id),
  first_name                    TEXT,
  first_name_en                 TEXT,                   -- transliteration; not yet populated
  sort_name                     TEXT,
  sort_name_en                  TEXT,                   -- transliteration; not yet populated
  full_name                     TEXT,                    -- search field with name-variant spellings
  full_name_en                  TEXT,                    -- transliteration; not yet populated
  type_id                       INTEGER NOT NULL REFERENCES sage_type(id),
  generation_code               TEXT,                    -- raw generation label, e.g. "4-5", "1א"
  generation_code_en            TEXT,                    -- mechanical rendering, e.g. "1a"
  generation_track_id           INTEGER REFERENCES generation_track(id),
  chronological_attribution     TEXT,                    -- generation anchored to defining sages (Hebrew)
  chronological_attribution_en  TEXT,
  place_id                      INTEGER REFERENCES place(id),
  city                          TEXT,
  city_en                       TEXT,                    -- transliteration; not yet populated
  city_sub                      TEXT,
  city_sub_en                   TEXT,                    -- transliteration; not yet populated
  attribution_notes             TEXT,
  attribution_notes_en          TEXT,                    -- translation; not yet populated
  goto_sage_id                  INTEGER REFERENCES sage(id)  -- canonical entry, if this row is a duplicate/variant
);

-- ---------------------------------------------------------------------
-- Sugya / memra -- the annotation core
-- ---------------------------------------------------------------------
CREATE TABLE sugya (
  id                    INTEGER PRIMARY KEY AUTOINCREMENT,
  masechet_id           INTEGER NOT NULL REFERENCES masechet(id),
  title                 TEXT,
  discourse_type_id     INTEGER REFERENCES discourse_type(id),
  datation              TEXT,
  datation_is_certain   INTEGER NOT NULL DEFAULT 0     -- boolean
);

CREATE TABLE sugya_legal_domain (
  sugya_id         INTEGER NOT NULL REFERENCES sugya(id),
  legal_domain_id  INTEGER NOT NULL REFERENCES legal_domain(id),
  PRIMARY KEY (sugya_id, legal_domain_id)
);

CREATE TABLE sugya_parallel (
  sugya_id            INTEGER NOT NULL REFERENCES sugya(id),
  parallel_sugya_id   INTEGER NOT NULL REFERENCES sugya(id),
  relation_note       TEXT,
  PRIMARY KEY (sugya_id, parallel_sugya_id)
);

CREATE TABLE memra (
  id                     INTEGER PRIMARY KEY AUTOINCREMENT,
  sugya_id               INTEGER NOT NULL REFERENCES sugya(id),
  textual_stratum_id     INTEGER NOT NULL REFERENCES textual_stratum(id),
  sage_id                INTEGER REFERENCES sage(id),
  language_id            INTEGER REFERENCES language(id),
  function_of_speech_id  INTEGER REFERENCES function_of_speech(id),
  datation               TEXT,
  is_baraita             INTEGER NOT NULL DEFAULT 0,   -- boolean; source text of the baraita is by definition lost
  text_content            TEXT,
  daf_start_id             INTEGER REFERENCES daf(id),  -- page where the memra begins
  column_position           TEXT,
  line_start                INTEGER,
  daf_end_id                INTEGER REFERENCES daf(id), -- page where it ends, if it crosses a page boundary
  line_end                  INTEGER
);

CREATE TABLE memra_place (
  memra_id  INTEGER NOT NULL REFERENCES memra(id),
  place_id  INTEGER NOT NULL REFERENCES place(id),
  PRIMARY KEY (memra_id, place_id)
);

CREATE TABLE quotation (
  id                INTEGER PRIMARY KEY AUTOINCREMENT,
  memra_id          INTEGER NOT NULL REFERENCES memra(id),
  source_reference  TEXT,                              -- e.g. biblical verse, Mishnah citation
  quoted_text       TEXT
);

CREATE TABLE memra_parallel (
  memra_id            INTEGER NOT NULL REFERENCES memra(id),
  parallel_memra_id   INTEGER NOT NULL REFERENCES memra(id),
  relation_note       TEXT,
  PRIMARY KEY (memra_id, parallel_memra_id)
);
