# Governo della qualità del backend Django

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> **Destinatari**: chi sviluppa o rivede codice nel backend.
>
> **Vedi anche** — regole (qui non si ricopiano):
>
> * [api.md](../api.md) — URL, layer, base view, envelope, errori, idempotenza, permessi, test
> * [Indice dei building block backend](indice-building-block-backend.md) — cosa esiste già in `apps/core` e nei domini, una riga per voce; il dettaglio sta nel [catalogo](catalogo-building-block-backend.md)
> * [Checklist di scrittura API](/backend/core/manual/api_write_checklist) — i passi per un endpoint nuovo
> * `.codex/AGENTS.md` — regole trasversali, regola zero, regola del 2
>
> **Vedi anche** — documenti di sviluppo:
>
> * [Sicurezza e qualità statica](../sicurezza-e-qualita-statica.md) — ruff, gitleaks, audit delle dipendenze, `check --deploy`
> * [Provisioning ruoli DB](provisioning-db-roles.md) — i ruoli con cui il backend si connette
> * [Indicatori di qualità BE/FE](../qualita-be-fe-indicatori.md) — le misure che si rileggono a mano

---

## A cosa serve questo documento

Le fondazioni del backend sono prese e non si rimettono in discussione. Questo
documento non spiega come si scrive un endpoint: quello sta in
[api.md](../api.md) e nella [checklist](/backend/core/manual/api_write_checklist).
Qui c'è **come si controlla** che il backend resti coerente: quali regole sono
presidiate da un test, quali restano affidate alla revisione, e il debito
dichiarato.

## Le fondazioni (decise)

* Layer `api → service → repository → PostgreSQL`. La logica di business sta nel
  DB, e Django orchestra.
* Solo `APIView` esplicite su quattro base view, in `apps/core/api/base_views.py`:
  `DomainAPIView` (domini operativi), `AdminAPIView` (amministrazione software),
  `PortaleAPIView` (portale clienti e fornitori), `ShopAPIView` (negozio). Niente
  `ModelViewSet`, niente router DRF.
* Errori centralizzati: `ServiceError`, `ErrorManager`, `ErrorTranslator`, il
  registro `error_policies` (in `apps/core/services/`, con la parte generata dal
  catalogo DB in `error_policies_generated.py`) e il middleware API.
* Helper di view in `apps/core/api/endpoint_helpers.py` (`handle_post_json`, …),
  `corpo_oggetto` in `apps/core/api/payload_validators.py`, e attributi
  dichiarativi sulle view (`area_funzionale`, `model_permission`,
  `post_permission`, `is_search_endpoint`, `skip_area_check`, `lista_codice`).
* Una POST che scrive porta l'`Idempotency-Key` **per costruzione**: lo controlla
  `_ApiViewBase.initial()`, dopo autenticazione e permessi. Una POST che legge lo
  dichiara con `post_accesso = "view"`.
  `handle_post_json(require_idempotency_key=True)` resta per la modalità forte
  (claim e replay su `dbops.idempotency_keys`).
* Il backend rifiuta di partire con gli `assert` disattivati (`python -O`,
  `PYTHONOPTIMIZE`): lo controlla `settings.py`.
* Test per app in `tests/api/`, `tests/services/` e, dove serve, `tests/db/`
  (sul database vero) e `tests/middleware/`.

## Cosa è presidiato da un test

Una regola con un presidio si rompe in CI, non in revisione: chi cambia la regola
cambia il test, per decisione. I presidi trasversali stanno in `apps/core/tests/`;
quelli di un dominio stanno nel dominio. Un presidio che si appoggia a un registro
(allowlist, debito, esenzioni) controlla anche il verso opposto: la voce sanata va
tolta, e il registro può solo calare.

I presidi in `tests/db/` girano sul database provvisto (opt-in
`ZEROERP_TEST_DB_E2E=1`, accesa in CI) e lì saltano se il DB non c'è.

### Codici errore ed eventi

