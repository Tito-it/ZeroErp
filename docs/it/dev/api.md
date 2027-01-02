# Linee guida API

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> **Destinatari**: chi scrive il backend di ZeroErp (persone e agenti), e chi scrive il
> frontend per la parte che legge le risposte.
>
> **Vedi anche** — building block e standard:
>
> * [Indice building block backend](backend/indice-building-block-backend.md) — una riga per BB, col rimando al catalogo; si legge prima di scrivere logica nuova
> * [Catalogo building block backend](backend/catalogo-building-block-backend.md) — firma, regole d'uso e storia di ogni BB
> * [Standard frontend](frontend/frontend-standards.md) — come il client rende capability, errori e liste
> * [Linee guida SQL](/linee-guida-sql) — §5b la funzione madre, §12 capability e motivi, §13 prestazioni
> * [Sicurezza e qualità statica](sicurezza-e-qualita-statica.md) — ruff, mypy, presidi a runtime
> * [Policy ricerca e paginazione](/dev/Policy-ricerca-e-paginazione(API-DB))
>
> **Vedi anche** — guide correlate:
>
> * [Messaggi di errore e log](/guide/Messaggi-di-Errore-e-Generazione-Log) — codici, catalogo, diario degli errori
> * [Le operazioni che non si ripetono](/guide/operazioni-che-non-si-ripetono) — l'`Idempotency-Key` raccontata per chi non legge il codice
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — aree, azioni di processo, livelli sugli oggetti
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — porte, vesti, identità digitali
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — le GUC d'identità
> * [Presidi e registri del debito](/guide/presidi-e-registri-del-debito) — i cancelli a cricchetto
> * [Guida fatturazione](/guide/fatturazione) — un dominio completo, con le sue API

---

## Come si legge questo documento

Il documento non si legge intero a ogni lavoro: si legge l'**elenco dei titoli**, poi le
sezioni che il lavoro tocca.

```text
grep -n '^## \|^### \|^#### ' docs/it/dev/api.md
```

L'elenco si legge **per intero**: un titolo che somiglia a ciò che si sta per scrivere si
apre, anche se la tabella non lo nomina. La tabella dà il minimo, non il massimo.

| Si sta per scrivere | Sezioni da aprire |
| --- | --- |
| Un endpoint nuovo, qualunque | §Checklist nuovo endpoint, §Base classes per view, §Architettura a tre layer |
| Una POST (creazione o azione) | §Endpoint POST, §Idempotency-Key, §Atomicità e composizione di scritture |
| Una PATCH o una PUT | §Endpoint PATCH, §Quando usare `handle_post_json` vs `request.data` |
| Una lista | §Endpoint GET, §Query params, §Paginazione, §Ricerca e throttling, §Scope emittente |
| Un dettaglio di documento | §Capability di riga, §Il blob sta SOTTO `capabilities`, §Un SATELLITE legge prima la sua testata |
| Un lookup per una tendina | §Lookup — due pattern, una regola |
| Un codice errore, una traduzione di un errore del DB | §Envelope risposte, §Tassonomia errori |
| Un permesso, una rotta senza area | §Base classes per view, §Autenticazione e autorizzazione |
| Un test o uno smoke | §Test |
| Una disattivazione o riattivazione | §Disattivazione record |

Il codice Python e i comandi stanno in coda, nell'«Area tecnica — esempi»;
il corpo rimanda all'esempio col suo numero (A1, A2…).

Chi aggiunge una sezione aggiorna la riga della tabella che la riguarda. Molti commenti del
codice citano le sezioni per titolo (`api.md §Paginazione`): un titolo si rinomina solo
cercando prima chi lo cita (`grep -rn "api.md §<titolo>" backend frontend scripts`).

---

## Principi di progettazione

ZeroErp espone **azioni di dominio**, non operazioni CRUD generiche.

| Principio | Regola |
| --- | --- |
| DB-first | Il database è l'autorità su stato, vincoli e regole. L'API non replica logica già garantita dal DB |
| Azioni atomiche | Ogni endpoint POST è un'unità di lavoro completa, eseguita in un'unica transazione |
| Separazione read/write | GET = consultazione, senza effetti (lo garantisce il DB: §Una GET non scrive). POST = comando. PATCH = aggiornamento parziale controllato |
| Nessun CRUD esposto | Niente `ModelViewSet` né router DRF automatici: ogni endpoint è una `APIView` esplicita |

---

## Grammatica URL — Regole vincolanti

### CRUD standard — nessun verbo nel path

Il metodo HTTP determina l'operazione; il path identifica solo la risorsa.

```text
GET    /api/v1/{modulo}/{risorsa}/            → lista
POST   /api/v1/{modulo}/{risorsa}/            → crea
GET    /api/v1/{modulo}/{risorsa}/{id}/       → dettaglio
PATCH  /api/v1/{modulo}/{risorsa}/{id}/       → aggiorna
DELETE /api/v1/{modulo}/{risorsa}/{id}/       → cancella (dove il dominio lo ammette)
```

|     | Esempio | Perché |
| --- | --- | --- |
| OK  | `POST /toponomastica/` | Il metodo POST dice «crea» |
| NO  | `POST /toponomastica/crea/` | Il verbo è nel metodo HTTP, non nel path |
| NO  | `PATCH /toponomastica/5/aggiorna/` | Idem |
| OK  | `DELETE /vendite/fondi-fattura/<id>/` | Il gesto è una cancellazione: lo dice il metodo |

### Azioni di dominio — verbo ammesso come ultimo segmento

Le operazioni non-CRUD (cambio stato, sospensione, esecuzione di una pipeline) usano un verbo
breve come ultimo segmento. Il verbo **nomina** l'azione, non descrive come si fa.

|     | Esempio | Perché |
| --- | --- | --- |
| OK  | `POST /pratiche/3/stato/` | `stato` è la sotto-risorsa che cambia |
| OK  | `POST /pratiche/3/sospendi/` | Azione atomica, nome diretto |
| NO  | `POST /pratiche/3/aggiorna-stato/` | Descrive l'azione invece di nominare la risorsa |
| NO  | `POST /pratiche/3/esegui-sospensione/` | Idem |

### Convenzione URL

| Tipo | Pattern | Esempio |
| --- | --- | --- |
| Lista | `GET /api/v1/<dominio>/<risorsa>/` | `GET /api/v1/pratiche/` |
| Dettaglio | `GET /api/v1/<dominio>/<risorsa>/<id>/` | `GET /api/v1/pratiche/42/` |
| Azione su entità | `POST /api/v1/<dominio>/<id>/<azione>/` | `POST /api/v1/pratiche/42/stato/` |
| Azione globale | `POST /api/v1/<dominio>/<azione>/` | `POST /api/v1/vendite/fatturazione/run/` |
| Risorsa annidata | `GET /api/v1/<dominio>/<id>/<sotto>/` | `GET /api/v1/pratiche/42/flussi/` |
| Azione su annidata | `POST /api/v1/<dominio>/<id>/<sotto>/<id>/<azione>/` | `POST /api/v1/pratiche/42/flussi/7/stato/` |
| Azione di collezione | `POST /api/v1/<dominio>/<risorsa>/<azione>/` con `{"ids": [...]}` | `POST /api/v1/core/tracciamento/coda-lavori/archivia/` |
| Export di una lista | `GET <lista>/export/?formato=csv\|xlsx` | `GET /api/v1/anagrafiche/clienti/export/` |

* I nomi usano kebab-case: `reset-draft`, `calcoli-tempo`, `regole-generazione`.
* ⛔ Il formato di un export si chiede con `formato` (o `tipo`), mai con `format`: DRF lo
  legge come parametro proprio e risponde 404.

### Lookup — due pattern, una regola

Per le tendine del frontend esistono due pattern complementari, più i parametri.

**1. Lookup generico** — per le tabelle a struttura `id, codice, descrizione`:
`GET /api/v1/core/lookup/codici/?rel=<schema.tabella>&search=…`.

* Un'unica API, parametro `rel` con whitelist. Risponde sempre `id, codice, codice_interno,
  descrizione, attivo, codice_stabile`, con paginazione e ricerca (senza soglia minima).
* La variante **specializzata** (`_LOOKUP_SPECIALIZZATE`) ha lo stesso contratto più **una**
  colonna per relazione (`pratiche.tipi_prestazione` → `categoria`, `catalogo.unita_misura` →
  `tipo_uom_id`, `config.registri_giornale` → `etichetta_key`): si preferisce a un endpoint
  dedicato quando serve un solo campo in più.
* ⚠️ Una tabella **senza `attivo`** si dichiara con `has_attivo: False`, e una rel deve avere
  le colonne che il contratto promette: una rel ammessa che non risponde è un 500. Il presidio
  `test_config_panel_registro_db` attraversa ogni riga del pannello di configurazione.
* Dettaglio: [api_lookup_codici](/backend/core/manual/api_lookup_codici).

**2. Lookup dedicato** — quando servono JOIN o colonne che non si riducono a
`id, codice, descrizione`. Suffisso `/lookup/` sulla risorsa, senza paginazione:

| Rotta | Colonne in più |
| --- | --- |
| `GET /anagrafiche/province/lookup/` | sigla, `regione_descrizione` |
| `GET /anagrafiche/regioni/lookup/` | `stato_descrizione` |
| `GET /anagrafiche/stati/lookup/` | `codice_iso2` |
| `GET /vendite/famiglie/lookup/` | `prefisso_default`, `lunghezza_default`, `gestisce_serie`, `ammette_regole_fiscali` |
| `GET /anagrafiche/risorse-umane/lookup/` | `display` (dalla vista `vw_risorse_umane_dettaglio`), qualifica, reparto: `risorse_umane` non ha codice né descrizione |
| `GET /core/lookup/tipi-entita/` | `codice`, `etichetta_key`, `key_selector` di `config.tipi_entita` (PK testo, niente `id`) |
| `GET /core/lookup/azioni-riga/` | `codice_interno`, `colonna_motivo`, `colonna_motivo_chiave` di `config.azioni_riga` |

⭐ Il lookup delle **famiglie di documento** è l'esempio di un dedicato giustificato:
`dbops.fn_get_lookup_codici` non porta i default della forma del numero né le due colonne di
natura, che sono ciò che il drawer dei registri usa per precompilare il prefisso e decidere
quali campi mostrare. ⛔ Non sta dietro il cancello dell'amministratore: lo chiama una
schermata di dominio, e chiuderlo spegnerebbe quei campi per tutti gli altri, in silenzio.

**3. Parametri** — valori di default e override personali, sotto `/api/v1/core/parameters/`:
`defaults/?codes=…` risolve fino a 20 parametri con l'override (utente → gruppo → emittente →
default), `settings/` dà la lista a ogni livello di scope, `settings/override/` (POST, e
DELETE su `<id>/`) gestisce l'override personale. Dettaglio:
[api_parameter_settings](/backend/core/manual/api_parameter_settings).

**Regola:** il lookup generico per le tabelle a struttura standard; un dedicato solo quando
servono colonne da JOIN o campi non standard.

| Criterio | Lookup generico | Lookup dedicato |
| --- | --- | --- |
| Struttura | `id, codice, descrizione` | Campi custom, JOIN |
| Endpoint | `GET /core/lookup/codici/?rel=...` | `GET /{risorsa}/lookup/` |
| Paginazione | Sì | No (lista completa) |
| Quando usarlo | Tabelle config standard | Province, regioni, stati, risorse umane, famiglie |

#### ⛔ L'ENVELOPE DI UN LOOKUP — `{"results": [...]}`, non la lista nuda

> Un lookup dedicato risponde **`{"data": {"results": [...]}}`**:
> `success_response({"results": ...})`, **mai** `success_response(<lista>)`.

⚠️ **È un difetto che non dà errore.** I composable `useLookup` e `useGlobalLookup`
trasformano ogni risposta con `r.data.data.results` di default. Su una lista nuda
l'espressione vale `undefined`, il primo `.map()` in un computed solleva e Vue svuota il
sottoalbero: a video resta una schermata bianca, col backend che ha risposto 200, nessuna riga
nei log e la suite verde.

**L'eccezione, dichiarata**: i tre lookup **enum statici** di vendite
(`/vendite/lookup/tipi-variazione-*`, `/vendite/lookup/ambiti-contratto/`) tornano la lista
nuda. Chi li consuma passa il transform esplicito `(r) => r.data.data`, e lo fanno tutti
passando da `TipoVariazioneSelect` e `AmbitoContrattoSelect`. ⛔ Non è un modello: un endpoint
nuovo usa `{"results": [...]}` e non ha bisogno di nessun transform da ricordare.

**Il presidio** guarda la **forma** della risposta, non solo lo status: il modello è
`test_il_lookup_torna_l_envelope_results` in `apps/vendite/tests/api/test_famiglie_api.py`.

---

## Architettura a tre layer

Ogni richiesta attraversa tre livelli con responsabilità distinte:

```text
APIView     (api/views_*.py)   — parsing, validazione del trasporto, envelope
  |
