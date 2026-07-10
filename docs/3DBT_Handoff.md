# 3DBT (Three-Dimensional Babylonian Talmud) — Documento di Handoff

**Autore progetto:** Francesco Carelli — Università degli Studi di Modena e Reggio Emilia
**Data documento:** luglio 2026
**Scopo:** riassunto strutturato delle decisioni prese, del ragionamento sottostante e dei prossimi passi, per proseguire il lavoro su Cowork.

---

## 1. Contesto e domanda di ricerca

Il progetto nasce dalla constatazione che la stratificazione redazionale del Bavli (tannaim, amoraim, voci anonime/stammaim) rende difficile la lettura diacronica del testo con gli strumenti tradizionali. La domanda di ricerca guida è:

> Come si possono usare le tecnologie computazionali esistenti per ridisegnare l'ergonomia del Talmud, in modo da potenziare gli studi critici sul testo?

Il progetto si colloca nel filone della "tagging the Talmud" (Satlow, Waxman, Katz/Gershuni/Bar per lo Yerushalmi), ma introduce una proposta specifica: un tool che permetta di **aggregare passaggi non contigui** del Talmud interrogando layer di annotazione strutturati — una lettura "tridimensionale" che attraversa gli strati compositivi invece di seguire la linearità del testo.

**Tractate pilota:** Masechet Sotah
**Scope pilota:** 50–100 sugyot

---

## 2. Decisioni chiave e motivazioni