| Presidio | Cosa impedisce |
| --- | --- |
| `test_error_codes_declared_guardrail.py` | un codice `E_*` scritto nel codice di produzione (ogni literal che è per intero un codice) e non dichiarato in `error_policies_generated.py`, o ritirato. Il registro `_DEBITO` è vuoto |
| `test_error_codes_db_policy_guardrail.py` | un codice `E_*` sollevato da una funzione PL/pgSQL viva senza policy; il debito sta nel CSV `codici_errore_senza_policy.csv` e deve calare (sul DB) |
| `test_error_policies_divergenza_db.py` | un `error_policies_generated.py` committato diverso da quello che la vista `vw_codici_errore_identita` rende ora (sul DB) |
| `test_ui_action_e_canale_campi.py` | un codice con `ui_action = highlight_form_fields` senza alcun punto (Python o PL/pgSQL) che manda il campo; un'esenzione che resta a registro dopo che il campo arriva (sul DB) |
| `test_event_codes_declared_guardrail.py` | un `event_code` scritto su `vendite.event_log` e assente da `config.eventi_dominio`, o deprecato; un `entity_type` senza modo di risoluzione dell'emittente |

### Contratto dell'API

| Presidio | Cosa impedisce |
| --- | --- |
| `test_schema_openapi_registro.py` + `openapi_schema.baseline.json` | nuovi rilievi drf-spectacular: una view senza serializer o senza `@extend_schema`, una collisione di `operation_id` |
| `api/test_openapi_params.py` | una frase di `order_by` nello schema che elenca colonne diverse dalla whitelist del repository |
| `test_copertura_doc_api_cancello.py` | una rotta servita senza pagina in `docs/it/backend`, o una pagina che nomina un path che nessuna rotta serve |
| `test_copertura_doc_api.py` | una misura di copertura della doc API sbagliata sulle trappole già note |
| `api/test_idempotency_post.py` | una POST che scrive senza `Idempotency-Key` |
| `test_idempotency_key_contratto_fe_be.py` | una rotta con `require_idempotency_key=True` il cui chiamante frontend non manda l'header |
| `test_patch_vuota_e_400.py` | una PATCH senza campi che risponde 200 o 404 invece di 400 |
| `test_envelope_lista_forma_unica.py` | un envelope di lista scritto a mano invece che dai BB `pagina_con_totale` / `collezione_completa` |
| `test_paginazione_fonte_unica.py` | un tetto o un default di pagina scritto a mano, fuori da `apps.core.api.constants` |
| `api/test_rotte.py` | una rotta condizionale dichiarata il cui urlconf non si carica, una rotta contata due volte |
| `api/test_superficie_pubblica.py` | admin Django, redirect della root, Swagger esposto senza `API_DOCS_ENABLED` |
| `api/test_https_header.py` | redirect HTTPS e HSTS fuori contratto, uno smoke bash che non passa dal BB `smoke_login` |

### Permessi e perimetro

| Presidio | Cosa impedisce |
| --- | --- |
| `test_skip_area_check_registro.py` | uno `skip_area_check = True` che convive con un'area dichiarata, che scrive senza permesso dichiarato, o non registrato |
| `db/test_aree_dichiarate_a_catalogo.py` | un'`area_funzionale` dichiarata da una view (anche su una rotta condizionale) che non è a catalogo o non è attiva (sul DB) |
| `test_catalogo_oggetti_rotte.py` | una rotta che chiede il livello di un oggetto che il catalogo non offre, o un override a catalogo che nessuna rotta chiede |
| `test_passaggio_rotte.py` | una dichiarazione `<metodo>_passaggio` con un `documento_kwarg` che la rotta non ha, o un'azione che la matrice non dichiara |
| `test_perimetro_emittente_copertura.py` | una lista configurabile senza view che dichiara `lista_codice` e fuori dal registro delle esenzioni |
| `test_export_lista_codice_pari.py` | una view `…/export/` con un `lista_codice` diverso da quello della lista da cui nasce |
| `test_system_context_usage_whitelist.py` | il ritorno di un canale di connessione `BYPASSRLS` (`system_process_context`): la whitelist è vuota |
| `amm_software/tests/db/test_operatori_senza_utenti_tecnici.py` | un utente tecnico di processo nelle liste delle persone di Amm. Software |

### Liste configurabili e cataloghi `ui`

| Presidio | Cosa impedisce |
| --- | --- |
| `test_liste_configurabili_seed.py` | un divario fra il seed di `ui.lista_colonna` e le whitelist di ordinamento dei repository |
| `test_ricerca_full_seed.py` | un flag `ricercabile_full` senza la dichiarazione `RicercaFull` del repository, o viceversa |
| `test_vuoto_come_massimo_seed.py` | un «vuoto come il massimo» scritto a mano in una whitelist invece che dichiarato a catalogo |
| `config/tests/test_sorgenti_seed.py` | un codice di `config.sorgenti` nominato dal backend che non esiste o non è attivo, o una copia locale |
| `db/test_config_panel_registro_db.py` | una tabella del pannello config che non risponde dal lookup generico, una colonna senza etichetta in `it.json`/`en.json`, una FK falsa (sul DB) |