Service     (services/*.py)    — orchestrazione, transazioni, regole Python
  |
Repository  (db/*.py)          — accesso al DB via cursor, chiamate a funzioni PG
  |
PostgreSQL                     — stato, vincoli, trigger, funzioni di dominio
```

Nessun livello replica la logica di un altro: il service non riscrive vincoli già nel DB, la
view non contiene logica di business.

### Struttura tipo per app

```text
apps/<dominio>/
  api/
    views_<risorsa>.py  # le view, una famiglia di risorse per file (views.py nelle app piccole)
    urls_v1.py | urls.py  # le rotte, montate in zeroerp_backend/urls.py sotto /api/v1/<dominio>/
    urls_<risorsa>.py   # (opz.) sotto-urlconf incluse dall'urlconf dell'app (vendite: urls_ddt, urls_fatture…)
  services/             # orchestrazione e logica Python
  db/                   # repository con SQL esplicito (cursor)
  types.py              # TypedDict per tipizzare le righe DB
  tests/
    api/                # test degli endpoint HTTP
    services/           # test della logica dei service
    db/                 # test sul DB vero (§Test)
```

* Il nome dell'urlconf non dice la versione: `anagrafiche`, `catalogo`, `config`, `documenti`,
  `portale`, `shop` e `ui` montano `urls.py`; `core`, `vendite`, `pratiche`, `pagamenti`,
  `magazzino`, `amm-software` e `ai-assistant` montano `urls_v1.py`. **Tutte** stanno sotto
  `/api/v1/`; la sede è `zeroerp_backend/urls.py`, comprese le rotte condizionali di
  `ROTTE_CONDIZIONALI` (oggi l'assistente AI, dietro `AI_ENABLED`). Fuori da `/api/v1/` ci sono
  solo `health`, `/api/schema/` e `/api/docs/` (§Schema OpenAPI).
* `acquisti`, `storico` e `contabilita` hanno l'urlconf ma non sono montate.
* App per **dominio** (`vendite`, `anagrafiche`), non per dettaglio tecnico; se uno schema DB
  coincide con un dominio stabile, la cartella dell'app si allinea allo schema. La
  configurazione del progetto sta in `backend/zeroerp_backend/`.
* Modelli ORM solo dove servono, altrimenti `managed = False`.

### Nomi di repository e service

Un'app può avere più repository e service. Il nome segue il **perimetro semantico**:

| Tipo | Nome file | Contenuto |
| --- | --- | --- |
| Generico di schema | `<schema>_repository.py` | Liste, ricerche, CRUD sulle entità dello schema senza logica propria (`vendite_repository.py`) |
| Sottodominio | `<sottodominio>_repository.py` | Un processo autonomo con logica propria (`pipeline_repository.py`) |
| Generico di schema | `<schema>_service.py` | Facade per le operazioni generiche (`vendite_service.py`) |
| Sottodominio | `<sottodominio>_service.py` | Facade del sottodominio (`pipeline_service.py`) |

* Un file `<sottodominio>_*` **solo** quando il sottodominio ha logica orchestrata autonoma
  (runner, executor, tracing, saga), non per singoli metodi.
* Non si frammenta per entità: tre metodi su `fatture` e due su `lotti` stanno in
  `vendite_repository.py`.
* ⚠️ Un **documento** con il suo ciclo (testata, righe, stati, capability) è un sottodominio,
  non un'entità: in `vendite/db/` ognuno ha il suo repository (`ordini_repository.py`,
  `ddt_repository.py`, `fatture_repository.py`, …), coi pezzi comuni nei mixin
  `_*_repo_mixin.py`.

### Convenzioni del codice Python

* **Header di licenza** sui file nuovi (`templates/python-header.txt`), più un breve commento
  iniziale sullo scopo del file. Lo presidia `scripts/check_license.py` (pre-commit), che guarda
  i file **aggiunti**.
* Commento `# Scopo: ...` in italiano prima di ogni `def`/`async def`; più dettagliato
  (obiettivo, perimetro, risultato atteso) per chi orchestra pipeline, transazioni, dispatch di
  task o integrazioni esterne. Commenti brevi nei blocchi non banali.
* Dopo un `ErrorManager.require(... is not None ...)`, l'`assert` corrispondente per il type
  checker (mypy gira in CI).
* Dopo `row = cursor.fetchone()`, un guard (`if not row`) o `assert row is not None` prima di
  usare `row[...]`.
* Nomi di metodo espliciti e di dominio (`run_pipeline`), mai generici (`run`).
* Errori: `apps/core/services/error_manager.py`; la mappa codice → classe → status e
  `ui_action` sta nei moduli di §Tassonomia errori.
* Niente `try/except Exception` generici nelle view di dominio: `ServiceError` nei service e
  ripiego al middleware `apps/core/middleware/api_exception_middleware.py` (solo `/api/*`,
  disattivabile con `DJANGO_API_EXCEPTION_MIDDLEWARE_ENABLED`).

---

## Base classes per view

Quattro classi base in `apps/core/api/base_views.py`, tutte figlie di `_ApiViewBase`, tolgono
il boilerplate di autenticazione e permessi (esempio A1).

| Base class | Auth | Permessi | Uso |
| --- | --- | --- | --- |
| `DomainAPIView` | JWT | `ZeroERPPermission` + `area_funzionale` | Endpoint di dominio |
| `AdminAPIView` | JWT | `IsAdminZeroERP` (binding `SUPER_ADMIN`) | Amministrazione software |
| `PortaleAPIView` | JWT | `PortaleBasePermission`: `ruolo_applicativo` in `RUOLI_PORTALE` (`CLIENTE`, `FORNITORE_PORTALE`) | Area clienti e portale fornitori |
| `ShopAPIView` | JWT facoltativo | `ShopBasePermission`: anonimo, oppure `ruolo_applicativo` in `RUOLI_SHOP` | Negozio online |

* ⚠️ `RUOLI_SHOP` è **vuoto**: la veste del cliente è `CLIENTE`, per azienda, e che cosa diventa
  la porta del negozio è una decisione aperta. Il negozio autenticato oggi non apre a nessuna
  veste; l'anonimo resta.
* `AdminAPIView`, `PortaleAPIView` e `ShopAPIView` dichiarano `skip_area_check = True`: non
  passano per la catena del livello d'area. Per portale e shop lo scope dei dati lo applica il
  DB (scope policy + RLS, [architettura multi-face auth](/guide/architettura-multi-face-auth)).
* Non si creano classi «V1» per gli endpoint nuovi: si eredita direttamente da una delle quattro.

### Attributi di classe

| Attributo | Scopo | Obbligatorio |
| --- | --- | --- |
| `area_funzionale` | Schema DB dell'area (`"vendite"`, `"anagrafiche"`) | Sì su `DomainAPIView` |
| `is_search_endpoint` | Abilita `SearchBurstRateThrottle` | No |
| `<metodo>_permission` (`post_permission`, `get_permission`, `delete_permission`…) | Codename dell'azione di processo che il metodo chiede | No |
| `<metodo>_passaggio` | Il **cambio di stato** di un documento portato al modello: vedi sotto | No |
| `<metodo>_accesso` | Il tipo di accesso (`view`/`add`/`change`/`delete`) che il metodo chiede al livello d'area quando **non** è quello del suo verbo HTTP. `post_accesso = "view"` = una lettura che viaggia in una POST. ⛔ Un valore fuori dai quattro **nega**. Da qui si deriva anche «la chiamata scrive?» (`chiamata_in_scrittura`) | No |
| `<metodo>_figli_scritti` | Tupla di oggetti `(app_label, model_name)` per la rotta che fa nascere un padre **insieme ai suoi figli** (un soggetto col contatto): dopo il permesso del padre la catena chiede la scrittura su ognuno, sempre, o è 403 `E_PERMESSO_NEGATO`. Il controllo che dipende dal corpo usa `richiedi_livello_oggetto`. Presidio: `core/tests/test_catalogo_oggetti_rotte.py` | No |
| `oggetto_permesso_da_richiesta()` | Metodo, per quando l'**oggetto** dipende dalla richiesta (una tabella nel path): torna `(app_label, model_name)` e la catena chiede il livello su quell'oggetto, nell'area di `script.fn_area_di_oggetto`; `None` ricade sull'area della classe. ⛔ Valutata sulla sola classe (i tool dell'assistente, `valuta_accesso_endpoint`) la view **nega** (`OGGETTO_SENZA_RICHIESTA`). Unico uso: il pannello «Gestione tabelle» (`views_config_crud.py`) | No |
| `skip_area_check` | Salta il check d'area: solo per gli endpoint cross-dominio (profilo, sessioni, lookup). Vedi sotto | No |
| `lista_codice` | Il codice della lista configurabile che la view serve: ne prende misura di pagina, ordinamento del preset e vuoto in ordine (§Paginazione) | Sulle liste a catalogo |
| `scrittura_in_get` | Il motivo per cui una GET scrive (§Una GET non scrive) | No |

**`<metodo>_passaggio`** — `PassaggioDocumento(testata, documento_kwarg, stato_chiesto=None,
campo_stato="stato_codice", risolvi_documento=None, stato_del_modello=None,
stato_del_campo=None)`, per il cambio di stato di un documento portato al modello (guida
[modello del documento di vendita](/guide/modello-documento-di-vendita) §6).

* L'azione **non si dichiara**: la catena la legge dalla riga del passaggio (stato corrente →
  stato chiesto) con `script.fn_doc_azione_passaggio`, prima della transazione.
* Lo stato chiesto: `stato_chiesto` fisso; `None` = il campo `campo_stato` del corpo;
  `stato_del_modello` (`"emissione"`, `"annullo"`, `"iniziale"`) = lo stato di quel ruolo letto
  dal DB a ogni richiesta, esclusivo con `stato_chiesto`; `stato_del_campo` = una mappa parola
  del corpo → ruolo del modello, per una rotta il cui campo porta una parola dell'API e non un
  codice di stato (l'esito dell'offerta).
* `risolvi_documento` per una rotta il cui parametro non è l'id del documento (il preventivo
  ROOT dal `pratica_id`).
* Con l'azione decide lei, come `post_permission`; senza, il livello sul documento.
* ⛔ Esclude `<metodo>_permission` sullo stesso metodo; valutato sulla sola classe **nega**
  (`PASSAGGIO_SENZA_RICHIESTA`). Presidio: `core/tests/test_passaggio_rotte.py`.

**`skip_area_check`** — tre regole:

* ⛔ **Non convive con `area_funzionale`**: la catena lo legge solo se l'area non si risolve,
  quindi una view che dichiara entrambi ha lo skip muto e vince l'area in silenzio.
* ⛔ Lo skip apre alla **sola veste `OPERATORE`**: un cliente ha un token valido anche qui. Le
  rotte su sé stessi (profilo, password, sessioni, secondo fattore, uscita, veste) dichiarano
  anche `ogni_veste = True`, e stanno nel registro.
* ⚠️ Una view con lo skip che **scrive** senza il `<metodo>_permission` è aperta a ogni
  operatore: è lecito solo se agisce su sé stessa. Presidio:
  `core/tests/test_skip_area_check_registro.py`.

### La catena dei permessi

La risoluzione segue la catena **azione di processo → livello d'area o d'oggetto**
(`TUTTO`, `LETTURA`, `BLOCCATO`), in `apps/core/api/permissions.py`. Decide il DB anche per il
`SUPER_ADMIN`: non ha scorciatoie, e un'area spenta o un'azione ritirata sono negate anche a
lui. Una veste spenta tiene il suo tipo e ha `attivo = false`, quindi non è l'identità attiva
di nessuna sessione e il livello d'area nega.

---

## Endpoint POST (Command API)

### `handle_post_json` — helper obbligatorio

Ogni endpoint POST usa `handle_post_json` di `apps.core.api.endpoint_helpers` (esempio A2),
che fa in un posto solo:

1. il parsing del corpo JSON come oggetto (`parse_json_body`);
2. la validazione dell'`Idempotency-Key`, se `require_idempotency_key=True`;
3. la modalità forte dell'idempotenza (prenotazione con `dbops.fn_idempotency_prenota`: esegui,
   replay, in corso);
4. l'esecuzione dell'handler e il wrap in `success_response`; per un'operazione `ATOMICA` in
   modalità forte, insieme all'esito `completed` in una transazione sola (§Idempotency-Key);
5. la traduzione degli errori con `exception_to_error_response`.

### Validazione parametri

La view estrae i parametri del corpo coi validator di `apps.core.api.payload_validators`:

| Funzione | Scopo |
| --- | --- |
| `optional_int(payload, "key")` | int o `None` (anche zero o negativo, tetto bigint); `zero_as_none` per lo 0 dei form |
| `optional_bool(payload, "key", default=False)` | bool con default: **solo booleani JSON** |
| `optional_iso_date(payload, "key")` | `date` da stringa ISO; `""` è un 400 |
| `optional_uuid(payload, "key")` | UUID canonico; `""`, `0`, `"0"` sono un 400 |

⭐ **Una regola sola.** Le quattro funzioni delegano a `PayloadValidator` col codice
`E_VALIDATION_INPUT`: assente o `null` è `None`, ogni altro valore che non è del tipo è un 400
**col campo**.

* ⛔ Servono **alla view**. Un service legge col proprio `PayloadValidator`, col codice del
  dominio (§Validazione input).
* ⛔ Query string e header sono testo: si leggono coi BB `qp_*` (§Query params), mai avvolgendo
  il valore in un dizionario per passarlo a queste.

⛔ **Tre regole del corpo**:

* **Un flag del corpo è un booleano JSON.** Mai `bool(payload.get("x"))`: `bool("false")` è
  `True`. `optional_bool` delega a `PayloadValidator.optional_bool`: `"false"`, `"1"`, `0` sono
  un 400 col campo. Query string e multipart sono stringhe per natura e hanno il loro helper
  (`qp_bool_optional`).
* **Una chiave fuori contratto è un 400**, non uno scarto silenzioso: `validate_allowed_keys`
  (o `PayloadValidator.solo_chiavi_ammesse`) prima di filtrare il payload, in creazione come in
  modifica. Le chiavi gestite a parte (`componenti_overrides`, `richiesta_approvazione`) si
  aggiungono all'insieme ammesso. Una risposta «ok» col valore perso non la vede nessuno.
* **Un campo obbligatorio si legge dal BB** (`PayloadValidator.require_*`), mai con
  `payload["x"]`: una chiave mancante sarebbe un `KeyError`, cioè un 500 per un errore di chi
  chiama.

### Idempotency-Key

| Regola | Dettaglio |
| --- | --- |
| Header | `Idempotency-Key` (stringa libera, di solito un UUID) |
| Obbligatorietà | **ogni POST che scrive**, per costruzione (`_ApiViewBase.initial`, sotto) |
| Modalità forte | Con `DJANGO_API_STRONG_IDEMPOTENCY_ENABLED=1`, sugli endpoint con `handle_post_json(require_idempotency_key=True)` |
| Prenotazione | `dbops.fn_idempotency_prenota` (key, utente, endpoint = metodo + percorso, `request_id`, ripresa ammessa), da `IdempotencyStore.claim_or_replay`; registro in `dbops.idempotency_keys` |
| Replay | Key già completata: risposta salvata, con header `X-Idempotency-Replayed: 1` |
| In corso | Key in elaborazione: 409 `E_IDEMPOTENCY_IN_PROGRESS` |
| Key riusata | Key prenotata da un altro utente o su un altro endpoint: 400 `E_IDEMPOTENCY_KEY_RIUSATA` (la risposta salvata non si rimanda) |
| Key fallita | `failed`: si riprende sempre, l'operazione si riesegue |
| Key orfana | `in_progress` oltre `SYSTEM_IDEMPOTENZA_IN_CORSO_SECONDI`: si riprende solo se l'endpoint è **ATOMICA** |

**L'unità di lavoro.** In modalità forte ogni endpoint dichiara com'è fatta la sua
operazione, `handle_post_json(..., unita_di_lavoro=UnitaDiLavoro.…)`:

| Valore | Com'è fatta | Transazione | Key orfana oltre la soglia |
| --- | --- | --- | --- |
| `ATOMICA` (default) | un'unità di lavoro sola, che **finisce dentro la richiesta** (niente thread, coda o job che continuano tenendo la key) | handler ed esito `completed` in un `transaction.atomic()`; `failed` scritto **fuori**, dopo il rollback | si riprende: se manca l'esito, manca anche l'operazione |
| `A_PASSI` | committa un passo alla volta (pipeline del lotto, numerazione del lotto, push delle commesse) | nessun `atomic` esterno | resta `IN_CORSO` finché scade o il frontend genera una key nuova |

* ⛔ Un endpoint nuovo che lavora a passi **lo dichiara** e si aggiunge al registro di
  `apps/core/tests/test_unita_di_lavoro.py`; il motivo sta nel commento `⭐ A_PASSI` accanto
  alla chiamata (il presidio è a cricchetto nei due versi).
* ⚠️ L'`atomic` esterno c'è **solo in modalità forte**: senza registro non c'è un esito da tenere
  insieme all'operazione. Un service che compone più scritture resta responsabile del proprio
  `atomic` (§Atomicità).
* ⚠️ **Il diario dentro l'`atomic`.** Dopo un errore DB catturato la transazione è abortita, e
  una riga di `dbops.error_log` scritta lì sparirebbe senza errore: per le `ATOMICA`
  `ErrorManager.log_error_only` la mette in coda e la scrive a transazione chiusa
  (`ErrorManager.diario_dopo_la_transazione`).
* ⭐ **La soglia sta sopra il timeout di gunicorn.** La ripresa è sicura solo perché nessuna
  richiesta vive più del timeout del worker. All'avvio e a ogni `kill -HUP`,
  `backend/gunicorn.conf.py` rifiuta di partire in modalità forte se
  `SYSTEM_IDEMPOTENZA_IN_CORSO_SECONDI` (letta da `dbops.fn_idempotency_soglia_secondi`, la
  stessa lettura della prenotazione) non supera il timeout di almeno 30 secondi, se il timeout
  è 0 o se il worker non è `sync` (in `gthread` il timeout non è il tetto di una richiesta). Le
  due impostazioni si cambiano insieme.

⛔ **Una POST che scrive porta la key, e lo garantisce la classe base.** Le quattro porte
ereditano da `_ApiViewBase`, il cui `initial()`, dopo autenticazione e permessi, risponde
**400 `E_IDEMPOTENCY_KEY_REQUIRED`** a ogni POST senza header. Il criterio è la semantica
HTTP: una POST di creazione o di azione non è idempotente; **PATCH, PUT e DELETE** lo sono, e
restano senza obbligo (alcune chiedono la modalità forte: §Quando usare `handle_post_json`).

* **Una POST che LEGGE lo dichiara**: `post_accesso = "view"` (anteprime, risoluzione di prezzo
  e IVA, verifiche, una domanda all'assistente). Lo stesso attributo abbassa il permesso alla
  lettura: senza, la POST chiederebbe la key e il livello di scrittura.
* `handle_post_json(require_idempotency_key=True)` resta per la **modalità forte**
  (claim/replay), che il solo controllo di presenza non fa.
* **Frontend**: la key la mette l'interceptor di `core/api.js` (`applicaIdempotencyKey`) su ogni
  POST/PUT/PATCH/DELETE che non ne porta una, una per chiamata. ⛔ Non si genera a mano nelle
  funzioni API. Un gesto che si può reinviare tiene la sua key con `useChiaveGesto`.
* **Test**: `ClientApi` (`apps/core/tests/_helpers/jwt_mock.py`, il `client_class` di
  `JwtMockedApiTest`) la mette da sé. Chi prova l'assenza usa `Client` semplice.
* **Smoke bash**: la funzione `curl()` di `_smoke_https.sh` la mette sulle POST.

---

## Endpoint GET (Read API)

Gli endpoint di lettura restituiscono dati senza modificare lo stato (esempio A3). La finestra
si legge con `pagina_da_query`, l'utente del perimetro con `get_scope_user_id`, e la risposta
è `success_response(...)`.

### Permesso di colonna (`BLOCCATO`)

Una view con `lista_codice` risponde **senza** i campi delle colonne che l'utente ha a livello
`BLOCCATO` (D-VS-4 di `brief-be-fe-db-verifica-sicurezza-2026-12`): la base view registra la lettura
(`applica_campi_bloccati`), `success_response` li toglie dalle righe. Non c'è niente da chiamare,
ma le righe devono uscire da `success_response`, sotto `results` o come lista nuda. Resta sempre `id`,
e resta il campo che alimenta anche una colonna permessa.

Per un campo bloccato non si **ordina**: un `order_by` chiesto dal client è lo stesso 400
`order_by_invalid` di una chiave fuori whitelist, perché l'ordine delle righe direbbe il valore.
I filtri della lista invece non guardano i permessi di colonna.

### Query params (filtri lista)

I filtri da query string si normalizzano con gli helper di `apps.core.api.payload_validators`,
passati **per valore** (`qp_bool_optional(qp.get("attivo"), "attivo")`):

| Funzione | Scopo |
| --- | --- |
| `qp_str(raw)` | stringa o `None` se assente o vuota (strip) |
| `qp_int_strict(raw, name, default)` | int con default; **400** se presente ma non numerico o fuori da `bigint` |
| `qp_int_optional(raw, name, *, min_val, max_val)` | int facoltativo: `None` se assente o vuoto, **400** se non numerico o fuori range (default `bigint`) |
| `qp_bool_optional(raw, name, default=None)` | il **flag** di query string e multipart: `true`/`false` (maiuscole e spazi ammessi), assente o vuoto = `default`, **ogni altro valore 400** (anche `1`, `yes`, `on`) |
| `qp_iso_date_optional(raw, name)` | `date` facoltativa: `None` se assente o vuota, **400** se malformata |
| `qp_uuid_optional(raw, name)` | UUID facoltativo, stesse regole |
| `parse_list_params(qp, *, default_limit, max_limit, default_order)` | il bundle `search/limit/offset/order_by/order_dir` di una lista |
| `pagina_da_query(qp, *, default_limit, max_limit)` | `(limit, offset)` di **ogni** lista (§Paginazione). Lo usa anche `parse_list_params` |
| `pagina_con_totale(results, totale)` (`apps.core.services.list_helpers`) | l'envelope di una pagina, `{count, results}` (§Paginazione) |

Il contratto dei `*_optional`:

* **valore vuoto** (`?attivo=`) = **assente** → `None`, nessun filtro;
* **valore non riconosciuto** (`?attivo=banana`, `?utility_id=abc`) → **400
  `E_VALIDATION_INPUT`**, niente coercion silenziosa.

⚠️ **Il tetto di un intero è il tipo DOVE ARRIVA.** Un confronto `col = %s` regge qualunque
intero; un **parametro di funzione** `integer` o un cast `::integer` no: `3000000000` parte come
`bigint`, la funzione non si risolve e la risposta è un 500 al posto di un 400. Il default di
`qp_int_optional` è `bigint`; chi passa il valore a un parametro `integer` dichiara
`min_val=INTEGER_MIN, max_val=INTEGER_MAX` (`apps.core.services.payload_helpers`).

#### ⛔ Un filtro a vocabolario chiuso si valida PRIMA della query

Un valore sbagliato che arriva nel `WHERE` risponde una lista **vuota** con un 200,
indistinguibile da «non c'è niente». Due forme, secondo chi possiede il vocabolario:

* **una tabella** (`config.stati_doc_*`, `config.tipi_entita`, …):
  `richiedi_codice_a_vocabolario(tabella, colonna, valore, codice_errore=…, parametro=…)`.
  Esistenza e basta: i codici **dismessi** sono ammessi, perché i documenti vecchi li portano;
* **un CHECK**: una costante specchio + `validate_enum_param`, e la costante si iscrive nel
  registro `core/tests/db/test_specchi_dei_check_db.py`, che la confronta col CHECK.

⛔ **Il 400 di un filtro NON porta `field`.** Un filtro è un parametro di query, non un input
del form in cui l'operatore si trova (§Envelope risposte, «Escono solo i nomi»): il valore esce
da una select o da un chip, quindi il 400 vuol dire un client che sbaglia (bundle vecchio, URL
scritto a mano, client esterno). Il nome del parametro sta nel messaggio e nel `context`
diagnostico, alla chiave `parametro`. I due BB lo fanno da soli.

#### ⛔ Un SATELLITE legge prima la sua testata

Una lista o un conteggio «di» un documento (righe, segnalazioni, task-run, contesto) legge
prima la testata nel perimetro, e su un padre inesistente o fuori perimetro risponde il **404**
del dominio, non `200 []` o zeri.

* Per i documenti il BB è `testata_o_not_found(getter, id, code=…, message=…, id_name=…,
  function_name=…)` in `apps/core/services/testata_guard.py`. Ogni service di documento lo
  avvolge nel proprio `_get_testata_or_raise(repo, id, *, op)` (stesso nome in ordini, DDT,
  preventivi e resi), e i satelliti (`list_righe`, `list_riepilogo_iva`, `list_revisioni`,
  `list_componenti_riga`) lo chiamano **prima** del repository.
* Per una **riga** nell'URL il gemello è `riga_del_padre_o_not_found` (via
  `_get_riga_or_raise(repo, <doc>_id, riga_id, *, op)`): la riga esiste **ed** è di quel
  documento, o 404. `/ordini/999/righe/24/` non apre la riga 24 di un altro ordine. Vale anche
  per le **scritture** su una riga.
* Per il lotto il BB è `lotto_visibile` (`vendite/services/_lotto_perimetro.py`).

Le tabelle figlie hanno anche la propria RLS (§Scope emittente), quindi leggere un satellite da
solo non è fail-open. L'ordine resta: fuori perimetro si risponde 404, non un pannello vuoto, e
un conteggio non deve dire «12» mostrandone 3.

#### ⛔ Un PERIMETRO non è un filtro, e «assente» non vale `False`

Un booleano di lista può essere due cose diverse, e si scrivono diversamente:

| | Chi decide | «assente» significa | Dove vive il default |
| --- | --- | --- | --- |
| **filtro** (`solo_aperte`) | l'operatore, da un widget | `False`, nessun filtro | nel client, che lo manda |
| **perimetro** (`solo_numerate`) | il **dominio** | **applica la regola** | nel service e nel repository, `= True` |

⭐ *La rata di un documento non numerato non è un credito su cui registrare un incasso*: è una
regola del dominio, quindi vale per **ogni** client, non solo per quello che si ricorda di
mandare il parametro. Un perimetro scritto nel frontend è una regola di business nella
presentazione.

La forma (`GET /pagamenti/rate/` è il modello):

* la **view** legge con l'helper stretto (`qp_bool_optional`): `?x=banana` resta un 400, non
  diventa `True` in silenzio;
* il **service** traduce l'assenza: `True if x is None else bool(x)`, col perché accanto.
  ⛔ Mai `bool(x)` secco, che mappa `None` su `False`;
* il **repository** dichiara `x: bool = True`, così anche un chiamante interno ottiene la regola;
* la **via d'uscita resta e si documenta** (`?x=false`): un perimetro senza uscita è un dato
  che manca, non una scelta.

⚠️ **Il sintomo sta nel frontend**: un perimetro tenuto in `filterDefaults` è anche una chiave
di filtro, quindi il segno dei filtri attivi lo conta e l'operatore legge «1 filtro attivo»
senza trovare niente da toccare. `filterDefaults` risponde a due domande, «cosa mando» e «cosa
conto come filtro», e per un perimetro le due risposte divergono.

**Ordinamento** nel service: `validate_order_params(order_by, order_dir, *, allowed_columns,
error_code, function_name, nullable=False)` (`apps.core.services.list_helpers`).

### Paginazione

| Parametro | Default | Massimo |
| --- | --- | --- |
| `limit` | lista configurabile: la sua misura; altrimenti `DEFAULT_LIMIT` (25) | il tetto della view, di norma `MAX_LIMIT` (200) |
| `offset` | 0 | — |

⛔ **Un dialetto solo: `limit`/`offset`.** Ogni lista legge la finestra **solo** da
`pagina_da_query` (anche via `parse_list_params`):

* `page` e `page_size` sono un **400**;
* `?limit=abc` e `?offset=xyz` sono un **400**, mai un ripiego muto sul default (che darebbe la
  prima pagina a chi ne ha chiesta un'altra);
* il **fuori limite** è un 400: `limit` fuori da 1..tetto è `limit_fuori_limiti_1_<tetto>`, un
  `offset` negativo è `offset_negativo`. Chi chiede «tutto» non riceve una parte credendola il
  tutto;
* il clamp di `limiti_pagina(limit, offset, tetto=MAX_LIMIT)` resta la difesa interna dei
  repository, non la risposta all'utente; i service non ripetono il controllo.

Presidi: `core/tests/api/test_paginazione_dialetto.py` (letture a mano di `limit`/`offset`,
letture di `page`/`page_size`) e, lato frontend, `src/core/paginazioneDialetto.spec.js`. Il
frontend costruisce la finestra con `paramsFinestra` (`core/utils/listParams.js`). Nello schema
OpenAPI i due parametri li dichiara `parametri_finestra(default_limit=…, max_limit=…)`
(`apps.core.api.openapi_params`).

⭐ **Senza `limit`, una lista configurabile pagina con la SUA misura**: le righe per pagina
della configurazione della lista per quell'utente (`ui.fn_misura_lista`: preferenza, preset di
base, default dell'uso). `_ApiViewBase.initial()` la registra per le view che dichiarano
`lista_codice`, e `pagina_da_query` la legge solo se la richiesta pagina. Vince sul
`default_limit` della view; il tetto resta della view, e una misura oltre il tetto si riporta
al tetto con un warning (è un difetto del catalogo: il fuori limite è un 400 solo per il
`limit` del client).

⭐ **Una sede sola: `apps.core.api.constants`.** `DEFAULT_LIMIT`, `MAX_LIMIT` e
`DEFAULT_LIMIT_EVENTI` (100, le liste di eventi fuori catalogo: giornale di una pratica,
registro di una commessa) stanno lì. `DEFAULT_LIMIT` è un numero del backend, «quanti record
chiede al massimo una chiamata», diverso dalle misure del paginatore (`ui.misure_pagina`).
⛔ Mai il numero scritto a mano: né nella descrizione OpenAPI (si scrive
`f"... (default {DEFAULT_LIMIT}, max {MAX_LIMIT})"`) né nelle **firme** di service e
repository (`limit: int = DEFAULT_LIMIT`). Lo presidia
`apps/core/tests/test_paginazione_fonte_unica.py`, con le eccezioni dichiarate (autocomplete,
batch, lookup) in `_FIRME_AMMESSE`.

⭐ **La risposta di una lista ha una forma sola: `{count, results}`.**

```text
{
  "data": { "count": 142, "results": [ ... ] },
  "meta": { "request_id": "..." }
}
```

* La costruisce il BB `pagina_con_totale(results, totale)`; una collezione consegnata per
  intero, senza `LIMIT`, usa `collezione_completa(results)`.
* `count` è il totale della query, mai le righe consegnate (sotto).
* ⛔ **Niente `page`/`page_size`/`total_pages`**: la finestra si chiede con `limit`/`offset`, e
  chi pagina sa già quale finestra ha chiesto.
* ⭐ **La finestra EFFETTIVA dei cruscotti** ha un campo suo, `offset_effettivo`: le liste che
  leggono con `query_paged_view` riportano un offset oltre la fine all'ultima pagina, e lo
  dichiarano lì. Il frontend ne ricava la pagina del paginatore (`usePagedDashFetch`).
* I campi propri di una lista (gli `stati` dei lotti, `scartate_count`, `archiviate_count`, il
  riepilogo di perimetro) stanno accanto: `{**pagina_con_totale(…), "stati": …}`.
* ⛔ Un lookup con un tetto non è una pagina: dichiara `troncato` accanto a `count` (BB
  `fetch_con_sonda`).
* Presidio: `apps/core/tests/test_envelope_lista_forma_unica.py` rifiuta un dizionario con
  `count` e `results` scritto fuori dal BB (le eccezioni sono elencate col loro motivo) e ogni
  chiave `page_size`/`total_pages`.

#### ⛔ Il `count` non si deriva MAI dalle righe che stai consegnando

Un endpoint di lista calcola `count` con una **valutazione indipendente** dalle righe che
ritorna:

* **paginato** → `COUNT(*) OVER ()` nella stessa query, col BB `fetch_paged_with_total`
  (`apps/core/db/_helpers.py`), che fa pagina e totale in una valutazione. Il ripiego per il
  rientro su una pagina stantia c'è **sempre**: senza un `fallback_count_sql` del chiamante il
  BB rilegge la stessa query con `LIMIT 1 OFFSET 0` (serve che finisca con `LIMIT %s OFFSET %s`
  e abbia parametri posizionali, e lo verifica a ogni chiamata). L'offset lo legge dall'ultimo
  parametro; `offset=` si passa solo coi parametri con nome, e deve coincidere.
  ⛔ Una `COUNT(*) OVER ()` letta a mano (`extract_paginated`, `rows[0][n]`) oltre l'ultima
  pagina dice totale 0, e la lista a video non sa tornare indietro (`useListaEmptyStateFetch`
  arretra da solo, ma solo su un totale vero). Le chiamate di `extract_paginated` che restano
  sono debito;
* **non paginato** → una `SELECT count(*)` sua, con lo **stesso perimetro** della lista.

⛔ **`len(results)` non è un conteggio: è un'eco.** Un numero derivato dalle righe non dice
niente *sulle* righe. E la forma sbagliata somiglia a quella giusta:
`{"count": len(atti), "results": atti}` sembra a posto, e non lo è.

**Chi lo consuma.** `<ListaConfigurabile>` con `:paginata="false"` tratta `rows` come il
dataset completo, confronta `rows.length` con `total` e si rifiuta di disegnare la tabella se
divergono. Il confronto vale solo se il `total` è indipendente.

⚠️ **Il perimetro del conteggio è quello della lista, JOIN compresi.** Con `INNER JOIN` che
tolgono righe, un `count(*)` sulla sola tabella madre conta di più e fa scattare il guard su
un troncamento che non esiste. Si condivide il frammento `FROM` + `WHERE` fra le due query, non
lo si riscrive.

#### ⭐ `parse_list_params`: `order_dir` assente è `None`, e decide il repository

`parse_list_params(qp)` restituisce `order_dir = None` quando il client non lo manda (o lo
manda vuoto), e il valore ripulito dagli spazi quando c'è. **Non lo valida**: la direzione
estranea la rifiuta chi ordina, con la regola unica `order_dir_ammessa`, nel service
(`validate_order_params`, `PayloadValidator.validate_order_by`) col codice del dominio o nel BB
SQL (`sql_order_direction`) col 400 `E_VALIDATION_INPUT`. Il `default_desc` dei repository si
accende solo su `None`: un'assenza trasformata in `"asc"` aprirebbe al contrario una lista che
deve partire dal più recente, senza errore.

⭐ **Il default segue la lista.** `parse_list_params(default_order=...)` riempie `order_by` con
la colonna di default, e quella colonna segue `default_desc` (una coda si apre crescente
apposta, come le rate). Ogni altra colonna chiesta senza verso va ASC, **date comprese**. Chi
compone l'`ORDER BY` a mano risolve la direzione con `sql_order_direction_lista`.

⛔ **Nessuna colonna ha un verso di partenza proprio.** Il giro di un'intestazione è niente →
crescente → decrescente → niente. Sulla colonna di partenza, quella dell'ordinamento del
preset, il «niente» non c'è: richiederebbe la lista senza `order_by`, e il backend rimetterebbe
il preset, cioè un ordine già a video. Lo spegne il frontend (`useSearchTable`); il backend non
cambia.

⚠️ **Un validatore di dominio che riceve `p["order_dir"]` ammette l'assenza**:
`validate_order_params(..., nullable=True)`. Senza, la lista risponde 400 a una richiesta senza
verso.

⚠️ **`order_by` è un'altra storia**: il bundle ha un `default_order` (`"descrizione"` se non lo
si passa) che per molte liste non è una colonna. Lì `order_by` si legge grezzo
(`qp_str(qp.get("order_by"))`).

#### ⛔ Un `order_by` fuori whitelist è un 400, in ogni lista

Una chiave di ordinamento **indicata** e assente dalla whitelist della lista risponde **400
`E_VALIDATION_INPUT`** (`order_by_invalid`), o il 400 del dominio dove il service la valida
prima. Una chiave **non indicata** prende il default della lista. Una lista che ripiega in
silenzio sul default risponde 200 ordinata diversamente da come è stato chiesto, e nessuno lo
vede.

* La sede della regola è il BB `colonna_ordinamento`, letto da `sql_order_clause`, da
  `sql_order_direction_lista` e dai repository che compongono l'`ORDER BY` a mano.
  ⛔ Mai `COLS.get(order_by, default)`.
* ⚠️ Il `default_order` di `parse_list_params` arriva al repository come se il client l'avesse
  chiesto: dev'essere una **chiave della whitelist**, o `""` per lasciare il default al
  repository.

#### La whitelist di ordinamento si chiava sul `campo_sorgente` FISICO

`<ListaConfigurabile>` monta le colonne con `:field="col.campo_sorgente"`, quindi `order_by`
porta il nome **fisico** del catalogo, non il codice logico.

* ⚠️ Il **valore** della whitelist è la colonna per cui si ordina davvero: **si ordina la
  colonna che si vede**. Una chiave `centro_descrizione` mappata su `centro_codice` ordina per un
  campo che a video non c'è, e l'ordine sembra arbitrario.
* ⚠️ Se la colonna è un'espressione della `SELECT` (un `CASE`, una sottrazione) si ordina per il
  suo **alias**, che PostgreSQL ammette in `ORDER BY`, e non riscrivendo l'espressione: una copia
  può divergere dall'originale.
* ⭐ **La frase nello schema OpenAPI si LEGGE dalla whitelist**:
  `descrizione_order_by(SORT_COLUMNS, nota)` di `apps/core/api/openapi_params.py`. Un elenco
  scritto a mano nella `description` diverge il giorno in cui la mappa prende una colonna.
* ⛔ **Una lista configurabile dichiara `order_by`/`order_dir` col BB
  `*parametri_ordinamento(colonne, senza=…, verso=…, nota=…)`** (stesso file): senza `order_by`
  la base view applica l'ordinamento del preset della lista, e la frase lo dice; `senza` è
  l'ordine del repository quando il preset non ne ha uno, `verso` il ripiego di `order_dir`
  quando c'è `order_by`. Fuori catalogo (view senza `lista_codice`) resta
  `descrizione_order_by`. Presidio sullo schema generato, nei due versi:
  `core/tests/api/test_openapi_params.py`.

#### ⭐ Dove va il vuoto: lo dichiara il catalogo, non la whitelist

Di regola il vuoto ordina come il **minimo** (`sql_order_direction`: `ASC NULLS FIRST` /
`DESC NULLS LAST`): è il «non ancora». La colonna il cui vuoto vuol dire
«senza fine» (una fine validità, una scadenza che non c'è) lo dichiara nel catalogo,
`ui.lista_colonna.vuoto_ordinato_come_massimo`, e allora il vuoto ordina come il **massimo**
(`ASC NULLS LAST` / `DESC NULLS FIRST`). Il numero di un documento fa caso a sé (BB `colonna_progressivo`):
chi non ha un progressivo sta in **fondo nei due versi**, e lo dichiara la voce della whitelist.

* La view con `lista_codice` registra la lettura del catalogo della sua lista, e
  `sql_order_direction_lista` (quindi `sql_order_clause`) la applica alla colonna che risolve.
* La whitelist resta la colonna nuda: ⛔ niente `COALESCE(col, 'infinity')`, `'-infinity'` o
  massimi di `integer` scritti a mano.
* ⛔ Un `ORDER BY` composto a mano prende la direzione da `sql_order_direction_lista`, non da
  `sql_order_direction`: la chiamata diretta non riceve la dichiarazione.
* Una lista ordinata fuori da una view con `lista_codice` segue la regola generale.
* Presidio: `core/tests/test_vuoto_come_massimo_seed.py`.

### Ricerca e throttling

* `is_search_endpoint = True` sulla view abilita `SearchBurstRateThrottle`.
* La ricerca testuale usa il parametro `search`, operatore ILIKE.
* ⭐ Sulle liste configurabili la **soglia è della lista**: la dichiara il catalogo
  (`ui.lista_definizione.ricerca_min_caratteri`, 1 sulle tabelle di configurazione a codici
  corti, 3 sulle altre), il BB `add_ricerca_full_condition` la legge da lì e sotto soglia il
  termine non filtra. La stessa colonna arriva al frontend nella configurazione della lista.
  ⛔ Nessun repository e nessuna view la scrivono a mano, e nessuna lista a catalogo risponde 400
  sotto soglia.
* La **ricerca universale** (`GET /api/v1/search/`) legge la soglia della sua lista a catalogo
  (`soglia_ricerca`), ma sotto soglia risponde 400 `E_SEARCH_VALIDATION` di
  `require_min_search_length`.
* I **lookup con ricerca obbligata** (risorse umane, articoli) usano la soglia di progetto
  `RICERCA_MIN_CARATTERI` (3, `apps/core/db/_helpers.py`), con lo stesso 400. Il lookup generico
  dei codici non ha soglia.
* Vedi [Policy ricerca e paginazione](/dev/Policy-ricerca-e-paginazione(API-DB)).

### ⭐ Capability di riga — come viaggia il motivo di un'azione spenta

> La regola non nasce qui: sta in [linee-guida-sql §12](/linee-guida-sql) per chi la produce e
> in [frontend-standards](frontend/frontend-standards.md) per chi la rende. Qui c'è la faccia
> di mezzo, **il trasporto**: una regola scritta su due lati di tre si perde nel mezzo.

**Permesso ⇒ nascondi. Stato ⇒ disabilita col motivo.** La risposta porta quindi **due
cose**: se dice solo «non si può», il client ha un pulsante grigio che non spiega niente,
indistinguibile da un bug.

| Ruolo del campo | Tipo | Cosa porta |
| --- | --- | --- |
| il flag | bool | `false` = azione **da disabilitare**, non da nascondere |
| il motivo | string \| null | codice **macchina** del primo motivo; `null` = ammesso |
| la chiave | string \| null | **chiave i18n** del tooltip |

⚠️ **Sui NOMI non c'è una forma unica.** Le famiglie in servizio:

| Superficie | Flag | Motivo | Chiave i18n |
| --- | --- | --- | --- |
| dettaglio documento | `can_push_commessa` | `can_push_commessa_reason` | `can_push_commessa_reason_key` |
| riga `sveglie[]` del dettaglio processo | `can_esegui_ora` | `can_esegui_ora_reason` | `can_esegui_ora_reason_key` (+ `can_esegui_ora_dettaglio`, i parametri con nome della frase) |
| documento interno di magazzino | `can_registra` | `can_registra_reason` | `can_registra_reason_key` |
| riga mapping billing account | `can_remove` | `rimozione_blocco_reason` | `rimozione_blocco_reason_key` |
| righe reso · coda accrediti | — | `annullo_blocco_codice` · `blocco_codice` | — |
| riga del piano d'inventario | — (`esito = NON_POSTABILE`) | `posting_blocco_reason` | `posting_blocco_reason_key` |
| dettaglio operatore (amm. software) | `can_invite` · `can_disable` · `can_demote_super_admin` · `can_set_valido_al` | `invite_reason` · `disable_reason` · `demote_reason` · `valido_al_reason` | `invite_reason_key` · `disable_reason_key` · `demote_reason_key` · `valido_al_reason_key` |

* ⭐ Le prime tre sono **terne coerenti**: motivo e chiave si ricavano dal nome del flag, e il
  client le legge con un solo prefisso (`bloccoAttivo(riga, 'can_esegui_ora',
  'can_esegui_ora')`).
* Il mapping billing account ha il motivo che non discende dal flag; reso e coda accrediti non
  hanno flag e portano due nomi diversi per la stessa cosa su due superfici; il piano
  d'inventario non ha flag perché l'esito della riga lo è già, e nomina il verbo che blocca
  (`posting_`); il dettaglio operatore ha la coppia col solo verbo, letta con `bloccoMotivo` e il
  prefisso del verbo (`motivoBloccoRiga(t, te, dettaglio, 'invite')`).
* ⚠️ Il predicato di «Esegui ora» sta in **Python** (`avvio_manuale.motivi_esegui_ora`) perché
  la whitelist è del deploy e il database non conosce le unit; la regola del trasporto vale
  uguale: lo stesso predicato serve capability, endpoint e handler.
* Un'azione di riga nuova si registra in `config.azioni_riga` (lookup `GET
  /core/lookup/azioni-riga/`): il BB frontend `useAzioneRiga` ne legge quali colonne della riga
  portano il motivo.

⇒ Ciò che vale in **tutte** è la proprietà, non il template: il nome dice **quale verbo**
blocca, e motivo e chiave viaggiano **in coppia**. Un `blocco_reason` generico su una riga che
ha due azioni bloccabili le confonde al primo che si aggiunge (linee-guida-sql §12.5.4).
⛔ Unificare i nomi è una decisione non presa, e non si prende di straforo rinominando: si segue
la famiglia della superficie su cui si lavora invece di coniarne una nuova.

⛔ **Il testo del motivo non viaggia mai nel payload.** Va la chiave: il messaggio è
multilingua e vive nei `locales`. Il client usa la chiave con un ripiego sul codice
(`labelOrCode`): chiave mancante ⇒ si vede il codice macchina, non un tooltip vuoto.

⛔ **Il backend TRASPORTA, non deduce.** Il flag si deriva dal motivo (`reason is None`), e il
motivo lo produce la **stessa** funzione che il database usa per rifiutare,
`script.fn_check_<azione>`, chiamata sia dalla madre che solleva l'errore sia dalla query di
lista. Così tooltip e rifiuto non possono divergere. Ricalcolare la condizione in Python è la
forma in cui i due si sfilano in silenzio.

⚠️ **E l'errore resta**: la capability è cosa si *propone*, il guard è cosa si *ammette*. Un
client che non legge la capability prende il 409.

**Due forme, non intercambiabili:**

| | Azione di **documento** | Azione **per riga** |
| --- | --- | --- |
| dove sta | blob `capabilities` nel **dettaglio** | **colonne della riga** di lista |
| esempio | `fn_available_actions_preventivo` | `can_remove` + `rimozione_blocco_reason` su `…/billing-account/` |

⛔ Una capability di dettaglio **non** risponde per una riga: il blob non sa niente delle righe.

⭐ **Prima di dichiarare fatta una capability, si verifica che il client la LEGGA.** Un campo
dichiarato e mai letto sembra presidiato e non presidia niente. Il cancello è
`npm run guard:capability` (`frontend/scripts/check-capability-contratto.mjs`): confronta ogni
campo letto da un blob `capabilities.*` con le chiavi che le `script.fn_available_actions_*` (e
`fn_capability_promo_articolo`) emettono, prese dalla **doc auto-generata**, compresi i nomi
passati al BB (`flag('can_x')`, `editFlag`). Conta anche le **letture piatte**: una chiave di
primo livello del blob letta fuori da `capabilities` è rossa, salvo gli omonimi dichiarati col
motivo in `frontend/scripts/capability-letture-piatte.json`, un registro che può solo calare.

### ⛔ Il blob sta SOTTO `capabilities`, non fuso nel dettaglio

> Una capability di documento viaggia in una chiave sua, `detail.capabilities.can_x`, e
> **non** si fonde nel dettaglio.

**Perché, sul modello.** Il dettaglio dice **com'è fatto** il documento; la capability dice
**che cosa ci si può fare adesso**. Sono due cose con due autori: le colonne e una funzione che
legge lo stato e i guard. Fonderle perde l'origine.

* ⛔ **il merge nasconde le collisioni**: il giorno in cui una testata ha una colonna che si
  chiama come un campo del blob, uno dei due vince in silenzio;
* ⛔ **il piatto invita a scriverci dentro**: un service che *arricchisce* il blob in Python
  prima di fonderlo sovrascrive campi che il database ha deciso, e «il backend trasporta, non
  deduce» è infranto;
* ⛔ **il piatto non è presidiabile**: `detail.can_x` è indistinguibile da un campo del
  dettaglio, e nessuna analisi statica può dire se è un nome che il database emette.

Le regole:

* ✅ **Il frontend legge da un posto solo**: `useEntityCapabilities` è il BB che unifica la
  lettura; motivi, chiavi i18n e sotto-oggetti si leggono dal suo `capabilities`, mai da
  `detail.x`.
* ⚠️ **La chiave c'è sempre**: un dettaglio che ripiega quando la capability fallisce (offerte,
  lotto) consegna `capabilities: {}`, non la omette. La forma non dipende dall'esito, e il
  client cade spento (fail-closed).
* ⛔ **Si trasporta tutto il blob, sotto-oggetti compresi.** Il blob ha chiavi di primo livello
  che non sembrano capability, `pdf` (`{mode, allow_allegati}`), `stato_info_key`,
  `stato_temporale`, `min_valido_*`, e sono quelle che si dimenticano. Le chiavi di primo
  livello si leggono dal `RETURN jsonb_build_object(...)` della funzione nella doc
  auto-generata.

---

## Endpoint PATCH (aggiornamento parziale)

Si usa quando un'entità ammette la modifica di campi specifici senza che sia un'azione di
dominio distinta (aggiornare descrizione o scadenza di una pratica).

⛔ **Una PATCH senza campi è un 400, in ogni dominio.** Il service la rifiuta col BB
`PayloadValidator.require_campi_da_aggiornare` sui campi **già estratti** (dopo whitelist e
normalizzazione), prima di scrivere. Senza, lo stesso corpo `{}` risponderebbe un 404 su un
record che esiste (l'UPDATE vuoto tocca zero righe) o un 200 senza scrivere. Presidio:
`apps/core/tests/test_patch_vuota_e_400.py`.

⭐ **Una chiave presente si scrive, anche `null`; una chiave assente non si tocca.** `null` su
un campo nullable lo svuota; su un campo NOT NULL (un flag, una descrizione obbligatoria) è un
400, mai «spegni» o «lascia com'è».

* ⛔ Niente `dynamic_update` (None = «non toccare») per una PATCH che riceve il `null` dal
  client: renderebbe impossibile svuotare un campo.
* La lettura per presenza ha un BB, **`PayloadValidator.campi_per_presenza`** (testi
  nullable/NOT NULL con `max_len`, maiuscoli, id nullable o obbligatori, flag NOT NULL, lettori
  di dominio per le altre forme; chiave fuori contratto e PATCH vuota sono 400 dentro il BB):
  non si riscrive a mano.

### Quando usare `handle_post_json` vs `request.data`

| Metodo | Protocollo | Motivo |
| --- | --- | --- |
| **POST** (create, azioni) | `handle_post_json` | Corpo come oggetto, idempotenza (presenza della key e modalità forte), envelope uniforme |
| **PATCH/PUT/DELETE** che chiedono la **modalità forte** | `handle_post_json(require_idempotency_key=True)` | Gesti da non ripetere: cancellazione di un fondo, di una riga di distinta, di una credenziale; le preferenze lista e dashboard |
| **PATCH/PUT**, tutte le altre | `corpo_oggetto(request)` | Una riga, nessun wrapper: errori dal service e dal middleware |

⭐ **Il criterio non è il verbo ma il bisogno di modalità forte.** `corpo_oggetto` e
`handle_post_json` leggono tutti e due `request.data` e applicano la stessa regola
(`oggetto_json`), quindi per una PATCH senza modalità forte il wrapper non compra niente.
Presidio: `core/tests/api/test_corpo_oggetto.py` (`DialettoPatchPutTests`), che segnala ogni
`patch`/`put` che chiama `handle_post_json` senza `require_idempotency_key=True`.

⛔ **Mai `request.data` grezzo.** Il JSON valido non è per forza un oggetto: con una lista
`request.data` è quella lista, il primo `.get()` è un 500 e `dict(request.data)` su una lista
di coppie la trasforma in un oggetto in silenzio. `corpo_oggetto` (in `payload_validators`)
risponde 400 `E_VALIDATION_INPUT` nell'envelope, anche per il JSON illeggibile. Non si ripiega
su `{}`: eseguirebbe la richiesta coi default.

La view resta di una riga (esempio A4): l'error handling lo garantiscono il service
(`ServiceError`) e il middleware (`ApiExceptionMiddleware`).

---

## Envelope risposte

### Successo

```text
{
  "data": { ... },
  "meta": { "request_id": "uuid-..." }
}
```

Lo genera `success_response()` di `apps.core.api.success_responses`. Il `data` di una
**lista** ha una forma sola, `{count, results}` (§Paginazione).

### Errore

```text
{
  "error": {
    "code": "E_PIPELINE_VALIDATION",
    "message": "Tipo documento fiscale non valido.",
    "detail": "tipo_doc_fiscale_id=42 non trovato",
    "retryable": false,
    "ui_action": "highlight_form_fields",
    "fields": ["tipo_doc_fiscale_id"],
    "targets": [{ "type": "FATTURA", "id": "820" }],
    "hint": "..."
  },
  "meta": { "request_id": "uuid-..." }
}
```

| Campo | Sempre | Note |
| --- | --- | --- |
| `code` | sì | Codice strutturato (`E_PRATICA_NOT_FOUND`) |
| `message` | sì | Messaggio per l'utente finale. Su un codice di classe `TECNICO` e sui ripieghi generici è la frase di ripiego del catalogo (sotto) |
| `detail` | no | Dettaglio aggiuntivo. Su un `TECNICO` e sui ripieghi generici è il rimando al `request_id`: il dettaglio vero sta nel log. Su una violazione di vincolo il testo di PostgreSQL non esce (`_detail_di_dominio`): `message` e `fields` bastano |
| `technical_message` | no | Solo con `DJANGO_API_EXPOSE_TECHNICAL_DETAILS=1` (mai in produzione) |
| `retryable` | no | `true` se il client può riprovare la stessa richiesta |
| `ui_action` | sì | Come dovrebbe reagire la pagina (§Cosa cambia davvero lo status, lato client) |
| `fields` | no | I **nomi** dei campi del form da correggere (`["partita_iva"]`) |
| `targets` | no | **Su quale cosa**: `[{type, id}]`, al massimo cinque |
| `hint` | no | L'**azione suggerita**: cosa può fare l'operatore adesso. Mai sui ripieghi generici |

Gli errori nascono da:

* `ServiceError`: errori di dominio, sollevati dai service;
* `ErrorManager.require(condizione, code=..., message=...)`: guard con errore strutturato;
* `exception_to_error_response(exc)`: il ripiego nel middleware `ApiExceptionMiddleware`.

#### `fields` — quale campo correggere

È l'informazione senza la quale `ui_action: highlight_form_fields` non è azionabile. Arriva da
due strade:

| Origine | Contratto |
| --- | --- |
| errori nati in **Python** | `context={"field": <nome>}` nel `ServiceError` (o `fields=`) |
| errori nati in **PL/pgSQL** | `RAISE … USING COLUMN = '<colonna>'` → `diag.column_name`; `script.fn_log_and_raise_error` lo valorizza dalla chiave `campo` o `parametro` del context |
| **violazione NOT NULL** (23502) | `column_name` lo valorizza PostgreSQL da solo |

* ⚠️ **Escono solo i nomi, e solo dalla chiave `field`.** Il `context` è una borsa diagnostica
  per `dbops.error_log`: contiene anche `lotto_id`, `contratto_id`, `order_dir`, che non sono
  campi di un form. E il **valore** non esce mai: è il dato che l'operatore ha appena scritto.
* ⚠️ Sul `COLUMN` non c'è il guard sullo SQLSTATE che protegge la lettura del `CONSTRAINT`, e
  l'asimmetria è voluta: `column_name` contiene sempre e solo un nome di colonna.
* ⭐ **La promessa e il canale sono presidiati insieme.** `ui_action = highlight_form_fields` è
  una promessa e `fields` è ciò che la mantiene. `apps/core/tests/test_ui_action_e_canale_campi.py`
  (opt-in `ZEROERP_TEST_DB_E2E=1`) incrocia il catalogo con i siti Python (AST) e con
  `dbops.vw_punti_canale_campo` per i siti PL/pgSQL: ogni codice `highlight_form_fields` ha
  **almeno un** sito che valorizza il canale, salvo esenzione motivata nel test.
* ⚠️ Vale anche il verso opposto: `highlight_form_fields` promette un input **nella pagina in
  cui l'operatore si trova**. Un id dall'URL, una query string, un header non lo sono: lì la
  promessa è sbagliata, e l'override si toglie.

#### `targets` — a quale altra cosa andare

`fields` dice quale campo correggere **dentro la pagina**; `targets` dice a quale **altra
cosa** andare, e fa disegnare un gesto («Apri la fattura 820»).

* Forma: array di `{type, id}`, al massimo cinque. `type` è un codice di `config.tipi_entita`
  (`FATTURA`, `COMMESSA`, `LOTTO`…), **mai** un nome di tabella: il catalogo dei messaggi serve
  anche l'area clienti, e lì un nome di tabella sarebbe ricognizione regalata.
* ⚠️ **È un'offerta, non una promessa.** Il bersaglio può puntare a qualcosa che chi legge non
  può aprire (permessi, perimetro, record cancellato): il messaggio si mostra, il pulsante no.
  Il frontend scarta da sé i bersagli irraggiungibili (`azioniDaBersagli`).
* ⛔ **Mai su un codice `TECNICO`**: su un 500 non c'è un gesto da offrire, e `_apply_policy` lo
  toglie anche se il database ce l'ha messo.

#### `hint` — la soluzione del catalogo

È la `soluzione` che il team DB scrive a catalogo per ogni codice, consegnata da PostgreSQL come
`HINT` dell'eccezione. Viaggia strutturata fino all'envelope, e il frontend la rende **sotto il
messaggio**: `useApiHandler` la estrae (`soluzione`) e la passa al toast, nel `detail` di
PrimeVue. I componenti che usano `execute` non scrivono niente.

* ⛔ **Sui ripieghi generici il suggerimento NON esce.** `_apply_policy` lo toglie su
  `E_DATABASE`, `E_DATABASE_RETRYABLE` ed `E_GENERICO` (`ErrorTranslator.is_generic_code`), i
  codici che il backend assegna quando l'errore arriva senza un codice di dominio: lì il canale
  `HINT` porta ciò che PostgreSQL scrive per lo sviluppatore, in inglese. Per la stessa ragione
  su quei tre non escono nemmeno `message` e `detail` (`ErrorTranslator.hides_text`): il
  conflitto ritentabile resta un 409 da riprovare, con la frase di ripiego, e il testo di
  PostgreSQL resta nel log.
* ⛔ **L'hint si legge solo su `P0001`**, nel BB `diagnostica_db`: è lo stesso patto del
  `CONSTRAINT`. Un errore di PostgreSQL che un service traduce in un codice di dominio (il
  `fallback_code` di `translate_db_errors` o di `ErrorManager.raise_from_database_error`) non è
  più `E_DATABASE`, e senza quel guard porterebbe a video la frase per lo sviluppatore. Test:
  `test_error_translator_soluzione.py`.
* Senza `hint`, il frontend ha una soluzione di ripiego per un **comportamento**, mai per un
  codice: oggi per `show_retry_dialog` («riprova fra poco»).

#### Su un codice di classe `TECNICO` il dettaglio NON esce

`ErrorTranslator.is_technical_code` legge la classe del catalogo (`config.codici_errore.classe`),
non un elenco di codici:

* il `detail` diventa il rimando al `request_id` (`_sanitize_public_detail`);
* il `message` è la frase di ripiego del catalogo (`error_messages_fallback.py`), che è quindi
  **la sola** che l'operatore legge, anche quando il DB ne ha scritta una coi valori (quella va
  nel log). Il ripiego senza segnaposto c'è per ogni codice vivo: lo presidia
  `test_ogni_codice_vivo_ha_un_messaggio_di_ripiego` (`test_error_policies_classi.py`);
* `exception_to_error_response` scrive una riga **ERROR con lo stack**;
* con `API_EXPOSE_TECHNICAL_DETAILS` acceso (debug) il dettaglio vero esce in
  `technical_message`;
* un codice non registrato non è tecnico: un `E_*` appena seminato ripiega a 400 col messaggio
  del DB.

⚠️ **Le regole sono diverse per ciascun campo.** Su un `TECNICO` registrato il dettaglio è
mascherato e il bersaglio non esce, ma la soluzione sì: «segnalare al supporto citando il
request_id» è ciò che chi legge può fare. La differenza è scritta nei test
(`test_error_translator_soluzione.py`, `test_errore_tecnico_per_classe.py`).

### 🔴 I cinque punti di traduzione, e perché contano

Un errore sollevato da `script.fn_log_and_raise_error` porta codice, campo, bersaglio, causa e
soluzione. Poi qualcuno lo traduce in `ServiceError`, **e la traduzione decide cosa
sopravvive**. I punti sono cinque, più un appiattimento che non produce un envelope:

| | Dove | Cosa fa col codice |
| --- | --- | --- |
| 1 | `ErrorTranslator._from_database_error`, il `DatabaseError` **nudo** al middleware | lo usa come `ApiError.code` (→ classe → status) |
| 2 | `payload_helpers.translate_db_errors` | lo usa al posto del `fallback_code` di dominio |
| 3 | `ErrorManager.raise_from_database_error` | lo usa **sempre**, con la frase del DB (`message_primary`); i `known_markers` e il `message` del chiamante restano il ripiego dei soli `RAISE` diretti senza campo |
| 4 | `pipeline_step_executor._run_per_fattura_task` | codice, `hint`, `fields` e bersagli da `diagnostica_db` |
| 5 | `pratiche_service._raise_known_db_error` | lo accetta se dichiarato dal dominio, con la frase del DB; un codice non dichiarato è rilanciato nudo e lo traduce il punto 1 |
| — | `pipeline_runner._drive_lotto_until_done` → `errore` del payload | ⚠️ non è un envelope: §Il runner risponde 200 |

* ➡️ **La lettura è UNA**: il BB `diagnostica_db(exc)` di `apps/core/services/db_error_fields.py`
  ritorna codice, messaggio, causa, soluzione, campo e bersagli in un colpo (il dettaglio nel
  docstring di `DiagnosticaDb`). I cinque punti la usano, e `ServiceError` porta `fields` e
  `targets` fino all'envelope.
* ⚠️ **Il BB unifica la lettura, non il trasporto**: che il valore arrivi all'envelope resta
  scritto in ciascun punto, ed è presidiato da `apps/core/tests/services/test_db_error_target.py`,
  che ha **un test per punto**. L'elenco si rilegge, non si dà per completo: un punto di
  traduzione nuovo vuole il suo test.

### ⚠️ Il runner risponde 200 anche quando fallisce

Gli endpoint di pipeline (`run_lotto_pipeline_until_done`, `numera_lotto`) rispondono **200
anche quando la catena si ferma per errore**: il fallimento è un campo del payload,
`motivo_stop` più `errore`, perché la catena può aver eseguito qualche step prima di fermarsi e
quel lavoro va raccontato.

```text
{ "data": { "motivo_stop": "ERRORE",
            "errore": { "code": "...", "message": "...", "detail": "...",
                        "hint": "...", "fields": [...], "targets": [...] } } }
```

* ⛔ **Chi legge guarda `motivo_stop`**: un 200 non è un successo.
* ⭐ **I nomi dentro `errore` sono quelli dell'envelope**, e così le **regole**: `hint` e
  `targets` si prendono da `ErrorTranslator.to_api_error(exc)`, la sede unica di quelle
  decisioni (niente bersaglio su un guasto, niente `HINT` grezzo). Presidio:
  `test_il_blob_di_errore_applica_le_politiche_dell_envelope`.
* ⚠️ **`message` e `detail` restano quelli grezzi dell'eccezione**, di proposito: il blob
  alimenta il pannello di diagnostica di un lotto, dove il testo del database è l'informazione
  utile.

Lo stesso vale per i verbi con **esito parziale per riga** (`run_fan_out`, un savepoint per
riga): rispondono 200 con `esito` e `falliti[]`, e ogni fallita porta il suo errore intero,
`ui_action` compresa. Chi consuma guarda `esito`, non lo status.

---

## Schema OpenAPI

Ogni endpoint dichiara il proprio schema con `@extend_schema` di drf-spectacular (esempio A5),
su ogni metodo HTTP pubblico, con `request` (se il metodo ha un corpo) **e** `responses`. Lo
schema resta vicino all'implementazione.

* Lo schema del **corpo** di una scrittura si legge dal contratto del service con
  `schema_da_contratto` (chiavi ammesse + dizionario dei tipi del dominio): una chiave senza
  tipo è un errore all'import. `inline_serializer` resta per le risposte e per i corpi che non
  hanno un contratto. I serializer sono **inline**, non in file separati.
* Senza `request` o `responses` drf-spectacular non trova il serializer (`W002`) e l'endpoint
  esce vuoto. Lista e dettaglio (`/x/`, `/x/{id}/`) avrebbero lo stesso `operationId` (`W001`):
  li separa l'hook `nomi_lista_dettaglio` (`apps/core/api/openapi_extensions.py`) in `x_list` /
  `x_retrieve`; le altre collisioni vogliono `operation_id=` esplicito.
* Presidio: `apps/core/tests/test_schema_openapi_registro.py`, registro a cricchetto
  `openapi_schema.baseline.json`, rosso su una view o un `operationId` nuovi e su una voce sanata
  e non tolta. ⚠️ Il `W002` è **per view**: una view ancora nel registro non è protetta sugli
  altri metodi.

Endpoint dello schema:

* `GET /api/schema/`: specifica OpenAPI 3.0 (JSON/YAML);
* `GET /api/docs/`: Swagger UI.

Sono anonime (`AllowAny`: non c'è un token da esibire) e per questo esistono **solo** con
`API_DOCS_ENABLED` (env `DJANGO_API_DOCS_ENABLED`, default = `DEBUG`): altrove rispondono
**404**, non 403. Il cancello è a ogni richiesta (`apps/core/api/api_docs_gate.py`), presidiato
da `apps/core/tests/api/test_superficie_pubblica.py` insieme all'assenza dell'admin Django
(`/admin/` → 404, `/` → 404).

---

## Routing

### Versioning

Tutte le API stanno sotto `/api/v1/*`. Non esistono route legacy né interruttori per
riaccenderle.

### Namespace per tipo di utente (multi-face auth)

| Namespace | Base view | Chi accede |
| --- | --- | --- |
| `/api/v1/<dominio>/` | `DomainAPIView` / `AdminAPIView` | Operatori interni (veste `OPERATORE`) |
| `/api/v1/portale/` | `PortaleAPIView` | Clienti (veste `CLIENTE`, per azienda) e fornitori (`FORNITORE_PORTALE`) |
| `/api/v1/shop/` | `ShopAPIView` | Il negozio online: oggi le sole rotte anonime (attivazione dei link già emessi); nessuna veste autenticata |

Sotto `/api/v1/portale/` c'è il negozio dell'area clienti, la prima API di dominio del portale. Vedi
[architettura multi-face auth](/guide/architettura-multi-face-auth) e il lavoro
aperto in `work-in-progress/`: `brief-negozio-area-clienti.md` (il negozio),
`analisi-modello-area-clienti.md` §11 (le fatture del cliente),
`analisi-simmetria-acquisti-vendite.md` §11-bis (il fornitore).

### Endpoint attivi

L'inventario completo sta nello schema OpenAPI (`/api/docs/`, dove `API_DOCS_ENABLED` è acceso)
e nelle pagine `manual/` di ogni dominio. ⛔ **Una rotta senza pagina è un rosso in CI**
(`core/tests/test_copertura_doc_api_cancello.py`, che vuole a zero anche i path fantasma);
l'elenco lo dà `./manage-env.sh copertura_doc_api --dettaglio`.

Le regole di un dominio stanno nella sua pagina, non qui: questa tabella dice dove cercarle.

| Dominio | Pagine |
| --- | --- |
| **Pratiche** | [agenda](/backend/pratiche/manual/api_agenda) · [coda lavoro](/backend/pratiche/manual/api_coda_lavoro) · [competenze flussi](/backend/pratiche/manual/api_competenze_flussi) · [definizioni workflow](/backend/pratiche/manual/api_definizioni_workflow) · [lista flussi](/backend/pratiche/manual/api_flussi_list) · [assegnazione flusso](/backend/pratiche/manual/api_flusso_assegnazione) · [canali flusso](/backend/pratiche/manual/api_flusso_canali) · [dettaglio flusso](/backend/pratiche/manual/api_flusso_detail) · [prerequisiti flusso](/backend/pratiche/manual/api_flusso_prerequisiti) · [riattiva flusso](/backend/pratiche/manual/api_flusso_riattiva) · [sospendi flusso](/backend/pratiche/manual/api_flusso_sospendi) · [stato flusso](/backend/pratiche/manual/api_flusso_stato) · [formule tempo](/backend/pratiche/manual/api_formule_tempo) · [genera pratica](/backend/pratiche/manual/api_genera_pratica) · [operatori reparto](/backend/pratiche/manual/api_operatori_reparto) · [percorso](/backend/pratiche/manual/api_percorso) · [assegnazione pratica](/backend/pratiche/manual/api_pratica_assegnazione) · [calcoli tempo](/backend/pratiche/manual/api_pratica_calcoli_tempo) · [dettaglio pratica](/backend/pratiche/manual/api_pratica_detail) · [giornale pratica](/backend/pratiche/manual/api_pratica_giornale) · [riattiva pratica](/backend/pratiche/manual/api_pratica_riattiva) · [sospendi pratica](/backend/pratiche/manual/api_pratica_sospendi) · [sospensioni](/backend/pratiche/manual/api_pratica_sospensioni) · [stato pratica](/backend/pratiche/manual/api_pratica_stato) · [allegati](/backend/pratiche/manual/api_pratiche_allegati) · [pratiche generate](/backend/pratiche/manual/api_pratiche_generate) · [lista pratiche](/backend/pratiche/manual/api_pratiche_list) · [note](/backend/pratiche/manual/api_pratiche_note) · [prendi in carico](/backend/pratiche/manual/api_prendi_in_carico) · [regole generazione](/backend/pratiche/manual/api_regole_generazione) |
| **Amm. software** | [amministrazione software](/backend/amm-software/manual/api_amm_software): operatori, area Accessi (`accessi/altri/`, `accessi/sistema/`, le azioni della credenziale), processi e presidi · [error log](/backend/amm-software/manual/api_error_log): la consultazione di `dbops.error_log` per i tecnici |
| **Anagrafiche** | [soggetti](/backend/anagrafiche/manual/api_soggetti) · [clienti](/backend/anagrafiche/manual/api_clienti) · [indirizzi](/backend/anagrafiche/manual/api_indirizzi) · [indirizzi ruolo](/backend/anagrafiche/manual/api_indirizzi_ruolo) · [contatti ruolo](/backend/anagrafiche/manual/api_contatti_ruolo) · [conti bancari ruolo](/backend/anagrafiche/manual/api_conti_bancari_ruolo) · [conti bancari soggetto](/backend/anagrafiche/manual/api_conti_bancari_soggetto) · [geo e config](/backend/anagrafiche/manual/api_geo_config) · [fornitori](/backend/anagrafiche/manual/api_fornitori) · [vettori](/backend/anagrafiche/manual/api_vettori) · [reseller](/backend/anagrafiche/manual/api_resellers) · [categorie clienti](/backend/anagrafiche/manual/api_categorie_clienti) · [listini delle categorie](/backend/anagrafiche/manual/api_categorie_clienti_listini) · [emittenti fiscali](/backend/anagrafiche/manual/api_emittenti_fiscali) · [lookup risorse umane](/backend/anagrafiche/manual/api_risorse_umane_lookup) · [titoli IVA](/backend/anagrafiche/manual/api_titoli_iva_soggetto) · [iscrizione da sé](/backend/anagrafiche/manual/api_iscrizione) (anonima) · [coda delle iscrizioni](/backend/anagrafiche/manual/api_iscrizioni_operatore) |
| **Config** | [utilities e tipi ruolo](/backend/config/manual/api_utilities_tipi_ruolo) · [utility e tipi di listino](/backend/config/manual/api_utilities_tipi_listino) · [tipi ruolo e tipi indirizzo](/backend/config/manual/api_tipi_ruolo_tipi_indirizzo) |
| **Catalogo** | [articoli](/backend/catalogo/manual/api_catalogo): CRUD, UoM operative, distinte base, note, approvvigionamento |
| **Accesso e sessione** | [token multi-veste](/backend/core/manual/api_multi_veste_token) · [audit delle view di auth](/backend/core/manual/auth_views_audit) · [profilo](/backend/core/manual/api_user_profile) · [cambio password](/backend/core/manual/api_token_cambio_password) · [reset password](/backend/core/manual/api_password_reset) · [invito operatore](/backend/core/manual/api_invito_operatore) · [invito e attivazione portale e shop](/backend/core/manual/api_invito_portale_shop) · [logout](/backend/core/manual/api_logout) · [secondo fattore](/backend/core/manual/api_secondo_fattore) · [sessioni attive](/backend/core/manual/api_sessioni_attive) |
| **Core** | [ricerca universale](/backend/core/manual/api_search_universale) · [email](/backend/core/manual/api_email) · [parametri](/backend/core/manual/api_parameter_settings) · [lookup codici](/backend/core/manual/api_lookup_codici) · [lookup dedicati](/backend/core/manual/api_lookup_dedicati) · [lookup tipi di entità](/backend/core/manual/api_tipi_entita_lookup) · [lookup azioni di riga](/backend/core/manual/api_azioni_riga_lookup) · [gestione code](/backend/core/manual/api_gestione_code) · [sveglie dei processi](/backend/core/manual/sveglie_processi) |
| **Vendite — prezzi e configurazione** | [preventivi](/backend/vendite/manual/api_preventivi) · [listini](/backend/vendite/manual/api_listini) · [contratti](/backend/vendite/manual/api_contratti) · [promo articoli](/backend/vendite/manual/api_promo_articoli) · [pricing](/backend/vendite/manual/api_pricing) · [approvazioni prezzo](/backend/vendite/manual/api_approvazioni_prezzo) · [lookup](/backend/vendite/manual/api_vendite_lookups) · [default dei form](/backend/vendite/manual/api_vendite_form_defaults) · [registri di numerazione](/backend/vendite/manual/api_registri_numerazione) · [famiglie di documento](/backend/vendite/manual/api_famiglie_documento) |
| **Vendite — ciclo attivo** | [offerte](/backend/vendite/manual/api_offerte) · [ordini](/backend/vendite/manual/api_ordini) · [DDT](/backend/vendite/manual/api_ddt) · [resi](/backend/vendite/manual/api_resi) · [situazione merce](/backend/vendite/manual/api_situazione_merce) · [passaggi fra documenti](/backend/vendite/manual/api_lineage_passaggi) |
| **Vendite — commesse** | [stato e testata](/backend/vendite/manual/api_commessa_stato) · [attività](/backend/vendite/manual/api_commessa_attivita) · [prezzi](/backend/vendite/manual/api_commesse_pricing) · [oneri](/backend/vendite/manual/api_commessa_oneri) · [riporta da emettere](/backend/vendite/manual/api_riporta_da_emettere) |
| **Vendite — fatture e fatturazione** | [lista fatture](/backend/vendite/manual/api_fatture_list) · [dettaglio fattura](/backend/vendite/manual/api_fattura_dettaglio) · [correzione di una fattura](/backend/vendite/manual/api_correzione_fattura) · [dichiara inviata](/backend/vendite/manual/api_dichiara_inviata) · [giornale fattura](/backend/vendite/manual/api_fattura_giornale) · [legami fattura](/backend/vendite/manual/api_fattura_legami) · [lista lotti](/backend/vendite/manual/api_lotti_list) · [documenti presi in carico dal lotto](/backend/vendite/manual/api_lotto_gruppi_list) · [pipeline del lotto](/backend/vendite/manual/api_run_lotto_pipeline) · [cockpit fatturazione](/backend/vendite/manual/api_fatturazione) · [fondi fattura](/backend/vendite/manual/api_fondi_fattura) |
| **Vendite — giornali e cruscotti** | [giornale trasversale](/backend/vendite/manual/api_giornale) · [situazione aperta](/backend/vendite/manual/api_dashboard_aperto) · [competenza](/backend/vendite/manual/api_dashboard_competenza) · [backlog](/backend/vendite/manual/api_dashboard_backlog) |
| **Pagamenti** | [incassi](/backend/pagamenti/manual/api_pagamenti): distinte, registrazione, abbinamento, code, rate e saldi, sistemazioni, canali di incasso · [PSP](/backend/pagamenti/manual/api_psp) |
| **Magazzino** | [anagrafiche di magazzino](/backend/magazzino/manual/api_anagrafiche_magazzino): magazzini, ubicazioni, lotti · [documento interno e consultazione](/backend/magazzino/manual/api_magazzino): inventari, rettifiche, disponibilità, movimenti |
| **Documenti** | [template e versioni](/backend/documenti/manual/api_documenti_templates) · [documenti per sorgente](/backend/documenti/manual/api_documenti_per_sorgente) · [helper per sorgente](/backend/documenti/manual/api_documenti_helpers) · [ristampa fedele](/backend/documenti/manual/api_ristampa_fedele) |
| **Portale** | [il negozio dell'area clienti](/backend/portale/manual/api_negozio): catalogo, carrello, conferma, ordini del cliente, immagini e PDF · [le fatture dell'area clienti](/backend/portale/manual/api_fatture): totali, elenco, dettaglio, PDF, mail su richiesta |
| **Negozio** | [il negozio, lato operatore](/backend/shop/manual/api_negozio_operatore): vetrina, categorie, richieste di prezzo |
| **UI** | [liste configurabili](/backend/ui/manual/api_ui_liste) (anche `GET /ui/misure-pagina/`) · [dashboard](/backend/ui/manual/api_ui_dashboard) · [export liste](/backend/ui/manual/api_export_liste) · [personalizzazioni (admin)](/backend/ui/manual/api_ui_admin_personalizzazioni) |
| **Assistente AI** | [domanda](/backend/ai-assistant/manual/api_ai_query) · [stato](/backend/ai-assistant/manual/api_ai_status) · [registro dei tool](/backend/ai-assistant/manual/ai_tool_registry). ⛔ Rotte montate solo con `AI_ENABLED=1` |

Tre regole trasversali che stanno qui perché valgono per molti domini:

* ⭐ **La view `…/export/` dichiara LO STESSO `lista_codice` della lista accanto**, nella forma
  che non diverge: `lista_codice = ApiLista.lista_codice`. Lo pretende
  `apps/core/tests/test_export_lista_codice_pari.py`, che legge le coppie dalle rotte. Il
  renderer è `ListaExportService` (`apps.ui.services.lista_export_service`), senza SQL dinamico:
  ogni dominio legge col proprio repository (`limit=EXPORT_MAX_ROWS + 1`, tetto 10.000 righe) e
  la coda invariante (formato, guard del limite, colonne dalla configurazione dell'operatore,
  render, `HttpResponse`) sta in `apps.ui.api.export_helpers`
  (`parse_export_format`, `build_export_response`). Errori: `E_UI_EXPORT_LIMIT_EXCEEDED` (422),
  `E_UI_EXPORT_FORMAT_INVALID` (400), `E_UI_EXPORT_FAILED` (500).
* ⭐ **La ricerca libera nel file la dichiara il BB, non la view**: `build_export_response`
  passa al renderer `filtri_export_con_ricerca(request, …)`, che scrive `"Ricerca"` **solo se ha
  filtrato davvero** (dopo lo `strip`, alla soglia della lista). Le view dichiarano solo i
  **propri** filtri. ⚠️ Una lista con colonne `ricercabile_full` applica `search` anche
  nell'export: il file è la lista che l'operatore vede.
* Una lista di **eventi** (giornali, registri, log) non nomina il vocabolario degli eventi e non
  lo filtra: un evento nuovo del DB compare da sé, e il frontend lo risolve con ripiego sul
  codice grezzo.

---

## Autenticazione e autorizzazione

| Aspetto | Dettaglio |
| --- | --- |
| Protocollo | JWT Bearer su tutti gli endpoint `/api/v1/*` |
| Login e refresh | Tre porte (`admin`, `portale`, `shop`), ciascuna con le sue vesti (sotto) |
| Dove sta il refresh | ⛔ **Mai nel corpo**: cookie `HttpOnly` (sotto) |
| Durata | access 10 minuti, tenuto dal frontend solo in memoria; refresh **12 ore dal login**, che i rinnovi non spostano: è la durata della sessione (`SIMPLE_JWT` in `settings.py`, `RefreshDiSessione`) |
| Refresh già ruotato | 401; oltre 10 secondi dalla rotazione **chiude la sessione** (`refresh_riusato`): lo stesso refresh è in due mani |
| Claim JWT propri | `identita_id`, `ruolo_applicativo`, `sid` (id di sessione stabile) |
| Permission class | `ZeroERPPermission`, risoluzione centralizzata |
| Superuser Django | Nessun privilegio: l'amministratore è il `SUPER_ADMIN` |
| `SUPER_ADMIN` | Nessuna scorciatoia: il DB gli dà `TUTTO` sulle aree accese e ogni azione non ritirata |
| Veste spenta | Nessuna identità attiva: niente GUC di veste, niente `SUPER_ADMIN`, il livello d'area nega |
| Azione di processo | Verificata se la view dichiara `<metodo>_permission`, o letta dalla riga del passaggio (`<metodo>_passaggio`) |
| CRUD standard | Livello d'area o d'oggetto (`TUTTO`, `LETTURA`, `BLOCCATO`) |
| Scope emittente | Filtra i dati per emittente fiscale autorizzato (§Scope emittente) |

### Endpoint login/refresh multi-veste

Ogni porta ha il suo login e il suo refresh, e fa entrare solo le sue vesti
(`RUOLI_DELLA_PORTA` di `apps/core/services/auth_constants.py`):

| Login | Refresh | Vesti |
| --- | --- | --- |
| `POST /api/v1/admin/token/` | `POST /api/v1/admin/token/refresh/` | `OPERATORE` |
| `POST /api/v1/portale/token/` | `POST /api/v1/portale/token/refresh/` | `CLIENTE`, `FORNITORE_PORTALE`: quali si offrono lo decide il DB dall'indirizzo della richiesta (`script.fn_vesti_della_porta`) |
| `POST /api/v1/shop/token/` | `POST /api/v1/shop/token/refresh/` | nessuna, finché non è deciso che cosa diventa il negozio |

* Non esiste un login unificato: `/api/v1/auth/token/` non c'è.
* ⭐ **La chiave d'ingresso è della porta**: `admin` vuole `{"username", "password"}`,
  `portale` e `shop` `{"email", "password"}` (email senza maiuscole). Il reset password accetta
  `{"identificativo"}`, nome utente o email.
* Contratto HTTP completo, claim JWT, codici e guard fra porte:
  [api_multi_veste_token](/backend/core/manual/api_multi_veste_token).

#### Il login a due passi (secondo fattore)

Con il secondo fattore **attivo** sulla credenziale, il login risponde 200 **senza** JWT e
senza cookie:

```text
{ "two_factor_required": true, "sfida": "<firmata>", "scade_in_secondi": 300 }
```

* Il secondo passo è `POST /api/v1/{admin|portale|shop}/token/secondo-fattore/` con
  `{"sfida", "codice"}` oppure `{"sfida", "codice_recupero"}`: risponde
  `{"data": {"access", "password_change_required"?, "codici_recupero_rimasti"?}}` e scrive il
  refresh nel cookie.
* Sfida scaduta, di un'altra porta o di un'altra provenienza → 401 `E_TOTP_SFIDA_NON_VALIDA`
  (si riparte dalla password); codice sbagliato → 400 `E_TOTP_CODICE_NON_VALIDO`, che conta come
  una password sbagliata. Il successo sul freno si registra solo al secondo passo.
* La configurazione è della persona, su `/api/v1/auth/secondo-fattore/`: `GET` lo stato,
  `POST registra/` (QR come data URI di un SVG, segreto e codici di recupero **una volta**),
  `conferma/` (`{codice}`), `codici-recupero/` (`{codice}`), `disattiva/` (`{codice}` o
  `{codice_recupero}`).
* Il `SUPER_ADMIN`, su `/api/v1/amm-software/credenziali/<id>/secondo-fattore/`: `GET`,
  `POST obbligo/` (`{valore}`), `POST disattiva/` (`{motivo}`). Il segno del profilo di reparto è
  `richiede_secondo_fattore` nel corpo di `reparti/<uo_id>/profilo/` (assente = invariato).
* ⭐ **Gli obblighi della credenziale** (cambio password, configurazione del secondo fattore) li
  fa rispettare il cancello dentro `JwtAuditAuthentication`: 403 `E_CAMBIO_PASSWORD_RICHIESTO` /
  `E_TOTP_CONFIGURAZIONE_RICHIESTA` su ogni view che non li dichiara in `obblighi_ammessi`.
  `GET /api/v1/core/me/` li pubblica in `obblighi_pendenti`, nell'ordine in cui si chiudono, e il
  frontend porta alla pagina del primo.

### ⛔ Il refresh token viaggia nel cookie, mai nel corpo

Il refresh rinnova la sessione: in `localStorage` o in un corpo JSON lo legge qualunque script
giri nella pagina. Sta in un cookie che il JavaScript non vede, e l'access vive solo nella
memoria del frontend.

| Aspetto | Regola |
| --- | --- |
| Cookie | `zeroerp_refresh`, `HttpOnly`, `SameSite=Strict`, `Path=/api/v1/`, `Secure` fuori da DEBUG, durata = `REFRESH_TOKEN_LIFETIME` |
| Chi lo scrive | login (anche il secondo passo) e refresh delle tre porte, cambio password, cambio emittente attivo: il refresh va nel `Set-Cookie` |
| Chi lo legge | refresh, logout, cambio emittente attivo: dal cookie, il corpo non lo porta |
| Chi lo cancella | il logout, in ogni risposta |
| Anti-CSRF | il refresh è l'unica rotta autenticata dal **solo** cookie, quindi pretende anche `X-Requested-With: XMLHttpRequest` (senza → 403 `E_PERMISSION_DENIED`). Logout e cambio emittente pretendono il Bearer |
| Sede | ⛔ **un** building block, `apps/core/api/refresh_cookie.py`: nome, attributi, lettura, scrittura, cancellazione. Un cookie scritto con un `Path` e cancellato con un altro non si cancella |

⚠️ `Path=/api/v1/` e non il solo endpoint di refresh: il cookie serve anche a logout, cambio
emittente e cambio password, che stanno altrove. Una view nuova che emette o consuma il refresh
passa dal BB, non scrive `set_cookie` a mano.

### Identita utente: `ruolo_applicativo` e `SUPER_ADMIN`

* `ruolo_applicativo` è la categoria dell'identità digitale: `OPERATORE`, `CLIENTE` (per
  azienda), `FORNITORE_PORTALE`, `API_CLIENT`. Una veste spenta tiene il tipo e ha
  `attivo = false`; `DISABILITATO`, `CLIENTE_PORTALE` e `SHOP_CUSTOMER` restano nell'enum come
  voci storiche, e la tabella rifiuta i valori ritirati (`E_RUOLO_APPLICATIVO_RITIRATO`).
* Si legge con `PermissionResolver.get_ruolo_applicativo(user)` (la sola GUC: senza, `None`), che
  risponde per la **sessione**. ⛔ Mai per un altro utente: di un altro si chiede il fatto
  preciso al DB, per esempio `script.fn_has_identita_attiva`.
* `SUPER_ADMIN` è il privilegio d'amministrazione, legato alla singola identità da
  `config.profili_accesso_bindings`. Si legge con `PermissionResolver.is_super_admin(user)`, e il
  frontend legge `is_super_admin`. Nessun punto del backend emette i vecchi `ADMIN`/`OPERATIVO`.

### Propagazione identita' al DB (GUC)

Su ogni richiesta JWT `JwtAuditAuthentication` imposta sei GUC di sessione PostgreSQL, per
audit e RLS:

| GUC | Valore |
| --- | --- |
| `app.jwt_user` | username Django |
| `app.current_user_id` | `auth_user.id` |
| `app.current_identita_id` | `identita_digitali.id` dell'identità attiva |
| `app.ruolo_applicativo` | `OPERATORE`, `CLIENTE`, `FORNITORE_PORTALE`… |
| `app.soggetto_ruolo_id` | `soggetti_ruoli.id` dell'identità |
| `app.current_emittente_id` | `emittenti_fiscali.id` dell'emittente in scope (vuoto se il token non ne dichiara uno) |

* Invariante «tutto o niente»: le GUC d'identità sono popolate insieme o restano stringa vuota.
  Vedi [risorse umane e accessi](/guide/risorse-umane-e-accessi).
* **Reset per richiesta.** `JwtAuditMiddleware` azzera le sei GUC all'**inizio** di ogni
  richiesta `/api/`, prima che l'autenticazione le ripopoli e prima di qualunque query. È
  incondizionato (anche le richieste anonime) e **fail-closed**: se il reset fallisce la
  richiesta non viene servita (500 `E_GUC_RESET_FAILED`). Chiude il passaggio di identità fra
  richieste sulle connessioni persistenti (`CONN_MAX_AGE > 0`, pooling).

**L'audit lo scrive il DB, non il repository.** Sulle tabelle che montano
`script.trgfn_audit_data_user_generic` (lo dice la scheda auto-generata della tabella, sezione
trigger) il trigger scrive dalla GUC `app.jwt_user` `user_insert` sull'INSERT e
`data_update`/`user_update` a ogni INSERT e UPDATE, e **sovrascrive** quello che passa il
backend.

* ⛔ Un INSERT non nomina `user_insert`; un UPDATE (o il ramo `DO UPDATE` di un upsert) non nomina
  `data_update` né `user_update`, nemmeno come `extra_set` di `execute_dynamic_update` o come
  `user_update = CURRENT_USER`. Riscriverli è la stessa regola su due livelli.
* Le colonne dell'audit **si leggono**, non si scrivono.
* ⚠️ La regola vale **solo** dove il trigger c'è. Le preferenze utente
  (`ui.lista_preferenza_utente`, `ui.dashboard_preferenza_utente`) hanno `data_update` senza
  trigger: lì il repository la scrive, ed è giusto.
* ⚠️ Una data con un **significato di dominio** non è l'audit e ha una colonna sua (per esempio
  `contenuto_aggiornato_il` dei preset): non si ricava da `data_update`.

### Scope emittente

Due pattern, secondo il dominio:

1. **Vendite**: `get_scope_user_id(request)` passa `auth_user_id` alle funzioni SQL, che
   risolvono lo scope via `fn_get_emittenti_scope_sr_ids`.
2. **Ricerca, anagrafiche**: `PermissionResolver.get_emittenti_sr_ids(request.user)` risolve
   in Python i `soggetto_ruolo_id` degli emittenti autorizzati e li passa come `bigint[]`.
   `get_emittenti_sr_ids` filtra su `*_soggetto_ruolo_id`, `get_emittenti_pk_ids` su
   `emittente_fiscale_id`: si sceglie secondo la colonna. Sono i **soli due nomi**. Ricevono un
   utente e delegano a `fetch_emittenti_scope_ids` con `user.id`, tenendo la cache della
   richiesta.

⛔ **Perimetro ≠ attore.** `get_scope_user_id` serve **solo alle letture**: è l'utente da cui il
database risolve il perimetro. Una scrittura che passa l'utente a un gate (prezzi L1/L2/L3),
all'audit o a una pratica usa `get_actor_user_id(request)`. Oggi i due danno lo stesso id, ma
dicono due cose diverse.

⛔ **Un perimetro senza utente si rifiuta.** `auth_user_id=None` che arriva al filtro di scope
(`fetch_emittenti_scope_ids`, e quindi `add_emittente_scope_condition`) solleva
`E_SCOPE_SENZA_UTENTE`; i metodi di lista con perimetro **non hanno default** per
`auth_user_id`, e un utente assente o anonimo dato a `get_emittenti_*` è lo stesso rifiuto. Il
`None` che il DB restituisce dalle funzioni di scope (amministratore globale) è un'altra cosa e
vuol dire «nessuna restrizione». Eccezione dichiarata: i verbi del lotto (`numera_lotto`,
`ristampa_lotto`, `finestra_numerazione`) tengono il default, e con `None` sollevano da
`get_lotto`. Il worker della coda stampa passa il suo utente tecnico.

#### Enforcement RLS (operatori)

Lo scope emittente degli operatori lo applica **anche il DB**, con la Row Level Security sulle
testate sensibili (`vendite.fatture`, `fatture_scadenze`, `fatturazione_lotti`, `ordini`,
`preventivi`, `contratti`, `offerte_commerciali`, `documenti.documenti_generati`,
`pratiche.pratiche`, `anagrafiche.billing_account`, …) **e sui loro satelliti**: righe,
componenti, indirizzi, riepiloghi IVA, note, log, gruppi di lotto, link delle pratiche. Ogni
tabella figlia di una testata protetta porta la propria policy
(il perimetro confrontato con l'emittente della testata, `script.fn_scope_ef_perimetro`
sopra `script.fn_resolve_emittente_fiscale_id`), e un presidio a criterio transitivo
(`dbops.vw_rls_perimetro_scoperto`, pgTAP `rls/test-rls-perimetro-scoperto.sql`) fa rosso su
una tabella nuova con una FK verso una protetta e nessuna policy.

Per chi consuma l'API:

* le **liste** restituiscono solo le righe degli emittenti in whitelist dell'operatore;
* un **dettaglio** di un record fuori scope torna **404** (`E_*_NOT_FOUND`), identico a un id
  inesistente; il frontend lo tratta come «non trovato o non accessibile»
  (`useDrawerDetailLoad`: toast e chiusura del drawer);
* una connessione **senza GUC** vede **zero righe** (fail-closed); i ruoli tecnici `BYPASSRLS`
  (migrazioni, job batch) sono esenti, e il percorso di una richiesta su un ruolo `BYPASSRLS` è
  rifiutato (500 `E_DB_ROLE_UNSAFE`).

Per chi scrive un endpoint:

* ⚠️ la RLS è il cancello uniforme; il filtro applicativo (`get_emittenti_*`) sta sulle **liste
  di testata** di `vendite`, `anagrafiche` e `pratiche`, e sui satelliti vale l'**ordine** di lettura
  (§Un SATELLITE legge prima la sua testata). ⛔ Un doppio filtro Python su ogni endpoint non è la
  regola;
* ⭐ **un pre-check Python di una regola che il DB fa rispettare usa il codice del DB**. «Le
  righe si toccano solo in bozza» è `E_RIGA_DOC_NON_BOZZA` sia dal trigger
  `trgfn_doc_righe_lock_fuori_bozza` sia dai pre-check di ordini, DDT, preventivi, contratti e
  resi (BB `richiedi_righe_in_bozza`). Il pre-check è lecito, un 409 prima di scrivere, ma la
  regola è **una** e ha un nome a catalogo. Alla testata resta un solo codice proprio,
  `E_ORD_STATO_TRANSIZIONE`; cancellazione e modifica della testata fuori bozza le dice il DB
  (`E_DELETE_DOC_NON_BOZZA`, `E_DELETE_DOC_CON_RIGHE`, `E_DOC_DATI_COLLEGATI_NON_BOZZA`).

---

## Decisioni architetturali

### Validazione input

La validazione vive nel **service layer**, col BB `PayloadValidator`
(`apps/core/services/payload_helpers.py`), istanziato una volta per service col codice d'errore
del dominio (esempio A6).

* Un metodo per tipo (`require_*` / `optional_*` / `extract_optional_*` a tre stati per le PATCH):
  stringhe, interi, decimali (rifiuta `NaN`), enum, date, uuid, booleani. L'elenco e le regole
  stanno nel [catalogo BB backend](backend/catalogo-building-block-backend.md)
  (`PayloadValidator`).
* ⛔ **Un flag del corpo non si legge con `bool(payload.get(...))`**: si usano `optional_bool` /
  `require_bool` (§Validazione parametri).
* ⛔ Niente helper locali `_require_str`, `_extract_*` nei service: sono copie del BB, e quelle
  che restano sono debito.
* Non si usano serializer DRF né Pydantic per **validare**. I serializer descrivono lo schema
  OpenAPI, e quello del corpo si legge dal contratto (`schema_da_contratto`).

### Comunicazione cross-modulo

I service possono chiamare direttamente service e repository degli **anelli interni**
(anagrafiche chiama core). Non sono ammesse chiamate laterali fra moduli dello stesso livello
(vendite non chiama pratiche direttamente). Quando servirà una comunicazione laterale si
introdurrà un dispatcher sincrono interno, non prima.

Una rotta di un dominio che serve la schermata di un altro (le rotte `fatture/<id>/…` di
`pagamenti`, che consuma il drawer fattura di `vendite`) sta nel dominio che possiede i dati e
dichiara `skip_area_check`: il frontend non chiama un dominio lateralmente.

### Letture vs scritture

Separazione logica, non fisica. Nei repository:

* **letture**: SQL diretto su viste PostgreSQL, ottimizzate per le proiezioni;
* **scritture**: funzioni PostgreSQL, transazionali coi loro trigger. Nei domini con il
  permesso applicato dal DB (`magazzino`, `acquisti`, il pannello di configurazione) ogni
  scrittura è un **verbo** del DB che nella prima riga chiama il suo guard, e l'app non scrive
  sulle tabelle che il verbo protegge
  ([architettura permessi](/guide/architettura-permessi-e-autorizzazioni) §7.4-7.5).

Non si creano sottocartelle `commands/` e `queries/`: la separazione sta nei commenti e nelle
sezioni del file.

#### ⛔ Una GET non scrive, e lo garantisce il DB

Ogni `GET`/`HEAD` delle API gira in una transazione di **sola lettura**
(`SolaLetturaMiddleware`, ultimo della catena; il blocco è il BB `transazione_sola_lettura`).
Una scrittura tentata dalla view, anche dentro una funzione `SECURITY DEFINER`, fallisce, e
arriva come **500 `E_SCRITTURA_IN_LETTURA`** col nome della view nel log.

* Un service chiamato da una GET non scrive sulla connessione della richiesta: se deve farlo, la
  scrittura esce dalla GET (un'azione POST), oppure la view lo **dichiara** con
  `scrittura_in_get = "<motivo>"`, e il presidio `test_sola_lettura_rotte` la elenca per nome. Una
  dichiarazione senza motivo non vale.
* Niente `SELECT ... FOR UPDATE` in una GET: in sola lettura PostgreSQL lo rifiuta.
* Niente `transazione_sola_lettura` dentro una GET: c'è già, e il BB rifiuta di partire dentro
  una transazione aperta.
* Le GUC (`set_config`), il `tx_id` e il diario degli errori funzionano: non sono scritture
  sulla connessione della richiesta.

Contratto completo: [sola_lettura_middleware](/backend/core/manual/sola_lettura_middleware).

### Atomicità e composizione di scritture

Un endpoint che modifica stato è **un'unità di lavoro atomica**. Quando l'operazione compone
**più scritture** (INSERT/UPDATE o `SELECT fn_...` di mutazione), si decide **dove** vive la
transazione: lasciarle in autocommit una dietro l'altra lascia uno stato parziale se la seconda
fallisce.

| L'operazione… | Meccanismo |
| --- | --- |
| compone **solo** scritture e funzioni DB | **una sola `SELECT fn_madre(...)`** nel repository: atomica per costruzione (preferito, DB-first) |
| richiede orchestrazione **Python** (lock, dispatch di handler, control-flow) | **`with transaction.atomic()`** esplicito nel service |
| ha un **effetto esterno** (email, SMTP) | pattern **outbox/saga**, mai dentro la transazione |

> ⚠️ **Non ci si affida a `ATOMIC_REQUESTS`.** `handle_post_json` **cattura** l'eccezione e
> restituisce una `Response`, quindi non esce mai dalla view: il rollback a livello di request
> non scatterebbe e il parziale verrebbe committato. `with transaction.atomic()` esplicito è
> invece sicuro: fa rollback al confine del blocco, *prima* che `handle_post_json` catturi
> l'eccezione.

**«Una azione = una unità atomica».** Un metodo service che compone due o più scritture le
avvolge in un solo `transaction.atomic()` **oppure** delega a una funzione madre DB. Nei domini
a natura mista (pratiche) le operazioni pure-dato vanno alla madre DB (`pratiche.fn_crea_pratica`),
il motore dei flussi con handler va in `transaction.atomic()`.

**Presidio.** Un test AST, `apps/core/tests/test_transaction_atomicity_guardrail.py` (gira senza
DB), fallisce se un metodo compone due o più scritture non tutte in un `transaction.atomic()`.
Copre il **livello repository** (`cursor.execute` di scrittura, con una `ALLOWLIST` motivata, oggi
vuota); il livello service (due chiamate a metodi di scrittura del repository) non è coperto. La
regola vale comunque per intero: il controllo automatico ne presidia il sottoinsieme più
verificabile, non sostituisce la review.

> Faccia DB della stessa regola, come si scrive la funzione madre:
> [linee-guida-sql §5b](/linee-guida-sql).

### Tassonomia errori

Ogni codice errore segue `E_{MODULO}_{TIPO}` (gli avvisi `W_`) e nasce **a catalogo** prima
dell'uso. Il suffisso **suggerisce** la categoria, non la decide:

| Suffisso | HTTP tipico | Esempio |
| --- | --- | --- |
| `_VALIDATION` / `_VALIDAZIONE` | 400 | `E_ANAG_VALIDAZIONE` |
| `_NOT_FOUND` | 404 | `E_PRATICA_NOT_FOUND` |
| `_DUPLICATO` / `_IN_ESECUZIONE` | 409 | `E_ANAG_DUPLICATO` |
| `_NEGATO` / `_DENIED` | 403 | `E_PERMESSO_NEGATO` |

Il catalogo, la frase e la soluzione stanno nella guida
[Messaggi di errore e log](/guide/Messaggi-di-Errore-e-Generazione-Log); qui c'è la parte del
backend: dalla classe allo status, alla `ui_action`, al client.

#### ⭐ Registrare un codice = dargli una **classe**

Non si scrive lo status: si dichiara **che cosa è** l'errore, la sua `classe`, e status e
`ui_action` si **derivano**.

| classe | HTTP | Quando |
| --- | --- | --- |
| `DATO_ERRATO` | 400 | la richiesta è malformata o il valore è sbagliato |
| `CONFLITTO_STATO` | 409 | in conflitto con lo stato attuale della risorsa |
| `NON_TROVATO` | 404 | la cosa indicata non esiste |
| `TECNICO` | 500 | guasto o pezzo non configurato: l'operatore non può farci niente. Il testo non va a video (§Su un codice di classe `TECNICO`) |
| `NON_PERMESSO` | 403 | il diritto manca, e non dipende dallo stato |
| `NON_ESEGUIBILE` | 422 | si capisce ma non si può eseguire |
| `NON_DISPONIBILE` | 501 | funzione presente ma non servita (disattivata) |
| `NON_AUTENTICATO` | 401 | non autenticato (≠ 403: autenticato ma senza diritto) |
| `ERRORE_ESTERNO` | 502 | un provider esterno ha risposto male |
| `AVVISO` | **nessuno** | non è un rifiuto: si scrive nel diario e non raggiunge mai il client |

Il vocabolario è quello di `config.classi_errore`. **La mappa classe → HTTP resta nel
backend**, ed è una scelta: è trasporto, non dominio, e il database non deve sapere cosa sia un
409. Una classe senza status mappato (`AVVISO`) solleva `ClasseErroreSenzaStatus` invece di
ripiegare: un avviso sfuggito al cancello non diventa un 500 col messaggio soppresso.

**Dove si mette cosa**: quattro moduli in `apps/core/services/`, separati per **quando
cambiano**:

| Modulo | Cosa | Chi lo scrive |
| --- | --- | --- |
| `error_policies_generated.py` | codice → classe, una voce per codice del catalogo, ritirati compresi (`CODICI_RITIRATI`) | ⛔ **GENERATO** da `config.vw_codici_errore_identita` |
| `error_policies.py` | classe → (status, `ui_action` di default) e la logica | a mano, quasi mai |
| `error_ui_overrides.py` | le `ui_action` fuori default, **coi loro perché** | a mano, quando cambia una scelta di UI |
| `error_messages_fallback.py` | i messaggi **senza segnaposto** | a mano |

I numeri li dice il codice (`len(CLASSE_PER_CODICE)`, `len(UI_ACTION_OVERRIDE)`), non questa
pagina.

* ⛔ **Il primo modulo non si modifica a mano.** Per dare una classe a un codice si cambia il
  catalogo e si rigenera (esempio A7). Il `--check` gira in CI come test
  (`test_error_policies_divergenza_db`).
* ⚠️ **I codici ritirati restano nel modulo e continuano a risolvere**, perché `dbops.error_log`
  contiene le loro righe; ma nessun punto di chiamata nuovo li nomina (lo presidia
  `test_error_codes_declared_guardrail`). `ErrorPolicyRegistry.has()` risponde «lo conosco», non
  «è buono»: la domanda «questo codice si può usare?» si fa su `CODICI_RITIRATI`.
* ⚠️ **Un codice nuovo vuole anche il suo ripiego** in `error_messages_fallback.py`, una frase
  senza segnaposto. Senza, l'operatore vede una frase neutra che non parla del suo problema.
* **I quattro codici di autenticazione** (`E_JWT_SENZA_IDENTITA`, `E_IDENTITA_NON_ATTIVA`,
  `E_AUTHENTICATION_FAILED`, `E_NOT_AUTHENTICATED`) prendono il 401 dalla **propria eccezione
  DRF** (le sottoclassi di `AuthenticationFailed`, lette da `drf_exception_handler`); la classe
  `NON_AUTENTICATO` dà loro messaggio e `ui_action`.
* `E_AI_PROVIDER_ERROR` non raggiunge il client: l'errore del provider finisce nel log delle
  domande all'assistente (`dbops.ai_query_log`) e l'utente riceve una risposta di cortesia.

⚠️ **`ui_action` non si deriva dalla classe.** Gli override stanno per lo più sulla classe
`DATO_ERRATO`: lì il discriminante non è la classe ma **dove manca il dato**, sul form in corso
(`highlight_form_fields`) o sull'entità collegata (`show_error_banner`). Il default scelto è il
banner: promettere un campo da evidenziare che non esiste è peggio del contrario. Su
`NON_AUTENTICATO` il default è il banner e `redirect_login` è un override esplicito: un
`redirect_login` sbagliato butta l'operatore fuori dall'applicazione.

#### ⛔ Il rubinetto degli accumulatori: riusare un codice per una condizione nuova

`scripts/codici-errore-baseline.sh` (CI) confronta, per ogni codice, le **famiglie di
condizione** su cui viene sollevato, lette dalla riga di guardia in `pg_proc`:

| guardia | famiglia |
| --- | --- |
| `EXCEPTION WHEN …` | `ECCEZIONE` |
| `IF NOT FOUND` | `NOT_FOUND` |
| `IS NULL` / `<= 0` su un `p_*` | `PARAMETRO` |
| `NOT IN (…)` | `ENUM` |
| `x <> 'LETTERALE'` | `VALORE_ATTESO` |
| tutto il resto | `IGNOTO`: lo strumento dichiara di non saper leggere |

L'ordine conta: un `NOT IN` resta `ENUM`, e una guardia su un parametro nullo resta `PARAMETRO`
anche se confronta un letterale. **Un codice che acquista una famiglia che non aveva ferma la
CI.**

> ⭐ È il modo in cui gli accumulatori si formano davvero: nessuno crea un codice generico di
> proposito. Si prende quello che c'è e lo si usa «anche per questo caso», una volta sola.

* ⛔ **La baseline non si aggiorna per far passare la CI.** Il rosso chiede una decisione: o il
  codice nuovo va creato, o l'uso è legittimo e la baseline si aggiorna **con la ragione nel
  messaggio di commit**.
* ⚠️ **La famiglia della condizione non decide la classe**: la prima dice com'è fatta la guardia,
  la seconda chi ha sbagliato. Un `IF NOT FOUND` su un id che il backend ha scritto un istante
  prima non è `NON_TROVATO` (un 404 manderebbe a cercare una risorsa mancante): è `TECNICO`,
  perché nessuna persona ha scelto quell'id (`E_EMAIL_LOG_INESISTENTE`). Una guardia che dice «la
  riga esiste ma è della porta sbagliata» non è un `DATO_ERRATO`: è un codice suo
  (`E_EMAIL_LOG_NON_DI_SISTEMA`).
* ⚠️ **Quando il classificatore impara una famiglia nuova**, gli effetti sono due e si separano
  codice per codice: cambia il metro su chi già usava quel codice, e rende visibile ciò che prima
  era illeggibile. Il primo si ri-basa, il secondo **no**: è una segnalazione vera arrivata in
  ritardo. Il discriminante è il **numero dei punti di sollevamento**: se non si muove, nessuno ha
  allargato niente. Ri-basare il secondo farebbe marcire la baseline nel verso permissivo, l'unico
  in cui un presidio marcisce senza che nessuno se ne accorga.

#### ⚠️ Il suffisso NON decide lo status: decide il punto che solleva

La tabella dei suffissi è una convenzione di naming, non una regola di mapping. Il nome mente:

| Codice | Cosa suggerisce il nome | Cosa fa il punto che solleva | Status |
| --- | --- | --- | --- |
| `E_SNAPSHOT_ID_NOT_FOUND` | 404 | `EXCEPTION WHEN OTHERS` nella storicizzazione: fallisce la lettura della chiave | **500** |
| `E_DELETE_NOT_ALLOWED` | 409 | blocca **sempre**, sbloccabile solo da una GUC di sistema: è un diritto che manca | **403** |
| `E_FULFILL_NOT_FOUND` | «manca un legame» | la riga indicata non esiste (`SELECT INTO` → NULL) | **404** |

> **Regola operativa: si legge la funzione che solleva, non il nome del codice.** Se il codice è
> sollevato da più punti con verità diverse, lo status giusto è il **denominatore sicuro**
> (quello che non fa danno in nessuno dei punti), e il codice si segnala al team DB come
> candidato allo split.

* ⚠️ **Conta il ramo, non la funzione.** Due `IF` adiacenti possono avere verità opposte: in
  `dbops.fn_accoda_lavoro`, `E_JOB_TYPE_NON_TROVATO` è 500 (tipo mai registrato: difetto di
  deploy) e `E_JOB_TYPE_NON_ATTIVO` è 501 (tipo esistente, disattivato di proposito).
* ⚠️ **Se la funzione ha gemelle per dominio, il perimetro sono tutte**
  (`fn_contratto_riga_componenti_init` e le gemelle di DDT, ordine, preventivo): un difetto
  corretto su una sola torna dalle altre.
* ⚠️ **Non si introducono codici generici nuovi.** Un codice che serve a due punti diversi è due
  codici. Un codice usato per due cose si spezza a monte, non si rimappa a valle.
* ⭐ **«Generico» e «accumulatore» non sono la stessa cosa.** Un codice è un accumulatore quando
  copre **condizioni** diverse, non quando è usato in **domini** diversi: `E_VALIDAZIONE` è
  sollevato in molte funzioni ma sempre dalla stessa guardia di parametro, e non è un
  accumulatore. Prima di proporre uno split si contano le condizioni ai punti che sollevano.
* **Quando spezzare e quando no.** Un codice a più significati si spezza quando i significati
  **portano a reazioni diverse della pagina**: «stato di workflow inesistente» (404, si torna
  indietro) e «nazione dell'indirizzo non risolta» (400, si evidenzia il campo) sono due codici.
  `E_SOGGETTI_RUOLI` copre tre casi che chiedono tutti un 400, e resta uno, con la ragione scritta.

#### Gli status in uso, tutti — e cosa è standard e cosa è nostro

Gli status HTTP vengono da uno standard IETF, **RFC 9110 «HTTP Semantics»** (che ha sostituito
RFC 7231/7235), col registro IANA dei codici. Tutti gli status in uso vengono da lì: 400, 401,
403, 404, 409, 422 (§15.5.21: sintassi valida, semantica no), 500, 501, 502.

| Cosa | Chi lo stabilisce |
| --- | --- |
| il significato di 400/403/404/409/500… | **RFC 9110** |
| il nome dei codici (`E_MODULO_TIPO`) | noi |
| quale codice mappa su quale status | **noi**: è la decisione di dominio, fatta con la classe |
| il vocabolario `ui_action` | noi: non esiste nulla di standard |

Tre scelte da sapere:

* ⛔ **Niente 423 per un account bloccato** (`E_UTENTE_BLOCCATO` è 403): il 423 di RFC 4918 è il
  lock WebDAV di una risorsa. E nemmeno 429: la pagina di login intercetta il 429 prima di
  leggere il codice (freno per IP), e il messaggio coi minuti rimanenti andrebbe perso.
* ⛔ **Una conferma richiesta non è un errore HTTP**: il flusso di conferma dei tool in scrittura
  dell'assistente risponde 200 con `requires_confirmation` nel payload. Una forzatura che chiede
  conferma è un errore con `ui_action = confirm_and_retry` (sotto).
* ⭐ **Il 502 resta** per un provider esterno che risponde male: è la definizione RFC, e un 500
  perderebbe l'informazione che serve leggendo i log. L'uniformità non è un valore in sé.

#### ⚠️ Il criterio che distingue un 404 da un 500: chi può rimediare

Prima di scrivere 404 su un «non trovato» ci si chiede **chi può fare qualcosa**:

* **l'operatore, cambiando la richiesta** → 404 («quel documento non c'è»);
* **nessuno, finché qualcuno non configura** → **500**: «non trovato» detto a chi non può
  trovarlo lo manda a cercare una cosa che per lui non esiste (`E_PIPELINE_NOT_FOUND`,
  `E_PIPELINE_TASK_HANDLER_NOT_FOUND`, `E_TASK_IMPLEMENTATION_NOT_FOUND`,
  `E_EMITTENTE_DEFAULT_MISSING`);
* la cosa c'è ma non vale alla data → **422**, non 404 (`E_LISTINO_VERSIONE_NON_ATTIVA`, come
  `E_CONTRATTO_LISTINO_SENZA_VERSIONE_ATTIVA`).

Si legge il codice prima di spostare: un codice che sembra «configurazione mancante» può essere
usato anche per un id nell'URL, dove il 404 è giusto (allora va spezzato, non rimappato).

⚠️ **Il nostro 404 è più largo di quello dell'RFC.** Nello standard il 404 riguarda la risorsa
indirizzata dall'URI; noi lo usiamo anche quando un'entità **referenziata nel payload** non c'è
(`E_FULFILL_NOT_FOUND`, `E_GESTORE_SOGGETTO_RUOLO_MANCANTE`). È innocuo, perché nessun
interceptor reagisce globalmente al 404, ma è una scelta: l'alternativa stretta sarebbe 422.

#### Cosa cambia davvero lo status, lato client

Il frontend reagisce a tre cose, in quest'ordine di peso: lo **status**, alcuni **codici** di
sessione, e due valori di `ui_action`. Il resto lo serve il toast.

**Gli effetti globali** (in `src/core/api.js` e in `useApiHandler`):

| Cosa arriva | Effetto | Dove |
| --- | --- | --- |
| **401** | rinnovo dell'access e nuovo tentativo; se il rinnovo fallisce, o il 401 arriva su una richiesta già ritentata, si va al login | `core/api.js` |
| `E_CAMBIO_PASSWORD_RICHIESTO`, `E_TOTP_CONFIGURAZIONE_RICHIESTA` | si porta l'operatore alla pagina dell'obbligo | `core/api.js` |
| **403** con `E_PERMESSO_NEGATO` o `E_REPARTO_SENZA_PROFILO` | si rileggono i permessi prima di consegnare l'errore, così il pulsante che l'ha provocato è già spento | `core/api.js` |
| **401 / 403** sul polling dei contatori | il polling si ferma | `useQueueCountsPolling` |
| **≥ 500** | toast «errore di sistema»: **stesso messaggio**, più a lungo | `useApiHandler` + `useNotify` |

**Le `ui_action`**: il vocabolario in uso è `show_error_banner`, `show_toast_error`,
`show_empty_state`, `highlight_form_fields`, `redirect_login`, `show_retry_dialog`,
`confirm_and_retry`. `useApiHandler` la estrae (`azioneUi`) insieme a `campiErrati`, `bersagli` e
`soluzione`.

| valore | chi lo serve |
| --- | --- |
| `confirm_and_retry` | il chiamante che lo dichiara in `azioniGestite` (`useForzaturaConfermata`): il toast non parte e la pagina chiede la conferma. È l'unico valore che chiede un comportamento che il default non sa produrre, una domanda invece di un rifiuto |
| `show_retry_dialog` | il toast, con la soluzione di ripiego «riprova fra poco» quando l'envelope non porta un `hint` |
| `highlight_form_fields` | **`campiErrati`**, che è l'informazione azionabile: `fields` dice quale campo |
| `redirect_login` | lo **status 401**, prima ancora che il codice si legga |
| `show_error_banner` · `show_toast_error` · `show_empty_state` | il toast, con la soluzione e, quando c'è un bersaglio raggiungibile, il gesto |

* ⛔ Il frontend riconosce **comportamenti**, mai elenchi di codici: si dichiara l'`ui_action`
  gestita, non i codici che la portano.
* ⚠️ Il giorno in cui un componente ramifica su un valore in più, le **righe di override** di quel
  valore si rileggono **prima** di accenderlo: sono state decise quando nessuno poteva
  verificarle a video.
* Lato frontend un 500 **non nasconde** il messaggio: lo mostra più a lungo. A decidere che cosa
  arriva è il backend, per classe: su un `TECNICO` il `message` è già il ripiego del catalogo e il
  dettaglio è nel log, legato al `request_id`. Gli altri 5xx (`NON_DISPONIBILE`,
  `ERRORE_ESTERNO`) portano il messaggio di chi li ha sollevati.
* ⚠️ I due percorsi che costruiscono l'envelope (`exception_to_error_response` e
  `drf_exception_handler`) emettono gli stessi campi: lo stesso codice esce con la stessa forma
  chiunque lo sollevi.

#### Scegliere fra 409 e 400: chi ha scelto il valore in conflitto

* **409 · `show_error_banner`**: l'operatore **non ha un campo da correggere**; il conflitto è
  fra righe che non ha scelto lui (legami creati dal sistema, stato del documento cambiato
  sotto). Il messaggio è «rileggi lo stato».
* **400 · `highlight_form_fields`**: il valore in conflitto **l'ha scelto lui** in un form (un
  parent, un soggetto, un conto). Il messaggio è «correggi quel campo».

Stesso difetto apparente, status diverso: `E_ARTICOLO_MISMATCH` (riga d'ordine contro riga di
DDT, legami di sistema) è 409; `E_ID_FISCALI_DIVERSI` (parent account scelto a mano) è 400.

#### Il cancello: ogni codice che il DB può nominare deve avere una policy

`apps/core/tests/test_error_codes_db_policy_guardrail.py` gira in CI a ogni PR (opt-in
`ZEROERP_TEST_DB_E2E=1`, acceso in `ci-validate.yaml`) e confronta
`dbops.vw_codici_errore_da_dichiarare` col dizionario. Fallisce in tre versi:

1. un codice che il DB può nominare, **senza policy e non nel registro** del debito
   `dbops.codici_errore_senza_policy`;
2. una voce del registro che **ha ottenuto** la sua policy (la riga va tolta dal CSV: è debito
   pagato);
3. una voce del registro che **nessuna funzione viva nomina più**.

* Il registro è **a zero**, quindi il verso 1 è il presidio vero: un codice nuovo senza policy è
  rosso il giorno stesso. Il registro resta, vuoto: è dove atterra un codice nell'intervallo fra
  il seed DB e la classificazione backend.
* ⚠️ Dare la classe (e rigenerare) a un codice che è nel registro **fa diventare rosso il
  cancello** finché il team DB non toglie la riga: le due metà si concordano insieme.
* Vedi [Presidi e registri del debito §3.4](/guide/presidi-e-registri-del-debito).

#### Come il codice arriva dal DB al backend

Gli errori di dominio nascono in PostgreSQL, da `script.fn_log_and_raise_error`. Il contratto di
trasporto è **uno solo**:

> **SQLSTATE `P0001` + campo `CONSTRAINT` valorizzato = errore di dominio**, e il contenuto di
> `CONSTRAINT` è il codice di `config.messaggi_errore`.

* Il codice viaggia in un **campo strutturato** dell'eccezione (`diag.constraint_name` lato
  psycopg), non nel testo. `DETAIL` è la causa, `HINT` la soluzione, il messaggio è il testo
  localizzato per l'operatore. Il codice non compare nel messaggio, che è per l'utente.
* ⚠️ **La condizione su `P0001` è necessaria.** Su una violazione di vincolo vera (classe
  `23xxx`) `constraint_name` contiene il nome del vincolo (`uq_...`, `fk_...`): leggerlo come
  codice applicativo scavalcherebbe `map_integrity_error`, che quei vincoli li traduce. E un campo
  vuoto è assente (`... or None`): un codice che vale NULL PostgreSQL lo consegna come stringa
  vuota.
* ⚠️ **Il ripiego a regex sul testo resta**, per i `RAISE EXCEPTION` diretti delle funzioni
  PL/pgSQL che non passano dall'helper: lì il campo esce vuoto. Si toglierà quando non ce ne
  saranno più.
* Presidio lato DB: `scripts/sql/guardrail_codice_errore_strutturato.sql` (CI) verifica che
  **nessun altro** `RAISE` scriva `CONSTRAINT`: un secondo mittente su quel canale non farebbe
  fallire niente, farebbe rispondere sbagliato.
* **Lato backend la lettura è una sola**, in `apps/core/services/db_error_fields.py`
  (`structured_db_error_code` → campo, `db_error_code` → campo con ripiego al testo, e
  `diagnostica_db` per tutto il resto). ⛔ Non si legge `diag.constraint_name` a mano. I punti che
  la usano sono quelli di §I cinque punti di traduzione.
* Test: `apps/core/tests/services/test_db_error_fields.py`, unitari sulla precedenza campo/testo
  ed end-to-end sul DB vero, compreso il caso in cui la regex non trova nulla e il campo sì.

#### La convenzione `E_` e i codici ereditati

`ErrorPolicyRegistry.resolve` cerca prima il nome esatto nel modulo generato, che contiene tutti
i codici del catalogo. La convenzione `E_`/`W_` serve ancora per due ragioni: la **finestra** fra
il migrate che crea il codice e il commit che rigenera il dizionario (lì un `E_*` non registrato
ripiega a 400, tutto il resto a `E_GENERICO`, cioè 500), e la **separazione** fra errori e
avvisi.

Il controllo (B) del guardrail rifiuta ogni codice **nuovo** fuori convenzione. I codici
ereditati da fuori, già storti, stanno nel registro del debito
`dbops.messaggi_errore_codici_legacy`, che deve calare; oggi è a zero righe e **non si droppa**:
il controllo (B) lo interroga, e il meccanismo serve alla prossima eredità.

| Cosa arriva | Dove va | Perché |
| --- | --- | --- |
| una **famiglia** nuova con una semantica sua (`W_`) | si **allarga la regola** | una famiglia dentro un registro di eccezioni si perde |
| un codice **ereditato** da fuori, già storto | **il registro** | è debito: ha una data (`data_registrazione`) e deve calare |
| un codice **nuovo** nato storto | si **corregge prima del merge** | non è debito, è un difetto |

Il registro non ha una colonna `motivo`, e non deve averla: risponderebbe a «perché questa
eccezione è legittima», che è la domanda della prima riga, quella che non passa di qui. Da non
confondere con `dbops.codici_errore_senza_policy`, il registro del cancello qui sopra: un'altra
tabella, un altro mestiere.

#### Eccezione — codici middleware-level

Alcune risposte le costruisce direttamente `JwtAuditMiddleware` (helper `_json_error`, stesso
envelope) e **non** passano dall'exception handler:

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_GUC_RESET_FAILED` | 500 | il reset delle GUC d'inizio richiesta è fallito (fail-closed, §Propagazione identita' al DB) |
| `E_DB_ROLE_UNSAFE` | 500 | la connessione del percorso richiesta è su un ruolo `BYPASSRLS` (`DB_USER` configurato sul ruolo batch, o canale di sistema usato nel web): richiesta rifiutata, fail-closed |

Non passare dal traduttore non li esenta dal catalogo: sono a catalogo come `TECNICO`, con la
frase di ripiego, e lo status scritto dal middleware coincide con quello della classe.

#### Codici di accesso e di attivazione

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_VESTE_NON_ATTIVA` | 403 | login o refresh su una porta senza un'identità con la veste che la porta ammette |
| `E_JWT_SENZA_IDENTITA` | 401 | JWT senza claim `identita_id` |
| `E_IDENTITA_NON_ATTIVA` | 401 | il claim `identita_id` non corrisponde a un'identità attiva (revocata dopo l'emissione) |
| `E_INVITO_PORTALE` | 400 | errore dell'amministratore nell'invio o reinvio di un invito (validazione, identità già attiva, veste non supportata) |
| `E_ATTIVAZIONE_PORTALE` | 400 | consumo del token di attivazione del portale (token assente o scaduto, password diverse, identità rimossa) |
| `E_ATTIVAZIONE_SHOP` | 400 | consumo di un link di attivazione dello shop già emesso |

Contratti completi: [api_multi_veste_token](/backend/core/manual/api_multi_veste_token) e
[api_invito_portale_shop](/backend/core/manual/api_invito_portale_shop).

### Test

Test progressivi insieme allo sviluppo, su **tre livelli**:

| Livello | Dove | Cosa | DB reale | In CI |
| --- | --- | --- | --- | --- |
| Unit test service / API | `apps/*/tests/services/`, `apps/*/tests/api/` | Validazione, dedup, not found, orchestrazione, envelope (repository mockati) | No | ✅ sempre |
| **Guardrail su DB provvisto** | `apps/*/tests/db/` + i guardrail di `core` | La **giuntura**: che `diag.constraint_name` sopravviva a libpq, che ogni codice del DB abbia una policy, che i tipi di handler della coda esistano | Sì | ✅ con `ZEROERP_TEST_DB_E2E=1` |
| Smoke end-to-end | `backend/scripts/tests/smoke-*` (`.py`, `.sh`) | Percorsi reali: i `.py` in `transaction.atomic()` + `set_rollback(True)`, i bash via HTTP | Sì | ⛔ no: ogni notte sul DB di sviluppo |

Quando si crea o si tocca un service, si scrivono o si aggiornano i test corrispondenti. A fine
blocco si lanciano **solo** i test di ciò che il blocco ha toccato
(`./manage-test.sh apps.<app>.tests.<modulo>`); la suite intera la lancia la CI, e a mano solo
alla chiusura di un brief o quando Tid la chiede (`.codex/AGENTS.md`, «Workflow Safety»).

⚠️ **Un test mockato non vede la giuntura, e il type checker sì.** Un `MagicMock` accetta
qualunque attributo: un test che dichiara `repo.metodo.return_value = …` resta verde anche il
giorno in cui `metodo` non esiste più. Lo vede **mypy** in CI, a cricchetto
([sicurezza-e-qualita-statica](sicurezza-e-qualita-statica.md) §mypy); la chiamata vera la prova
solo il secondo livello.

⭐ **Il secondo livello si accende con `richiedi_db_provvisto`** (`apps/core/tests/db_e2e.py`); il
numero dei file che lo usano lo stampa `scripts/indicatori-qualita-be-fe.sh`
([indicatori](qualita-be-fe-indicatori.md)). È l'unico che vede il pezzo in mezzo: i pgTAP coprono
il lato DB, i test col `diag` finto il lato Python.

⚠️ **Il terzo livello non è un cancello**: la CI non lo lancia. Lo lancia il giro notturno
(§Gli smoke): una regressione arriva nel digest del mattino, non blocca un merge.

#### Convenzioni dei file di test

* Struttura per app: `apps/<schema>/tests/` con almeno `api/` e `services/`.
* In testa a ogni file, un breve indice dei test; negli smoke bash
  (`backend/scripts/tests/smoke-test-*.sh`) un blocco `# Indice test (0..N):` dopo l'header.
* ⛔ **Ogni patch di un repository ha `autospec=True`**, sulla classe
  (`patch("…XRepository", autospec=True)`, `patch.object(modulo, "XRepository", autospec=True)`)
  e sul metodo (`patch.object(XRepository, "metodo", autospec=True)`). Un mock libero accetta
  metodi e parametri che il repository non ha: il test resta verde dopo una rinomina, e
  `assert_not_called()` su un nome sparito passa a vuoto. Col mock `autospec` il nome sbagliato è
  `AttributeError`, il parametro sbagliato `TypeError`.
  * il mock di un **metodo** registra anche `self`, quindi negli `assert_called_*` il primo
    argomento è `mock.ANY`;
  * un repository finto passato come `return_value=` nasce da
    `create_autospec(XRepository, instance=True)`, non da `MagicMock()`;
  * un metodo che una classe base di test patcha già (`AuthRepository.get_fatti_obblighi` in
    `JwtMockedApiTest`) si **configura** dal mock che la base espone: una seconda patch
    `autospec` è `InvalidSpecError`;
  * sono esenti le patch che passano già l'oggetto sostitutivo (`new`).

  Presidio: `apps/core/tests/test_presidio_autospec_repository.py`.
* Esecuzione: `./manage-test.sh apps.core.tests.api -v 2`. Smoke di docs e schema:
  `apps/core/tests/api/test_diagnostics_api.py`.

#### Test Django in CI: senza dipendere da un DB reale

* ⛔ **`unittest.TestCase` e `SimpleTestCase` non sono equivalenti**: solo `SimpleTestCase`
  **impedisce** al codice sotto test di parlare col database (`DatabaseOperationForbidden`).
  `unittest.TestCase` glielo permette, quindi un mock dimenticato lì non fallisce: parla col DB di
  sviluppo, e il test resta verde raccontando una cosa che in CI non succede. Per i test con mock
  si usa `SimpleTestCase`; `unittest.TestCase` resta legittimo solo dove il test non tocca Django
  (una funzione pura). Il pregresso nell'altra forma è debito.
* ⚠️ **Nessun test dichiara un database** (`django.test.TestCase`, `TransactionTestCase`,
  `databases = [...]`), quindi il runner stampa «Skipping setup of unused database(s)» e la
  connessione resta quella **configurata**, un DB con lo schema Liquibase completo. Ci si
  appoggiano i test del secondo livello. **Il primo test che dichiarasse un database farebbe
  creare al runner un DB vuoto per tutta la suite**, e quei test fallirebbero in una PR che non
  c'entra: non è un divieto, ma vanno adeguati nello stesso commit.
* **Ogni accesso al DB si mocka** (cursor, advisory lock, query dirette): esempio A8.
* **Prova locale come la CI**: esempio A9. ⚠️ Senza `ZEROERP_TEST_DB_E2E=1` il secondo livello si
  salta in silenzio. ⚠️ `DB_USER=zeroerp_app`, non `zeroerp`: l'owner salta la RLS, e un test
  no-leak sul DB vero con lui va rosso (presidio: `richiedi_ruolo_soggetto_a_rls` in
  `apps/core/tests/db_e2e.py`). La fonte delle variabili è `.github/workflows/ci-validate.yaml`.

#### Gli smoke

Due famiglie in `backend/scripts/tests/`, un runner solo:

| | `smoke-*.py` | `smoke-test-*.sh` |
| --- | --- | --- |
| Come parlano | in-process (`./manage-env.sh shell <`), col database di sviluppo | via **HTTP** col backend in esecuzione (`BASE_URL`), con l'utente degli smoke di `backend/.env.systemd` (dal provisioning di sviluppo) |
| Cosa lasciano | niente: `transaction.atomic()` + `set_rollback(True)` | ⚠️ **scrivono** sul database di sviluppo (documenti di prova sull'emittente attivo dell'utente degli smoke) |

* ⛔ Non li raccoglie il runner Django e non li esegue la CI. Li lancia `scripts/smoke-baseline.sh`
  (esempio A10), a mano o **ogni notte**: il management command `smoke_notturno` (timer
  `zeroerp-smoke-notturno`) gira il runner sul DB di sviluppo, e con una regressione la corsa
  chiude `ok=false` e finisce nel digest del mattino.
* ⛔ **Solo sviluppo**: la sveglia è spenta di default e il processo non si accende in produzione
  (catalogo `dbops.processi`, colonna `accendibile_in_produzione`, nessun «Esegui ora»), perché i
  bash scrivono.
* Stessa forma di `pgtap-baseline.sh`: non-verde **noto** → silenzio, **nuovo** → `exit 1`, noto
  rientrato → segnalato. Registro: `backend/scripts/tests/baseline-smoke.tsv`, un debito che deve
  calare.
* ⛔ **Il codice di uscita di uno smoke non dice la verità**: uno stampa «ESITO: FALLITO» ed esce
  0. Il runner classifica dall'**output**.
* ⚠️ **Gli esiti sono tre**: oltre a verde e rosso c'è `SENZA_MATERIA` (una precondizione assente,
  dichiarata con `raise SystemExit`), la cui copertura vale zero. Uno smoke che chiude con dei
  `SKIP` nel riepilogo è `PARZIALE`, non verde.