### 2.1 Unità di analisi: sugya, non daf
La sugya (non il daf/pagina) è stata scelta come unità primaria di annotazione. **Motivazione:** la sugya corrisponde a un confine semantico naturale (un'unità discorsiva che racchiude un dibattito), coerente con le convenzioni della filologia talmudica. Il daf è un'unità puramente editoriale/tipografica (derivata dall'edizione Bomberg/Vilna), non strutturale.

### 2.2 Framing terminologico: "elaborazione discorsiva", non "commento"
Definire il rapporto Bavli–Mishnah come "commento" è stato giudicato inadeguato. Si preferisce:
- "discursive elaboration on the Mishnah" (coglie la natura argomentativa e polifonica)
- oppure "opera redazionale multistrato che usa la Mishnah come impalcatura organizzativa e testuale primaria"

**Motivazione:** "commento" implica un rapporto gerarchico e lineare (testo + glossa) che non rende conto della natura dialettica e multivocale della Gemara.

### 2.3 Architettura del database: SQLite relazionale, gerarchia esplicita
Schema: `digital_text → seder → masechet → daf → sugya → memra`, con tabelle di giunzione per i campi multivalore (discourse type, legal domain, parallel passages, places, quotations).

**Motivazione:** una gerarchia relazionale esplicita riflette la struttura reale del testo e permette query incrociate (es. "tutte le sugyot di Sotah attribuite a una data generazione che trattano un certo dominio legale") senza duplicazione dei dati.

### 2.4 Sequenza di popolamento: tabelle stabili prima, tabelle dinamiche dopo
Le tabelle di riferimento stabili (`seder`, `masechet`, `generation`, `discourse_type`) vengono seminate per prime; le tabelle dinamiche come `place` crescono organicamente durante l'annotazione.

**Motivazione:** evita il lock-in prematuro dello schema — i valori stabili sono noti a priori, quelli dinamici emergono dai dati e non conviene fissarli in anticipo.

### 2.5 Tabella dei saggi (`sage_attribution`)
Costruita a partire dal database Access *Otzar HaShemot HaShalem BeSifrut Chazal* (Shiluvim Institute / Yeshivat HaKibbutz HaDati Ein Tzurim, dir. Menahem Katz), ~2.260 voci. Include: nome canonico ebraico, titoli onorifici, strato compositivo (tannaitico/amoraico), gruppo generazionale, luogo canonico, forme alternative del nome per il matching NER, copertura bilingue (ebraico/inglese) su tutti i campi categoriali.

**Nota aperta:** la colonna `name_en` è intenzionalmente vuota, in attesa di un passaggio dedicato di traslitterazione (vedi §4).

**Decisione ancora aperta:** se il campo `sage_attribution` su `memra` debba restare testo libero o diventare foreign key verso la tabella dei saggi.

### 2.6 Pipeline di annotazione: human-in-the-loop con REINFORCE
La pipeline è progettata come sistema AI supervisionato dall'uomo: un LLM estrae i metadati strutturati, un segnale di reward viene calcolato contro annotazioni ground-truth, e i prompt vengono raffinati iterativamente (policy gradient loop, REINFORCE, via Anthropic Python SDK).

**Motivazione:** allinea il progetto al precedente più avanzato nel campo (il progetto Yerushalmi di Katz/Gershuni/Bar con Vidas a Princeton), che adotta lo stesso approccio HITL; permette di misurare e migliorare la qualità dell'estrazione automatica contro un benchmark manuale.

### 2.7 Pipeline testuale: Sefaria → Intermediate Representation (IR) → TEI P5
Il testo grezzo viene acquisito da Sefaria (CC0/CC-BY, JSON pulito, paginazione Vilna), passa attraverso un layer di Intermediate Representation, e viene esportato come XML TEI P5-compatibile. Gli ID di segmento deterministici (es. `Berakhot_2a_mishnah_seg0`) persistono dall'IR fino al `@xml:id` TEI.

**Motivazione:** Sefaria non è nativamente TEI, quindi la compatibilità TEI viene raggiunta tramite una pipeline di output dedicata, non tramite una fonte già strutturata in TEI. Gli ID deterministici garantiscono referenziabilità univoca cross-layer (IR → estrazione → TEI).

### 2.8 Corpus e lingua di lavoro
Si è scelto di lavorare sull'edizione digitalizzata standard del Vilna Shas via Sefaria, seguendo la prassi di progetti analoghi (Waxman, Satlow), piuttosto che partire dai manoscritti più accurati (opzione filologicamente più corretta ma non praticabile in fase sperimentale).

**Motivazione:** compromesso tra rigore filologico e fattibilità tecnica nella fase pilota; è un punto esplicitamente segnalato come limite metodologico nel research proposal.

### 2.9 Traduzione parziale nomi delle generazioni: dizionari a frase intera
Per la traduzione ebraico→inglese dei gruppi generazionali è necessario un dizionario a frase intera, non una sostituzione token-per-token.

**Motivazione:** token brevi in ebraico compaiono come sottostringhe in parole non correlate (es. רב dentro חורבן), quindi la sostituzione a livello di token produce errori sistematici.

---

## 3. Stato attuale dell'infrastruttura

| Componente | Stato | Strumenti |
|---|---|---|
| Schema relazionale (gerarchia + junction tables) | Definito e implementato | SQLite, DBeaver, PyCharm |
| Tabelle di riferimento stabili (`seder`, `masechet`, `generation`, `discourse_type`) | Seminate | SQL scripts (versionati in git; `.db` gitignored) |
| `sage_attribution` (~2.260 voci) | Costruita, bilingue, `name_en` da completare | Parsing da Access `.mdb` via `mdbtools` |
| Pipeline testuale IR → TEI | Progettata, ID deterministici definiti | Python, Sefaria API |
| Schema JSONL di annotazione | Definito (sage, language, datation, discourse type, legal domain/topic, parallel passages, places, quotations) | — |
| Pipeline di annotazione HITL (REINFORCE) | In fase di progettazione/prototipazione | Anthropic Python SDK |
| Tractate pilota | Masechet Sotah selezionato, annotazione iniziale avviata (dichiarato a giugno 2026 nel research proposal) | — |

---

## 4. Prossimi passi

1. **Traslitterazione:** completare la colonna `name_en` nella tabella `sage_attribution` (passaggio dedicato, richiede attenzione perché i nomi brevi sono ambigui — vedi §2.9).
2. **Dataset JSONL di training:** costruire e validare il primo batch (3–5 sugyot da Bava Metzia).
3. **QA workflow:**
   - controlli di coerenza per le assegnazioni sage–generazione tra sugyot;
   - validazione dei campi JSONL;
   - metriche di inter-annotator agreement.
4. **Decisione aperta sullo schema:** stabilire se `sage_attribution` su `memra` resta testo libero o diventa FK verso `sage_attribution` (tabella saggi).
5. **Scaling:** procedere verso il target pilota di 50–100 sugyot su Sotah.
6. **Valutazione infrastrutturale:** decidere se migrare da SQLite a PostgreSQL in vista della produzione, una volta superata la fase pilota.
7. **Fasi successive del research design** (da proposal): UX analysis con un gruppo di esperti di dominio (filologi rabbinici, manoscrittisti, DH practitioners); case study finale sul tractate selezionato.

---

## 5. Principi metodologici da mantenere

- Sviluppo iterativo e modulare: schema → seeding tabelle di riferimento → annotazione pilota → valutazione pipeline → scaling.
- Versionamento degli schemi di annotazione (`v1/`, `v2/`) con `ANNOTATION_GUIDE.md` come riferimento bloccato.
- Uso di literature review per contestualizzare le scelte di design (progetti analoghi in diritto romano, diritto islamico, digest legali medievali irlandesi, common law inglese).
- Preferenza per formulazioni concise e accademicamente precise; evitare linguaggio ipotetico ("could", "would be necessary") e costruzioni passive nella scrittura del proposal.

---

## 6. Fonti di riferimento del progetto

- **Ancoraggi storiografici:** Halivni, Rubenstein, Friedman, Kalmin, Elman (dibattito sulla redazione del Bavli e teoria stammaitica).
- **Progetti computazionali affini:** Waxman (*Mi va Mi* — NER su rabbini), Satlow & Sperling (*Rabbinic Social Network* / *Rabbi Tagging Database*), Katz/Gershuni/Bar (Talmud Yerushalmi Digital Critical Edition, con Vidas a Princeton — riferimento più prossimo per approccio HITL).
- **Risorse dati:** Sefaria (testo digitalizzato), Friedberg Jewish Manuscript Society / Hachi Garsinan (manoscritti), Bar-Ilan Responsa Project.
- **Database di riferimento saggi:** *Otzar HaShemot HaShalem BeSifrut Chazal* (Shiluvim Institute).

---

*Documento generato a partire dalla cronologia di lavoro su 3DBT e dai file di progetto (research proposal esteso, research proposal breve, schema metadati) presenti nel progetto Claude. Da aggiornare mano a mano che il lavoro procede su Cowork.*
