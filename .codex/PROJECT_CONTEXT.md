# ZeroErp — Contesto di Progetto per Sessioni AI

> Questo file è pensato per essere letto all'inizio di ogni sessione Claude Code,
> su qualsiasi server (DB o backend). Integra AGENTS.md con lo stato corrente del progetto.
>
> Ultima revisione: 2026-12-08 (immutabilità: il giro 4a applicato, pgTAP verdi, doc rigenerata; V3 e V5 (`20261207-28` … `-31`) applicati e verdi; il giro 4a committato); il 2026-12-07 (immutabilità: Q-IM-3B-1 committata col passo BE/FE; il giro di Q-IM-DC-1 (b), con Q-IM-DC-2 (a), col ritiro di `script.fn_doc_colonna_modificabile` (`20261207-08` … `-11`) verificato, applicato, pgTAP verdi, doc rigenerata e committato; il passo BE/FE del §10.17.5 resta aperto); il 2026-12-06: (lo smoke dell'invito shop archiviato, il copione in `collaudo-in-app-accessi-clienti-invito-e-porta`; il piano di test dei listini v5 archiviato, il copione in `collaudo-in-app-listini-e-prezzi`; `sviluppo-portale-shop` archiviato, superato da `sviluppo-multi-face-da-completare`, riletto contro l'area clienti; clienti: `sviluppo-gestione-clienti-v2` archiviato, i temi rimasti in `clienti-temi-aperti`; l'analisi dei contratti v1, mai avviata e sul modello di aprile, archiviata in `work-done/2026/`: l'idea resta fra i residui; revisione di `magazzino`: brief aperto, il censimento fatto, Q1 … Q8 a Tid, la guida del magazzino decisa per dopo le verifiche; immutabilità: il giro 1 verificato, applicato, pgTAP verdi, doc rigenerata, aspetta il commit; area clienti, l'iscrizione: i lotti L2 e L3 (le utility aperte, il soggetto da verificare) applicati, verdi e committati, Q-CF-1 … Q-CF-3 decise, il lotto L1 (il codice fiscale coerente con la persona) applicato, verde e committato il 2026-12-06; immutabilità: due pgTAP del «primo trigger» corretti); il 2026-12-04: (immutabilità in `a05`: analisi critica del brief, D-IM-1 … D-IM-3 decise, analisi fatta, D-IM-1-bis, D-IM-2-bis, D-IM-4 decise; seconda analisi critica, E1-bis, E5-bis, D-IM-5 decise, aspetta il via al primo giro; chiave verso un catalogo inesistente: ritorno BE verificato, brief chiuso e archiviato in `work-done/2026/`, il debito dell'immutabilità in `a05` in un brief nuovo, aperto, non iniziato; area clienti: il giro delle porte (`20261204-23` … `-35`) applicato, verificato, pgTAP verdi, committato; il BE/FE del §5.14.6 committato (PR #358): ora l'iscrizione, al via di Tid; le colonne «predefinito» delle liste: la parte DB fatta (anche la porta principale), resta il FE; permesso sul sotto-oggetto: l'analisi critica apre D-SO-4 … D-SO-9 decise, analisi fatta, D-SO-10 … D-SO-15 decise; guard e colonne generate: il test 12 per i guard nuovi (Q-4 a), brief chiuso e archiviato in `work-done/2026/`; il `tx_id` dei guard: aperta la bonifica per schema, `vendite` committato, cinque schemi committati, script e pratiche committati, `anagrafiche` applicato: a zero sul vivo, brief chiuso e archiviato in `work-done/2026/`; anagrafiche: la revisione chiusa e archiviata in `work-done/2026/brief-db-revisione-anagrafiche.md`, i residui nel registro); il 2026-12-03: (area clienti: il brief degli accessi separato dal suo archivio, D-VA-1 (a), D-P1 … D-P9 decise, giro «la veste cliente per azienda» analizzato e deciso (D-VC-1 … D-VC-6); chiave verso un catalogo inesistente: giro scritto e provato sullo scratch, aspetta /verifica-db; titoli IVA: la restituzione del plafond chiusa e archiviata, D-T10-3-bis e D-T10-12 nei residui, il collaudo resta da eseguire; storico dei documenti: decise D-E-7 … D-E-10; lo storico continuo chiuso e archiviato; mail dei documenti stampati: analisi aperta, brief degli endpoint senza porta chiuso; anagrafiche: il giro T3 committato, PR #315; T10 nel brief dei titoli IVA; catena delle istanze: chiusa e archiviata in `work-done/2026/brief-db-catena-istanze-pdp.md`, DB in PR #318, BE in `ec32618dc`).
> Ultima revisione: 2026-12-06 (revisione di `magazzino`: Q1 … Q9 decise, il giro 0 della documentazione fatto e committato; la guida del magazzino decisa per dopo le verifiche; immutabilità: il giro 1 verificato, applicato, pgTAP verdi, doc rigenerata, aspetta il commit; area clienti, l'iscrizione: i lotti L2 e L3 (le utility aperte, il soggetto da verificare) applicati, verdi e committati, Q-CF-1 … Q-CF-3 decise, il lotto L1 (il codice fiscale coerente con la persona) applicato, verde e committato il 2026-12-06; immutabilità: due pgTAP del «primo trigger» corretti); il 2026-12-04: (immutabilità in `a05`: analisi critica del brief, D-IM-1 … D-IM-3 decise, analisi fatta, D-IM-1-bis, D-IM-2-bis, D-IM-4 decise; seconda analisi critica, E1-bis, E5-bis, D-IM-5 decise, aspetta il via al primo giro; chiave verso un catalogo inesistente: ritorno BE verificato, brief chiuso e archiviato in `work-done/2026/`, il debito dell'immutabilità in `a05` in un brief nuovo, aperto, non iniziato; area clienti: il giro delle porte (`20261204-23` … `-35`) applicato, verificato, pgTAP verdi, committato; il BE/FE del §5.14.6 committato (PR #358): ora l'iscrizione, al via di Tid; le colonne «predefinito» delle liste: la parte DB fatta (anche la porta principale), resta il FE; permesso sul sotto-oggetto: l'analisi critica apre D-SO-4 … D-SO-9 decise, analisi fatta, D-SO-10 … D-SO-15 decise; guard e colonne generate: il test 12 per i guard nuovi (Q-4 a), brief chiuso e archiviato in `work-done/2026/`; il `tx_id` dei guard: aperta la bonifica per schema, `vendite` committato, cinque schemi committati, script e pratiche committati, `anagrafiche` applicato: a zero sul vivo, brief chiuso e archiviato in `work-done/2026/`; anagrafiche: la revisione chiusa e archiviata in `work-done/2026/brief-db-revisione-anagrafiche.md`, i residui nel registro); il 2026-12-03: (area clienti: il brief degli accessi separato dal suo archivio, D-VA-1 (a), D-P1 … D-P9 decise, giro «la veste cliente per azienda» analizzato e deciso (D-VC-1 … D-VC-6); chiave verso un catalogo inesistente: giro scritto e provato sullo scratch, aspetta /verifica-db; titoli IVA: la restituzione del plafond chiusa e archiviata, D-T10-3-bis e D-T10-12 nei residui, il collaudo resta da eseguire; storico dei documenti: decise D-E-7 … D-E-10; lo storico continuo chiuso e archiviato; mail dei documenti stampati: analisi aperta, brief degli endpoint senza porta chiuso; anagrafiche: il giro T3 committato, PR #315; T10 nel brief dei titoli IVA; catena delle istanze: chiusa e archiviata in `work-done/2026/brief-db-catena-istanze-pdp.md`, DB in PR #318, BE in `ec32618dc`).
> Ultima revisione: 2026-12-06 (`sviluppo-portale-shop` archiviato, superato da `sviluppo-multi-face-da-completare`, riletto contro l'area clienti; clienti: `sviluppo-gestione-clienti-v2` archiviato, i temi rimasti in `clienti-temi-aperti`; l'analisi dei contratti v1, mai avviata e sul modello di aprile, archiviata in `work-done/2026/`: l'idea resta fra i residui; revisione di `magazzino`: brief aperto, il censimento fatto, Q1 … Q8 a Tid, la guida del magazzino decisa per dopo le verifiche; immutabilità: il giro 1 verificato, applicato, pgTAP verdi, doc rigenerata, aspetta il commit; area clienti, l'iscrizione: i lotti L2 e L3 (le utility aperte, il soggetto da verificare) applicati, verdi e committati, Q-CF-1 … Q-CF-3 decise, il lotto L1 (il codice fiscale coerente con la persona) applicato, verde e committato il 2026-12-06; immutabilità: due pgTAP del «primo trigger» corretti); il 2026-12-04: (immutabilità in `a05`: analisi critica del brief, D-IM-1 … D-IM-3 decise, analisi fatta, D-IM-1-bis, D-IM-2-bis, D-IM-4 decise; seconda analisi critica, E1-bis, E5-bis, D-IM-5 decise, aspetta il via al primo giro; chiave verso un catalogo inesistente: ritorno BE verificato, brief chiuso e archiviato in `work-done/2026/`, il debito dell'immutabilità in `a05` in un brief nuovo, aperto, non iniziato; area clienti: il giro delle porte (`20261204-23` … `-35`) applicato, verificato, pgTAP verdi, committato; il BE/FE del §5.14.6 committato (PR #358): ora l'iscrizione, al via di Tid; le colonne «predefinito» delle liste: la parte DB fatta (anche la porta principale), resta il FE; permesso sul sotto-oggetto: l'analisi critica apre D-SO-4 … D-SO-9 decise, analisi fatta, D-SO-10 … D-SO-15 decise; guard e colonne generate: il test 12 per i guard nuovi (Q-4 a), brief chiuso e archiviato in `work-done/2026/`; il `tx_id` dei guard: aperta la bonifica per schema, `vendite` committato, cinque schemi committati, script e pratiche committati, `anagrafiche` applicato: a zero sul vivo, brief chiuso e archiviato in `work-done/2026/`; anagrafiche: la revisione chiusa e archiviata in `work-done/2026/brief-db-revisione-anagrafiche.md`, i residui nel registro); il 2026-12-03: (area clienti: il brief degli accessi separato dal suo archivio, D-VA-1 (a), D-P1 … D-P9 decise, giro «la veste cliente per azienda» analizzato e deciso (D-VC-1 … D-VC-6); chiave verso un catalogo inesistente: giro scritto e provato sullo scratch, aspetta /verifica-db; titoli IVA: la restituzione del plafond chiusa e archiviata, D-T10-3-bis e D-T10-12 nei residui, il collaudo resta da eseguire; storico dei documenti: decise D-E-7 … D-E-10; lo storico continuo chiuso e archiviato; mail dei documenti stampati: analisi aperta, brief degli endpoint senza porta chiuso; anagrafiche: il giro T3 committato, PR #315; T10 nel brief dei titoli IVA; catena delle istanze: chiusa e archiviata in `work-done/2026/brief-db-catena-istanze-pdp.md`, DB in PR #318, BE in `ec32618dc`).

## Identità del Progetto

- Nome: ZeroErp
- Tipo: ERP open-source (AGPL v3, doppia licenza con licenza commerciale), progetto serio orientato alla produzione
- Autore: Tid (Michele Carlo Titini) — 30+ anni di esperienza ERP (AS/400)
- Repo: https://github.com/Tito-it/ZeroErp
- Lingua doc/commenti: it-IT

## Filosofia Architetturale (NON negoziabile)

1. **DB-first**: tutta la logica di business vive in PostgreSQL (funzioni, trigger, viste)
2. **Django**: orchestrazione, API REST, e logica che non può stare nel DB
3. **Vue**: SOLO presentazione — zero logica business nel frontend
4. **No logica duplicata** tra livelli: se è nel DB non va replicata in Python, e viceversa
5. ⛔ **Si progetta sul modello, mai su una fotografia**: le misure sui *dati* del DB
   di sviluppo (`count(*)`, «zero righe in quello stato», «N su M») non decidono
   nulla — decide ciò che il modello **ammette**. Le misure sulla *struttura*
   (nullabilità, CHECK, RLS, GRANT, corpo di una funzione) sì: quelle sono il
   progetto, non il contenuto. Regola completa, con il corollario sui test, in
   [AGENTS.md § «Regola zero — le misure non disegnano il progetto»](AGENTS.md)

## Stack Tecnico

| Componente | Versione | Note |
|---|---|---|
| Python | da `.python-version` | Fonte unica di verità per la versione |
| Django | da `backend/requirements.in` | DRF, SimpleJWT, drf-spectacular; versioni esatte nel lock `requirements.txt` |
| PostgreSQL | dall'immagine `postgres:` di `.github/workflows/ci-validate.yaml` | PostGIS, pgTAP, pgAgent; ⛔ la versione non si ricopia qui |
| Liquibase | 5 Community | Migrazioni YAML in `db/changelog/migrations_v2/` |
| Frontend Vue | da `frontend/package.json` | **Fonte unica di verità per le versioni** (Vue, Vite, PrimeVue, Pinia, Vue Router, vue-i18n, Axios; Node in `engines.node`): ⛔ non ricopiarle qui. Standard: `docs/it/dev/frontend/frontend-standards.md` + catalogo BB FE |

## Infrastruttura di Sviluppo

- **Server DB**: PostgreSQL su server dedicato
- **Server backend**: Django, accessibile via VSCode SSH
- **Branch centrale**: `Tito-dev` (integrazione); branch di lavoro: `dev/db-tid` e `dev/backend-tid`
- **Flusso PR**: branch lavoro → `Tito-dev` → `main`
- **CI**: due workflow — `ci.yaml` (build+docker+docs) e `ci-validate.yaml` (test backend+DB)

## Struttura Repository

```
ZeroErp/
├── backend/                  # Django project
│   ├── zeroerp_backend/      # Config Django (settings, urls, wsgi)
│   ├── apps/                 # App per dominio — 17, elenco COMPLETO (2026-09-09)
│   │   ├── core/             # Utilities trasversali (error_manager, middleware, throttling)
│   │   ├── ai_assistant/     # Assistente AI: 18 tool, provider pluggabile. Dietro AI_ENABLED
│   │   ├── amm_software/     # Amministrazione software (AdminAPIView, SUPER_ADMIN)
│   │   ├── anagrafiche/
│   │   ├── catalogo/
│   │   ├── config/
│   │   ├── documenti/        # Motore documentale parametrico + ristampa fedele
│   │   ├── pagamenti/
│   │   ├── portale/          # Veste CLIENTE_PORTALE / FORNITORE_PORTALE (auth + attivazione)
│   │   ├── pratiche/         # Motore di workflow versionato
│   │   ├── shop/             # Veste SHOP_CUSTOMER (auth + attivazione)
│   │   ├── ui/               # Liste configurabili: la configurazione è DATO, non DDL
│   │   ├── vendite/          # App più attiva — pipeline fatturazione
│   │   ├── acquisti/         # 🔵 PROSSIMO CANTIERE (Tid, 2026-09-11) — modello a DB, comportamento da scrivere
│   │   ├── magazzino/        # 🔵 CANTIERE APERTO (idem) — Lotti 1-2 chiusi; Lotti 3 e 3-bis fatti, da collaudare a video
│   │   ├── storico/          # ⚠️ scheletro (13 file, 23 righe, 0 test) — nessuna decisione presa
│   │   └── contabilita/      # ⛔ scheletro vuoto — schema DB vuoto, fuori perimetro per decisione
│   ├── requirements.in       # Dipendenze dirette (editare qui)
│   └── requirements.txt      # Generato da pip-compile (non editare)
├── db/
│   └── changelog/migrations_v2/  # Tutte le migrazioni Liquibase
│       ├── 00_schema/        # DDL tabelle
│       ├── 20_code/          # Funzioni, trigger, viste
│       ├── 80_data/          # Seed dati
│       └── 90_end/           # Indici FK (apply_fk_index_policy)
├── db/pgtap/                 # Test DB con pgTAP
├── docs/it/                  # Documentazione MkDocs
│   ├── linee-guida-sql.md    # prima di scrivere SQL: titoli, poi le sezioni toccate
│   ├── linee-guida-trigger.md
│   ├── guide/                # Guide operative (fatturazione, pagamenti, ecc.)
│   ├── dbzero/<schema>/      # Doc auto-generata (NON modificare)
│   └── dbzero/<schema>/manual/  # Doc manuale (modificare qui)
├── .codex/AGENTS.md          # Istruzioni per agenti AI
├── .codex/PROJECT_CONTEXT.md # Questo file
└── .python-version           # Fonte unica versione Python
```

## Schemi DB

| Schema | Scopo |
|---|---|
| `anagrafiche` | Soggetti, indirizzi, contatti, ruoli, emittenti fiscali |
| `catalogo` | Articoli, UoM, distinte base |
| `config` | Dati di riferimento (stati, nazioni, termini pagamento, regimi fiscali…) e credenziali |
| `vendite` | Ciclo vendite: preventivi→ordini→DDT→fatture + pipeline fatturazione |
| `acquisti` | Ciclo acquisti |
| `magazzino` | Movimenti, giacenze, lotti, seriali |
| `pagamenti` | Scadenze, riconciliazioni, contabili |
| `documenti` | Motore documentale: template versionati, documenti generati, ristampa fedele |
| `pratiche` | Motore di workflow versionato |
| `ui` | Liste configurabili (la configurazione è dato) |
| `shop` | Veste SHOP_CUSTOMER |
| `contabilita` | ⛔ **VUOTO e fuori perimetro**: zero tabelle, funzioni e viste. Se servirà sarà un **aggancio a una contabilità esterna**, con la forma dettata dal sistema di destinazione |
| `storico` | Audit temporale (storicizzazione tabelle) |
| `dbops` | Strumenti DBA, registry task, presidi, FK policy |
| `script` | Viste e funzioni applicative riusabili (building block, risoluzione permessi) |
| `maintenance` | Job schedulati (pgAgent) |
| `django` | Tabelle di Django (auth, sessioni) |
| `public` | Estensioni (`dblink`, `unaccent`, `postgis`, `plpgsql_check`, `btree_gist`), **nessuna tabella**. Per la versione applicata: `DATABASECHANGELOG` |

Schemi non applicativi presenti su dbdev: `topology` (PostGIS), `pgagent` (scheduler),
`data_conversion`, `internal`, `test`.

## Struttura App Django (pattern per ogni dominio)

```
apps/<dominio>/
├── api/
│   ├── views.py       # ViewSet / APIView
│   └── urls.py        # Route
├── services/          # Orchestrazione business logic
├── db/ o repositories/ # Accesso DB/SQL (cursor, funzioni PG)
├── models.py          # Minimale, managed=False dove possibile
└── tests/
    ├── api/
    └── services/
```

## Pattern Backend Chiave

### Error handling
```python
# In services: usa ServiceError
from apps.core.services.error_manager import ErrorManager, ServiceError

# Guard su valori richiesti:
ErrorManager.require(value is not None, "CODICE_ERRORE", "messaggio")
assert value is not None  # sempre dopo require, per il type checker (mypy, in CI dal 2026-10-08)

# In views: NON catturare Exception generici
# Il middleware apps/core/middleware/api_exception_middleware.py gestisce il fallback
```

### Endpoint API (pattern uniforme)
```python
from apps.core.api.endpoint_helpers import handle_post_json

# Usa handle_post_json per parsing input + error envelope uniforme
```

### Accesso DB
```python
# Dopo fetchone() aggiungere sempre guard:
row = cursor.fetchone()
if not row:
    raise ServiceError(...)
# oppure: assert row is not None
```

### Commenti Python (obbligatori)
```python
# Scopo: descrizione sintetica della funzione/metodo
def nome_metodo(self, ...):
    ...

# Per metodi complessi (pipeline, transazioni, dispatch):
# Scopo: obiettivo, perimetro e risultato atteso dettagliati
```

## Stato del Progetto — cantieri

> Lo stato reale sta nei documenti di `docs/it/dev/work-in-progress/` e nel repo; qui solo
> le decisioni di rotta e una riga per cantiere aperto.

### ⛔ Fermo dei temi trasversali sui documenti di vendita (Tid, 2026-10-21; allentato il 2026-10-25)

Il modello del documento di vendita è scritto:
[guida del modello](../docs/it/guide/modello-documento-di-vendita.md). Il fermo resta, **allentato**
(Tid, 2026-10-25, scelta C):

- ✅ un tema nuovo che tocca tutti i documenti di vendita (preventivo, offerta, contratto, ordine,
  DDT, reso, commessa, fattura, listino) è ammesso **se poggia su un pezzo comune già fatto** (un
  building block montato su tutte le testate, come la nascita nello stato iniziale) e rispetta la
  guida;
- ⛔ resta fermo il tema che andrebbe **ricopiato documento per documento** (nelle capability, nei
  guard, nei verbi di ciascuno): aspetta che il cantiere porti quei documenti al modello.

Si correggono i difetti; i brief già in esecuzione arrivano in fondo. Il perché, con i fatti datati,
sta nel §1 di `work-done/2026/brief-modello-documento-vendita.md`. La regola generale «un tema, un
brief» è in `.codex/AGENTS.md`.

### 🔵 Il cantiere principale — `acquisti` e `magazzino` (decisione di Tid, 2026-09-11)

Le due app sono il cantiere in corso (voce D11 di
[migliorie-generali-BE-FE-da-test-valutazione.md](../docs/it/dev/work-done/2026/migliorie-generali-BE-FE-da-test-valutazione.md)).
`magazzino` ha il comportamento dei Lotti 1-2; `acquisti` ha il solo modello DB.

⭐ **Ogni decisione presa su `vendite` è presa anche per `acquisti`** — envelope,
capability di riga, scope emittente, ordinamento, export, drawer autonomi,
`ListaConfigurabile`. Quando un'asimmetria fra i due domini emerge, si chiude
**subito**, non in una «fase due».

⚠️ `storico` **resta senza decisione** e `contabilita` resta **fuori perimetro**:
non sono la stessa cosa e non vanno letti insieme ai due sopra.

- **Magazzino, Lotti 1 e 2: chiusi** (`work-done/2026/brief-db-magazzino-lotto-1-terreno-vuoto.md`,
  `work-done/2026/brief-db-magazzino-lotto-2-motore.md`, `work-done/2026/piano-be-fe-magazzino-lotto-2-motore.md`;
  API in `docs/it/backend/magazzino/manual/api_magazzino.md`). ⏳ Collaudo a video di Tid:
  `work-in-progress/collaudo-in-app-magazzino.md`, Parte I (copione unico coi Lotti 3 e 3-bis dal 2026-11-29).
- ⏳ **Magazzino, Lotti 3 e 3-bis — la merce esce con la bolla e rientra col reso**: DB applicato
  (28/29-09), BE/FE fatto il 2026-10-13; i due brief DB **chiusi il 2026-10-14**
  (`work-done/2026/brief-db-magazzino-lotto-3-scarico-da-ddt.md`, `work-done/2026/brief-db-magazzino-lotto-3-bis-carico-da-reso.md`).
  Aperto in un solo documento, `work-in-progress/piano-be-fe-magazzino-lotto-3.md` (§5 i residui: la vista
  della merce in viaggio, in pausa; CI da zero e pgTAP kit/seriali col runner fatti il 2026-11-29); ⏳ collaudo a video di Tid:
  `work-in-progress/collaudo-in-app-magazzino.md`, Parte II. Il difetto DB dei motivi della «Conferma» del reso
  è chiuso il 2026-10-14 (`work-done/2026/brief-db-reso-motivi-conferma-con-valori.md`), a video al §11.3/§11.7 del collaudo.
- **`acquisti`**: il documento unico del cantiere è `work-in-progress/analisi-simmetria-acquisti-vendite.md`
  (dal 2026-12-02: la mappa di tutti i documenti, ordini, ricezione, RFQ; riparte col riscontro sulla vendita di
  oggi). Le due date di `acquisti.ordini_righe` sono a DB **senza consumatore** (nessun
  repository di righe, nessuna chiave i18n). Alla ripartenza: quali articoli ammettono le righe
  d'acquisto è rinviato a `work-done/2026/brief-db-articoli-ammessi-per-documento.md` §8.4 (D-5). Il documento passivo
  del **fornitore privato** (ricevuta o nota compenso, ritenuta d'acconto, F24, CU; l'indirizzo fiscale chiesto dal
  documento, non dal ruolo) è da progettare: `work-done/2026/brief-db-fornitore-privato-indirizzi.md` §7. Ordini e DDT d'acquisto entrano nel modello del documento (`script.fn_doc_stato_modello`, con la matrice) e allora tornano in classe `E` nel registro dello storico: `work-done/2026/brief-db-storico-documenti-dall-emissione.md` §4, D-E-2 (parte dello sviluppo `acquisti`).

⭐ **I domini nuovi nascono con il permesso applicato dal DB**
(`work-done/2026/brief-db-permesso-nel-verbo-di-scrittura.md`, D-1 → D-5 di Tid). Il modello è
«una scrittura = un verbo»: una funzione DB che nella prima riga chiama un guard —
`script.fn_guard_azione` (azione di processo), `script.fn_guard_livello` (livello sull'oggetto)
o `script.fn_guard_super_admin` (gestione accessi) — e l'app che perde la scrittura diretta sulle
tabelle che il verbo protegge (guida `architettura-permessi-e-autorizzazioni.md` §7.4-7.5).
`magazzino` e `acquisti` nascono così; gli altri domini ci passano quando un cantiere tocca le loro
scritture. Il limite è scritto: il modello protegge da un backend che **sbaglia**, non da uno
**manomesso** (l'identità la dichiara il backend). Già su verbo: le poste di inventario e
rettifica (`registra_magazzino`), il pannello di configurazione (`config.fn_pannello_scrivi`, lista
in `config.tabelle_gestibili`; `config.aree_funzionali` in sola lettura per l'app).

### 🟡 Altri cantieri aperti

- 📝 **Il permesso sul sotto-oggetto** («TUTTO sul cliente, BLOCCATO sui suoi indirizzi») (`work-in-progress/brief-db-be-fe-permessi-sotto-oggetti.md`, aperto, non iniziato, 2026-12-02): riscrive la v3 dei permessi, dormiente da aprile e archiviata in `work-done/2026/permessi-e-autorizzazioni-v3.md`. D-SO-1 … D-SO-3 decise il 2026-12-04 (il padre raggruppa, non limita; relazioni in tabella; primo giro: i due indirizzi e i contatti). L'analisi critica dello stesso giorno corregge le rotte del §1 (quelle di `indirizzi/` sono dello stradario) e apre D-SO-4 … D-SO-9 (§3-bis). Decise lo stesso giorno: D-SO-4 (a), chi non scrive i figli non crea il padre; D-SO-5 (a), un oggetto `indirizzo` sulle due tabelle, più `contatto`; D-SO-6, sì al conto bancario sotto i suoi padri; D-SO-9 (a), le relazioni seminate col catalogo. D-SO-8, il padre è solo il proprietario (soggetto, ruolo). D-SO-7 è caduta. Analisi fatta il 2026-12-04 (§5: le porte BE/FE censite, la tabella delle relazioni sul modello della FK composita di `user_override_oggetti`, gli esiti delle guide, un difetto nel blocco di `ContiBancariDrawer`): D-SO-10 … D-SO-15 decise lo stesso giorno, come proposte (§5.5): aspetta il via di Tid al giro e il range.
- ⏳ **Accessi, il collaudo a video di D-5** (la veste spenta chiude solo le sue sessioni): `work-in-progress/collaudo-in-app-accessi-sessioni-per-veste.md`, da eseguire. Il brief (`work-done/2026/brief-be-accessi-credenziale-e-vesti.md`) è archiviato dal 2026-11-27. ⚠️ Riletto il 2026-12-06: costruisce le persone con l'invito allo shop e prova «Disattiva accesso shop», ritirati il 2026-12-04; va riallineato sulla veste `CLIENTE` prima di eseguirlo.
- 📝 **L'area clienti: una porta sola, l'iscrizione da sé, il documento scelto all'ordine** (`work-in-progress/analisi-modello-area-clienti.md`, Tid 2026-11-25): portale e shop non sono più due porte; la visibilità la decide il soggetto, non il canale; privati e partite IVA si iscrivono da sé con la conferma dell'email; l'email resta la chiave, protegge il secondo fattore. Revoca le decisioni 1, 3, 4 del 2026-04-20 (`work-done/2026/pr-b-shop-b2c-cambio-modello.md`). Decise D-M4, D-M5, D-M7, D-M8 (2026-11-25) e D-M9 (2026-11-28). Il brief DB unico, `work-in-progress/brief-db-accessi-area-clienti.md`, riorganizzato il 2026-12-03: i giri chiusi (1, 2, 3b, 3c, 3, 4 e il BE/FE fino a B5, PR #279) sono nell'archivio `work-done/2026/brief-db-accessi-area-clienti-storia.md`, con la numerazione originale. L'iscrizione da sé è analizzata e decisa (§5.6, D-IS-1-bis … D-IS-6, 2026-12-03); l'analisi critica del 2026-12-03 ne riapre una parte (§5.8, P-1 … P-7) e pone una domanda di modello, D-VA-1, decisa (a) lo stesso giorno: la veste del cliente porta l'azienda (§5.9). P-1 … P-7 analizzati sul catalogo (§5.8.1) e D-P1 … D-P9 decise lo stesso giorno (§5.8.3-§5.8.4: l'ordine prima della verifica, l'estero, la finestra di correzione dell'identificativo; D-P6 revoca D-IS-6). Il giro «la veste cliente per azienda» (D-P3: la porta e la veste cliente unica in un giro) è analizzato e deciso (§5.10, D-VC-1 … D-VC-6, 2026-12-03); «Che cosa si costruisce» dell'iscrizione riscritta per intero (§5.6.5, C1), con D-IC-1 … D-IC-4 decise come proposto; la seconda analisi critica sul catalogo (§5.12) porta D-VC-9 (a), le vesti sotto la RLS dello scope emittente, ed E-2 … E-7, decise lo stesso giorno, come D-VC-7 (b), D-VC-8 (sì) e, per l'iscrizione, D-P10 e D-P11: con il via di Tid la sessione DB lo costruisce, poi l'iscrizione. Il giro è costruito e committato (2026-12-04), il BE/FE fatto e non committato; l'analisi critica delle tre richieste BE sulle porte (§5.14, 2026-12-04) le fa un giro DB solo; D-PO-1 … D-PO-6 decise come proposto, e il giro (`20261204-23` … `-33`, la lista 116) è applicato e verificato (§5.14.5, «La verifica»), con V-PO-1 e V-PO-2 (`20261204-34`, `-35`), e i pgTAP sono verdi; committato il 2026-12-04, come il BE/FE del §5.14.6. L'iscrizione si costruisce a lotti (§5.15, via di Tid del 2026-12-04): L1, L2 e L3 applicati e committati (L1 il 2026-12-06); L4, la finestra di correzione dell'identificativo, applicato, verde col runner, verificato e committato il 2026-12-06, con la correzione della verifica (§5.15.6 … §5.15.9; V-L4-3 limite dichiarato, col suo debito). L5, la domanda d'iscrizione, applicato e verde col runner il 2026-12-06 (§5.15.10; Q-IS-1: la pulizia è il framework CLEANUP, termine 30 giorni). L6, il token in una sede sola, applicato e verde col runner il 2026-12-06 (§5.15.11; Q-TK-1 … Q-TK-3: pulizia CLEANUP, ponte del JSON nel DB, il verbo del link dell'invito). L5 e L6 committati il 2026-12-06. L7, la madre della credenziale del cliente (§5.15.12, Q-CR-1 … Q-CR-8): applicato, verde col runner e committato il 2026-12-06 (PR #375). L8, i verbi dell'iscrizione e il freno: analisi fatta il 2026-12-06 (§5.15.14), Q-L8-1 … Q-L8-9 decise come proposto il 2026-12-06 (Q-L8-7 `contatti.email` a 254, Q-L8-9 già in L8); costruzione scritta il 2026-12-07 (`20261206-60` … `77`, `20261207-03` … `-06`), pgTAP del lotto verde sullo scratch (`anagrafiche/test-iscrizione-v1`, 40). Le prove hanno trovato quattro buchi dell'analisi, decisi da Tid lo stesso giorno: la domanda porta gli indirizzi (Q-L8-10), il motivo sta anche in `RICHIESTA` (Q-L8-11), le condizioni commerciali del cliente nuovo sono parametri `iscrizione_*` con l'override per azienda (Q-L8-12), il conto nasce `PORTALE` (Q-L8-13), il ruolo cliente nuovo di un soggetto che c'era copia l'indirizzo del soggetto (Q-L8-14). Guide e pagine aggiornate il 2026-12-07 (§8.2 di `architettura-multi-face-auth` racconta l'iscrizione da sé). Verificato il 2026-12-07 (due difetti corretti, §5.15.14 «La verifica»); Q-L8-15 (il registro del freno scade prima di finestra e blocco lunghi) decisa (a) da Tid e costruita lo stesso giorno in `20261207-04` (la scadenza della riga è la più lontana fra ttl, finestra e freno; il login si allinea nel suo giro, debito); applicato su dbdev, verde col runner, doc auto-generata rifatta e committato il 2026-12-07 (`6fc788e62`). L9 scritto e provato sullo scratch il 2026-12-07 (§5.15.15): i pgTAP dei casi che mancavano, la nota di `E_TOKEN`, la richiesta al team BE/FE consolidata (§5.15.16); i pgTAP hanno trovato F-18 (una società non poteva completare l'iscrizione), corretto con Q-L9-4 (a) in `20261207-07`. Verificato il 2026-12-07 (il `COMMENT` di `iscrizioni.indirizzi` e il caso del ruolo del soggetto nato, §5.15.15 «La verifica»); applicato e committato il 2026-12-07 (`6201410a9`). Il BE/FE ha preso la richiesta consolidata (§5.15.16) il 2026-12-07: le policy coi ripieghi `E_ISCRIZIONE_*` e D15, la congruenza del codice fiscale letta dal DB (PR #383); Q-CR-7 decisa (il cliente entra con l'email); il calcolo del codice fiscale è chiesto al DB (§5.15.17). Prossimo blocco BE: C11-C13, inviti e token. Il 2026-12-06 il lavoro chiuso del brief (§5.8-§5.14, i lotti L1 … L6) è passato nell'archivio `work-done/2026/brief-db-accessi-area-clienti-storia.md`, con la stessa numerazione; ciò che lascia a L8 e L9 è al §5.15.13 del documento vivo. Le liste chieste dal BE per B6 e B7 (R-B6-1, R-B7-1, §5.15.18): analisi, Q-LI-1 (a) (il codice in `motivo`, il testo dell'operatore in `motivo_rifiuto`), Q-LI-2 e Q-LI-3 (il BB `script.fn_ragione_sociale_completa`, la colonna generata dei soggetti lo adotta) decise il 2026-12-08; costruite e provate sullo scratch lo stesso giorno (`20261208-01` … `-07`, i CSV di `ui`; Q-LI-4, il contatto sul BB, in `-07`), verificate lo stesso giorno insieme ai due rossi di L5/L6 (§5.15.19); applicate, verdi col runner e committate lo stesso giorno: tocca al BE/FE; il cancello `check-i18n-keys` resta rosso finché il FE non aggiunge le 13 intestazioni di colonna.
- 📝 **Clienti: i temi aperti** (`work-in-progress/clienti-temi-aperti.md`, aperto, non iniziato, 2026-12-06): subentro e disdetta dall'applicazione, il conto padre a video, le azioni di permesso del cliente, due domande da verificare alla partenza. Prende il posto di `work-done/2026/sviluppo-gestione-clienti-v2.md`, archiviato perché scritto prima delle regole del DB; le regole stanno nelle guide e nella doc del DB, non lì.
- **GUIDA roll-out multi-dominio** (`work-in-progress/brief-design-guida-rollout-multidominio.md`):
  deciso, si parte da OFFERTA.
- **PrimeVue 5** (`work-in-progress/piano-migrazione-primevue-5.md`): leggere prima il §1-bis, il
  cambio di licenza.
- 📝 **L'immutabilità parla per prima: i guard d'immutabilità in `a05`** (`work-in-progress/brief-db-immutabilita-parla-per-prima.md`,
  aperto 2026-12-04, giro 1 scritto il 2026-12-05): le linee guida dei trigger vogliono l'immutabilità prima della validità del valore
  (`a05`), ma i guard d'immutabilità stanno quasi tutti in `a10`, LOCK_COLUMNS compreso; la fase `a09` delle chiavi
  inesistenti lo rende visibile. Nasce da Q-PI-6 (b) di `work-done/2026/brief-db-padre-inesistente-prima-della-fk.md`
  (chiuso il 2026-12-04). L'analisi critica del 2026-12-04 (§5) trova che `a05` ospita già tre famiglie di «non si tocca» e un guard che normalizza e giudica (`emittenti_fiscali.guard_codice_forma`); decise D-IM-1 (regola `a01` forma · `a05` non si tocca · `a10` valore, eccezioni E1 … E6) e D-IM-2 (sui documenti «immutabile sempre» in una sede sola). D-IM-3 decisa (prima l'immutabilità che vale sempre); analisi fatta lo stesso giorno (§6): propone D-IM-1-bis (`a03` per ciò che non si tocca mai), D-IM-2-bis (la sede unica in LOCK_COLUMNS, D-IM-2 contraddiceva `automazione-db` §4.1) e D-IM-4 (le 8 funzioni miste si dividono), decise lo stesso giorno come proposto. Seconda analisi critica (§7, 2026-12-04): la normalizzazione generata del codice (CODICE_MAIUSCOLO, `a15`) gira dopo il lucchetto, il prefisso accorciato fa parlare un `a03` dopo la `a09`; decise E1-bis (CODICE_MAIUSCOLO in `a01`), E5-bis (presidio sull'ordine effettivo, E5 allargato) e D-IM-5 (quattro giri). Giro 1 (§8, `20261205-01` … `-07`, 2026-12-05): la norma nelle guide, CODICE_MAIUSCOLO in due montaggi (forma `a01`, giudizio `a15`), il lucchetto di colonna in `a03`, il presidio dell'ordine effettivo; verificato, applicato, pgTAP verdi e doc rigenerata il 2026-12-05, committato (#360). Giro 2 (§9) committato il 2026-12-06, col passo 6-bis del BE (D-IM-9 (a), #369). Giro 3 (§10, `20261206-27` … `-36`, 2026-12-06): utility ed emittente di preventivo, offerta e contratto passano dal montaggio (la terna `-`, ritirata: D-IM-10) al lucchetto di colonna; le capability leggono il lucchetto vivo e le copie scritte a mano si ritirano; verificato, applicato, pgTAP verdi, doc rigenerata e committato il 2026-12-06. D-IM-11 decisa lo stesso giorno (§10.12): un building block del lucchetto e le regole condizionali nella capability, giro 3-bis. Il passo BE/FE del giro 3 (§10.13) è committato il 2026-12-06 (#374). Giro 3-bis (§10.14, `20261206-49` … `-59`, via e range `-49` … `-62` di Tid il 2026-12-06): `dbops.fn_lucchetto_colonne`, il lucchetto di una riga in una sede sola, letto dal form e dalle capability dei documenti, regole condizionali comprese; applicato, verde e committato il 2026-12-06 (`0ef8fd7ed`). Q-IM-3B-1 (a) scritta e provata sullo scratch lo stesso giorno (§10.15, `20261207-01`, `-02`: il lucchetto ha un motivo suo, e la check per riga passa la sua riga); verificata, applicata, pgTAP verdi e doc rigenerata il 2026-12-07, committata (`63d8d0ac7`, #380) col passo BE/FE (`e0a82aebb`, #381). Q-IM-DC-1 (b) decisa il 2026-12-07 (il lock vivo ferma il gesto, la regola di riga fa saltare la riga): analisi del giro fatta lo stesso giorno (§10.17), Q-IM-DC-2 decisa (a) con il via e il range `20261207-08` … `-12`: il giro DB (`20261207-08` … `-11`, col ritiro di `script.fn_doc_colonna_modificabile`) è applicato, verde e committato il 2026-12-07 (`a05f2f384`); riparte il team BE/FE col passo del §10.17.5 (non ancora fatto al 2026-12-08). Il giro 4 (D-IM-4): il §7.4 scritto il 2026-12-08 (§11, le 17 funzioni sul catalogo), con l'analisi critica dello stesso giorno (§11.9: Q-G4-9 … Q-G4-13, riviste Q-G4-1, Q-G4-6, Q-G4-8); decise lo stesso giorno come proposte, col via e il range `20261207-12` … `-32`. Giro 4a (§11.10, `20261207-12` … `-27`: le sette funzioni miste divise in una metà `a03`/`a05` e una di valore, la regola 3 di `protect_pubblicata` per complemento, il seed delle note, i pgTAP della frase nei domini) scritto e provato sullo scratch il 2026-12-08, verificato lo stesso giorno (`/verifica-db`: commenti di `-18`/`-19` e tredici pagine `manual/` vicine corrette; V3 e V5 decise da Tid); applicato da Tid lo stesso giorno, pgTAP verdi, doc rigenerata. Poi, su richiesta di Tid, V3 (le pagine `manual/` delle sette funzioni nuove) e V5 (`20261207-28` … `-31`: la regola del tempo della promo in una sede sola, `vendite.fn_promo_vincoli_temporali`, letta dai due guard e dalla capability; presidio `test-promo-vincoli-temporali-v1`), applicati da Tid, pgTAP verdi; il giro 4a è committato il 2026-12-08. Resta `manage.py genera_error_policies`; poi il giro 4b, col suo via. Il 2026-12-08 i giri chiusi (§2-§10, tranne il §7.4, il §10.17.5 e il §10.17.6) sono passati nell'archivio `work-done/2026/brief-db-immutabilita-parla-per-prima-storia.md`, con la numerazione originale: i rimandi a quei paragrafi vanno lì. Il vivo tiene il giro 4 (§11) e i debiti dichiarati dei giri chiusi (§12).
- 📝 **La revisione dello schema `magazzino`** (`work-in-progress/brief-db-revisione-magazzino.md`, aperto il 2026-12-05): la documentazione contro lo standard e contro il codice, sullo stile delle revisioni di `maintenance` e `anagrafiche`. Il censimento in sola lettura è fatto: la forma delle 75 pagine regge, il contenuto no in tutte e tre le aree; quattro pagine mancano; nessuna guida del dominio (Tid, 2026-12-05: la guida si scrive dopo le verifiche); le segnalazioni di codice più gravi sono il blocco manuale che ferma anche il suo beneficiario, l'uscita che non guarda l'ubicazione, l'inventario senza taglio alla data, le anagrafiche usate che non si spengono più, le causali scrivibili dal pannello. Riparte Tid con Q1 … Q8 (§8) e l'ordine dei giri (§9).
- ⏳ **Accessi dei clienti, il collaudo a video della porta e dell'invito** (la veste `CLIENTE` per azienda, le porte, l'ingresso «per chi»): `work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md`, da eseguire. Scritto il 2026-12-06 dallo smoke di aprile (`work-done/2026/smoke-b1-invito-shop-checklist.md`, archiviato). ⚠️ Il cliente oggi non entra dal form di login (forzato sul canale amministrazione): il copione lo prova dalla console, ed è lavoro FE (§6 del copione).
- ⏳ **Listini e prezzi, il collaudo a video** (i kit nel preventivo, chiedere e approvare un prezzo, la sola lettura): `work-in-progress/collaudo-in-app-listini-e-prezzi.md`, da eseguire. Scritto il 2026-12-06 dal piano di aprile (`work-done/2026/sviluppo-listini-v5-test-ui.md`, archiviato), riletto sul codice: il già passato non si ripete.
- ⏳ **Titoli IVA, il collaudo a video della restituzione del plafond** (la nota di credito che rende il plafond al titolo): `work-in-progress/collaudo-in-app-titoli-iva-restituzione-plafond.md`, da eseguire. Il brief (`work-done/2026/brief-db-titoli-iva-restituzione-plafond.md`) è archiviato dal 2026-12-02: DB in PR #334, BE/FE in `47ae1a6b8` (PR #335); i due residui verso vendite stanno in «Aperto — Media priorità».
- 📝 **La mail del documento stampato** (`work-in-progress/analisi-email-documenti-stampati.md`, aperta il 2026-12-01): dalla stampa si spedisce il PDF alla controparte (ruolo del soggetto), coi destinatari dai suoi contatti; lo storico per documento e per controparte; l'azione `consulta_email_tutte` per chi vede tutte le mail, sempre dentro il perimetro emittente; `invia_email` apre l'outbox all'operatore (ha assorbito il §1 di `work-done/2026/brief-be-endpoint-senza-porta.md`, chiuso il 2026-12-01 coi tre ritiri fatti). Decise D-0 … D-10 (2026-12-01; D-6: destinatari e copie liberi, lo storico resta della controparte del documento; la mail spedita si conserva intera, R-6). Riparte la sessione DB col giro 1.
- 📝 **Il reseller** (`work-in-progress/brief-db-reseller.md`, aperto, non iniziato, 2026-11-27): il codice senza generatore, il legame col billing account senza periodo né tipo di ruolo, il reseller della fattura preso dal legame più vecchio (ed è nella chiave che divide le fatture). Prima decisione di Tid, D-R-0: a che cosa serve oggi il reseller e chi scrive il legame.

> I cantieri **chiusi** non stanno qui: ognuno ha il suo documento in `docs/it/dev/work-done/`, e ciò che ha
> lasciato aperto è una voce di § «Aperto — Media priorità». Alla chiusura di un brief la sua voce si **toglie**
> da questa lista, non si marca ✅.

### Aperto — Media priorità

> Qui c'è **una riga per residuo**: il titolo e, per i residui di un brief, i titoli delle sue voci. Il dettaglio
> (da dove viene, le strade, chi decide) sta nel
> [registro dei residui aperti](../docs/it/dev/work-in-progress/registro-residui-aperti.md), alla voce con lo
> **stesso titolo**: si apre quando il lavoro tocca quel punto. Un residuo nuovo si scrive nel registro e si
> aggiunge qui la sua riga; uno chiuso si toglie da tutti e due.

- **Briciole lasciate aperte da brief chiusi**: D31 resta aperta per ORARIO e CONSUMO; collaudo a video dei form di DDT e ordine; il «perché» nel tooltip di `RIGA_NON_AMMESSA`; la sorgente sugli acquisti; i residui del cliente manuale
- **Residui di `work-done/2026/brief-db-contratto-righe-periodiche-in-commessa.md`**: il collaudo a video; la colonna «Periodicità» della lista 37
- **Residui di `work-done/2026/brief-db-scadenza-preventivi.md`**: `validita_al` dice due cose; il verbo di chiusura del listino
- **Residui di `work-done/2026/brief-modello-documento-vendita.md`**: i permessi `emetti_offerta`, `emetti_contratto`, `emetti_ordine`, `attiva_listino` ai profili; due rami del preventivo senza strada dall'interfaccia; `DocumentoDrawerHost` tace sul drawer che non si carica
- **Residui di `work-done/2026/collaudo-in-app-capability-annidata-e-prezzi-autorizzati.md`**: il reset del rifiuto sta solo nel BE del preventivo
- **Residui di `work-done/2026/brief-db-modelli-documento-standard.md`**: `vendite.fatture.utility_id NOT NULL`
- **Residui di `work-done/2026/brief-db-presidio-job-run-a-chi-tocca.md`**: errori lato client senza SQLSTATE; `SMOKE_GIRO_FALLITO`; `error_detail` con la riga `CONTEXT:`; il `%TYPE` mancato del giro 1
- **Residui di `work-done/2026/brief-db-dati-fiscali-e-societari-del-soggetto.md`**: D-4, che cosa registra il titolo IVA `COOPERATIVA`; censimento dei titoli IVA fuori regola; `SGT-0000121` con `cliente_pa = 'S'`
- **Residui di `work-done/2026/brief-db-titoli-iva-restituzione-plafond.md`**: la nota di credito «dal segno» esce ad aliquota ordinaria; la rettifica di uno sconto non muove il plafond
- **La commessa vuota lasciata dal push batch** [DB + BE]
- **Residui di `work-done/2026/brief-db-istanza-nasce-col-ba.md`**: collaudo a video delle pratiche
- **La coerenza tra codice fiscale e sesso ha una sede sola, e parziale** [DB + BE] — decisa (D-IC-1, 2026-12-03): si costruisce col giro dell'iscrizione; lato DB costruita, applicata e committata il 2026-12-06 (lotto L1, brief-db-accessi-area-clienti §5.15.5); resta il BE, che ritira la sua copia (richiesta consolidata al lotto L9). Il residuo si toglie dal registro alla chiusura del giro
- **La corsa appesa non è «in corso» nella liveness del BE** [BE/FE]
- **La lista dei processi non dice se un processo gira adesso**
- **Presidi, i residui del brief dei testi per chi agisce**: D-4, le quattro misure larghe per costruzione; la postura in sola lettura di `dbops.presidi` per l'app
- **Le colonne «predefinito» delle liste col `formato = predefinito`** [FE: il DB è fatto, 2026-12-04]
- **`HTML_MARKDOWN_BLOCKS` si sceglie ma non fa niente** [BE]
- **Le versioni pubblicate stampano coi margini delle colonne (15 mm), non coi 18/16 mm del loro CSS**
- 🟡 **L'editor dei workflow perde le righe in compilazione senza chiedere** [FE]
- **Residui di `work-done/2026/brief-db-stati-documento-dal-vocabolario.md`**: i prezzi del kit di una versione non in bozza non si vedono; `VersioneDrawer.vue` senza uno spec sui motivi del registro [FE]
- 🟡 **IVA per cassa: i residui del cantiere** [DB]
- 🟡 **Le variabili di una versione di template non si validano alla pubblicazione** [DB + BE]
- ⏳ **«Annulla» e «Porta a Bozza» sulle distinte non manuali: spenti col motivo** [DB poi BE/FE]
- 🟡 **Colori PrimeVue ancora scritti nei componenti** [FE]
- 🟡 **`djangorestframework-simplejwt` senza un manutentore certo** [BE]
- 🟡 **Tetto d'area dei permessi — due decisioni residue di Tid**
- **Il `codice` delle sei famiglie di documento di seed si perde al migrate** [DB]
- **Il «ripristina il valore di fabbrica» di una riga di seed personalizzata** [DB + BE/FE]
- **Righe di listino: la gamba dei compositi bundle non è provata sul DB** [BE]
- **La porta dell'esito ancora aperta** [DB]
- **`zeroerp_log` in CI non ha `USAGE` su `dbops`: ogni test Django lavora con `tx_id = uuid_nil`** [DB+CI]
- **La distinta del fondo fattura fuori lotto** [DB]
- **La scala di `vendite_contabili_righe.importo`** [DB]
- **Su quale documento si può registrare un incasso** [DB]
- **«Riavvia» un servizio dall'interfaccia** [DB + deploy + BE]
- **Il Giornale eventi non è multi-emittente** [DB]
- **Builder XML SDI** (sospeso per decisione di Tid, 2026-08-05)
- **Persistenza esito SDI**
- **Pratica di approvazione prezzo su revisione superata** [BE]
- **L'L3 dei componenti non esiste** [DB + BE]
- **`user_update` nullable su `dbops.transaction_ids`** [DB]
- **`data_update` nullable e senza default su tabelle che hanno l'audit** [DB]
- **I lettori applicativi del `tx_id` contano sulla nascita della riga?** [BE/FE]
- 📝 **La documentazione d'uso: decisa dominio per dominio, mai come insieme, e l'assistente AI non la legge** [Tid, poi BE + doc]
- **Residui di `work-done/2026/brief-db-storico-scrivibile-dall-app.md`**: le assegnazioni esplicite `user_update = current_user`; i COMMENT storici delle viste ricreate dal blocco 2b
- **L'unità catastale lasciata da un'istanza cancellata** [DB]
- **Residui di `work-done/2026/brief-db-revisione-anagrafiche.md`**: `anagrafiche` sul verbo, per tutte le specializzazioni insieme; le pagine delle tre ombre di `storico`; l'indice `"uq:codice"`; la descrizione di `sync_auth_user_expired_daily` nel seed dei processi; i collaudi a video; i conti di prova sulla filiale 6
- **L'analisi dei contratti: scadenze, non rinnovati, pricing** [BE/FE]
- **Residui della roadmap fatturazione**: Esercizio fiscale come entità; Vista push; Alerting sui dati; Diagrammi di stato; Preview di fatturazione del contratto

### Note operative
- `config.stati_doc_fiscale.chiude_lotto = true` → unico meccanismo di chiusura lotto (nessun hardcode)
- Reset lotto MASSIVO: ammesso in DRAFT; la DEFINITIVA fa resume per fattura (non reset globale)
- L'orchestrazione della pipeline è in Django (`run_lotto_pipeline`), non in una procedura SQL

## File Django Chiave (vendite)

```
apps/vendite/
├── services/
│   ├── pipeline_runner.py          # LottoPipelineRunner — orchestrazione step pipeline
│   ├── pipeline_step_executor.py   # Esecuzione singolo step + dispatch task
│   └── fatture_righe_service.py    # Generazione righe fattura
├── db/
│   └── pipeline_repository.py      # Lookup registry DB, fn SQL
├── types.py                        # TypedDict per pipeline/lotto
└── tests/
    ├── services/
    │   ├── test_pipeline_runner.py
    │   └── test_pipeline_step_executor.py
    └── api/
        ├── test_pipeline_api.py
        └── test_reset_lotto_*.py
```

## Comandi Utili

```bash
# Test Django (dalla root backend/)
./manage-test.sh apps.vendite.tests.services -v 2
./manage-test.sh apps.vendite.tests.api -v 2
./manage-test.sh apps.core.tests.api -v 2

# Test DB (pgtap)
scripts/testpgtap.sh db/pgtap/<schema>/<test-file>.sql

# Aggiornare dipendenze backend
pip-compile backend/requirements.in --output-file backend/requirements.txt

# Aggiornare strumenti dev (mkdocs, pre-commit, ecc.)
scripts/update-venv.sh

# Liquibase: wrapper scripts/liquibase5.sh (procedura in docs/it/liquibase-setup-workflow.md).
# ⛔ Le migrazioni le applica Tid: l'hook guardrail_no_db_migrate.py le blocca all'agente.
```

## Documentazione di Riferimento Rapido

- Convenzioni SQL: `docs/it/linee-guida-sql.md`
- Convenzioni trigger: `docs/it/linee-guida-trigger.md`
- Guida fatturazione: `docs/it/guide/fatturazione.md`
- WIP pipeline: `docs/it/dev/work-done/2026/fatturazione-attivita-progetto.md`
- Domini engine (archiviato 2026-08-22, con la verifica dei concetti in testa): `docs/it/dev/work-done/2026/pipeline-domini-engine.md`
- Template doc backend: `docs/it/backend/_templates/manual-standard.md`