* Uno smoke che non si può lanciare nell'ambiente (`smoke-test-ai-assistant.sh` senza
  `AI_PROVIDER=mock`) è **stampato** fra gli esclusi, mai saltato in silenzio. ⛔ È escluso anche
  `smoke-c9-fatturazione-parte-alta.py`, salvo chiamarlo per nome: non fa rollback (approva,
  emette fatture, consuma la numerazione fiscale), quindi non sta nel giro di ogni notte.
* ⏱ A fine giro il runner stampa i **tempi** (durata, attesa sul freno, gli smoke più lenti): i
  rimedi alla lentezza si scelgono su questi numeri.

Le regole dei **bash**:

* ⛔ Uno smoke bash nuovo, subito dopo `BASE_URL=`, include `_smoke_https.sh` (riga in esempio
  A11): parla con Gunicorn diretto in HTTP, e fuori da `DEBUG` Django redirige in HTTPS (301). Il
  file si dichiara HTTPS come Nginx, e come Nginx dichiara la **provenienza**
  (`X-Forwarded-For: 127.0.0.1`): senza, il login risponde `E_AUTH_CHIAMATA_NON_VALIDA` (freno
  sulla credenziale, fail-closed). Presidio: `apps/core/tests/api/test_https_header.py`. I test
  Django non ne hanno bisogno: il redirect lo spegne il runner.
