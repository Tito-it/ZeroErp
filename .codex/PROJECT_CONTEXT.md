# ZeroErp — Contesto di Progetto per Sessioni AI

> Questo file è pensato per essere letto all'inizio di ogni sessione Claude Code,
> su qualsiasi server (DB o backend). Integra AGENTS.md con lo stato corrente del progetto.
>
> Ultima revisione: 2026-12-21 (reseller: la lista dei soggetti mostra chi non ha la natura, §6.6.12, fatta, provata e committata; poi l'archiviazione).
> Ultima revisione: 2026-12-21 (mail del documento stampato: le righe delle liste 6 e 90 applicate, la metà BE della lista 90 fatta; la mail proposta dopo l'emissione, D-41, e il drawer della mail corretto sui documenti emessi; da committare e da collaudare a video).
> Ultima revisione: 2026-12-21 (reseller: nessun ruolo su un soggetto senza natura, D-R-36 … D-R-39; il giro DB `20261221-25` … `-27` coi CSV applicato, pgTAP verdi, committato; riparte il BE/FE con la lista dei soggetti).
> Ultima revisione: 2026-12-21 (revisione dello schema `script`: la metà BE/FE del giro 1b e le chiavi di D-3 committate, `07e77d46b`, col ritiro della scorciatoia del super admin; dopo il merge riparte la sessione DB).
> Ultima revisione: 2026-12-21 (revisione dello schema `script`: il giro 1b, `20261221-01` … `-21`, applicato, pgTAP verdi col runner; ripartono il team BE/FE con la richiesta del §7 e la sessione DB con la fase 5).
> Ultima revisione: 2026-12-21 (incassi: il brief riletto sul catalogo, il cantiere è costruito e resta il collaudo a video; archiviato il piano della ricerca rate; chiusa la scala dell'importo).
> Ultima revisione: 2026-12-21 (mail del documento stampato: secondo giro BE/FE fatto e committato, `131413f70`, la data dell'offerta, la data nella mail e l'ambito scelto nel drawer; riparte la sessione DB con le righe delle liste 6 e 90).
> Ultima revisione: 2026-12-20, notte (mail del documento stampato: le due richieste del BE/FE al DB analizzate, D-34 … D-39 proposte; riparte Tid).
> Ultima revisione: 2026-12-20, notte (reseller: la metà BE/FE di D-R-32 fatta e provata, §6.6.9, da committare; resta l'archiviazione).
> Ultima revisione: 2026-12-20, notte (reseller: il giro DB di §6.6.8, `20261219-66` … `-71`, applicato e committato; riparte il BE/FE).
> Ultima revisione: 2026-12-20 (revisione dello schema `script`: analisi critica del piano dei giri, brief corretto; tutte le decisioni Q-S-1 … Q-S-22 prese, riparte Tid col via al giro 1a).
> Ultima revisione: 2026-12-20 (revisione dello schema `script`: aperto il brief col censimento delle nove aree; tolte le righe di due brief già archiviati il 2026-12-10, righe del documento e test di ruolo delle policy).
> Ultima revisione: 2026-12-20, sera (reseller: il BE/FE fa il punto 4 di §6.5, lista, nascita, dettaglio e ritiro, `RE` nella ricerca universale, §6.6.6; committato; resta al DB `entita_tabella` per `RE`; D-R-32, un privato non è reseller, §6.6.7, richiesta al DB).
> Ultima revisione: 2026-12-20 (reseller: la richiesta del BE di §6.6.2, la vista, la lista, il modello di permesso e la `reason_key`, `20261219-24` e `-25` coi CSV: applicata, pgTAP verdi, doc rigenerata, committata; riparte il team BE/FE col punto 4, dopo la PR).
> Ultima revisione: 2026-12-20 (mail del documento stampato: seconda verifica critica del brief DB; D-15 … D-32 accolte, riparte Tid col via allo sviluppo).
> Ultima revisione: 2026-12-19, notte, dopo il commit (reseller: il giro 2 è applicato da Tid, pgTAP verdi, verifica fatta, doc rigenerata, committato; riparte il team BE/FE col §6.5).
> Ultima revisione: 2026-12-19, notte (reseller: giro 2, il censimento prima del giro è fatto; un reseller per azienda, D-R-24 … D-R-28 decise, range occupato).
> Ultima revisione: 2026-12-19 (canone: due pezzi nello stesso mese; la chiave del contratto passa al giorno, `segment_key` a 256, il test BE allineato; il brief è chiuso e archiviato in `work-done/2026/brief-db-canone-due-pezzi-nello-stesso-mese.md`).
> Ultima revisione: 2026-12-19 (reseller: il giro 1 è applicato, verde e committato; decise D-R-10 … D-R-16, il collegamento ruolo–azienda del giro 2).
> Ultima revisione: 2026-12-18 (il giro DB del reseller è scritto e provato sullo scratch, da applicare; prima, lo stesso giorno: il privato non ammette titoli IVA, brief chiuso e archiviato in `work-done/2026/brief-db-titoli-iva-privato-senza-104.md`).
> Ultima revisione: 2026-12-18 (listino: il brief della versione chiusa dalle date è chiuso e archiviato da Tid; il giro a video passa al §8 del collaudo dei listini, il limite del §17.8 a un brief nuovo, `brief-db-canone-due-pezzi-nello-stesso-mese`).
> Ultima revisione: 2026-12-18 (listino: R-G2-2-BE, il builder dell'offerta in forma 4 e le chiavi della colonna «Prezzi bloccati», fatta; riparte Tid col giro a video).
> Ultima revisione: 2026-12-18 (secondo fattore per chi entra per un'azienda, D-M5: R-BE-6 chiusa senza codice; il brief è chiuso e archiviato in `work-done/2026/brief-db-secondo-fattore-vesti-aziendali.md`, il collaudo a video passa nel copione dell'area clienti, §4-bis).
> Ultima revisione: 2026-12-18 (revisione di `pagamenti` archiviata da Tid; resta aperto solo il collaudo a video, nel suo copione).
> Ultima revisione: 2026-12-18 (secondo fattore per chi entra per un'azienda, D-M5: misurato il costo; D-SF-8, la lista «Altri accessi» calcolata prima delle colonne, applicata; ripartono Tid col collaudo a video e il BE/FE con R-BE-6).
> Ultima revisione: 2026-12-18 (revisione di `pagamenti`: R-CH-1 … 3 fatte dal BE/FE, riviste e committate; riparte Tid col collaudo a video).
> Ultima revisione: 2026-12-18 (listino: la frase nell'offerta stampata, forma 4, applicata con le copie; riparte il BE col builder dell'offerta in forma 4).
> Ultima revisione: 2026-12-18 (listino: R-G2-1, la colonna «Prezzi bloccati» nelle liste, scritta e provata; la frase nell'offerta stampata aspetta D-11 e D-12 di Tid).
> Ultima revisione: 2026-12-17 (revisione di `pagamenti`: suite intera fatta, copione del collaudo riscritto, decisioni marcate nel brief degli incassi; applicato `20261217-31`; riparte il BE/FE con R-CH-1 … 3, poi Tid col collaudo a video).
> Ultima revisione: 2026-12-17 (revisione di `pagamenti`: i presidi scritti, solo pgTAP; resta la chiusura, riparte Tid con la suite intera).
> Ultima revisione: 2026-12-17 (revisione di `pagamenti`: il giro dei metadati e R-DB-G5-1, i `null` annidati, applicati, pgTAP verdi; restano i presidi e la chiusura).
> Ultima revisione: 2026-12-17 (listino: la metà BE/FE del giro 2 fatta; riparte la sessione DB con la colonna nelle liste e la frase nell'offerta stampata, a Tid il giro a video).
> Ultima revisione: 2026-12-17 (listino: il giro 2, il contratto segue il listino, applicato, pgTAP verdi; riparte il team BE/FE).
> Ultima revisione: 2026-12-17 (listino: ricadute BE/FE del giro 1b fatte; riparte la sessione DB col giro 2, resta a Tid il giro a video).
> Ultima revisione: 2026-12-17 (listino: il giro 1b, che ritira lo stato CHIUSA, applicato, pgTAP verdi; riparte il team BE/FE).
> Ultima revisione: 2026-12-16 (revisione di `pagamenti`: ricadute BE/FE del giro 5 fatte e riviste; riparte la sessione DB col giro dei metadati).
> Ultima revisione: 2026-12-16 (revisione di `pagamenti`: giro 5 applicato; ricadute BE/FE sbloccate, R-G5-1 urgente).
> Ultima revisione: 2026-12-16 (listino: la metà BE/FE del giro 1a, R-2 e R-3 fatte; riparte la sessione DB col giro 1b).
> Ultima revisione: 2026-12-16 (revisione di `pagamenti`: ricadute BE/FE del giro 4b fatte; riparte la sessione DB col giro 5).
> Ultima revisione: 2026-12-16 (revisione di `pagamenti`: giro 4b applicato, ricadute BE/FE sbloccate).
> Ultima revisione: 2026-12-16 (listino: il giro 1a, la versione finita dalle date e i prezzi dei kit col periodo del legame, applicato, pgTAP verdi; giro 0 verde come app).
> Ultima revisione: 2026-12-16 (listino: il giro 0, sconto e periodicità del contratto sui canoni, applicato; deciso che il contratto segue il listino e non una sua versione, salvo i prezzi bloccati).
> Ultima revisione: 2026-12-15 (listino: il brief della versione chiusa dalle date corretto, decise tutte le decisioni D-1…D-6).
> Ultima revisione: 2026-12-15 (revisione di `pagamenti`: R-DB-3, la sede unica della capienza e R-V-2 chiusi; deciso Q28 (a), il giro 3 è chiuso e applicato).
> Ultima revisione: 2026-12-15 (`anagrafiche`: il brief dei difetti emersi scrivendo le pagine è chiuso e archiviato in `work-done/2026/brief-db-revisione-anagrafiche-fix.md`, senza residui).
> Ultima revisione: 2026-12-15 (revisione di `pagamenti`: R-DB-3, la sede unica della capienza e R-V-2 chiusi; riparte la sessione DB col giro 3).
> Ultima revisione: 2026-12-14 (revisione di `pagamenti`: giri 1, 2a e 2b chiusi; riparte il team BE/FE con R-G2b, aperta Q27).
> Ultima revisione: 2026-12-14 (gli accessi e l'area clienti: il brief dei residui è chiuso e archiviato; della voce resta D-M6).
> Ultima revisione: 2026-12-13 (piano PrimeVue: ridotto al vivo, il chiuso nell'archivio `work-done/2026/piano-migrazione-primevue-5-storia.md`).
> Ultima revisione: 2026-12-13 (registro dei residui: le voci chiuse passano all'archivio `work-done/2026/registro-residui-aperti-storia.md`).
> Ultima revisione: 2026-12-13 (magazzino: la revisione dello schema è chiusa e archiviata, con la guida nuova; i residui in «Aperto — Media priorità»).
> Ultima revisione: 2026-12-13 (listino: aperto il brief della versione chiusa dalle date, il residuo del verbo di chiusura vi passa).
> Ultima revisione: 2026-12-12 (fatturazione: i diagrammi di stato del lotto e del task-run nella guida, il residuo è chiuso).
> Ultima revisione: 2026-12-12 (`anagrafiche`: scritte le pagine `manual/` mancanti, aperto il brief dei difetti emersi).
> Ultima revisione: 2026-12-12 (revisione dello schema `pagamenti`: censimento e giro 0 della documentazione fatti, decisioni di Tid attese).
> Ultima revisione: 2026-12-12 (magazzino: il §16.9 e la Q27 sono scritti, provati e verificati, da applicare).
> Ultima revisione: 2026-12-12 (il brief dei permessi sui sotto-oggetti è archiviato: prova a video fatta, D-SO-17 costruita).
> Ultima revisione: 2026-12-12 (gli accessi e l'area clienti: il brief DB chiuso e archiviato, la suite pgTAP intera verde; i residui in un brief nuovo; a zero i `var(--p-*)` fuori da `theme.css`).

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
│   │   ├── portale/          # Accessi esterni: veste CLIENTE (per azienda) e FORNITORE_PORTALE (auth, invito, attivazione)
│   │   ├── pratiche/         # Motore di workflow versionato
│   │   ├── shop/             # Shop B2C, solo l'attivazione dei link già emessi: SHOP_CUSTOMER confluita in CLIENTE dal 2026-12-04, che cosa diventa il negozio è da decidere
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
| `shop` | Il negozio B2C: oggi le sole ricevute consumer (`shop.ricevute`). La veste SHOP_CUSTOMER è confluita in CLIENTE dal 2026-12-04 |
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

- ⏳ **Magazzino, Lotti 1, 2, 3 e 3-bis** (il motore; la merce esce con la bolla e rientra col reso): DB e BE/FE
  fatti, i brief in `work-done/2026/`; API in `docs/it/backend/magazzino/manual/api_magazzino.md`. Restano il
  collaudo a video di Tid, `work-in-progress/collaudo-in-app-magazzino.md` (Parte I i Lotti 1-2, Parte II i Lotti 3
  e 3-bis), e i residui di `work-in-progress/piano-be-fe-magazzino-lotto-3.md` §5 (la vista della merce in viaggio,
  in pausa).
- **`acquisti`**: il documento unico del cantiere è `work-in-progress/analisi-simmetria-acquisti-vendite.md`
  (la mappa di tutti i documenti, ordini, ricezione, RFQ). Si parte dalle tabelle:
  `work-in-progress/brief-db-acquisti-allineamento-tabelle.md` (2026-12-11, aspetta Q1 … Q7 di Tid); le funzioni in un
  secondo brief. Le due date di `acquisti.ordini_righe` sono a DB **senza consumatore** (nessun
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

- ⏳ **Accessi, il collaudo a video di D-5** (la veste spenta chiude solo le sue sessioni): `work-in-progress/collaudo-in-app-accessi-sessioni-per-veste.md`, da eseguire. Il brief (`work-done/2026/brief-be-accessi-credenziale-e-vesti.md`) è archiviato dal 2026-11-27. ⚠️ Riletto il 2026-12-06: costruisce le persone con l'invito allo shop e prova «Disattiva accesso shop», ritirati il 2026-12-04; va riallineato sulla veste `CLIENTE` prima di eseguirlo.
- 📝 **L'area clienti: una porta sola, l'iscrizione da sé, il documento scelto all'ordine** (`work-in-progress/analisi-modello-area-clienti.md`, Tid 2026-11-25): portale e shop non sono più due porte; la visibilità la decide il soggetto, non il canale; privati e partite IVA si iscrivono da sé con la conferma dell'email; l'email resta la chiave, protegge il secondo fattore. Il brief DB unico è **chiuso e archiviato** il 2026-12-12 (`work-done/2026/brief-db-accessi-area-clienti.md`, con l'archivio `-storia`), con la suite pgTAP intera verde; i suoi residui sono in § «Aperto — Media priorità». L'analisi resta aperta per D-M6 (aspetta il cantiere del negozio) e per la riscrittura della guida multi-face.
- 📝 **Revisione dello schema `script`** (`work-in-progress/brief-db-revisione-script.md`, aperto il 2026-12-20; i rapporti delle nove aree in `brief-db-revisione-script-censimento.md`): la doc (72 pagine `manual/` conformi su 356, 124 oggetti senza pagina), il codice contro la doc, gli oggetti morti (29 funzioni e 2 viste), i duplicati e i building block. Censimento in sola lettura fatto il 2026-12-20; EH-12 deciso (il preambolo comune delle funzioni nuove del giro della mail, prima dell'apply: nota in testa a quel brief); Q-S-1 … Q-S-12 accolte come proposte, tranne Q-S-6 e Q-S-11 ancora aperte (Tid, 2026-12-20). Giro 0 della documentazione chiuso su tutte le aree e committato, doc auto-generata rigenerata (2026-12-20; il racconto in `work-done/2026/brief-db-revisione-script-storia.md`). Lo stesso giorno l'analisi critica del piano (brief §9): ogni scoperta verificata ha un giro (§4.6), il giro 1 è diviso in 1a e 1b, l'elenco dei morti è riallineato a Q-S-9, le ricadute BE di Q-S-1 ed EH-1 sono nel §7, i censimenti per Q-S-15 e Q-S-18 sono fatti (§5.1); correzioni al brief non committate. La sera Tid accoglie Q-S-14, Q-S-15, Q-S-18, Q-S-21 e Q-S-22. La notte accoglie anche Q-S-6, Q-S-11, Q-S-13, Q-S-16, Q-S-17, Q-S-19 e Q-S-20: nessuna domanda del §5 resta aperta. Giro 1a applicato e committato (2026-12-20, notte). Giro 1b, `20261221-01` … `-21`, applicato, pgTAP verdi col runner, doc rigenerata, committato (2026-12-21): la metà BE/FE (brief §7) e le chiavi i18n di D-3 sono committate lo stesso giorno (`07e77d46b`), col ritiro della scorciatoia del super admin in BE e FE; il DB può scrivere D-3 dopo il merge. Q-S-23 (l'area spenta nega a tutti, super admin compreso), `20261221-22` … `-24`, applicata, pgTAP verde, committata (2026-12-21); la sessione DB riparte dal resto della fase 5, al via di Tid.
- 📝 **Clienti: i temi aperti** (`work-in-progress/clienti-temi-aperti.md`, aperto, non iniziato, 2026-12-06): subentro e disdetta dall'applicazione, il conto padre a video, le azioni di permesso del cliente, due domande da verificare alla partenza. Prende il posto di `work-done/2026/sviluppo-gestione-clienti-v2.md`, archiviato perché scritto prima delle regole del DB; le regole stanno nelle guide e nella doc del DB, non lì.
- **GUIDA roll-out multi-dominio** (`work-in-progress/brief-design-guida-rollout-multidominio.md`): il
  milestone della pratica avanza sullo stato del documento anche per offerta, contratto e ordine. Le decisioni
  del 2026-07-07 dicono come e in che ordine (OFFERTA → CONTRATTO → ORDINE); non avviato: il cantiere pratiche è
  fermo, e alla ripresa Tid sceglie fra questa direzione e il secondo consumatore non-vendite
  (`work-in-progress/gestione-pratiche-come-procedere.md` §5.4). Riletto sul catalogo il 2026-12-09 (§2-bis).
- **PrimeVue** (`work-in-progress/piano-migrazione-primevue-5.md`): si resta sulla 4.5.5 per la licenza (§1-bis, da
  leggere prima) e si prepara l'uscita: OpenVue in osservazione (P2 aspetta il via di Tid), Vuetify la riserva. Il
  chiuso (upgrade preparato e fermato, binario delle liste, P1) sta in `work-done/2026/piano-migrazione-primevue-5-storia.md`.
  Nello stesso piano il **Gruppo C** (l'editor delle definizioni di workflow sulle liste configurabili) è ✅ chiuso il
  2026-12-14: seed (DB), R-C1 (BE), R-C2 (FE), il padre senza emittente (strada B) e il collaudo a video. I sei tab dei
  figli e il rientro nell'editor si collaudano alla ripresa delle pratiche (`gestione-pratiche-come-procedere.md` §2).
- ⏳ **Incassi, il collaudo a video di distinte, abbinamento, registrazione e sistemazioni**: `work-in-progress/collaudo-in-app-incassi-distinte-e-sistemazioni.md`, da eseguire (Tid, con un operatore). La revisione dello schema `pagamenti` che l'ha riscritto è archiviata il 2026-12-18 (`work-done/2026/brief-db-revisione-pagamenti.md`, i giri §0-§17 in `work-done/2026/brief-db-revisione-pagamenti-storia.md`) e non aspetta il collaudo: un difetto trovato apre un brief nuovo. L'elenco dei crediti da rimborsare (D8 b) è rimandato allo scadenzario (brief degli incassi §3.4).
- ⏳ **Accessi dei clienti, il collaudo a video della porta, dell'invito e dell'iscrizione** (la veste `CLIENTE` per azienda, le porte, l'ingresso «per chi», l'iscrizione da sé): `work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md`, da eseguire (Tid). Scritto il 2026-12-06 dallo smoke di aprile (`work-done/2026/smoke-b1-invito-shop-checklist.md`, archiviato). Dal 2026-12-11 il form di login segue la porta e il profilo di `/core/me/` è quello della veste della sessione (R-PROFILO-1); dal 2026-12-12 le rotte senza area sono della sola veste `OPERATORE` (Q-PROFILO-1). Il 2026-12-12 vi è entrato il §5-bis, l'iscrizione da sé, dalla chiusura del brief DB: le pagine non le ha mai guardate nessuno; con lui il link «Iscriviti» dal login della porta. Il 2026-12-18 vi è entrato il §4-bis, il secondo fattore di chi entra per un'azienda (D-M5), dalla chiusura di `work-done/2026/brief-db-secondo-fattore-vesti-aziendali.md`.
- ⏳ **Listini e prezzi, il collaudo a video** (i kit nel preventivo, chiedere e approvare un prezzo, la sola lettura; dal 2026-12-18 il §8, la versione finita dalle date e i prezzi bloccati): `work-in-progress/collaudo-in-app-listini-e-prezzi.md`, da eseguire. Il §8 viene da `work-done/2026/brief-db-listino-versione-chiusa-dalle-date.md`, archiviato il 2026-12-18 da Tid, e non lo tiene aperto: un difetto trovato apre un brief nuovo. Scritto il 2026-12-06 dal piano di aprile (`work-done/2026/sviluppo-listini-v5-test-ui.md`, archiviato), riletto sul codice: il già passato non si ripete.
- ⏳ **Titoli IVA, il collaudo a video della restituzione del plafond** (la nota di credito che rende il plafond al titolo): `work-in-progress/collaudo-in-app-titoli-iva-restituzione-plafond.md`, da eseguire. Il brief (`work-done/2026/brief-db-titoli-iva-restituzione-plafond.md`) è archiviato dal 2026-12-02: DB in PR #334, BE/FE in `47ae1a6b8` (PR #335); i due residui verso vendite stanno in «Aperto — Media priorità».
- 📝 **La mail del documento stampato** (`work-in-progress/analisi-email-documenti-stampati.md`, aperta il 2026-12-01): dalla stampa si spedisce il PDF alla controparte (ruolo del soggetto), coi destinatari dai suoi contatti; lo storico per documento e per controparte; l'azione `consulta_email_tutte` per chi vede tutte le mail, sempre dentro il perimetro emittente; `invia_email` apre l'outbox all'operatore (ha assorbito il §1 di `work-done/2026/brief-be-endpoint-senza-porta.md`, chiuso il 2026-12-01 coi tre ritiri fatti). Decise D-0 … D-10 (2026-12-01; D-6: destinatari e copie liberi, lo storico resta della controparte del documento; la mail spedita si conserva intera, R-6). Il brief DB del giro 1 è `work-in-progress/brief-db-email-documenti-stampati.md` (2026-12-19): D-11 … D-14 accolte come proposte il 2026-12-19 (la sede della controparte, perché `fn_resolve_controparte_sr_id` è ritirata dal 2026-12-03; l'evento all'esito; la bozza senza destinatario; i formati ammessi); D-15 … D-27 accolte il 2026-12-20, con la regola nuova «nessuno vede le mail di tutte le aziende: si lavora dentro un'azienda scelta» (D-15). La seconda verifica critica (2026-12-20, §2.7 del brief) corregge i lotti e apre D-28 … D-32 (§3-ter), accolte come proposte lo stesso giorno. **Giro DB scritto e provato sullo scratch il 2026-12-20** (via di Tid lo stesso giorno): lotti A … H e la D-33, quaranta changeSet `20261219-26 … -65`, guide e `manual/` aggiornati; stato, limiti della prova e richieste al BE nel brief (§5-bis, §7). La D-33 è presa (Tid, 2026-12-20): `invia_email` non ha tetto d'area, e un minimo d'area `BLOCCATO` dichiara un'azione senza tetto. **Applicato da Tid il 2026-12-20**, pgTAP verdi e doc auto-generata rigenerata; `/verifica-db` non fatta, per decisione di Tid. Committato (PR #522); giri BE e FE fatti e committati lo stesso giorno (`637e6dbbe`), con due richieste al DB (brief §7-bis): la data del documento nel catalogo delle sorgenti, l'ambito scelto in composizione. Analizzate dalla sessione DB il 2026-12-20 (§7-ter): D-34 … D-39 proposte; il 2026-12-21 Tid trova che all'offerta manca la data del documento (D-40, l'offerta allineata agli altri). D-34 … D-40 accolte lo stesso giorno, e il giro è scritto e provato sullo scratch (§7-ter.3): dodici changeSet `20261220-16` … `-27`, la data dell'offerta, la data nel catalogo delle sorgenti, l'ambito della bozza cambiato dall'autore. **Applicato da Tid il 2026-12-21**, dopo la `/verifica-db`: pgTAP verdi, doc auto-generata rigenerata, committato. **Secondo giro BE/FE fatto e committato il 2026-12-21** (`131413f70`, §7-quinquies del brief): la data dell'offerta in creazione, modifica, lista, drawer e contesto di stampa; `documento_data` nella mail; l'ambito della bozza scelto nel drawer dall'autore; i due codici nuovi. Le due richieste al DB (§7-sexies) sono applicate e committate lo stesso giorno (`1df29dc18`): la colonna `data` nella lista 6, visibile, e nella lista 90 al posto di `data_emissione` (Tid). La metà BE della lista 90, la mail proposta dopo l'emissione (D-41, §7-septies) e i file che si vedono senza scaricarli (D-42, §7-octies) sono fatte e riviste, da committare; poi il collaudo a video, la suite intera e l'archiviazione. Quando il modello di stampa dell'offerta passa a `offerta.data` la forma dei dati sale a 5.
- 📝 **La versione di listino si chiude dalle date** (`work-in-progress/brief-db-listino-versione-chiusa-dalle-date.md`, aperto il 2026-12-13): Tid decide che la versione di listino tiene solo bozza e attivata, e che «finita» lo dicono le date; revoca la L-2 del 2026-10-28 (CHIUSA scritta dal job). Censimento lato DB e verifica dei rischi fatti: nessuno blocca, sette chiedono una regola scritta (la versione finita resta ferma se ne ha una successiva, l'offerta non congela una versione finita, la conversione delle righe CHIUSA). Il 2026-12-15 il censimento è riletto sul catalogo e corretto, e Tid decide D-3 (il codice resta ATTIVA, la descrizione diventa «Attivata») e D-4 (lo stato visibile lo calcola il DB: in bozza, futura, in vigore, finita). Lo stesso giorno decide D-1 («finita» è la fine prima della data operativa, in un building block solo), D-2 (l'ultima versione del listino si può prolungare anche da finita), D-5 (i codici restano) e D-6 (una bozza con la fine passata si attiva con conferma). Il resto di D-3 resta come oggi. R-1, il censimento dei lettori applicativi, è fatto lo stesso giorno (§10): sei richieste al DB. Tid decide D-7 (l'attivazione chiude la versione precedente come oggi, anche da una bozza già finita) e D-8 (i prezzi dei kit seguono la fine della versione: oggi non la seguono, si corregge nel giro 1). Il 2026-12-16 l'analisi critica (§11) riproduce il difetto di D-8 e trova che la correzione decisa toglierebbe i prezzi dei kit ai contratti con la versione fissata: Tid decide il giro DB in due tempi e la parola «finita» a video; e D-9 (§11.7): il contratto è legato al listino e non a una sua versione, quindi segue gli aumenti e dà errore se il listino non copre la data (revoca la versione fissata all'attivazione). Analizzato l'impatto sulla generazione delle attività (§11.8): nessun blocco, ma va costruito periodo per periodo; le quote fisse nuove del listino si addebitano anche ai contratti attivi. Trovato un difetto di oggi: i canoni presi dal listino ignorano lo sconto globale del contratto. È il primo passo (giro 0, §11.9, §12.6): `20261216-01` … `-05` applicati su dbdev il 2026-12-16, pgTAP verdi come app. Le decisioni rilette dopo D-9 (§12): Tid conferma D-8 nella forma del §11.2; vale la periodicità scritta sul contratto, col prezzo del listino convertito (P-1, nel giro 0); il contratto può scegliere i **prezzi bloccati**, cioè la versione fissata (P-2, §12.5, nel giro 2); chi chiude un listino vede quanti contratti restano senza prezzi (P-3). Decise anche B-1 … B-3 (§12.5). Il giro 1a (§13, `20261216-10` … `-29`) è applicato lo stesso giorno, pgTAP verdi e doc rigenerata: il team BE/FE chiude lo stesso giorno la sua metà, R-2 e R-3 (§14), con lo smoke verde; resta il giro a video. Il giro 1b, che ritira CHIUSA (§16, `20261216-48` … `-57`), è applicato lo stesso giorno, pgTAP verdi e doc rigenerata il 2026-12-17: le ricadute BE/FE sono fatte lo stesso giorno (§16.6). Il giro 2 (§17, `20261217-01` … `-26`: il contratto segue il listino, salvo i prezzi bloccati) è applicato il 2026-12-17, pgTAP verdi e doc rigenerata; D-10 è decisa lo stesso giorno, l'eccezione di riga si confronta col listino come oggi (§17.6). La metà BE/FE è fatta e rivista lo stesso giorno (§17.9): il campo, la spunta «Prezzi bloccati», l'avviso dei contratti senza prezzi. Il 2026-12-18 la colonna «Prezzi bloccati» entra nelle due liste (§17.12, committata) e Tid decide D-11 (a) e D-12: la frase nell'offerta stampata porta l'offerta alla forma dei dati 4, `20261217-32` è scritto, provato e applicato su dbdev, e Tid ha portato anche le copie degli emittenti alla forma 4 (§17.13). Riparte il team BE/FE col builder dell'offerta in forma 4: fino ad allora l'offerta non si stampa (409). Resta il giro a video (§14.3, §17.11).
- 📝 **Il secondo fattore obbligatorio per chi entra per un'azienda (D-M5)** (`work-in-progress/brief-db-secondo-fattore-vesti-aziendali.md`, aperto il 2026-12-14): un terzo motivo, `SOGGETTO`, in `script.fn_totp_obbligatorio`, per chi ha una veste `CLIENTE` o `FORNITORE_PORTALE` utilizzabile su un soggetto che non è un privato (ditta individuale compresa); la definizione di privato è un building block, `anagrafiche.fn_natura_e_privato`, usato anche dall'iscrizione. DB e BE/FE applicati e committati il 2026-12-17. Il 2026-12-18 misurato il costo (nessun difetto nel controllo a ogni richiesta) e curata la lista «Altri accessi», che col filtro sull'obbligo girava su ogni credenziale (D-SF-8, `20261217-33`). Ripartono Tid col collaudo a video e il team BE/FE con R-BE-6; poi l'archiviazione.
- 🟡 **Il reseller** (`work-in-progress/brief-db-reseller.md`, aperto il 2026-11-27): il codice senza generatore, il legame col billing account senza periodo né tipo di ruolo, il reseller della fattura preso dal legame più vecchio (ed è nella chiave che divide le fatture). Deciso D-R-0 (Tid, 2026-12-16): un billing account ha al massimo un reseller, e un reseller diverso vuole un billing account nuovo. Decise anche D-R-6 (mai due reseller insieme per la stessa fornitura) e D-R-7 (il reseller si dà dopo solo finché non ci sono documenti). Il reseller diventa una colonna del billing account, al posto della tabella dei legami, e si ritira con una data (D-R-3); codice `RES-` (D-R-1). Una famiglia padre-figli ha un reseller solo: un billing account con un altro reseller ne resta fuori (D-R-8, D-R-9). Il giro 1 (`20261218-01` … `-19`) è applicato su dbdev il 2026-12-19, pgTAP verdi, doc rigenerata, committato. Lo stesso giorno Tid decide il giro 2 (§7 del brief): un collegamento generico ruolo–azienda, coi tipi di ruolo che lo usano scelti da un flag su `config.tipi_ruoli` (reseller, fornitore, venditore, distributore; non cliente, vettore, PSP, istituto di credito), un predicato solo per le policy, il ritiro sul collegamento (D-R-10 … D-R-16). Il 2026-12-19 Tid decide anche D-R-17 … D-R-23 (§7.3, §7.4) e dà il via al giro 2; il censimento prima del giro (§7.5) porta D-R-24 … D-R-26 (il ruolo col flag senza collegamento, il ruolo che il soggetto ha con un'altra azienda, lo storico): D-R-24 decisa; D-R-25: un reseller per azienda (cambio di modello), D-R-26 cade; D-R-27 e D-R-28: fornitore, venditore e distributore per azienda, al momento opportuno; il giro 2 sul solo reseller (§7.6, `20261219-01` … `-23`) è scritto, provato e rivisto da `/verifica-db` (§7.7, corretto il picker): applicato da Tid lo stesso giorno, pgTAP verdi, verifica fatta, doc rigenerata, committato: riparte il team BE/FE col §6.5, dopo la PR; D-R-29 e D-R-30: il reseller si dà solo dopo la nascita del cliente, nel form; il DB resta com'è (§7.7). Il BE/FE fa i punti 2, 3, 5 e 6 (§6.6.1, mergiato) e chiede al DB la vista, la lista e il modello di permesso dei reseller e la `reason_key` della check (§6.6.2): il 2026-12-20 il giro DB è scritto e provato (§6.6.5, `20261219-24`, `-25` e i CSV di lista e catalogo), da applicare; poi il BE/FE col punto 4 e le 9 chiavi delle intestazioni (il presidio i18n è rosso fino ad allora, e con lui tre test del BE che leggono i CSV del seed). La `/verifica-db` dello stesso giorno aggiunge al preset dei reseller le sue colonne, che mancavano, e il caso 6 di `ui/test-liste-preset-default-v1`. Applicato da Tid lo stesso giorno; i tre rossi della corsa (test rimasti indietro dai giri 1 e 2 e dal giro 2 del listino) sono corretti, pgTAP verdi, doc rigenerata, committato: riparte il team BE/FE, dopo la PR. Il 2026-12-20 sera il BE/FE fa il punto 4 (§6.6.6): la lista, la nascita per l'azienda su cui si lavora, il dettaglio e il ritiro con la data, come quarta sorgente del BB delle specializzazioni, e `RE` nella ricerca universale; test del blocco verdi, committato. Resta al DB `config.tipi_ruoli.entita_tabella` per `RE`, perché la ricerca apra il drawer. Lo stesso giorno Tid decide D-R-32 (§6.6.7): un privato (`fn_natura_e_privato`) non può essere reseller, la ditta individuale sì; la richiesta è al team DB (nascita, cambio di natura, una sede letta anche dal form della nascita, i reseller già nati da un privato), poi la metà BE/FE; poi l'archiviazione. Lo stesso giorno la sessione DB analizza le due richieste sul catalogo (§6.6.8): `entita_tabella` ed `entita_esistenza` per `RE` non chiedono decisioni; D-R-33 … D-R-35 proposte (un flag `privato_ammesso` su `config.tipi_ruoli` composto con la matrice in un BB, lo stesso codice del rifiuto, la migrazione che si ferma sui reseller già nati da un privato). Tid decide D-R-33 (a), D-R-34 (a), D-R-35 (nessuno da sistemare) e l'esclusione dei privati dal form, e dà il via. Il giro (`20261219-66` … `-71`, i CSV di `tipi_ruoli`, codici e messaggi) è scritto e provato sullo scratch il 2026-12-20 notte: il flag `privato_ammesso`, il BB `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo` letto dal guard della nascita, dalla check del cambio di natura (motivo nuovo `E_CAMBIO_NATURA_RUOLI_NON_AMMESSI`) e dalla domanda d'iscrizione; il reseller nella ricerca universale. Applicato da Tid lo stesso giorno (pgTAP verdi, verifica, doc rigenerata) e committato. La stessa notte il BE/FE fa la sua metà (§6.6.9): il codice nuovo col ripiego, la `reason_key`, il resolver della nascita e l'elenco dei ruoli per natura sul BB nuovo, la ricerca del soggetto nel form che spegne il privato sulla natura di dettaglio; test del blocco verdi, mergiato (PR #523). Il 2026-12-21 Tid decide D-R-36 (nessun ruolo su un soggetto senza natura) e D-R-37 … D-R-39: il flag `natura_richiesta` su `config.tipi_ruoli`, spento solo per il processo automatico. Il giro DB (§6.6.11, `20261221-25` … `-27` e i CSV) è applicato lo stesso giorno, pgTAP verdi, doc rigenerata, committato. Lo stesso giorno il BE/FE fa la lista dei soggetti (§6.6.12): chi non ha la natura si vede e si completa, il soggetto di un processo no; test del blocco verdi, committato. Resta l'archiviazione, con la suite intera.

> I cantieri **chiusi** non stanno qui: ognuno ha il suo documento in `docs/it/dev/work-done/`, e ciò che ha
> lasciato aperto è una voce di § «Aperto — Media priorità». Alla chiusura di un brief la sua voce si **toglie**
> da questa lista, non si marca ✅.

### Aperto — Media priorità

> Qui c'è **una riga per residuo**: il titolo e, per i residui di un brief, i titoli delle sue voci. Il dettaglio
> (da dove viene, le strade, chi decide) sta nel
> [registro dei residui aperti](../docs/it/dev/work-in-progress/registro-residui-aperti.md), alla voce con lo
> **stesso titolo**: si apre quando il lavoro tocca quel punto. Un residuo nuovo si scrive nel registro e si
> aggiunge qui la sua riga; uno chiuso si toglie da tutti e due, e il suo testo passa all'archivio
> [registro-residui-aperti-storia.md](../docs/it/dev/work-done/2026/registro-residui-aperti-storia.md).

- **Residui di `work-done/2026/brief-db-accessi-area-clienti.md`**: D-M6
- **Briciole lasciate aperte da brief chiusi**: D31 resta aperta per ORARIO e CONSUMO; collaudo a video dei form di DDT e ordine; il «perché» nel tooltip di `RIGA_NON_AMMESSA`; la sorgente sugli acquisti; i residui del cliente manuale
- **Residui di `work-done/2026/brief-db-contratto-righe-periodiche-in-commessa.md`**: il collaudo a video; la colonna «Periodicità» della lista 37
- **Residui di `work-done/2026/brief-db-scadenza-preventivi.md`**: `validita_al` dice due cose
- **Residui di `work-done/2026/brief-modello-documento-vendita.md`**: i permessi `emetti_offerta`, `emetti_contratto`, `emetti_ordine`, `attiva_listino` ai profili; due rami del preventivo senza strada dall'interfaccia
- **Residui di `work-done/2026/collaudo-in-app-capability-annidata-e-prezzi-autorizzati.md`**: il reset del rifiuto sta solo nel BE del preventivo
- **Residui di `work-done/2026/brief-db-modelli-documento-standard.md`**: `vendite.fatture.utility_id NOT NULL`
- **Residui di `work-done/2026/brief-db-presidio-job-run-a-chi-tocca.md`**: errori lato client senza SQLSTATE; `SMOKE_GIRO_FALLITO`; il `%TYPE` mancato del giro 1
- **Residui di `work-done/2026/brief-db-dati-fiscali-e-societari-del-soggetto.md`**: D-4, che cosa registra il titolo IVA `COOPERATIVA`; censimento dei titoli IVA fuori regola; `SGT-0000121` con `cliente_pa = 'S'`
- **Residui di `work-done/2026/brief-db-titoli-iva-restituzione-plafond.md`**: la nota di credito «dal segno» esce ad aliquota ordinaria; la rettifica di uno sconto non muove il plafond
- **La commessa vuota lasciata dal push batch** [DB + BE]
- **Residui di `work-done/2026/brief-db-istanza-nasce-col-ba.md`**: collaudo a video delle pratiche
- **La corsa appesa non è «in corso» nella liveness del BE** [BE/FE]
- **La lista dei processi non dice se un processo gira adesso**
- **Presidi, i residui del brief dei testi per chi agisce**: D-4, le quattro misure larghe per costruzione; la postura in sola lettura di `dbops.presidi` per l'app
- **`HTML_MARKDOWN_BLOCKS` si sceglie ma non fa niente** [BE]
- **Le versioni pubblicate stampano coi margini delle colonne (15 mm), non coi 18/16 mm del loro CSS**
- 🟡 **L'editor dei workflow perde le righe in compilazione senza chiedere** [FE]
- **I legami della distinta in un periodo non hanno una sede nel DB** [DB poi BE]
- 🟡 **IVA per cassa: i residui del cantiere** [DB]
- 🟡 **Le variabili di una versione di template non si validano alla pubblicazione** [DB + BE]
- ⏳ **«Annulla» e «Porta a Bozza» sulle distinte non manuali: spenti col motivo** [DB poi BE/FE]
- 🟡 **`djangorestframework-simplejwt` senza un manutentore certo** [BE]
- 🟡 **Tetto d'area dei permessi — due decisioni residue di Tid**
- **Il `codice` delle sei famiglie di documento di seed si perde al migrate** [DB]
- **Il «ripristina il valore di fabbrica» di una riga di seed personalizzata** [DB + BE/FE]
- **Righe di listino: la gamba dei compositi bundle non è provata sul DB** [BE]
- **La porta dell'esito ancora aperta** [DB]
- **`zeroerp_log` in CI non ha `USAGE` su `dbops`: ogni test Django lavora con `tx_id = uuid_nil`** [DB+CI]
- **La distinta del fondo fattura fuori lotto** [DB]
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
- **Residui di `work-done/2026/brief-db-revisione-anagrafiche.md`**: `anagrafiche` sul verbo, per tutte le specializzazioni insieme; le pagine delle tre ombre di `storico`; la descrizione di `sync_auth_user_expired_daily` nel seed dei processi; i collaudi a video; i conti di prova sulla filiale 6
- **Residui di `work-done/2026/brief-db-revisione-magazzino.md`**: i due ripieghi del BE dopo la Q27; la prova a video del ritiro e del pannello; il pulsante «Registra» acceso su un seriale che l'operatore non vede; i COMMENT con la marca «rev» di sei `script.fn_scope_ef_whitelist_via_*`
- **L'analisi dei contratti: scadenze, non rinnovati, pricing** [BE/FE]
- **Residui di `work-done/2026/brief-db-immutabilita-parla-per-prima.md`**: il prefisso accorciato su otto tabelle; D-IM-7, DELETE_BLOCK resta in `a10`; due commenti `--` con un nome di trigger vecchio; il `COMMENT` di `vendite.trgfn_doc_fornitura_segue_cliente` [DB]
- **Residui della roadmap fatturazione**: Esercizio fiscale come entità; Vista push; Alerting sui dati; Preview di fatturazione del contratto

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
- Template doc backend: `docs/it/backend/_templates/manual-standard.md`
