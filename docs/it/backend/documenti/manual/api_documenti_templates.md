# API documenti — Templates e versioni (Django)

## Scopo

Esporre via HTTP il lato amministrativo del motore documentale: template
(lista, dettaglio, crea/aggiorna, risoluzione per azienda, personalizza di uno
standard), versioni (bozze, clona, pubblica), asset e registro dei context builder.

## Contesto

Endpoint v1 del refactor `sviluppo-documenti.md` (Decisioni 25/30/72-76).
Gli endpoint di lettura interrogano direttamente le tabelle
`documenti.template_documenti` e `documenti.template_documenti_versioni`
con JOIN sui lookup (`documenti.tipi_documento_output`, `config.sorgenti`,
`documenti.render_engine_documento`) e **LEFT JOIN** sull'emittente
(`anagrafiche.emittenti_fiscali`): un modello standard non ne ha. I comandi admin di scrittura passano
dal service applicativo; la pubblicazione di una versione delega al DB la
chiusura atomica della versione pubblicata precedente tramite
`documenti.fn_pubblica_template_documento_versione(...)`.

Dal 2026-11-24 (giro 16 di `brief-db-porte-aperte-dalla-sola-guc` §9) quel verbo è `SECURITY DEFINER` e
**ricontrolla da sé** l'azione dell'endpoint, `documenti_template_manage`: chi non ce l'ha riceve `403`
`E_PERMESSO_NEGATO` anche se arriva al DB per un'altra strada. È l'unica strada per la pubblicazione: il guard
della versione pubblicata apre solo dentro il verbo, e un `UPDATE` diretto dell'app verso `PUBBLICATA` si ferma
anche con la GUC accesa. Il backend non accende niente.

Gli endpoint template/versioni hanno `area_funzionale = "documenti"`
(id area=11, schema_db=`documenti`). Il livello area si applica con la
catena standard TUTTO/LETTURA/BLOCCATO; lo scope dati e' applicato in
repository tramite `PermissionResolver.get_emittenti_pk_ids` (whitelist
`emittenti_fiscali.id`): il `SUPER_ADMIN` vede tutto, gli
operatori vedono i template dei propri emittenti **più i modelli standard**
(condizione `t.standard OR t.emittente_fiscale_id = ANY(whitelist)`); con
whitelist vuota si vedono i soli standard. Le mutazioni admin usano
`post_permission = "documenti_template_manage"` (Decisione 75).

### I modelli standard (dal 2026-10-20)