* ⛔ Uno smoke bash che fa il **login** include invece solo `_smoke_auth.sh` (che porta con sé
  `_smoke_https.sh`, `_smoke_secondo_fattore.sh` e `_smoke_refresh.sh`) e chiama
  **`smoke_login`** (opzioni `-D`, `--login-vero`, `--senza-prompt`, `--uscita N`).
  * Se l'utente degli smoke ha il secondo fattore attivo, il secondo passo lo fa il BB col codice
    calcolato da `SMOKE_TOTP_SECRET`; il DB accetta un codice per intervallo di 30 secondi, e fra
    due login il BB **aspetta** il codice nuovo.
  * Un login che il BB non copre resta `curl_login` con `# login esplicito: <perché>`.
  * L'utente viene da `SMOKE_USER`, mai scritto a mano. Il login unico per un giro è
    `eval "$(scripts/tests/smoke-login.sh)"`, rinnovato quando il token sta per scadere.
  * Il refresh sta nel cookie `zeroerp_refresh`: lo si legge dal `Set-Cookie`
    (`smoke_login -D`) e si ripresenta con `curl_refresh`.
* Su un `429` (freno dei login, o delle ricerche) i bash aspettano e riprovano una volta
  (`LIMITE_RICHIESTE` se non basta).

#### Misurare una query come la esegue l'app

