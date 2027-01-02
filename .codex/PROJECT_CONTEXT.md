# ZeroErp — Contesto di Progetto per Sessioni AI

> Questo file è pensato per essere letto all'inizio di ogni sessione Claude Code,
> su qualsiasi server (DB o backend). Integra AGENTS.md con lo stato corrente del progetto.
>
> In testa c'è **una riga di revisione per cantiere in corso**, l'ultima: quella nuova **sostituisce** la precedente
> dello stesso cantiere, e alla chiusura del cantiere si toglie. Il racconto sta nel brief. Le righe fino al
> 2026-12-25 sono nell'archivio
> [project-context-revisioni-storia.md](../docs/it/dev/work-done/2026/project-context-revisioni-storia.md).
>
> Ultima revisione: 2026-12-27, alla chiusura della revisione dello schema `script` (`work-done/2026/brief-db-revisione-script.md`): le due richieste al BE/FE, fatte lo stesso giorno, sono in `work-done/2026/brief-db-be-capability-documenti-vendita.md`, archiviato; il cantiere delle azioni dei documenti di vendita è passato a `brief-db-acquisti-allineamento-tabelle` §8-bis.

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
- **CI**: `ci.yaml` (build, docker, docs), `ci-validate.yaml` (test backend e DB), `ci-frontend.yaml`, `cla.yaml`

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
│   │   ├── shop/             # Il negozio dell'area clienti lato OPERATORE (area `shop`: vetrina, categorie, richieste di prezzo, `/api/v1/negozio/`), più l'attivazione dei link shop già emessi. Il lato cliente sta in `portale/`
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
│       ├── 70_dati_sistema/  # Dati di sistema
│       ├── 80_data/          # Seed dati
│       ├── 85_pgagent/       # Job pgAgent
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
  e 3-bis, Parte III il ritiro e le causali), e due voci del registro dei residui (la merce in viaggio, la merce
  presso terzi).
- **`acquisti`**: il documento unico del cantiere è `work-in-progress/analisi-simmetria-acquisti-vendite.md`
  (la mappa di tutti i documenti, ordini, ricezione, RFQ, portale fornitore). Si parte dalle tabelle:
  `work-in-progress/brief-db-acquisti-allineamento-tabelle.md` (2026-12-11, aspetta Q1 … Q7 di Tid); poi il building
  block delle azioni dei documenti, con le otto funzioni di vendita (§8-bis); le funzioni d'acquisto in un secondo brief. Le due date di `acquisti.ordini_righe` sono a DB **senza consumatore** (nessun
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

> Una voce dice che cos'è, dove sta e **che cosa resta**. I giri fatti, coi numeri dei changeSet, stanno nel brief.

**Da collaudare a video** (Tid; un difetto trovato apre un brief nuovo). Magazzino è nel cantiere principale.

- ⏳ **Incassi**: distinte, abbinamento, registrazione, sistemazioni, con un operatore
  (`work-in-progress/collaudo-in-app-incassi-distinte-e-sistemazioni.md`). Gli sviluppi che seguono, scadenzario coi
  crediti da rimborsare compreso, sono in `work-in-progress/brief-incassi-riconciliazione-rate-promemoria.md`.
- ⏳ **Accessi dei clienti**: la porta, l'invito, l'iscrizione da sé, il secondo fattore di chi entra per un'azienda
  (`work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md`).
- ⏳ **Accessi, D-5**: la veste spenta chiude solo le sue sessioni
  (`work-in-progress/collaudo-in-app-accessi-sessioni-per-veste.md`). ⚠️ Il copione usa ancora l'invito allo shop,
  ritirato il 2026-12-04: va riallineato sulla veste `CLIENTE` prima di eseguirlo.
- ⏳ **Listini e prezzi**: i kit, la richiesta e l'approvazione di un prezzo, la sola lettura, i prezzi bloccati
  (`work-in-progress/collaudo-in-app-listini-e-prezzi.md`).
- ⏳ **Agenda dell'operatore, calendario ed eventi** (`work-in-progress/collaudo-in-app-agenda-operatore-e-calendario.md`).
- ⏳ **Titoli IVA**: la nota di credito che rende il plafond; in più il cambio di natura col titolo di un'altra azienda (§7-bis)
  (`work-in-progress/collaudo-in-app-titoli-iva-restituzione-plafond.md`).

**Fermi o non iniziati**