### Database, transazioni e fuso

| Presidio | Cosa impedisce |
| --- | --- |
| `test_transaction_atomicity_guardrail.py` | un metodo che compone due o più scritture DB fuori da `transaction.atomic()` |
| `test_presidio_fuso_sql.py` | un SQL del backend che prende «oggi» dalla sessione (`CURRENT_DATE`, `LOCALTIMESTAMP`, `now()::date`) invece di `script.fn_data_operativa()` |
| `db/test_presidio_fuso_sql_db.py` | una colonna istante che passa al calendario della sessione (sul DB) |
| `test_comandi_fuso_aziendale.py` | un management command che non eredita da `ComandoAziendale` |
| `test_unita_di_lavoro.py` | una view che dichiara `unita_di_lavoro=A_PASSI` fuori dal registro delle view a passi, o una voce del registro che non lo dichiara più |
| `test_naming_codice_interno_python.py` | un `codice_interno AS <x>_codice` nuovo nel SQL del backend; le regole sono quelle del guardrail SQL e il registro del debito può solo calare |
| `test_archiviazione_code_non_e_un_annullo.py` | claim, drainer, reaper, `mark_*` e `count_*` delle code che leggono la bandiera `archiviato` |
| `vendite/tests/services/test_whitelist_service_dentro_repository.py` | una chiave che il service manda al repository fuori dalle colonne che il repository sa scrivere |

### Registri e vocabolari: Python contro DB

Il backend tiene una copia di un vocabolario o di un registro che il DB possiede; il
presidio li legge insieme. Girano sul DB, tranne `test_contratto_liveness_vs_deploy.py`, che legge il seed.

| Presidio | Cosa impedisce |
| --- | --- |
| `vendite/tests/db/test_pipeline_task_handler_guardrail.py` | un task di pipeline attiva senza handler, senza riga a registro o senza task policy; un debito dormiente che cresce |
| `pratiche/tests/db/test_handler_registro_coerente_db.py` | un handler attivo a DB non registrato nel backend |
| `core/tests/db/test_coda_lavori_tipi_handler_guardrail.py` | un tipo di coda attivo senza handler, un handler orfano, filtri del service diversi dai `CHECK` |
| `core/tests/db/test_email_log_stati_guardrail.py` | un mirror degli stati di `email_log` diverso dal `CHECK` |
| `core/tests/db/test_email_outbox_ambito_guardrail.py` | un mirror di `config.email_outbox.ambito` diverso dal `CHECK` |
| `core/tests/test_stati_check_scrittori_python.py` | una dichiarazione `DICHIARATO_APPLICAZIONE` che nessun file Python scrive più, o uno stato scritto da Python senza dichiarazione |
| `core/tests/db/test_presidi_catalogo.py` | un mirror di nature, cadenze o perimetri del catalogo dei presidi diverso dai `CHECK`; una cadenza che il digest non guarda |
| `core/tests/db/test_vocabolari_dei_filtri_db.py` | un vocabolario dei filtri di lista che non esiste o che accetta un valore inventato |
| `core/tests/services/test_contratto_liveness_vs_deploy.py` | una sveglia `timer` con intervallo oltre la tolleranza del contratto del suo processo; un segno di vita `SESSIONE` su un processo che non è un servizio, o viceversa |
| `vendite/tests/db/test_esito_esecuzione_lotto_guardrail.py` | un vocabolario dell'esito di lotto diverso dai `CHECK` delle due tabelle che lo possiedono |

### I test e il catalogo

| Presidio | Cosa impedisce |
| --- | --- |
| `test_presidio_autospec_repository.py` | una patch di un repository senza `autospec=True`, che resta verde quando il metodo sparisce |
| `test_coercizione_jsonb_dal_bb.py` | una conversione JSONB scritta a mano invece che dai due BB (registro a zero) |
| `test_segnaposto_dal_builtin.py` | un segnaposto `NOME = object()` a livello di modulo, nei sorgenti e nei test, invece del `sentinel` di `payload_helpers` (registro a zero) |
| `test_indice_building_block.py` | un generatore dell'indice BB che nasconde o inventa una voce; il pre-commit rifiuta un indice non rigenerato |