Una lista o una vista lenta si misura col ruolo `zeroerp_app` e il contesto di un operatore vero:
da owner la RLS non si applica e il piano è un altro ([linee-guida-sql](/linee-guida-sql) §13.1).
Lo fa `scripts/misura_query_come_app.py` (esempio A12).

* Stampa il piano dell'ultimo giro (`EXPLAIN (ANALYZE, BUFFERS)`) e la mediana dei tempi. La
  prima esecuzione scalda la cache e non conta; `MISURA_GIRI` dice quante se ne leggono (5).
* Il contesto lo apre `set_jwt_gucs`, lo stesso di ogni richiesta. La transazione è `READ ONLY` e
  si annulla: una query che scrive fallisce.
* Si ferma se la veste non è utilizzabile o se il ruolo salta la RLS.
* Si prova con **più operatori**: il perimetro cambia il piano, non solo il numero di righe.
* ⚠️ I tempi sono fatti datati: in un documento vanno con la data e il database su cui sono presi.

---

## Checklist nuovo endpoint

1. La view eredita dalla porta giusta: `DomainAPIView` (o `AdminAPIView` per amm-software,
   `PortaleAPIView`, `ShopAPIView`).
2. `area_funzionale` sulla classe (o `skip_area_check`, con le sue regole).
3. Lista e creazione sulla stessa URL: `def get` + `def post`.
4. Dettaglio e modifica sulla stessa URL: `def get` + `def patch`.
5. POST: `handle_post_json` con un handler che chiama il **service**; PATCH/PUT:
   `corpo_oggetto(request)`, mai `request.data` grezzo (§Endpoint PATCH).