- ⭐ **L'ordine dei prossimi sviluppi** (`work-in-progress/a-roadmap-2026.md`, Tid 2026-12-27): prima il primo
  blocco della gestione operativa (richiesta all'amministratore, agenda dell'operatore, avvisi al login), poi il
  negozio dell'area clienti, la privacy per ultima. Il cantiere principale non è ordinato da quella pagina.

- 📝 **L'area clienti: una porta sola, l'iscrizione da sé, il documento scelto all'ordine**
  (`work-in-progress/analisi-modello-area-clienti.md`, Tid 2026-11-25): il DB è chiuso
  (`work-done/2026/brief-db-accessi-area-clienti.md`) e la guida multi-face è sul modello nuovo (Tid, 2026-12-26).
  Restano il collaudo a video, la seconda metà di D-M6 (la ricevuta), D-M9 (b), il secondo fattore proposto al
  privato, senza brief, la doc manuale del DB ancora sulle due vesti (§5.2) e, passate qui il 2026-12-29 da
  `sviluppo-multi-face-da-completare` (archiviato), le fatture nell'area clienti e i residui degli accessi (§11). Il negozio ne è uscito: voce qui sotto.
- 📝 **L'area clienti: le fatture e che cosa resta da pagare** [DB, poi BE/FE] (`work-in-progress/brief-area-clienti-fatture-e-saldi.md`,
  2026-12-31): elenco, dettaglio, saldi, PDF e mail su richiesta. Le decisioni sulla pagina sono prese (D-F1 … D-F6); il brief
  assorbe le scadenze del cliente dal brief degli incassi (§3.3). Decise il 2026-12-31 le domande del §5 (il cliente vede la
  fattura dall'invio allo SDI; la stessa regola di perimetro va nella policy, e gli ordini si allineano nello stesso giro).
  Dopo la rilettura critica (§10, 2026-12-31) le domande D-F14 … D-F20 sono decise e Tid ha dato il via al
  giro DB, sul piano a un giro DB e un giro BE/FE (§10.3). Prima metà del giro DB scritta e provata sullo scratch il
  2026-12-31 (§10.5): il perimetro del cliente su fatture e ordini, il verbo «dichiara
  inviata», la valuta della fattura obbligatoria (`20261230-28` … `-33`). Il 2027-01-01 Tid ha confermato il contratto
  (§10.6) e la seconda metà è scritta e provata sullo scratch: le tre letture, la mail su richiesta, la postura,
  il destinatario della bozza del processo (`20261230-34` … `-38`). Il giro DB è applicato e committato il 2027-01-01 (`/verifica-db` passata, pgTAP verdi come applicazione). Il giro BE/FE è scritto e provato lo stesso giorno (§10.7): rotte del cliente, terzo lavoro del processo delle mail, le pagine «Fatture», «Dichiara inviata» sulla fattura, doc e guida d'uso. Restano il collaudo a video, il pulsante «Dichiara inviate» sul lotto: il lato DB (R-F5, brief §10.8) è applicato e committato il 2027-01-02 (changeSet `20261230-41` … `-43`, `/verifica-db` passata, pgTAP verdi come applicazione); ora tocca al BE/FE (D-F23: il lotto dichiara le fatture ancora dichiarabili e salta le già inviate). Le scelte B-1 … B-7 sono confermate.
- 📝 **Il negozio dell'area clienti: catalogo col prezzo del cliente, carrello, ordine, import**
  (`work-in-progress/analisi-negozio-area-clienti.md`, Tid 2026-12-27; scorporata lo stesso giorno dal §10
  dell'analisi dell'area clienti): verificato e deciso nelle linee (sei decisioni, otto problemi del software),
  non costruito. Dopo la rilettura critica (§9) Tid decide D-N7 (una tabella sola per i codici esterni, anche
  per i flussi dei fornitori), D-N8 (l'import passa da anteprima e conferma), D-N9 (all'ingresso si sceglie il cliente,
  che ha un'utility e un conto soli), D-N10, D-N11, D-N12 (i listini del gestionale diventano listini, il cliente ci
  arriva dalla categoria del conto) e D-N13 (la risposta alla richiesta del prezzo sta sulla riga del
  carrello). Dal riscontro col brief dell'interfaccia (`work-in-progress/brief-fe-negozio-interfaccia.md`; §10)
  D-N14 … D-N17 (le categorie del negozio, più d'una per articolo). Il piano è
  `work-in-progress/brief-negozio-area-clienti.md`: due giri DB e due BE/FE invece di sei lotti. Le
  decisioni Q-1 … Q-6 sono prese. La base del frontend è costruita e gli schermi sono approvati
  (2026-12-29). Il giro DB 1 è **applicato e committato** (2026-12-30; changeSet `20261229-07` … `-38`, nove pgTAP verdi come applicazione, guide, §13): del giro BE/FE 1 sono scritti il lato cliente, il processo delle mail, le richieste di prezzo, le immagini e i testi dell'articolo, i pulsanti su ordine e bolla, l'interruttore del negozio, il censimento del §3.6 (2026-12-30, §14), restano vetrina, categorie e immagini per il cliente (§14.3). Il giro di ritorno del DB, R-3 … R-9 con l'area «Negozio», è applicato (`20261230-01` … `-07`, §15, 2026-12-30). Il secondo, R-10 … R-14 (origine `CONTRATTO_AGGIUNTA`, consegna abituale, ordini per periodo, PDF di ordine e fattura; `20261230-08` … `-13`, §17), è **applicato e committato** (2026-12-31, §17.9; `/verifica-db` al §17.7, le sue tre decisioni al §17.8, changeSet `-08` … `-14`, pgTAP verdi come applicazione). Il giro BE/FE 1 è scritto per intero (2026-12-31, §18): i punti del §15.4 e del §17.5, col negozio dell'operatore come dominio suo del menu (area `shop`, rotte `/api/v1/negozio/`), committato, **da guardare a video**. Il terzo giro di ritorno del DB, R-15 e R-16 (il canale dell'ordine al cliente, «Metti in vendita» che propone la sola merce; `20261230-15` … `-17`, §19), è **applicato e committato** (2026-12-31, §20.10; `/verifica-db` al §20.9, pgTAP verdi come applicazione): al BE/FE il §19.5. Lo stesso vale per R-17 (`20261230-18` … `-27`, §20, 2026-12-31): il negozio non si apre se l'azienda non ha un'email fra i contatti predefiniti, a negozio aperto non si toglie, e la mail del negozio è d'azienda (ambito `AZIENDA`, col «rispondi a»); al BE/FE il §20.6. La CI ha chiesto una correzione su R-17 (2027-01-01, §21): in `config.fn_email_bozza_crea` l'azienda che non esiste ha il suo codice `E_EMAIL_AZIENDA_INESISTENTE` (`20261230-39`), **applicata e committata**; dalla corsa dei pgTAP dello stesso giorno, sei test rimasti indietro corretti (§21.6) e tre decisioni di Tid scritte al §22 (l'entità del carrello, il legame `RICHIESTA_MAIL` con `20261230-40`, la baseline di `E_FATTURA_NON_TROVATA`), **applicate e committate**; le richieste al BE/FE del §21.4 e del §22.5 sono chiuse (`20e72661d`). Riparte Tid, col collaudo a video (riga 9) e con le scelte da confermare del §18.4 e del §23.4 (testata del brief, 2027-01-02) e la prova del vetro su un telefono; la sessione DB riparte col giro DB 2 (import) quando c'è un file vero del gestionale.
- 📝 **La richiesta all'amministratore** (`work-in-progress/brief-db-richiesta-all-amministratore.md`, Tid 2026-12-27): chi è
  fermato da una regola chiede dal software, con una pratica interna. Corretti e applicati i due difetti della
  coda (`20261227-17`, `-18`). Tutte le domande sono decise e il piano è
  scritto (§7.3): il giro DB (`20261227-37` … `-59`) è
  applicato e quello BE/FE è scritto (§7.5 … §7.7, 2026-12-27): resta il collaudo a video, insieme a quello delle pratiche.
- 📝 **L'agenda dell'operatore e gli avvisi al login** (`work-in-progress/brief-db-agenda-operatore-e-avvisi.md`, 2026-12-27): il secondo
  pezzo del passo 1 della roadmap. Decisioni prese, compresa la vista del reparto per chi è autorizzato.
  Il giro DB (`20261227-62` … `-66`) è applicato e quello BE/FE è scritto (§8, 2026-12-28), con l'agenda a destra in ogni pagina e il
  calendario (§9), e con gli eventi dell'operatore (DB `20261228-01` … `-11`, BE/FE §10.7, 2026-12-29). La colonna «In carico a»
  della lista pratiche è scritta (due righe di seed, §11.4, 2026-12-30): restano l'apply e il collaudo a video.
- 📝 **Gli indirizzi di chi è già cliente, e l'azienda del fornitore nella ricerca** [BE/FE] (`work-in-progress/brief-be-fe-indirizzi-nuovo-cliente-e-azienda-del-fornitore.md`,
  Tid 2026-12-27): il residuo del fornitore per azienda, chiuso (`work-done/2026/brief-db-fornitore-per-azienda.md`). Il DB è applicato e il giro BE/FE è scritto
  (§4, 2026-12-27): restano il collaudo a video e una decisione sull'indirizzo del cliente nella ricerca (§4.3).
- 📝 **Venditore e distributore per azienda** (`work-in-progress/brief-db-venditore-distributore-per-azienda.md`,
  rinominato il 2026-12-27): una specializzazione per azienda (D-R-28 di Tid). Non iniziato; il venditore è legato
  all'analisi dell'agente.
- 📝 **Clienti: i temi aperti** (`work-in-progress/clienti-temi-aperti.md`): subentro e disdetta dall'applicazione, il
  conto padre a video, le azioni di permesso del cliente. Non iniziato.
- **GUIDA roll-out multi-dominio** (`work-in-progress/brief-design-guida-rollout-multidominio.md`): il milestone della
  pratica avanza sullo stato del documento anche per offerta, contratto e ordine, in quest'ordine. Il cantiere
  pratiche si riprende (Tid, 2026-12-28; il perimetro emittente lato Python è chiuso), e viene prima il secondo consumatore non-vendite, la richiesta all'amministratore
  (Tid, 2026-12-27; `work-in-progress/gestione-pratiche-come-procedere.md` §5.4); lì si collaudano anche i sei tab dei figli e il
  rientro nell'editor dei workflow (§2).
- 📝 **Le rettifiche di prezzo: correggere il prezzo di una fattura già inviata** (`work-in-progress/sviluppo-rettifiche.md`):
  oggi una nota di credito nasce solo da un reso o dallo storno di un canone. Per ora nessuna correzione automatica; servono
  sia i due documenti sia il documento unico (Tid, 2026-12-29). Non iniziato: aspetta le domande del §5 e il via.
- 📝 **Il modello di estensione: come un modulo o un cliente aggiunge senza toccare il nucleo**
  (`work-in-progress/analisi-modello-di-estensione.md`, 2026-12-29): analisi senza codice. Decise da Tid D-ME-1 … D-ME-4:
  un modulo è la versione per un tipo di business, cioè per una o più utility (`config.utilities`). Accettate anche le
  linee di Q-1 (riscritta lo stesso giorno, vedi sotto) e Q-2 (le varianti dell'articolo nel nucleo), da approfondire. Che
  cos'è un'utility: guida `tipo-di-business-utility`. Decisa P-6: ogni tabella di un modulo dichiara quali vesti la
  leggono, e senza dichiarazione solo l'operatore. P-1, il business fatto di caratteristiche, è rimandata col
  ragionamento scritto (una caratteristica sta dove sta la cosa che descrive). P-2 e P-3 sono tenute, in un brief loro (voce qui sotto). P-4, il
  business in un pacchetto, è rimandata a quando due business veri sono configurati a mano. Rimandata anche P-5, l'assistente che
  prepara il business. Nessuna decisione aperta: riparte Tid, col via.
  Dopo la rilettura critica (§9, 2026-12-29) Tid decide Q-R-1 … Q-R-5: il modulo dichiara per quali business vale
  (tutti o alcuni) e si accende azienda per azienda, il menu guarda l'azienda e il documento il suo
  business, l'elenco pubblico nasce col primo modulo, basta il presidio finché i moduli sono nostri, l'approvazione sopra
  soglia è nucleo. Q-1 è riscritta (§4): un modulo acceso si
  spegne, con la conferma chiesta più volte, e si controlla da sé dove è spento.
- 📝 **«Questo business è pronto?»** [DB, poi BE/FE] (`work-in-progress/brief-db-be-fe-business-pronto.md`, Tid 2026-12-29):
  una pagina che per azienda e business dice che cosa manca per la prima fattura. Nata dalla proposta P-2 dell'analisi
  qui sopra; il secondo giro è P-3, la prova in CI che un business arriva alla fattura (§5-bis). Fuori dalla roadmap. Riletto criticamente il 2027-01-02 (§7): registri e passi della fatturazione non sono voci che possono mancare, il listino non ferma la fattura. Decise lo stesso giorno: la pagina mostra solo i business accesi, «pronto» lo decidono i soli blocchi e gli avvisi stanno a parte, nessuna spia, la prova P-3 è un test Django, «supportato» è una colonna di `config.utilities`. Il piano è a un passaggio (§7.7): un giro DB con tutto il lavoro DB, colonna compresa, poi un giro BE/FE con pagina e prova. Tid dà il via il 2027-01-02 e il censimento è fatto (§8): il ruolo cliente che manca tace, i tipi di listino fermano anche offerta e contratto, registri e passi possono mancare dopo la nascita. Le cinque domande del §8.5 sono decise lo stesso giorno (la vedono super admin e amministratore dell'azienda, «pronto» arriva alla fattura, quattro blocchi e quattro avvisi dopo la verifica, nasce supportato solo `BASE`); il giro DB è verificato, applicato e committato lo stesso giorno (§9, changeSet `20261230-44` … `-56`). Riparte il BE/FE, dal contratto del §9.3; aperta Q-BP-11, il permesso dell'amministratore dell'azienda.
- 📝 **La revisione dello schema `vendite`** [DB, poi BE/FE] (`work-in-progress/brief-db-revisione-vendite.md`, Tid 2027-01-02):
  il censimento dei 636 oggetti è fatto (allegato `brief-db-revisione-vendite-censimento.md`): pagine che mancano o dicono il falso, e funzioni che
  non mantengono ciò che la doc promette. Il giro 0, pagine e guide, è chiuso (2027-01-02); nel codice niente è ancora corretto. Il giro 1 ha il via e si prepara; per il giro 2 servono le decisioni di Tid del §5.1 (la 5, sui negativi, è presa: §5.3).
- 📝 **I tipi di listino di un'utility si configurano dall'interfaccia** [DB, poi BE/FE]
  (`work-in-progress/brief-db-be-fe-tipi-di-listino-per-utility.md`, 2026-12-29): un'utility creata dal pannello non può
  avere un listino, perché la matrice dei tipi ammessi la scrive solo il CSV. Giro DB (P1), changeSet `20261229-01` … `-06`, applicato e committato; giro BE/FE scritto lo stesso giorno (§6-ter), la scheda «Utility/Tipi di listino» delle Matrici: resta il collaudo a video; la richiesta DB-8 (il guard dei listini) è applicata il 2027-01-02, changeSet `20261230-46`.
- 📝 **Le viste nominate delle liste, poi la condivisione** (`work-in-progress/sviluppo-personalizzazioni-liste_def.md`): una
  vista ricorda anche i filtri, solo per le liste (Tid, 2026-12-29). Sviluppo futuro, non iniziato: aspetta che Tid lo riapra.
- **PrimeVue** (`work-in-progress/piano-migrazione-primevue-5.md`): si resta sulla 4.5.5 per la licenza (§1-bis, da
  leggere prima) e si prepara l'uscita: OpenVue in osservazione (P2 aspetta il via di Tid), Vuetify la riserva.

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
- **Residui di `work-done/2026/brief-db-dati-fiscali-e-societari-del-soggetto.md`**: D-4, che cosa registra il titolo IVA `COOPERATIVA`; censimento dei titoli IVA fuori regola
- **Residui di `work-done/2026/brief-db-titoli-iva-restituzione-plafond.md`**: la nota di credito «dal segno» esce ad aliquota ordinaria; la rettifica di uno sconto non muove il plafond
- **La commessa vuota lasciata dal push batch** [DB + BE]
- **Residui di `work-done/2026/brief-db-istanza-nasce-col-ba.md`**: collaudo a video delle pratiche
- **La corsa appesa non è «in corso» nella liveness del BE** [BE/FE]
- **La lista dei processi non dice se un processo gira adesso**
- **Presidi, i residui del brief dei testi per chi agisce**: D-4, le quattro misure larghe per costruzione
- **`HTML_MARKDOWN_BLOCKS` si sceglie ma non fa niente** [BE]
- **Le versioni pubblicate stampano coi margini delle colonne (15 mm), non coi 18/16 mm del loro CSS**
- 🟡 **L'editor dei workflow perde le righe in compilazione senza chiedere** [FE]
- **I legami della distinta in un periodo non hanno una sede nel DB** [DB poi BE]
- 🟡 **IVA per cassa: i residui del cantiere** [DB]
- 🟡 **Le variabili di una versione di template non si validano alla pubblicazione** [DB + BE]
- ⏳ **«Annulla» e «Porta a Bozza» sulle distinte non manuali: spenti col motivo** [DB poi BE/FE]
- 🟡 **Tetto d'area dei permessi — due decisioni residue di Tid**
- **Il `codice` delle sei famiglie di documento di seed si perde al migrate** [DB]
- **Il «ripristina il valore di fabbrica» di una riga di seed personalizzata** [DB + BE/FE]
- **Righe di listino: la gamba dei compositi bundle non è provata sul DB** [BE]
- **La porta dell'esito ancora aperta** [DB]
- **`zeroerp_log` in CI non ha `USAGE` su `dbops`: ogni test Django lavora con `tx_id = uuid_nil`** [DB+CI]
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
- **Residui di `work-done/2026/migliorie-generali-da-test-valutazione.md`**: D7, i rossi noti dei pgTAP, i test da rileggere, due cancelli; D9, il guard per-figlia e la fase dei trigger; D11, due registri senza un verso e sette `W_` senza messaggio
- **Residui di `work-done/2026/piano-be-fe-magazzino-lotto-3.md`**: la vista della merce in viaggio; la merce presso terzi
- **Residui di `work-done/2026/brief-db-revisione-magazzino.md`**: i due ripieghi del BE dopo la Q27; la prova a video del ritiro e del pannello; il pulsante «Registra» acceso su un seriale che l'operatore non vede
- **L'analisi dei contratti: scadenze, non rinnovati, pricing** [BE/FE]
- **Residui di `work-done/2026/brief-db-immutabilita-parla-per-prima.md`**: il prefisso accorciato su tre tabelle; D-IM-7, DELETE_BLOCK resta in `a10`; due commenti `--` con un nome di trigger vecchio; il `COMMENT` di `vendite.trgfn_doc_fornitura_segue_cliente` [DB]
- **Residui di `work-done/2026/brief-db-email-documenti-stampati.md`**: il contatore `tentativi` può scendere; il tempo riservato alla conferma non ha un tetto; le prove come applicazione non fatte; la mail proposta dopo l'emissione non ha un test suo in quattro drawer
- **Residui di `work-done/2026/brief-db-contatori-non-arretrano.md`**: le sequenze dei codici automatici; due registri della stessa azienda senza prefisso né suffisso
- **Residui di `work-done/2026/brief-db-revisione-script.md`**: il rapporto di lavoro in corso; la sorgente di una tabella; la grammatica della segment key; i presidi deboli
- **Residui di `work-done/2026/brief-db-be-residui-fattura-numerata.md`**: il collaudo a video (uscite dal lotto, «escludi dal giro», arrotondamento, reso di una riga spezzata, dichiarazione nel recupero); nessuna stampa di fattura per mail finché l'invio SDI non scrive `INVIATA`
- **Residui di `work-done/2026/brief-be-fe-indirizzi-nuovo-cliente-e-azienda-del-fornitore.md`**: l'indirizzo del cliente nella ricerca universale
- **Residui di `work-done/2026/brief-db-be-fe-immagine-del-soggetto.md`**: il resto del collaudo a video
- **Residui di `work-done/2026/brief-db-seed-per-id-e-righe-nate-dal-pannello.md`**: la modifica dal pannello a una riga del programma si perde al migrate
- **Residui di `work-done/2026/valutazione-modello-di-dominio-db.md`**: lo stato sulla riga d'ordine; le tabelle col solo `codice`; `vendite.fatture_stampa_coda.documento_id`
- **Residui della roadmap fatturazione**: Esercizio fiscale come entità; Vista push; Alerting sui dati; Preview di fatturazione del contratto

### Note operative
- `config.stati_doc_fiscale.chiude_lotto = true` → unico meccanismo di chiusura lotto (nessun hardcode)
- Reset lotto MASSIVO: ammesso in DRAFT; la DEFINITIVA fa resume per fattura (non reset globale)
- L'orchestrazione della pipeline è in Django (`run_lotto_pipeline`), non in una procedura SQL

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