La testata ha la colonna `standard` (bool): un modello standard non ha
emittente (`emittente_fiscale_id` NULL, CHECK
`chk_template_documenti_standard_senza_emittente`) e serve a tutti. Lo
standard e le sue versioni si scrivono **solo** da seed/changeSet: ogni
scrittura dall'applicazione (PATCH della testata, crea/aggiorna/elimina/clona/
pubblica versione) la rifiuta il trigger
`documenti.trgfn_template_standard_guard_sola_lettura` con `403`
`E_DOCUMENTI_TEMPLATE_STANDARD_SOLA_LETTURA`. Chi lo vuole diverso lo
**personalizza** (§5-bis): la copia è un modello dell'emittente, la cui prima
versione porta `derivata_da_versione_id` (la versione standard d'origine). Nella
generazione lo standard subentra quando l'emittente non ha modelli suoi che
possono stampare (vedi [api_documenti_per_sorgente](api_documenti_per_sorgente.md) §3.2).

Gli endpoint di generazione/anteprima/download/ristampa dei documenti generati
vivono sotto il path delle sorgenti (`/api/v1/vendite/<dominio>/{id}/...`): la
mappa delle rotte è [api_documenti_per_sorgente](api_documenti_per_sorgente.md).

### La forma dei dati (dal 2026-09-30)

Ogni versione dichiara la **forma dei dati che legge**
(`versione_contesto`, intero >= 1, NOT NULL senza default). Il builder di
contesto del template dichiara la forma che **produce** (`CONTEXT_VERSION`
nel codice, da cui esce anche `_meta.context_version` del contesto). Una
versione si **pubblica** e si **stampa** solo se le due coincidono: lo decide
`documenti.fn_guard_versione_contesto`, chiamata dal verbo di pubblicazione,
dal backend prima del render (generazione e anteprima) e dal trigger
sull'INSERT della stampa. Il rifiuto è `409
E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA`, con la frase a catalogo che nomina
versione, template e le due forme. Una BOZZA può dichiarare una forma che il
builder non produce ancora: è così che si prepara la versione successiva.
La ristampa fedele non ricontrolla: la coppia versione/contesto congelata è
stata verificata alla stampa. Brief:
`brief-db-documenti-versione-contesto-template.md`.

---

## Endpoint

### 1. Lista template

#### Input

- Metodo: `GET`
- Path canonico: `/api/v1/documenti/templates/`
- Header sicurezza: `Authorization: Bearer <access_token>`
- `is_search_endpoint = True` -> attiva `SearchBurstRateThrottle`
- Query param (tutti opzionali; assente o vuoto = nessun filtro):
  - `search` (string) — ricerca libera: le colonne le decide il catalogo della lista
    `documenti.template_documenti` (`ricerca_full` nella sua configurazione). Da un
    carattere, senza 400: tabella di configurazione (Tid, 2026-09-24). ⛔ Il `codice_interno` non si cerca (dal
    2026-09-24, decisione di Tid)
  - `attivo` (bool) — `true`/`false` per filtrare solo attivi/disattivati
  - `tipo_documento_output_id` (int)
  - `sorgente_tipo_id` (int)
  - `emittente_fiscale_id` (int) — ulteriore filtro dentro lo scope operatore
  - `standard` (bool) — `true` solo i modelli standard, `false` solo quelli
    delle aziende (dal 2026-10-21)
  - `limit` (int) — default `25`, max `200`
  - `offset` (int) — default `0`
  - `order_by` (string) — whitelist di 11 colonne (`TEMPLATES_ORDER_COLUMNS`):
    `codice` (default), `codice_interno`, `descrizione`, `attivo`, `is_default`,
    `tipo_documento_output_descrizione`, `sorgente_tipo_descrizione`,
    `emittente_ragione_sociale`, `standard` (dal 2026-10-21), `data_insert`,
    `data_update`. Fuori whitelist: `400` `E_DOCUMENTI_VALIDATION`
  - `order_dir` (string) — `asc` o `desc`. Assente: `asc` su ogni
    colonna, date comprese (dal 2026-11-24 nessuna colonna ha un verso di partenza proprio: la regola «le date partono `desc`» è ritirata)

  ⚠️ Dal 2026-09-27 la paginazione è `limit`/`offset` con default 25: `page` e
  `page_size` in query sono un 400 `E_VALIDATION_INPUT` (dal 2026-10-20; prima
  non erano letti, e prima ancora `page_size` valeva 50). Lo schema OpenAPI
  della view dichiara `limit`/`offset`.

#### Output

- `200`:

```json
{
  "data": {
    "count": 1,
    "results": [
      {
        "id": 1,
        "codice": "TPL-PREV-001",
        "codice_interno": "TPL_PREV_001",
        "descrizione": "Template preventivo standard",
        "is_default": true,
        "attivo": true,
        "tipo_documento_output_id": 1,
        "tipo_documento_output_codice": "PREVENTIVO",
        "tipo_documento_output_descrizione": "Preventivo",
        "tipo_documento_output_etichetta_key": "documenti.tipi_documento_output.preventivo",
        "sorgente_tipo_id": 10,
        "sorgente_tipo_codice": "PREVENTIVO",
        "sorgente_tipo_descrizione": "Preventivo vendita",
        "context_builder_code": "PREVENTIVO",
        "file_name_pattern": "preventivo-{preventivo[numero]}.pdf",
        "standard": false,
        "emittente_fiscale_id": 5,
        "emittente_fiscale_codice": "EF-001",
        "emittente_ragione_sociale": "Acme SRL",
        "data_insert": "2026-04-29T00:00:00+02:00",
        "data_update": "2026-04-29T00:00:00+02:00"
      }
    ]
  },
  "meta": { "request_id": "..." }
}
```

Su un modello standard `emittente_fiscale_id`, `emittente_fiscale_codice` ed
`emittente_ragione_sociale` sono `null`.

`tipo_documento_output_etichetta_key` (dal 2026-11-16) è l'indirizzo i18n che il
vocabolario dichiara: la lista lo traduce, come le tendine del tipo di documento.
`tipo_documento_output_descrizione` resta per l'ordinamento e l'export. La
risoluzione per emittente (§1-bis) porta la stessa coppia.

- `400`: parametri non validi (query param int malformato, `order_by` fuori whitelist)
- `401`: JWT mancante o non valido
- `403`: livello area `documenti` = BLOCCATO

### 1-bis. Con che cosa stampa ogni azienda (dal 2026-10-21)

#### Input

- Metodo: `GET`
- Path: `/api/v1/documenti/templates/risoluzione/`
- Permesso: livello d'area `documenti` (lettura)
- Query param (opzionale): `emittente_fiscale_id` (int, PK) — solo quell'azienda
  (il filtro della lista Modelli documento), dentro lo scope. Non paginata.

#### Output

Una riga per **azienda attiva del perimetro × documento** (tipo output,
sorgente), con l'esito della stessa regola della stampa. L'esito non lo calcola
il backend: lo legge dalla vista `documenti.vw_template_risoluzione_emittente`
(K-5 di `brief-db-modelli-documento-standard`). È il pannello sopra la lista
Modelli documento: «si usa lo standard», «nessun predefinito».

- `200`:

```json
{
  "data": {
    "results": [
      {
        "emittente_fiscale_id": 5,
        "emittente_fiscale_codice": "EF-001",
        "emittente_ragione_sociale": "Acme SRL",
        "tipo_documento_output_id": 1,
        "tipo_documento_output_descrizione": "Preventivo",
        "tipo_documento_output_etichetta_key": "documenti.tipi_documento_output.preventivo",
        "sorgente_tipo_id": 10,
        "sorgente_tipo_descrizione": "Preventivo vendita",
        "esito": "STANDARD",
        "template_documento_id": 3,
        "template_codice": "STD-PREV",
        "template_versione_id": 7,
        "modelli_stampabili": 0
      }
    ],
    "total_count": 1
  },
  "meta": { "request_id": "..." }
}
```

| `esito` | Significato |
|---|---|
| `EMITTENTE` | stampa col predefinito dell'azienda |
| `STANDARD` | l'azienda non ha modelli suoi che stampano: stampa lo standard predefinito |
| `SENZA_PREDEFINITO` | l'azienda ha modelli suoi che stampano, nessuno predefinito: la stampa si ferma (`E_DOCUMENTI_TEMPLATE_SENZA_PREDEFINITO`) |
| `NON_RISOLTO` | né modello dell'azienda né standard utilizzabile (`E_DOCUMENTI_TEMPLATE_NON_RISOLTO`) |

`template_documento_id`, `template_codice` e `template_versione_id` sono `null`
quando l'esito non porta a un modello. `modelli_stampabili` conta i modelli
dell'azienda che oggi possono stampare per la coppia.

- `400`: `emittente_fiscale_id` non intero
- `401` / `403`: come la lista

### 2. Dettaglio template

#### Input

- Metodo: `GET`
- Path: `/api/v1/documenti/templates/<int:template_id>/`
- Header sicurezza: `Authorization: Bearer <access_token>`

#### Output

- `200`: stessi campi della lista + `meta` (jsonb),
  `user_insert`, `user_update`, e `versione_contesto_builder` (int|null): la
  forma dei dati che il builder del template (`context_builder_code`) produce
  **oggi**. Non è una colonna: la legge il backend dal registry dei builder.
  `null` = builder non registrato, e il template non genera né pubblica.
  La portano anche le risposte di crea/aggiorna testata.
- `404`: template inesistente o fuori scope emittente — codice
  `E_DOCUMENTI_NOT_FOUND`. La risposta non distingue i due casi (no leak
  di esistenza fuori scope).

### 3. Lista versioni di un template

#### Input

- Metodo: `GET`
- Path: `/api/v1/documenti/templates/<int:template_id>/versioni/`
- Lista a catalogo `documenti.template_versioni` (dal 2026-09-27: paginata).
- Query param (opzionali):
  - `attivo` (bool strict) — assente = nessun filtro (attive e non)
  - `stato` (string) — whitelist: `BOZZA`, `PUBBLICATA`, `OBSOLETA` (case-insensitive; vuoto o di soli spazi = nessun filtro). La whitelist è lo specchio del CHECK `chk_template_documenti_versioni_stato`, confrontato col DB da `core/tests/db/test_specchi_dei_check_db.py`
  - `search` (string) — ricerca libera sulle colonne accese a catalogo (`titolo`)
  - `limit` / `offset` (int) — paginazione (default 25, massimo 200)
  - `order_by` (string) — whitelist `TEMPLATE_VERSIONI_ORDER_COLUMNS`:
    `versione`, `titolo`, `stato`, `valido_dal`, `valido_al` (NULL = senza
    scadenza, in fondo in ASC), `attivo`, `data_update`; senza = `versione DESC`
  - `order_dir` (string) — `asc` / `desc`. Assente: `asc` sulla colonna chiesta, date comprese; `desc` solo senza `order_by` o su `versione`, il default della lista (dal 2026-11-24 nessuna colonna ha un verso di partenza proprio: la regola «le date partono `desc`» è ritirata)
  - `emittente_fiscale_id` (int, PK) — `lista_emittente_param`: scioglie il
    cancello di perimetro per chi vede più emittenti (il super admin su
    «Tutti»). Vale anche sul **POST** di creazione versione (§7), che sta sulla
    stessa rotta: il FE lo manda con `paramsEmittente()`. Non filtra.

#### Output

- `200`:

```json
{
  "data": {
    "count": 1,
    "results": [
      {
        "id": 11,
        "template_documento_id": 1,
        "versione": 1,
        "stato": "PUBBLICATA",
        "titolo": "v1 standard",
        "formato_template": "HTML",
        "render_engine_id": 1,
        "render_engine_codice_interno": "WEASYPRINT",
        "render_engine_codice": "WEASYPRINT",
        "render_engine_descrizione": "WeasyPrint",
        "page_format": "A4",
        "page_orientation": "PORTRAIT",
        "valido_dal": "2026-05-01",
        "valido_al": null,
        "versione_contesto": 2,
        "derivata_da_versione_id": null,
        "attivo": true,
        "data_insert": "2026-04-29T00:00:00+02:00",
        "data_update": "2026-04-29T00:00:00+02:00"
      }
    ]
  },
  "meta": { "request_id": "..." }
}
```

`derivata_da_versione_id` (int|null): sulla prima versione di una copia
personalizzata, l'id della versione standard da cui è partita; `null` altrove.

- `400`: `stato` non in whitelist — codice `E_DOCUMENTI_VALIDATION`, col nome del parametro nel `context` (`parametro: stato`), mai come `field`; `order_dir` non valido
- `404`: template inesistente o fuori scope — codice `E_DOCUMENTI_NOT_FOUND`
- `422`: `E_UI_LISTA_EMITTENTE_DA_SCEGLIERE` — più emittenti nello scope e nessun `emittente_fiscale_id` in query

> **Campi render engine** — `render_engine_codice_interno` e' la chiave
> **immutabile** (`documenti.render_engine_documento.codice_interno`, es.
> `WEASYPRINT`): e' su questo che il backend valida la whitelist engine. Il
> `render_engine_codice` e' l'etichetta **mutabile** a video (rinominabile
> dall'utente) — usarlo solo per display, mai per logica. La logica FE che deve
> discriminare l'engine usi `render_engine_codice_interno`.

### 4. Dettaglio versione

#### Input

- Metodo: `GET`
- Path: `/api/v1/documenti/templates/<int:template_id>/versioni/<int:versione_id>/`

#### Output

- `200`: campi della lista versione + payload completo:
  - `html_template` (text)
  - `css_template` (text|null)
  - `markdown_template` (text|null)
  - `margin_top_mm`, `margin_right_mm`, `margin_bottom_mm`, `margin_left_mm` (numeric)
  - `context_schema` (jsonb)
  - `meta` (jsonb)
  - `user_insert`, `user_update`
- `404`: template o versione inesistente / fuori scope — codice
  `E_DOCUMENTI_NOT_FOUND`. Defense-in-depth: la versione e' ritornata solo
  se il binding `versione.template_documento_id` corrisponde al
  `template_id` del path (un id versione orfano di altro template
  servito tramite path di un template diverso ritorna 404).

### 5. Crea testata template (Tranche E)

#### Input

- Metodo: `POST`
- Path: `/api/v1/documenti/templates/`
- Header sicurezza: `Authorization: Bearer <access_token>`
- Permesso azione: `documenti_template_manage` (`post_permission`)
- Body JSON (campi obbligatori marcati con `*`):
  - `tipo_documento_output_id`* (int positivo)
  - `sorgente_tipo_id`* (int positivo)
  - `emittente_fiscale_id`* (int positivo, **deve essere nello scope dell'utente**)
  - `codice`* (string non vuota, max 120 char)
  - `codice_interno`* (string non vuota, max 120 char)
  - `descrizione`* (string non vuota, max 500 char)
  - `context_builder_code`* (string non vuota, max 160 char — la create non lo confronta col registry: vedi Regole)
  - `file_name_pattern` (string nullable, max 200 char; solo segnaposti semplici, vedi [Asset documentali](#asset-documentali-loghi-firme-immagini))
  - `is_default` (bool, default `false`)
  - `attivo` (bool, default `true`)
  - `meta` (jsonb object)

#### Output

- `200`: dettaglio del template appena creato (stesso shape di "Dettaglio template").
- `400` `E_DOCUMENTI_VALIDATION`:
  - chiave non whitelisted nel payload;
  - campo richiesto mancante o vuoto;
  - `emittente_fiscale_id` fuori dallo scope dell'utente (no `403`/`404` leak);
  - violazione vincolo unique `uq_template_documenti_emittente_sorgente_codice` -> "Esiste gia' un template con questo codice per emittente e sorgente.";
  - violazione `uq_template_documenti_emittente_sorgente_codice_interno` -> idem per codice interno;
  - violazione partial-unique `uq_template_documenti_default_attivo` -> "Esiste gia' un template default attivo per emittente, sorgente e tipo output." (FE deve disabilitare il vecchio default prima di settarne uno nuovo, vedi Regole);
  - FK violation su `tipo_documento_output_id`/`sorgente_tipo_id`/`emittente_fiscale_id` -> messaggio specifico.
- `401`: JWT mancante o non valido.
- `403`: utente senza azione processo `documenti_template_manage` abilitata sul proprio profilo.

### 6. Aggiorna testata template (Tranche E)

#### Input

- Metodo: `PATCH`
- Path: `/api/v1/documenti/templates/<int:template_id>/`
- Header sicurezza: `Authorization: Bearer <access_token>`
- Permesso azione: `documenti_template_manage` (`patch_permission`)
- Body JSON (tutti opzionali; almeno uno obbligatorio):
  - `codice` (string non vuota, max 120)
  - `codice_interno` (string non vuota, max 120)
  - `descrizione` (string non vuota, max 500)
  - `context_builder_code` (string non vuota, max 160)
  - `file_name_pattern` (string nullable, max 200)
  - `is_default` (bool, **non NULL**)
  - `attivo` (bool, **non NULL**)
  - `meta` (jsonb object)

**Campi immutabili dopo create** (rifiutati con `E_DOCUMENTI_VALIDATION`
prima di qualsiasi altra validazione):

- `tipo_documento_output_id`
- `sorgente_tipo_id`
- `emittente_fiscale_id`

Per "spostare" un template ad altro emittente/sorgente/output: creare un
nuovo template e disabilitare il precedente.

#### Output

- `200`: dettaglio del template aggiornato (stesso shape di "Dettaglio
  template"; ricarica via `get_template` per restituire decodifiche
  fresche delle FK).
- `400` `E_DOCUMENTI_VALIDATION`:
  - campo immutabile in payload;
  - chiave extra non whitelisted;
  - `is_default`/`attivo` esplicito a `null`;
  - payload privo di campi aggiornabili dopo validation -> "Nessun campo aggiornabile presente nel payload.";
  - violazione unique/partial-unique come per la create.
- `401`/`403`: come la create.
- `403` `E_DOCUMENTI_TEMPLATE_STANDARD_SOLA_LETTURA`: il template è uno standard
  (lo rifiuta il DB).
- `404` `E_DOCUMENTI_NOT_FOUND`: template inesistente o fuori scope
  emittente. La risposta non distingue i due casi (no leak di esistenza).

### 5-bis. Personalizza un modello standard (dal 2026-10-20)

#### Input

- Metodo: `POST`
- Path: `/api/v1/documenti/templates/<int:template_id>/personalizza/`
- Permesso azione: `documenti_template_manage` (`post_permission`)
- Body JSON:
  - `emittente_fiscale_id`* (int positivo, **nello scope dell'utente**)
  - `is_default` (bool, facoltativo). **Assente = decide il DB** (D-6, dal
    2026-10-21): la copia nasce predefinita se l'azienda non ha già un suo
    predefinito attivo per la coppia (tipo, sorgente), non predefinita se ce
    l'ha. Fino al 2026-10-21 il service la forzava a `true`, e chi aveva già un
    predefinito incontrava l'unico
  - `codice`, `codice_interno`, `descrizione` (string; default: quelli dello
    standard — servono quando l'emittente ha già un modello con quel codice)
  - Un valore `null` vale come assente. Altre chiavi: `400`.

#### Output

Lo fa la funzione madre del DB `documenti.fn_personalizza_template_standard`
(K-6 di `brief-db-modelli-documento-standard`), tutto o niente: crea la
**testata** (copia di tipo output, sorgente, `context_builder_code`,
`file_name_pattern` dello standard; `attivo=true`, `standard=false`) e la
**versione 1 in BOZZA**, copiata dalla **versione con cui lo standard stampa
oggi** (la porta unica `fn_risolvi_template_applicabile`), con
`derivata_da_versione_id` = quella versione. Al service restano la forma del
payload e il perimetro. Finché la bozza non è pubblicata la copia non stampa e
l'emittente resta sullo standard.

- `200`: dettaglio del modello nuovo (shape di "Dettaglio template").
- `400` `E_DOCUMENTI_PERSONALIZZA_NON_STANDARD`: il modello indicato è già di
  un'azienda, non uno standard (lo dice il DB).
- `400` `E_DOCUMENTI_VALIDATION`: chiave fuori contratto; `emittente_fiscale_id`
  mancante o fuori scope; unique violate come nella create (`is_default=true`
  esplicito dove c'è già un predefinito attivo; codice già usato → un `codice`
  proprio).
- `404` `E_DOCUMENTI_NOT_FOUND`: template inesistente o fuori scope.
- `409` `E_DOCUMENTI_TEMPLATE_NON_STAMPABILE`: lo standard oggi non può stampare
  (spento, o senza una versione in vigore); il motivo nel `context`.

### 7. Crea versione BOZZA (Tranche F)

#### Input

- Metodo: `POST`
- Path: `/api/v1/documenti/templates/<int:template_id>/versioni/`
- Permesso azione: `documenti_template_manage` (`post_permission`)
- Body JSON (campi obbligatori marcati con `*`):
  - `titolo`* (string non vuota, max 500)
  - `html_template`* (string non vuota — payload HTML del template)
  - `render_engine_id`* (int positivo, FK su `documenti.render_engine_documento`)
  - `versione_contesto`* (int positivo) — la forma dei dati che la versione
    legge. **Nessun default**, né qui né a DB: la dichiara chi scrive la
    versione (il frontend propone `versione_contesto_builder` del template)
  - `formato_template` (string, un `codice_interno` di `documenti.formati_template`, default `HTML`)
  - `css_template` (string nullable)
  - `markdown_template` (string nullable)
  - `page_format` (string, un `codice_interno` di `documenti.formati_pagina`, default `A4`)
  - `page_orientation` (string, un `codice_interno` di `documenti.orientamenti_pagina`, default `PORTRAIT`)
  - ⭐ I valori ammessi dei tre campi sono i **vocabolari** a DB (dal 2026-10-04,
    `brief-db-vocabolari-versione-template`), non una lista del backend: il frontend li legge dal
    lookup generico (`rel=documenti.formati_template` / `formati_pagina` / `orientamenti_pagina`,
    con `etichetta_key`) e il rifiuto lo da' la FK, tradotto sul campo.
  - `margin_top_mm` / `margin_right_mm` / `margin_bottom_mm` / `margin_left_mm` (number >= 0, default 10; sono accettate anche stringhe numeriche come `"15.00"`, normalizzate dal service)
  - `valido_dal` (date ISO, nullable in BOZZA — diventa obbligatorio in pubblicazione)
  - `valido_al` (date ISO, nullable)
  - `context_schema` (jsonb object, default `{}`)
  - `meta` (jsonb object, default `{}`)
  - `attivo` (bool, default `true`)
  - ⭐ Un campo **omesso** prende il default della **colonna** (formato, pagina, orientamento,
    margini): il drawer della versione lascia vuoti quei campi in creazione e non li manda, cosi'
    il default resta uno solo, a DB.

#### Output

- `200`: dettaglio della versione creata (stesso shape di "Dettaglio versione").
  - `versione`: il numero lo assegna il database alla nascita, il successivo
    all'ultimo del template (trigger `trgfn_template_documenti_versioni_assegna_numero`,
    in fila per template: due creazioni contemporanee prendono due numeri). Non
    si manda: `versione` non è una chiave ammessa nel payload.
  - `stato`: sempre `BOZZA` su create.
- `400` `E_DOCUMENTI_VALIDATION`: chiave non whitelisted, campo richiesto
  mancante (anche `versione_contesto`, col campo), `formato_template`/`page_format`/
  `page_orientation` fuori vocabolario (FK, col campo), margine negativo.
- `404` `E_DOCUMENTI_NOT_FOUND`: template inesistente o fuori scope.

### 8. Aggiorna versione BOZZA (Tranche F)

#### Input

- Metodo: `PATCH`
- Path: `/api/v1/documenti/templates/<int:template_id>/versioni/<int:versione_id>/`
- Permesso azione: `documenti_template_manage` (`patch_permission`)
- Body JSON (tutti opzionali; almeno uno obbligatorio): stesse chiavi della
  create, esclusi i campi calcolati `template_documento_id`, `versione`,
  `stato`. La transizione di stato passa solo dall'endpoint dedicato
  `pubblica/`. `versione_contesto` si cambia qui, solo in BOZZA (da
  PUBBLICATA lo rifiuta anche il trigger A1, dal `20260930-17`).

#### Output

- `200`: dettaglio della versione aggiornata.
- `400` `E_DOCUMENTI_VALIDATION`: chiave extra, payload vuoto post-validation,
  `formato_template`/`page_format`/`page_orientation` fuori vocabolario (FK, col
  campo), margine negativo o non numerico,
  `attivo`/`is_default` esplicito a `null`. I margini provenienti dal DB come
  stringhe decimali (`"15.00"`) sono validi e vengono convertiti prima del write.
- `404` `E_DOCUMENTI_NOT_FOUND`: template/versione inesistente o fuori scope.
- `403` `E_DOCUMENTI_TEMPLATE_STANDARD_SOLA_LETTURA`: versione di un modello
  standard (vale anche per create, delete, clona e pubblica).
- `409` `E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE`: la versione e' in
  stato `PUBBLICATA` (o `OBSOLETA`). Per modificare crea o clona una nuova
  BOZZA. Defense-in-depth: il service applica il check prima del DB; il
  trigger DB A1 (`trgfn_template_documenti_versioni_protect_pubblicata`)
  blocca comunque la mutazione su PUBBLICATA come guardrail finale.

### 9. Elimina versione BOZZA (Tranche F)

#### Input

- Metodo: `DELETE`
- Path: `/api/v1/documenti/templates/<int:template_id>/versioni/<int:versione_id>/`
- Permesso azione: `documenti_template_manage` (`delete_permission`)
- No body.

#### Output

- `200`: `{"data": {"deleted": true, "versione_id": <id>}}`.
- `404` `E_DOCUMENTI_NOT_FOUND`: template/versione inesistente o fuori scope.
- `409` `E_DOCUMENTI_VERSIONE_DELETE_BLOCKED`: la versione e' in stato
  `PUBBLICATA`/`OBSOLETA` oppure e' gia' usata da almeno un documento
  generato. Defense-in-depth: il service applica il check stato; il
  trigger DB A2 (`trgfn_template_documenti_versioni_block_delete`) blocca
  comunque la DELETE come guardrail finale anche per il caso "documenti
  generati collegati" (verifica solo lato DB). Il messaggio è quello del
  catalogo in tutti e due i casi: il check del service non scrive una frase
  sua (dal 2026-11-17).

### 10. Clona versione (Tranche F)

#### Input

- Metodo: `POST`
- Path: `/api/v1/documenti/templates/<int:template_id>/versioni/<int:versione_id>/clona/`
- Permesso azione: `documenti_template_manage` (`post_permission`)
- Body JSON (tutti opzionali): override sui campi del source.
  - `titolo` (string non vuota, max 500)
  - `valido_dal` (date ISO)
  - `valido_al` (date ISO)
  - `attivo` (bool, **non NULL**)
  - `meta` (jsonb object)

#### Output

- `200`: dettaglio della nuova versione clone.
  - Source copiato: `formato_template`, `html_template`, `css_template`,
    `markdown_template`, `render_engine_id`, `page_format`,
    `page_orientation`, `margin_*`, `context_schema`, `versione_contesto`
    (il corpo è lo stesso, quindi legge le stesse chiavi; per preparare la
    forma successiva la si cambia sulla bozza). (`meta` se non overrideato.)
  - Default forzati: `stato='BOZZA'`, `valido_dal=NULL`, `valido_al=NULL`
    (le date di una nuova bozza si fissano alla pubblicazione). Il numero
    `versione` lo assegna il database, come alla creazione.
- `400` `E_DOCUMENTI_VALIDATION`: chiave non whitelisted in payload override.
- `404` `E_DOCUMENTI_NOT_FOUND`: source inesistente o fuori scope.

### 11. Pubblica versione (Tranche F)

#### Input

- Metodo: `POST`
- Path: `/api/v1/documenti/templates/<int:template_id>/versioni/<int:versione_id>/pubblica/`
- Permesso azione: `documenti_template_manage` (`post_permission`)
- Body JSON:
  - `valido_dal`* (date ISO) — obbligatorio per la transizione: il service
    lo chiede prima del verbo (`E_DOCUMENTI_VALIDATION`). Il DB lo pretende
    per ogni stato fuori bozza (`chk_template_documenti_versioni_valido_dal_fuori_bozza`),
    ma dal backend il vincolo non si raggiunge e non ha voce nella mappa.
  - `valido_al` (date ISO, nullable) — se valorizzato deve essere `>= valido_dal`
    (lo giudica il database, non il service: vedi sotto).

#### Output

- `200`: dettaglio della versione pubblicata (`stato='PUBBLICATA'`,
  `valido_dal` valorizzato).
- `400` `E_DATA_AL_MINORE_DAL` (campo `valido_al`): `valido_al < valido_dal`.
  Lo solleva il guard comune `script.trgfn_guard_date_validita` sull'UPDATE
  finale della funzione di pubblicazione, come negli altri scritti delle
  versioni; le chiusure delle versioni precedenti già fatte si annullano con la
  transazione. Dal 2026-09-24 la funzione non ripete più la regola sui
  parametri (brief-db-guard-date-validita §14).
- `400` `E_DOCUMENTI_VALIDATION`:
  - `valido_dal` mancante;
  - versione gia' in `PUBBLICATA` o `OBSOLETA` (idempotenza per design:
    una seconda chiamata dopo la pubblicazione iniziale ritorna 400 con
    "stato_corrente=PUBBLICATA").
- `400` `E_DOCUMENTI_VALIDATION` dal registry: il `context_builder_code` del
  template non è un builder registrato — non c'è una forma con cui
  confrontare, e la pubblicazione non arriva al verbo.
- `409` `E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA`: la versione legge una forma
  dei dati diversa da quella che il builder del template produce oggi. Il
  service passa al verbo la forma del builder (`p_versione_contesto`,
  obbligatorio dal `20260930-21`); il confronto è del DB, prima di chiudere
  qualunque altra versione. La versione resta BOZZA.
- `409` `E_DOCUMENTI_VERSIONE_OVERLAP`: lo solleva il verbo di pubblicazione —
  le date si sovrappongono con un'altra versione attiva, pubblicata o superata
  ma ancora in vigore, e la chiusura automatica non risolve (nuova decorrenza
  uguale o precedente a quella della pubblicata più recente, o dentro una
  superata). Il testo dice all'operatore di scegliere una data di inizio che
  venga dopo l'inizio della pubblicata più recente: la precedente si chiude da
  sola il giorno prima. La versione resta BOZZA. Il giudice è il vincolo
  `ex_template_documenti_versioni_no_overlap_pubblicata`, e il verbo ne rende la
  violazione col codice; il service non traduce niente.
- `409` `E_DOCUMENTI_VERSIONE_PUBBLICA_SPENTA`: la bozza è spenta
  (`attivo = false`). Pubblicata non stamperebbe e chiuderebbe la versione che
  stampa oggi: si riaccende, poi si pubblica. Lo dice il verbo DB, prima di
  chiudere qualunque altra versione; la versione resta BOZZA.
- `404` `E_DOCUMENTI_NOT_FOUND`: template/versione inesistente o fuori scope.

#### Auto-close versione precedente

La pubblicazione passa dalla funzione DB
`documenti.fn_pubblica_template_documento_versione(...)`. Nella stessa
transazione la funzione:

1. blocca le versioni dello stesso template;
2. individua le versioni `PUBBLICATA + attivo` con `valido_dal < nuovo.valido_dal`
   ancora aperte a `nuovo.valido_dal` (`nuovo.valido_al` non entra nel
   giudizio: con date valide è lo stesso insieme delle «sovrapposte»);
3. le porta a `OBSOLETA`;
4. imposta `valido_al = nuovo.valido_dal - 1`;
5. pubblica la nuova `BOZZA`.

I passi 3 e 4 sono una scrittura sola, sotto la porta interna della funzione
(il BE non la apre). Il vincolo EXCLUDE resta il guardrail finale contro
sovrapposizioni non gestibili automaticamente.

⭐ **OBSOLETA stampa ancora fino a `valido_al`** (dal 2026-11-14, `20261114-02`):
la stampabilita' la decide la validita', non lo stato
(`documenti.vw_template_versioni_stampabili`). Una versione pubblicata da domani
porta subito la precedente a OBSOLETA, e oggi la stampa usa ancora quella. La
porta `fn_risolvi_template_applicabile` puo' quindi restituire una versione
OBSOLETA: il BE la usa cosi' com'e', senza ricontrollarne lo stato.

### 12. Builder di contesto registrati (dal 2026-10-03)

- Metodo: `GET`
- Path: `/api/v1/documenti/context-builders/`
- Permesso: livello d'area `documenti` (lettura)
- Output `200`: `{"data": {"results": [{"codice", "versione_contesto"}]}}`, ordinati per codice
  — l'envelope `results` dei lookup.

Il **registro** dei builder (`context_builders.registry.builder_registrati`), cioè cio' che il
processo backend sa davvero costruire, con la forma dei dati di ciascuno. ⭐ E' la tendina
«Context builder» del drawer del template: fino al 2026-10-03 il frontend ne teneva una copia
scritta a mano, con un flag «registrato» anch'esso a mano. Il registro e' di processo
(`VenditeConfig.ready()`), non del DB. L'etichetta la danno i locales
(`documenti.context_builders.<CODICE>`), con ripiego sul codice.

---

## Regole

- **Scope operatore**: tutti gli endpoint applicano lo scope emittente
  via `PermissionResolver.get_emittenti_pk_ids(user)`. Operatore con
  emittenti assegnati vede solo i template dei propri emittenti; il
  `SUPER_ADMIN` vede tutto. I modelli standard sono visibili a
  tutti, anche con whitelist vuota (che mostra i soli standard). Utente
  assente o anonimo: `E_SCOPE_SENZA_UTENTE`, un rifiuto e non una lista vuota.
- **Lookup vs scope**: il filtro query `emittente_fiscale_id` si applica
  *dentro* lo scope. Un operatore che chiede `?emittente_fiscale_id=999`
  fuori dal proprio scope ottiene comunque lista vuota (no
  `forbidden`/`leak`).
- **Search ricerca testuale**: le colonne le decide il catalogo della lista
  (BB `add_ricerca_full_condition`, dal 2026-09-24). Da un carattere, senza
  400 (tabella di configurazione, Tid 2026-09-24); search vuota = nessun filtro.
- **Paginazione**: `limit` in `[1, 200]` (default 25), `offset >= 0`.
  Tiebreaker `t.id` per una paginazione deterministica anche con duplicati
  sulla colonna di sort.
- **Whitelist ORDER BY**: solo le 11 colonne di `TEMPLATES_ORDER_COLUMNS`
  (vedi §1) sono ammesse. Valori fuori whitelist -> `400 E_DOCUMENTI_VALIDATION`
  con elenco delle colonne ammesse (defense-in-depth lato repository,
  fail prima del round-trip DB).
- **Validazione `stato` versione**: il caller passa lowercase o uppercase;
  il service normalizza a UPPER e confronta con `{BOZZA,PUBBLICATA,OBSOLETA}`.
  Set chiuso allineato al CHECK DB.
- **Defense-in-depth versione**: `get_versione` in repository binda
  `template_documento_id`; la view passa il template_id dal path. Un id
  versione di un template diverso non e' mai esposto via path di un
  altro template.
- **Idempotency-Key**: nessun endpoint lo richiede.
- **Versione: ciclo vita di stato e immutabilita'**:
  - `BOZZA` -> editable (PATCH) ed eliminabile (DELETE) finche' non viene
    referenziata da documenti generati;
  - `BOZZA -> PUBBLICATA` solo via endpoint `pubblica/`, mai via PATCH
    diretto. Richiede `valido_dal NOT NULL`.
  - `PUBBLICATA` e `OBSOLETA` -> immutabili, stato compreso (trigger DB A1
    + service guard). Per modificare, `clona` la versione in nuova BOZZA.
  - `OBSOLETA` -> stato terminale. La transizione `PUBBLICATA -> OBSOLETA`
    e' eseguita solo dalla funzione DB di pubblicazione quando una nuova
    versione successiva sostituisce la precedente; fino al suo `valido_al`
    la versione OBSOLETA stampa ancora.
- **Numero versione dal database**: ogni versione nuova (creazione, clone,
  «personalizza») riceve il successivo all'ultimo del suo template dal trigger
  `trgfn_template_documenti_versioni_assegna_numero`, sotto un lock di
  transazione per template: le nascite contemporanee si mettono in fila e non
  c'è gara da ripetere. Dopo la nascita il numero è fermo (lucchetto di
  colonna, `E_CODICE_NON_MODIFICABILE`).
- **Pubblicazione e overlap**: il comando `pubblica/` delega alla funzione DB
  `documenti.fn_pubblica_template_documento_versione(...)`. La funzione blocca
  le versioni dello stesso template, chiude a `nuovo.valido_dal - 1` le
  `PUBBLICATA` con decorrenza strettamente precedente ancora aperte a quella data,
  le porta a `OBSOLETA` e pubblica la nuova `BOZZA`. Il vincolo GiST EXCLUDE
  `ex_template_documenti_versioni_no_overlap_pubblicata` (PUBBLICATA e OBSOLETA)
  resta il giudice delle sovrapposizioni che la chiusura non risolve e delle
  pubblicazioni concorrenti: la funzione ne rende la violazione come
  `E_DOCUMENTI_VERSIONE_OVERLAP`.
- **`is_default` partial-unique senza demote automatico**: setting
  `is_default=true` su create/update (e su personalizza, quando e' esplicito) mentre esiste gia' un altro
  template default attivo per `(tipo_documento_output_id, sorgente_tipo_id,
  emittente_fiscale_id)` ritorna `400 E_DOCUMENTI_VALIDATION`. Il FE
  deve disabilitare il vecchio default (`PATCH is_default=false`) prima
  di settare il nuovo. Decisione di design: nessuna magia in transazione
  2-step lato BE.
- **`context_builder_code` e registry**: create e update controllano solo il
  formato (string non vuota), quindi si può creare un template che punta a un
  builder non registrato. Il registry
  (`apps.documenti.services.context_builders.registry`) lo consultano: il
  dettaglio template (`versione_contesto_builder`, `null` se non registrato),
  la pubblicazione (`400` se non registrato), generazione e anteprima, e
  `GET context-builders/` (§12).
- **Campi immutabili in update** (`tipo_documento_output_id`,
  `sorgente_tipo_id`, `emittente_fiscale_id`): rifiutati prima della
  validazione `validate_allowed_keys` per messaggio parlante. La chiave
  logica del template e' la tripla (output, sorgente, emittente):
  cambiarla equivale a creare un template diverso.
- **Scope emittente in create**: l'`emittente_fiscale_id` del payload
  deve appartenere alla whitelist `PermissionResolver.get_emittenti_pk_ids`
  dell'utente. Il `SUPER_ADMIN` non ha restrizione (la FK DB blocca id
  inesistenti). Operatore fuori scope -> `400 E_DOCUMENTI_VALIDATION`
  (no `403`/`404`: l'utente conosce gia' il proprio scope dal `/me/`).
- **JWT obbligatorio** su tutte le 13 rotte di `/api/v1/documenti/` (template,
  risoluzione, versioni e comandi, personalizza, context-builders, asset).

---

## Dipendenze DB

- `documenti.template_documenti` — testata template
- `documenti.template_documenti_versioni` — versioni (HTML/CSS/markdown)
- `documenti.tipi_documento_output` (INNER JOIN decodifica)
- `documenti.render_engine_documento` (INNER JOIN decodifica)
- `config.sorgenti` (INNER JOIN decodifica)
- `anagrafiche.emittenti_fiscali` (LEFT JOIN decodifica + scope: lo standard non ha emittente)
- `script.fn_get_emittenti_scope_pk_ids` (via `PermissionResolver.get_emittenti_pk_ids`; fino al 2026-09-12 questa riga nominava una `fn_get_emittenti_for_user` che non esiste)

Nessuna funzione DB applicativa intermedia: query raw SQL parametriche
nel repository.

---

## Permessi

- **Lettura** (endpoint 1-4, risoluzione §1-bis, context-builders §12): livello area `documenti` >= LETTURA. Nessun
  `permission_codename` aggiuntivo richiesto sulla view.
- **Scrittura testata** (endpoint 5-6, Tranche E):
  - `ApiTemplateList.post_permission = "documenti_template_manage"`
  - `ApiTemplateDetail.patch_permission = "documenti_template_manage"`
- **Scrittura versioni** (endpoint 7-11, Tranche F): stesso permesso
  `documenti_template_manage` su:
  - `ApiTemplateVersioniList.post_permission`
  - `ApiTemplateVersioneDetail.patch_permission` + `delete_permission`
  - `ApiTemplateVersioneClona.post_permission`
  - `ApiTemplateVersionePubblica.post_permission`
- **Personalizza** (§5-bis): `ApiTemplatePersonalizza.post_permission = "documenti_template_manage"`.
- **Asset**: upload (`POST asset/`) e PATCH metadati con
  `documenti_asset_manage`; lettura, download e miniatura col livello d'area.
- **Generazione/lista/download PDF**: permessi del dominio sorgente (area
  `vendite` + oggetto della sorgente), vedi
  [api_documenti_per_sorgente](api_documenti_per_sorgente.md).

Vedi Decisione 75 in `sviluppo-documenti.md` §10.

---

## Codici errore

| Codice | HTTP | Quando |
|---|---|---|
| `E_DOCUMENTI_VALIDATION` | 400 | `stato` versione fuori whitelist; `template_id`/`versione_id` non interi positivi; in write: chiave non whitelisted, campo richiesto mancante, campo immutabile, `emittente_fiscale_id` fuori scope, margini non numerici/negativi, violazioni unique/partial-unique/FK del DDL; pubblicazione: `valido_dal` mancante, stato non BOZZA |
| `E_DATA_AL_MINORE_DAL` | 400 | `valido_al < valido_dal` in create/clone/update/pubblicazione di una versione e in upload/PATCH di un asset: guard comune `script.trgfn_guard_date_validita`, campo `valido_al`. Il service non lo anticipa (dal 2026-09-23) |
| `E_DOCUMENTI_VERSIONE_OVERLAP` | 409 | pubblicazione con overlap residuo verso un'altra versione attiva, `PUBBLICATA` o `OBSOLETA` ancora in vigore, che la chiusura automatica non risolve: lo solleva il verbo di pubblicazione dal vincolo `ex_template_documenti_versioni_no_overlap_pubblicata`. Testo: «Le date di validita' si sovrappongono con un'altra versione attiva del template, pubblicata o superata ma ancora in vigore. Scegli una data di inizio che venga dopo l'inizio della versione pubblicata piu' recente: la precedente si chiude da sola il giorno prima.» |
| `E_DOCUMENTI_NOT_FOUND` | 404 | template/versione inesistente o fuori scope emittente (no leak) |
| `E_DOCUMENTI_TEMPLATE_STANDARD_SOLA_LETTURA` | 403 | scrittura su un modello standard o su una sua versione (trigger `trgfn_template_standard_guard_sola_lettura`) |
| `E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE` | 409 | tentativo di modificare una versione `PUBBLICATA` o `OBSOLETA`, stato compreso (Tranche F; OBSOLETA dal `20261114-04`). Trigger DB A1 + service guard |
| `E_DOCUMENTI_VERSIONE_PUBBLICA_SPENTA` | 409 | pubblicazione di una bozza spenta (`fn_pubblica_template_documento_versione`) |
| `E_DOCUMENTI_VERSIONE_STATO_FUORI_VERBO` | 500 | una versione nasce fuori bozza o ne esce senza il verbo di pubblicazione (`trgfn_template_documenti_versioni_protect_pubblicata`). Il backend crea solo bozze e pubblica dal verbo: se arriva, è rotto il chiamante |
| `E_DOCUMENTI_COPIA_DOCUMENTO_DIVERSO` | 500 | copia di una versione in un template di un altro documento (`fn_crea_bozza_da_versione`). Il clone copia nello stesso template, «personalizza» nel modello della stessa coppia: se arriva, è rotto il chiamante |
| `E_DOCUMENTI_VERSIONE_DELETE_BLOCKED` | 409 | tentativo di eliminare versione non-BOZZA o gia' usata da documenti generati (Tranche F). Trigger DB A2 + service guard |
| `E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA` | 409 | pubblicazione (e generazione/anteprima) di una versione che legge una forma dei dati diversa da quella del builder (`fn_guard_versione_contesto`, §11) |
| `E_DOCUMENTI_VERSIONE_CONTESTO_NON_VERIFICABILE` | 500 | `fn_guard_versione_contesto` chiamata senza versione o senza forma dei dati: un builder che non dichiara la sua forma. Se arriva, è rotto il chiamante |
| `E_DOCUMENTI_PERSONALIZZA_NON_STANDARD` | 400 | «personalizza» su un modello che è già di un'azienda (`fn_personalizza_template_standard`, §5-bis) |
| `E_DOCUMENTI_TEMPLATE_NON_STAMPABILE` | 409 | «personalizza» di uno standard che oggi non stampa (spento o senza versione in vigore); motivo nel `context` |
| `E_DOCUMENTI_FORMATO_NON_AMMESSO` | 400 | upload di un asset in un formato che il suo tipo non ammette (`trgfn_guard_formato_ammesso`) |
| `E_DOCUMENTI_ASSET_FILE_IMMUTABILE` | 409 | modifica del file di un asset (storage, hash, dimensione, MIME, nome): trigger A4. Il PATCH non espone quei campi |
| `E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE` | 409 | cambio d'azienda di un asset (lucchetto di colonna). Il PATCH non espone il campo |
| `E_DOCUMENTI_ASSET_DELETE_BLOCKED` | 409 | cancellazione fisica di un asset: trigger A3. Nessuna rotta DELETE |
| `E_DOCUMENTI_RENDER_FAILED` | 500 | render fallito: anche costrutto rifiutato dalla sandbox, segnaposto del nome del file non ammesso o senza valore, asset non risolto, schema di risorsa non ammesso, dato di pagina assente, miniatura illeggibile |
| `E_DOCUMENTI_STORAGE_FAILED` | 500 | storage non disponibile, o file che non corrisponde allo `sha256` registrato |

L'elenco completo dei codici `E_DOCUMENTI_*` (con classe e frase) è il catalogo
generato `apps.core.services.error_policies_generated`; questa tabella riporta
quelli che le rotte di questa pagina possono restituire.

**Mapping vincoli DB -> messaggio applicativo** (via
`apps.core.services.payload_helpers.map_integrity_error` su frammento
nome vincolo, case-insensitive):

| Vincolo DDL | Frammento match | Messaggio |
|---|---|---|
| `uq_template_documenti_emittente_sorgente_codice` | `uq_template_documenti_emittente_sorgente_codice` | "Esiste gia' un template con questo codice per emittente e sorgente." |
| `uq_template_documenti_emittente_sorgente_codice_interno` | `uq_template_documenti_emittente_sorgente_codice_interno` | "Esiste gia' un template con questo codice interno per emittente e sorgente." |
| `uq_template_documenti_default_attivo` (partial unique) | `uq_template_documenti_default_attivo` | "Esiste gia' un template default attivo per emittente, sorgente e tipo output." |
| FK `tipo_documento_output_id` | `tipo_documento_output_id_fkey` | "tipo_documento_output_id non valido (FK su documenti.tipi_documento_output)." |
| FK `sorgente_tipo_id` | `sorgente_tipo_id_fkey` | "sorgente_tipo_id non valido (FK su config.sorgenti)." |
| FK `emittente_fiscale_id` | `emittente_fiscale_id_fkey` | "emittente_fiscale_id non valido (FK su anagrafiche.emittenti_fiscali)." |

---

## Note di migrazione

- Endpoint nuovi: nessuna retro-compatibilita' richiesta.
- `tipi_documento_output.area_funzionale_id` previsto in §5.1 originale
  non e' atterrato in Fase A (DDL `20260429-52`): la decodifica per area
  passa via `aree_funzionali.schema_db`. Se in futuro servira', sara'
  una micro-tranche DB additiva.
- Set CHECK chiuso v1 di `template_documenti_versioni.stato`:
  `BOZZA`, `PUBBLICATA`, `OBSOLETA` (DDL `20260429-54`). Estensioni
  Fase B via migration successiva.
- Set CHECK chiuso v1 di `documenti_generati_eventi.evento_tipo`:
  `GENERATO`, `SCARICATO`, `STORAGE_ORPHAN` (DDL `20260503-06`); da allora
  esteso (per esempio `RISTAMPA_FEDELE`, `20260803-05`): l'elenco vigente è il
  CHECK `chk_documenti_generati_eventi_evento_tipo` nella doc DB.
  L'INSERT lato BE non passa `tx_id` esplicito: lo popola la regola 4
  dell'automation (Decisione 76 — nota implementativa team DB).
- Tranche E (CRUD admin testata template, 2026-05-03): nessuna `DELETE`
  fisica esposta. Il "delete" in UX e' un PATCH `attivo=false` —
  pattern coerente con `catalogo` / `categorie_clienti`. Il record DB
  resta come storia per le versioni gia' pubblicate e per i documenti
  gia' generati.
- `is_default` partial-unique senza demote automatico: scelta esplicita
  per evitare side-effect non visibili al caller. Comportamento
  multi-template default va orchestrato dal FE (disabilita vecchio,
  abilita nuovo) o, in futuro, da un endpoint comando dedicato
  (`POST .../templates/<id>/set-default/`).
- Tranche F (CRUD versioni + comandi clona/pubblica, 2026-05-03):
  `DELETE` versione e' fisica (hard) ma vincolata dal trigger DB A2 a
  versioni `BOZZA` non ancora referenziate da `documenti.documenti_generati`.
  Le versioni `PUBBLICATA`/`OBSOLETA` restano nel DB per audit dei
  documenti generati che le usano (integrita' referenziale storica).
- Pubblicazione con auto-close DB (2026-05-06): il precedente comportamento
  "no auto-close" e' stato sostituito da una funzione DB atomica dedicata,
  per allineare il ciclo versioni template al pattern di sostituzione delle
  versioni listino. Il FE non orchestra piu' la chiusura della versione
  precedente.

---

## Asset documentali (loghi, firme, immagini)

Gli asset sono i file che i template incorporano: logo dell'emittente, firma,
timbro. Vivono per conto loro perche' hanno **validita' temporale** — un logo
cambia, e le ristampe di ieri devono continuare a mostrare quello di ieri.

| | |
|---|---|
| **Lista** | `GET /api/v1/documenti/asset/` — `search`, `attivo`, `asset_tipo_id`, `emittente_fiscale_id`, `utilizzabili`, `limit` (default 25, max 200), `offset`, `order_by` (whitelist `ASSET_ORDER_COLUMNS`, default `codice`; fuori whitelist `400`; ⛔ `valido_al` non ordina dal 2026-11-24, D-4 di brief-db-lista-colonna-vuoto-in-ordine: la lista di catalogo degli asset non ha la colonna, e `order_by=valido_al` è un `400`), `order_dir` (assente: `asc` su ogni colonna, date comprese: la regola «le date partono `desc`» è ritirata dal 2026-11-24). Ogni riga porta il tipo come `asset_tipo_codice`, `asset_tipo_descrizione` e, dal 2026-11-16, `asset_tipo_etichetta_key` (l'indirizzo i18n che la lista traduce). ⚠️ dal 2026-09-27 la paginazione è `limit`/`offset` (`page`/`page_size` non sono letti); lo schema OpenAPI dichiara `limit`/`offset` |
| **Upload** | `POST /api/v1/documenti/asset/` — **multipart**: campo `file` piu' l'anagrafica (`codice`, `codice_interno`, `descrizione`, `asset_tipo_id`, `emittente_fiscale_id`, `valido_dal`, `valido_al`, `attivo`, `meta`). I metadati si possono passare come campi form singoli **oppure** come JSON nel campo `metadati`: la view accetta entrambe le forme. Il formato del file lo giudica il DB alla nascita della riga: un MIME che il tipo di asset non ammette (`documenti.tipi_asset_documento_formati`) è `400` `E_DOCUMENTI_FORMATO_NON_AMMESSO`, e il file non viene scritto. Dimensione massima dal parametro `documenti_asset_upload_max_mb` |
| **Dettaglio / aggiorna** | `GET` `PATCH /api/v1/documenti/asset/{asset_id}/` — la `PATCH` tocca i soli **metadati** `descrizione`, `valido_dal`, `valido_al`, `attivo`, `meta`. Il file e l'azienda non cambiano: li proteggono il trigger A4 (`E_DOCUMENTI_ASSET_FILE_IMMUTABILE`) e il lucchetto di colonna (`E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE`). Per un file nuovo si carica un asset nuovo |
| **Download** | `GET /api/v1/documenti/asset/{asset_id}/file/` — il file originale, come `attachment`; il nome in `Content-Disposition` ha le due forme di [api_documenti_per_sorgente](api_documenti_per_sorgente.md), §3.8 |
| **Miniatura** | `GET /api/v1/documenti/asset/{asset_id}/miniatura/` — vedi sotto |

Upload e PATCH chiedono l'azione `documenti_asset_manage`.

### Miniatura di un asset

`GET /api/v1/documenti/asset/{asset_id}/miniatura/`, nessun parametro; livello
d'area `documenti`. Risposta binaria inline: PNG di lato massimo 128 px per le
immagini raster, il file così com'è per un SVG. Header `ETag`
(`"<sha256>-128"`) e `Cache-Control: private, no-cache`: con `If-None-Match`
uguale risponde `304` senza corpo (lo scope si controlla prima dell'ETag).
Errori: `404` `E_DOCUMENTI_NOT_FOUND` (inesistente o fuori scope), `400`
`E_DOCUMENTI_VALIDATION` (l'asset non è un'immagine), `E_DOCUMENTI_RENDER_FAILED`
(immagine illeggibile).

⛔ **Non esiste la DELETE, ed e' un divieto del database**: il trigger A3 blocca
la cancellazione fisica. Per «togliere» un asset si usa `PATCH attivo=false`
oppure `valido_al=<data passata>`.

⭐ E' la stessa logica della ristampa fedele: un asset cancellato davvero
renderebbe **irriproducibile** ogni documento che lo incorporava — la
riproducibilita' si difende impedendo la cancellazione, non sperando che
nessuno la faccia.

La lista e' `is_search_endpoint` (throttling di ricerca). `search`: le colonne le
decide il catalogo della lista `documenti.template_asset`; da un carattere, senza
400 (tabella di configurazione, Tid 2026-09-24). ⛔ Il `codice_interno` non si cerca (dal 2026-09-24).

### Come un template richiama un asset

Nell'HTML o nel CSS di una versione un asset si richiama per **`codice_interno`**,
con lo schema `asset:`:

```html
<img src="asset:LOGO_INTESTAZIONE">
<link rel="stylesheet" href="asset:STILE_BASE">
```

```css
.firma { background: url(asset:FIRMA_AD); }
```

Il `codice_interno` non si modifica (lock automatico del DB), mentre il `codice`
e' un'etichetta che si puo' cambiare: per questo il riferimento sta sul primo.

**Che cosa il render carica**, ed e' una lista chiusa:

| Riferimento | Esito |
|---|---|
| `asset:<codice_interno>` | l'asset **dello stesso emittente del template**. Nella generazione e nell'anteprima deve essere attivo e valido oggi; nella **ristampa fedele** vale anche se oggi e' scaduto o disattivato, perche' e' il file di allora |
| `data:...` | ammesso: il contenuto e' gia' nella stringa |
| `file:`, `http:`, `https:`, ogni altro schema | **rifiutato** |

Gli asset di un altro emittente non si vedono, e non esiste un livello globale
da usare come ripiego.

⭐ **Il filtro `utilizzabili` della lista** (`true` = solo gli asset attivi e
validi oggi, `false` = solo gli altri, assente = tutti) usa **la stessa
condizione** con cui il render risolve `asset:` (`_ASSET_UTILIZZABILE_OGGI` nel
repository). È quello che usa l'editor dei template per proporre gli asset da
richiamare: un asset proposto lì non viene rifiutato alla stampa per scadenza.
È un **filtro**, non un perimetro: la lista di amministrazione degli asset
continua a mostrarli tutti.

Ogni rifiuto **ferma il render** con `E_DOCUMENTI_RENDER_FAILED` e l'URL nel
`detail`: un asset che l'emittente non ha, uno schema non ammesso, anche dentro
un SVG o un CSS importato. Un PDF senza logo e senza errore non esce mai. Un
render carica al massimo 50 risorse: e' il limite che ferma un CSS che importa
se stesso. Se il file sullo storage non corrisponde allo `sha256` registrato, il
render si ferma con `E_DOCUMENTI_STORAGE_FAILED`.

Decisioni e motivi: `work-done/2026/brief-be-documenti-risorse-esterne-render-pdf.md`.

⛔ **Il sorgente del template gira in una sandbox** (Jinja2 `ImmutableSandboxedEnvironment`,
2026-12-25): il template legge il contesto e usa filtri e costrutti di Jinja, ma non risale agli
interni di Python (attributi con l'underscore, come `__class__` e `__globals__`) e non modifica le
liste e i dizionari del contesto. Un tentativo ferma il render con `E_DOCUMENTI_RENDER_FAILED`.
Vale per generazione, anteprima e ristampa. Non c'è un tetto a tempo e memoria.

**Il nome del file** (`file_name_pattern`) ammette solo segnaposti di lettura: `{numero}` o
`{fattura[numero]}`, che camminano sui dizionari del contesto fino a un valore semplice. Ogni altra
graffa (attributi con il punto, formati come `{numero:05d}`) e ogni segnaposto che nel contesto non
esiste danno `E_DOCUMENTI_RENDER_FAILED` alla generazione: il salvataggio del template non li controlla.
Un segnaposto che esiste ma è **vuoto**, come il numero di una bozza in anteprima, cade coi separatori
che lo precedono: `ddt-{ddt[numero]}.pdf` dà `ddt.pdf`; se non resta niente, il nome è il codice del
template. I caratteri che un nome di file non ammette (barre, due punti, virgolette…) diventano `-`:
la fattura `12/2026` si salva come `fattura-12-2026.pdf`. Vale anche per il codice del template, quando fa da
nome. Se il pattern non finisce in `.pdf`, l'estensione si aggiunge.

**La pagina la decidono le colonne della versione** (dal 2026-10-04, D-1 strada A e R-BE-V2a di
`brief-db-vocabolari-versione-template`): formato (`page_format`), orientamento
(`page_orientation`) e i quattro margini (`margin_*_mm`). Il render compone una regola
`@page { size: <formato> <orientamento>; margin: <top> <right> <bottom> <left>mm }` e la applica
**sopra** il CSS del template:

* un `@page` scritto nel template (nel CSS o in uno `<style>` dell'HTML) **non** cambia
  formato, orientamento né margini: le colonne vincono sempre. Restano del template le altre
  dichiarazioni dell'`@page`, cioè i box di margine (`@bottom-left` e simili: piè di pagina,
  numeri di pagina);
* un dato di pagina assente o non valido **ferma il render** con `E_DOCUMENTI_RENDER_FAILED`
  e il campo nel `detail`: niente A4 di ripiego;
* vale anche per la **ristampa fedele**, che usa le colonne della versione di allora.