6. Una POST che scrive porta l'`Idempotency-Key` (senza: 400 `E_IDEMPOTENCY_KEY_REQUIRED`); una
   POST che **legge** dichiara `post_accesso = "view"`. In modalità forte, un'operazione a passi
   dichiara `unita_di_lavoro=UnitaDiLavoro.A_PASSI` e si registra in `test_unita_di_lavoro.py`
   (§Idempotency-Key).
7. GET: `success_response()`. Una lista legge la finestra con `pagina_da_query` (o
   `parse_list_params`), prende righe e totale dal BB `fetch_paged_with_total` e costruisce
   l'envelope con `pagina_con_totale`; se è a catalogo dichiara `lista_codice` (§Paginazione).
8. `@extend_schema` con `request` e `responses`. Lo schema del **corpo** di una scrittura si legge
   dal contratto del service con `schema_da_contratto`; `inline_serializer` resta per le risposte
   e per i corpi senza contratto (§Schema OpenAPI).
9. La rotta nell'urlconf dell'app (`urls_v1.py` o `urls.py`), con name
   `<dominio>-<risorsa>-list` / `<dominio>-<risorsa>-detail`.
10. Test service in `tests/services/` (validazione, dedup, not found), test API con
    `JwtMockedApiTest` (il suo `ClientApi` mette già la key; chi prova l'assenza usa `Client`) e,
    se l'endpoint chiama una funzione del DB, un test sul DB vero (`richiedi_db_provvisto`).
11. La rotta documentata in `docs/it/backend/<dominio>/manual/`: una rotta senza pagina è un rosso
    in CI (`core/tests/test_copertura_doc_api_cancello.py`); l'elenco lo dà
    `./manage-env.sh copertura_doc_api --dettaglio`.
12. Endpoint di ricerca: `is_search_endpoint = True`.
13. I codici errore nascono **a catalogo** (`config.codici_errore`, con la classe: richiesta al team
    DB), poi `./manage-env.sh genera_error_policies` li porta nel backend. Status e `ui_action` si
    derivano dalla classe; il modulo generato non si tocca a mano.

---

## Disattivazione record — ordine UPDATE e trigger

Sulle tabelle con il campo `attivo` il database monta `dbops.trgfn_prevent_deactivate_if_children`,
generato dall'automazione ATTIVO a partire dalle FK: **impedisce di disattivare un padre che ha
figli attivi**.

Il guard ha un **rovescio** sul figlio, generato dalla stessa automazione
(`dbops.trgfn_child_requires_active_parent`): un figlio non nasce né si riattiva sotto un padre
spento, e il rifiuto è `E_ATTIVO_PADRE_NON_ATTIVO` (409, la colonna FK nel campo); un padre
inesistente è `E_PADRE_INESISTENTE` (400).

* Vale per le relazioni legate da una FK verso un padre con `attivo`, **tranne** quelle dichiarate
  in `dbops.automazione_attivo_eccezioni` (una FK per riga, col motivo): lì il padre si spegne
  anche con figli collegati, e chi legge quella colonna FK non può dare per scontato che il padre
  sia acceso.
* Dove la FK manca, il guard è scritto a mano con la stessa regola: per esempio `risorse_umane` →
  l'identità `OPERATORE` della stessa persona in `anagrafiche.identita_digitali`
  (`anagrafiche.trgfn_risorse_umane_guard_identita_attiva`, codice
  `E_RISORSA_UMANA_IDENTITA_ATTIVA`).

### Regola: disattivare dal basso verso l'alto, riattivare dall'alto verso il basso

* **Disattivazione**: prima i figli, poi il padre.
* **Riattivazione**: prima il padre, poi i figli.

L'esempio A13 mostra l'ordine su `risorse_umane` e `identita_digitali`.

### Perche'

Il trigger è una guardia d'integrità: un figlio attivo senza padre attivo non ha senso nel
dominio. Se il codice non rispetta l'ordine, il trigger blocca l'operazione con uno di tre
codici:

* `E_ATTIVO_BLOCK_SI_RITIRA` (409, campo `obsoleto_dal`) se il **padre** ha il ritiro
  (`obsoleto_dal`): una voce che altri nominano non si spegne, si ritira con una data;
* `E_ATTIVO_BLOCK_CHILDREN_ACTIVE` se la figlia ha `attivo`: contano le sole figlie attive, e il
  rimedio è disattivarle;
* `E_ATTIVO_BLOCK_CHILDREN_EXIST` se la figlia non ha `attivo`: blocca su qualunque riga
  collegata, e il rimedio è toglierla.

In riattivazione, nell'ordine sbagliato, risponde il guard del figlio
(`E_ATTIVO_PADRE_NON_ATTIVO`); dove il guard è scritto a mano risponde il suo codice. Le frasi non
nominano tabelle: padre, figlia e colonna FK stanno nel contesto di `dbops.error_log`.

La regola vale per **qualsiasi** disattivazione o riattivazione, non solo per gli operatori: un
endpoint nuovo `disabilita`/`riattiva` verifica le relazioni padre-figlio e rispetta l'ordine.

---

## Area tecnica — esempi

**A1** — Le quattro porte, come si eredita da ciascuna.

```python
from apps.core.api.base_views import AdminAPIView, DomainAPIView, PortaleAPIView, ShopAPIView

# Endpoint di dominio (anagrafiche, vendite, pratiche...)
class ToponomasticaView(DomainAPIView):
    area_funzionale = "anagrafiche"
    is_search_endpoint = True        # facoltativo, per il throttling della ricerca

    def get(self, request): ...      # lista
    def post(self, request): ...     # crea

# Endpoint riservati all'amministratore (amm-software)
class UtentiListView(AdminAPIView):
    is_search_endpoint = True

    def get(self, request): ...

# Endpoint del portale (/api/v1/portale/*)
class PortaleFattureListView(PortaleAPIView):
    def get(self, request): ...

# Endpoint del negozio (/api/v1/shop/*, anche anonimi)
class ShopCatalogoView(ShopAPIView):
    def get(self, request): ...
```

**A2** — Una POST d'azione con `handle_post_json` e l'azione di processo.

```python
from apps.core.api.endpoint_helpers import handle_post_json

class ApiPraticaStato(DomainAPIView):
    area_funzionale = "pratiche"
    post_permission = "cambia_stato_pratica"

    # Scopo: Gestisce la richiesta HTTP POST per cambiare stato pratica.
    def post(self, request: Request, pratica_id: int) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            pratiche_service.cambia_stato_pratica(
                pratica_id, _V_PRATICA.require_string(payload, "nuovo_stato"),
            )
            return {"status": "ok"}

        return handle_post_json(request, handler=_handler)
```

**A3** — Una GET di lista con filtro, finestra e perimetro.

```python
class ApiLottiList(DomainAPIView):
    area_funzionale = "vendite"
    is_search_endpoint = True

    # Scopo: Restituisce via GET l'elenco paginato dei lotti di fatturazione.
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        competenza_mese = qp_iso_date_optional(qp.get("competenza_mese"), "competenza_mese")
        limit, offset = pagina_da_query(qp)
        data = fn_list_lotti(
            competenza_mese=competenza_mese,
            auth_user_id=get_scope_user_id(request),
            limit=limit,
            offset=offset,
        )
        return success_response(data)
```

**A4** — Una PATCH di una riga con `corpo_oggetto`.

```python
class OperatoriDetailView(AdminAPIView):
    def patch(self, request, auth_user_id):
        result = AmmSoftwareService().update_operatore(auth_user_id, corpo_oggetto(request))
        return success_response(result)
```

**A5** — Lo schema OpenAPI di una POST, coi serializer inline.

```python
@extend_schema(
    request=inline_serializer(
        name="PraticaStatoRequest",
        fields={"nuovo_stato": serializers.CharField()},
    ),
    responses={200: inline_serializer(
        name="PraticaStatoResponse",
        fields={"data": inline_serializer(name="PraticaStatoData", fields={
            "status": serializers.CharField(),
        })},
    )},
)
def post(self, request: Request, pratica_id: int) -> JsonResponse:
    ...
```

**A6** — La validazione nel service con `PayloadValidator`.

```python
_V = PayloadValidator(validation_code="E_DDT_VALIDAZIONE")

# il contratto: una chiave fuori whitelist e' un 400, prima di qualunque lettura
data = _V.solo_chiavi_ammesse(payload, ammesse=CREATE_PAYLOAD_RIGA, colonne=CREATE_KEYS_RIGA,
                              function_name=f"{_FN}.gestisci_riga")
quantita = _V.require_decimal(payload, "quantita", min_value=Decimal("0"))
tipo = _V.optional_enum(payload, "tipo", allowed=TIPI_AMMESSI)
```

**A7** — Portare nel backend la classe di un codice nuovo (il team DB l'ha seminato in
`codici_errore.csv`).

```bash
cd backend
./manage-env.sh genera_error_policies          # riscrive error_policies_generated.py
./manage-env.sh genera_error_policies --check  # non scrive: dice se diverge dal catalogo
```

**A8** — Mockare un accesso al DB in un test unitario.

```python
def setUp(self):
    patcher = patch.object(MyClass, "_metodo_che_usa_db", return_value=valore)
    self._mock = patcher.start()
    self.addCleanup(patcher.stop)
```

**A9** — Lanciare i test in locale come la CI (le variabili vengono da `ci-validate.yaml`).

```bash
DB_HOST=localhost DB_PORT=5432 DB_NAME=zeroerp DB_USER=zeroerp_app DB_PASSWORD=secret-app \
DJANGO_SECRET_KEY=ci-placeholder DJANGO_FIELD_ENCRYPTION_KEYS="$(printf ci-placeholder-fernet-key-32byte | base64)" DJANGO_SECURE_HSTS_SECONDS=0 \
DJANGO_ALLOWED_HOSTS="localhost,127.0.0.1" DJANGO_DEBUG=0 DJANGO_TRUSTED_PROXY_COUNT=0 FRONTEND_URL=https://localhost \
ZEROERP_TEST_DB_E2E=1 DJANGO_API_SEARCH_THROTTLE_RATE=100000/min DJANGO_REQUEST_LOG_ENABLED=0 CACHE_BACKEND=locmem \
.venv/bin/python manage.py test apps.<app>.tests.<modulo> -v 2
```

**A10** — Lanciare gli smoke e aggiornare il registro dei noti.

```bash
scripts/smoke-baseline.sh                   # tutti
scripts/smoke-baseline.sh fattura-scadenze  # solo quelli col nome dato
scripts/smoke-baseline.sh c9                # lo smoke senza rollback, solo per nome
scripts/smoke-baseline.sh --update          # rigenera il registro dei noti
```

**A11** — La riga d'apertura di uno smoke bash, subito dopo `BASE_URL=`.

```bash
# smoke senza login
source "$(dirname "${BASH_SOURCE[0]}")/_smoke_https.sh"
# smoke con login (al posto della riga sopra)
source "$(dirname "${BASH_SOURCE[0]}")/_smoke_auth.sh" "$@"
```

**A12** — Misurare una query col ruolo dell'app e il contesto di un operatore.

```bash
cd backend
MISURA_OPERATORE=<username>:<auth_user_id>:<identita_id> \
MISURA_QUERY="select * from vendite.vw_dash_competenza_gruppi where competenza_mese = '2026-11-01'" \
./manage-env.sh shell < ../scripts/misura_query_come_app.py
```

**A13** — L'ordine di disattivazione e riattivazione fra padre e figlio.

```sql
-- Disattivazione: prima il figlio, poi il padre (il trigger trova il figlio già spento)
UPDATE anagrafiche.identita_digitali SET attivo = false WHERE ...;
UPDATE anagrafiche.risorse_umane     SET attivo = false WHERE ...;

-- Riattivazione: prima il padre, poi il figlio (il guard del figlio trova il padre acceso)
UPDATE anagrafiche.risorse_umane     SET attivo = true WHERE ...;
UPDATE anagrafiche.identita_digitali SET attivo = true WHERE ...;
```