Fuori dai test Django: `ruff` (`ruff.toml`), gitleaks, l'header di licenza
(`scripts/check_license.py`), il pre-commit e i guardrail in `scripts/guardrail_*.py`.
Sono in [Sicurezza e qualità statica](../sicurezza-e-qualita-statica.md) e in AGENTS.md.

## Cosa resta affidato alla revisione

Non hanno (ancora) un presidio automatico. In revisione si guarda:

* **base view e helper**: che un endpoint nuovo usi la base view giusta e
  `handle_post_json` per le POST (e per PATCH/PUT/DELETE in modalità forte),
  `corpo_oggetto` per le altre PATCH/PUT;
* **`try/except Exception` nelle view**: un'eccezione generica nasconde il
  codice d'errore giusto. Dove serve davvero (una scrittura best-effort, un
  canale che non deve mai far fallire la risposta) va motivata nel commento;
* **`is_search_endpoint`** sulle ricerche e sulle liste pesanti (freno
  `DJANGO_API_SEARCH_THROTTLE_RATE`);
* **permessi** dichiarati nel punto giusto (area, oggetto, azione);
* **regola del 2**: la seconda copia di una logica diventa un building block nel
  catalogo, e le copie si ritirano nello stesso giro;
* **typing** dove riduce un rischio reale: `TypedDict` per le righe dei
  repository e i payload normalizzati, return type espliciti nei service
  pubblici, `assert` dopo `ErrorManager.require(...)` e dopo un
  `cursor.fetchone()` che non può mancare;
* **log con contesto**: codice d'errore, area, funzione o processo. Il
  `request_id` è già su ogni riga.

## Il confine DB ↔ Django

Spostare logica dal SQL a Django **non** è un obiettivo. Una funzione si
classifica solo quando c'è una ragione concreta:

| Stato | Criterio |
| --- | --- |
| `DB-only` | invarianti, coerenza dei dati, trigger, controlli set-based, funzioni chiamate da più canali |
| `Hybrid` | regola nel DB, orchestrazione, policy o flusso UX in Django |
| `Migrated` | logica applicativa che cambia spesso o va composta con servizi esterni |

Non si duplica in Django un vincolo che il DB già garantisce. Al massimo si
aggiunge una pre-validazione, per un errore più parlante, e il DB resta la
difesa finale.

## Il lavoro dello sviluppatore

* La suite si lancia con `manage-test.sh`, che carica l'ambiente da
  `backend/.env.systemd` come gli altri comandi del backend.
* `ruff` si lancia dalla radice del repo, dove sta `ruff.toml`.
* La documentazione si costruisce con `scripts/build_docs_zensical.py`, non con
  `mkdocs build`.
* I test in `tests/db/` girano sul database vero e saltano se il DB non è
  provvisto (`richiedi_db_provvisto`, in `apps/core/tests/db_e2e.py`). Il perché e i
  building block dei test sono nel [catalogo](catalogo-building-block-backend.md).

I comandi sono nell'area tecnica, in coda.

## Debito dichiarato

Fatti datati, non obiettivi: si chiudono o si motivano.

* **22-12-2026** — `except Exception` non motivato in `apps/core/api/password_reset_views.py`,
  nei due invii email (richiesta e conferma del reset). Sono best-effort e scrivono
  `logger.exception`, ma il commento non dice perché l'errore non deve arrivare alla
  risposta. Gli altri `except Exception` del livello API (`endpoint_helpers.py`,
  `auth_views.py`, `base_views.py`, `apps/ui/api/export_helpers.py`) sono motivati.

## Quando si aggiorna

* Il **catalogo** a ogni building block nuovo, nello stesso giro, e l'indice si rigenera.
* **api.md** solo per regole vincolanti o pattern architetturali.
* **Questo documento** quando nasce o sparisce un presidio, o quando cambia il
  debito dichiarato.

## Area tecnica — esempi

Lanciare la suite completa, con l'ambiente del backend:

```bash
cd backend
./manage-test.sh
```

Lanciare un modulo solo, con l'elenco dei test:

```bash
cd backend
./manage-test.sh apps.vendite.tests -v 2
```

Lanciare anche i test che girano sul database provvisto:

```bash
cd backend
ZEROERP_TEST_DB_E2E=1 ./manage-test.sh apps.core.tests.db
```

Controllare lo stile, dalla radice del repo:

```bash
ruff check .
```

Costruire la documentazione:

```bash
python scripts/build_docs_zensical.py
```
