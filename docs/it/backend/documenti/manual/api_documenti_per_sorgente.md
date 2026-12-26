# API — documenti generati per sorgente (la mappa delle rotte)

## Scopo

Dire **quale URL chiamare** per stampare, scaricare e ristampare il documento di
una sorgente — preventivo, offerta, contratto, ordine, DDT, fattura — e cosa
cambia da un dominio all'altro.

⚠️ **Questa pagina e' la mappa, non il manuale del motore.** Il *perche'* dei
percorsi documentali sta in [api_ristampa_fedele](api_ristampa_fedele.md), gli
helper condivisi in [api_documenti_helpers](api_documenti_helpers.md), il lato
amministrativo (template, versioni, asset) in
[api_documenti_templates](api_documenti_templates.md). Qui ci sono i path, che
in quelle pagine non compaiono mai per esteso — ed e' il motivo per cui questa
pagina esiste: **le rotte c'erano, cercabili no.**

> Scritta il 2026-08-19 chiudendo il buco piu' grande dell'analisi di copertura
> ([analisi-copertura-doc-api-vendite-core](../../../dev/work-done/2026/analisi-copertura-doc-api-vendite-core.md)):
> 26 rotte su 6 domini, nessuna nominata da nessun `.md`.

## Contesto

Le view **non sono sei copie**: nascono da una factory,
`build_documenti_sorgente_views(...)` in
`apps/documenti/api/sorgente_documenti_views.py`, che costruisce le otto view di
un dominio; ogni dominio dichiara solo i propri delta in
`apps/vendite/api/<dominio>_documenti_views.py` (repository, service, messaggi,
codice sorgente). Quindi **il comportamento e' lo stesso ovunque**, e questa
pagina lo descrive una volta sola.

Le rotte vivono sotto il path del **dominio** (`/api/v1/vendite/<dominio>/...`),
non sotto `/api/v1/documenti/`: quello e' il motore, questi sono i suoi usi.

## 1. La matrice — chi espone cosa

`{id}` = id della sorgente. Tutte le rotte sono sotto
`/api/v1/vendite/<dominio>/{id}/`.

| dominio | `codice_interno` sorgente | `emetti/` | `documenti/genera/` | `documenti/anteprima/` | `documenti/` | `…/allegati/` | `…/file/` | `…/file/{file_id}/` | `…/ristampa/` |
|---|---|:--:|:--:|:--:|:--:|:--:|:--:|:--:|:--:|
| `preventivi` | `PREVENTIVO` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `offerte` | `OFFERTA_COMMERCIALE` | ✅ | ⛔ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `contratti` | `CONTRATTO` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `ordini` | `ORDINE_VENDITA` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `ddt` | `DDT_VENDITA` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `fatture` | `FATTURA` | ⛔ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

**Le due caselle vuote sono volute, e sono asimmetrie di dominio, non buchi:**

* **fatture senza `emetti/`** — una fattura non si «emette» a mano: la produce la
  pipeline di fatturazione. Qui si stampa e si ristampa. Nel codice e' il
  parametro `emetti_call=None`, che *non costruisce* la view;
* **offerte senza `documenti/genera/`** — l'offerta si stampa **una volta**, con
  `emetti/` (transizione + PDF + allegati in un colpo). La view esiste nella
  factory ma non e' cablata: e' dichiarato in `offerte_documenti_views.py`.

## 2. I quattro percorsi, e quale scegliere

E' la distinzione che [api_ristampa_fedele](api_ristampa_fedele.md) spiega per
esteso, qui in forma di tabella decisionale:

| voglio… | endpoint | scrive a DB? | produce |
|---|---|---|---|
| **vedere come verra'** prima di decidere | `POST /api/v1/vendite/<dominio>/{id}/documenti/anteprima/` | **no**, niente record e niente file | PDF `inline`, temporaneo |
| **emettere** il documento avanzando lo stato | `POST /api/v1/vendite/<dominio>/{id}/emetti/` | si', transizione + record + file + allegati | JSON con `{<dominio>, documento}` |
| **generare un documento nuovo** (senza toccare lo stato) | `POST /api/v1/vendite/<dominio>/{id}/documenti/genera/` | si', record + evento `GENERATO` | JSON del documento |
| **vedere o riscaricare l'originale** | `GET /api/v1/vendite/<dominio>/{id}/documenti/{doc}/file/` | evento `SCARICATO` | il file di allora, byte per byte |
| **riprodurre l'originale** anche senza file salvato | `GET /api/v1/vendite/<dominio>/{id}/documenti/{doc}/ristampa/` | solo l'evento di audit | PDF ri-renderizzato `inline` |

⚠️ **`genera/` non e' una ristampa** — su un documento del 2025 produce il
modello di oggi con i dati di oggi. Fino al 2026-08-03 il commento nel codice lo
chiamava «ristampa», e il nome faceva credere al chiamante di avere una cosa che
non aveva. La ristampa vera e' `…/ristampa/`.

## 3. Gli endpoint

### 3.1 `POST /api/v1/vendite/<dominio>/{id}/emetti/` — multipart

Transizione di stato del dominio **+** generazione del documento **+** allegati,
in **una** transazione.

| | |
|---|---|
| **Content-Type** | `multipart/form-data` (come `POST …/allegati/`; gli altri `POST` sono JSON) |
| **Campi** | `template_documento_id` (int, opz.) · `tipo_documento_output_id` (int, opz.) · `allegati` (file multipli, opz.) |
| **Risposta 200** | `{"data": {"<chiave dominio>": {...}, "documento": {...}}}` — la chiave e' `preventivo`, `offerta`, `contratto`, `ordine`, `ddt` |

⭐ **L'ordine dentro l'atomic non e' un dettaglio**: prima la transizione, poi la
generazione (savepoint annidato). Cosi' lo snapshot del contesto vede lo stato
gia' avanzato — **numero e stato assegnati dai trigger DB finiscono nel PDF** — e
se il render fallisce il rollback annulla anche la transizione: niente documento
orfano, niente stato avanzato senza stampa.

### 3.2 `POST /api/v1/vendite/<dominio>/{id}/documenti/genera/`

Body JSON: `template_documento_id` (opz.), `tipo_documento_output_id` (opz.).
Senza `template_documento_id` il modello lo sceglie il DB
(`documenti.fn_risolvi_template_applicabile`), a **due livelli**: il
predefinito dell'emittente, se l'emittente ha modelli suoi che possono stampare
per (tipo, sorgente); altrimenti il predefinito **standard**. Con l'override il
modello deve essere della stessa sorgente e dello stesso emittente, oppure uno
standard. Rifiuti della risoluzione: `409` `E_DOCUMENTI_TEMPLATE_SENZA_PREDEFINITO`
(l'emittente ha modelli ma nessuno predefinito: lo standard non subentra), `404`
`E_DOCUMENTI_TEMPLATE_NON_RISOLTO` (né modello dell'emittente né standard
utilizzabile), `500` `E_DOCUMENTI_TEMPLATE_AMBIGUO` (senza
`tipo_documento_output_id` su una sorgente con più tipi).
Con `template_documento_id` il modello non si sceglie, **si verifica** con la
stessa funzione: `400` `E_DOCUMENTI_TEMPLATE_NON_COERENTE` (non adatto al
documento: sorgente, tipo o emittente; motivo nel `context`), `409`
`E_DOCUMENTI_TEMPLATE_NON_STAMPABILE` (oggi non può stampare: spento, senza
versione in vigore; motivo nel `context`).
Una fattura che cambia mentre si stampa non si salva: `409` `E_CORREZIONE_GIA_APERTA`
(correzione aperta) o `E_DOCUMENTI_SORGENTE_CAMBIATA` (corretta e richiusa, o numero
recuperato): si stampa di nuovo.
Risposta **200** con il documento (anche nello schema OpenAPI); scrive il record
e l'evento `GENERATO`. Stessa risoluzione per `emetti/` e `anteprima/`.

### 3.3 `POST /api/v1/vendite/<dominio>/{id}/documenti/anteprima/`

Stesso body di `genera/`. Risposta **binaria**: `application/pdf`,
`Content-Disposition: inline`, `Content-Length` valorizzato. **Non scrive
niente** — nessun record, nessun file, nessun evento.

Il frontend la **mostra a video** (dal 2026-12-21; prima la scaricava): il pulsante PDF di un documento in bozza, «Vedi
stampa» della fattura, la dialog di emissione.

### 3.4 `GET /api/v1/vendite/<dominio>/{id}/documenti/`

Lista a catalogo `documenti.documenti_sorgente` (dal 2026-09-27: contratto di
lista standard; fino ad allora `page`/`page_size` con default 50, che il FE non
passava — la lista troncava in silenzio).

| query param | effetto |
|---|---|
| `search` | ricerca libera sulle colonne accese a catalogo (`titolo`, `nome_file`) |
| `limit` / `offset` | paginazione (default 25, **max 200**) |
| `order_by` | whitelist `DOCUMENTI_SORGENTE_ORDER_COLUMNS` (`progressivo_sorgente`, `generato_at`, `titolo`, `nome_file`, `stato`); senza = `generato_at DESC` |
| `order_dir` | `asc` / `desc`. Assente: `asc` sulla colonna chiesta, date comprese; `desc` solo senza `order_by` o su `generato_at`, il default della lista (dal 2026-11-24 nessuna colonna ha un verso di partenza proprio: la regola «le date partono `desc`» è ritirata) |
| `emittente_fiscale_id` | PK dell'emittente del documento — `lista_emittente_param`: scioglie il cancello di perimetro per chi vede più emittenti (il dialog lo passa dal documento aperto). Non filtra |

Risposta: envelope di lista `{count, results}` (`pagina_con_totale`, [api.md §Paginazione](../../../dev/api.md)). `422 E_UI_LISTA_EMITTENTE_DA_SCEGLIERE` con più
emittenti nello scope e nessun `emittente_fiscale_id`.

⭐ **La stampa superata** (dal 2026-12-25): ogni riga porta `superata`, vero quando la stampa porta un dato che il
documento non ha più, come il numero tolto da un recupero. La regola è di `documenti.fn_documento_generato_superato`,
chiamata per le sole righe mostrate; il frontend mostra il segno accanto allo stato e non legge la cronologia.

⭐ **La capability «Invia per email»** (dal 2026-12-20,
[brief-db-email-documenti-stampati](../../../dev/work-done/2026/brief-db-email-documenti-stampati.md)):
ogni riga porta `invia_email_blocco_reason` e `invia_email_blocco_reason_key`, NULL quando la
stampa si può spedire, letti dalla superficie del DB `documenti.vw_documenti_generati_azioni`
(azione di riga `INVIA_EMAIL_DOCUMENTO`). Chiavi i18n:
`documenti.generati.invia_email_reason.azienda_non_scelta`, `…senza_file`. Si innestano
**sopra la pagina** (la check gira per le sole righe mostrate, BB `sql_lateral_primo_motivo`
§costo). Il permesso `invia_email` non è un motivo: nasconde l'azione. L'azione apre
`POST /api/v1/core/email/bozze/da-documento/` ([API Email](../../core/manual/api_email.md)).

### 3.5 `GET/POST /api/v1/vendite/<dominio>/{id}/documenti/{documento_id}/allegati/`

* **GET** — elenco di **tutti** i file del documento: principale **e** allegati, in
  `{"data": {"results": [...], "total_count": n}}`. Ogni riga porta `id`, `file_name`, `mime_type`,
  `file_size_bytes`, `ordinamento`, `file_tipo_codice` e `is_principale`, che distingue i due.
  E' quello che alimenta la row-expand del dialog documenti nel FE;
* **POST** — multipart, campo `allegati`: aggiunge file a un documento gia'
  generato (append). MIME e dimensione li valida il service.

### 3.6 `GET /api/v1/vendite/<dominio>/{id}/documenti/{documento_id}/file/`

Download del **documento principale** persistito: `Content-Disposition:
attachment`, evento `SCARICATO`.

⚠️ L'evento registra che il file e' **uscito dall'archivio**, non che e' stato salvato su disco: «Vedi» e «Scarica»
del frontend chiamano la stessa rotta, e lo scrivono tutti e due (D-42, 2026-12-21).

### 3.6-bis `GET /api/v1/vendite/<dominio>/{id}/documenti/{documento_id}/file/{file_id}/`

Stessa cosa, evento compreso, per **uno specifico file per id** — principale o allegato: e' la
variante che cabla la row-expand del dialog documenti nel FE (`downloadFile`).

### 3.7 `GET /api/v1/vendite/<dominio>/{id}/documenti/{documento_id}/ristampa/`

Ri-renderizza l'originale dalla **versione di template con cui nacque** e dal
**contesto congelato** di allora. Non persiste nulla oltre all'evento di audit.
Stream `inline`, come l'anteprima: e' una consultazione.

⭐ **Header di risposta `X-Ristampa-Pdf-Hash-Match`**: `1` se il PDF ricostruito
coincide **byte per byte** con l'originale, `0` se e' fedele nel contenuto ma
non nei byte (renderer non deterministico). La fedelta' viaggia in **header** e
non nel corpo perche' il corpo e' il PDF — dichiarata, non nascosta.

### 3.8 Il nome del file nelle risposte binarie

Vale per `anteprima/`, `file/`, `file/{file_id}/` e `ristampa/` (dal 2026-12-21): il nome sta in `Content-Disposition`, in
una di due forme, secondo i caratteri che contiene.

| nome | intestazione |
|---|---|
| solo ASCII | `filename="fattura-1.pdf"`; virgolette e barre rovesciate del nome sono protette (`\"`, `\\`) |
| con altri caratteri (accenti, «–», «€») | `filename*=utf-8''Offerta%20%E2%82%AC.pdf`, senza `filename` |

Un client deve leggerle tutte e due (nel frontend `extractFileName`).

## 4. I guard comuni, e cosa rispondono

⚠️ **Un rifiuto e' sempre JSON**, l'envelope standard `{"error": {...}}`, anche sulle rotte che rispondono un file. Un
client che chiede la risposta come binario (axios `responseType: 'blob'`) riceve binario anche l'errore: per leggerne il
messaggio lo deve riconvertire (nel frontend `messaggioErroreDownload`).

Ogni endpoint nidificato risolve il contesto **prima** di fare qualsiasi cosa
(`resolve_contesto_documentale`), anche quando l'id della sorgente non gli
servirebbe:

| condizione | codice | esito |
|---|---|---|
| sorgente inesistente o fuori perimetro | `E_DOCUMENTI_NOT_FOUND` | 404 |
| sorgente senza emittente fiscale risolto | `E_DOCUMENTI_VALIDATION` | 400 |
| documento che non è di quella sorgente, inesistente o fuori perimetro | `E_DOCUMENTI_NOT_FOUND` | 404 |
| fattura con una [correzione aperta](../../vendite/manual/api_correzione_fattura.md): niente stampa nuova né anteprima (la ristampa fedele resta) | `E_CORREZIONE_GIA_APERTA` | 409 |
| fattura corretta e richiusa, o col numero recuperato, mentre si stampava (`genera/`): si stampa di nuovo | `E_DOCUMENTI_SORGENTE_CAMBIATA` | 409 |
| tipo sorgente non configurato o non attivo | `E_DOCUMENTI_VALIDATION` | 400 |
| render fallito | `E_DOCUMENTI_RENDER_FAILED` | 500 (`TECNICO`) |
| storage non disponibile | `E_DOCUMENTI_STORAGE_FAILED` | 500 (`TECNICO`) |

⛔ **Il documento si legge dentro la sorgente del path** (2026-12-25). Su `file/`,
`file/{file_id}/`, `allegati/` (lettura e aggiunta) e `ristampa/` tipo e chiave della sorgente
stanno nel `WHERE` insieme al `documento_id` e all'emittente: il permesso della rotta e' quello
della sorgente, quindi il documento di un'altra e' un 404. Fino a quel giorno si filtrava per id ed
emittente, e chi leggeva un preventivo scaricava il PDF di una fattura che gli era bloccata.

## 5. Permessi

Tutte le view dichiarano `area_funzionale = "vendite"` **e** l'oggetto del
catalogo permessi della sorgente (`model_permission`, applicato dalla factory a
tutte le otto view): i documenti sono una parte dell'oggetto e ne chiedono il
livello.

| dominio | `model_permission` |
|---|---|
| `preventivi` | `("vendite", "preventivo")` |
| `offerte` | `("vendite", "offerta_commerciale")` |
| `contratti` | `("vendite", "contratto")` |
| `ordini` | `("vendite", "ordine")` |
| `ddt` | `("vendite", "ddt")` |
| `fatture` | `("vendite", "fattura")` |

Il livello segue il metodo: i `GET` (lista, `file/`, `ristampa/`, elenco
allegati) bastano con **LETTURA**; i `POST` chiedono **TUTTO**, anche quelli che
non scrivono — `anteprima/` compresa — perché solo la lista ha
`is_search_endpoint`. Chi ha la sola lettura vede e scarica i documenti, ma non
genera né l'anteprima né un documento nuovo.

⭐ **Il permesso dell'emissione dalla riga del passaggio.** Un documento portato
al modello (guida `modello-documento-di-vendita` §6) passa
`emetti_passaggio=<testata>`: la factory dichiara `post_passaggio` con
`stato_del_modello="emissione"`, e la catena dei permessi legge l'azione dalla riga della
matrice verso lo **stato di emissione**, la stessa del verbo. Lo stato non è
scritto nel codice: si chiede al vocabolario a ogni richiesta
(`script.fn_doc_stato_codice(t, script.fn_stato_emissione_id(t))`, letto da
`DocumentoModelloRepository.stato_di_emissione`). Lo fanno tutti e cinque i
documenti che si emettono: **DDT** (`"vendite.ddt"`), **preventivo**
(`"vendite.preventivi"`), **ordine** (`"vendite.ordini"`), **offerta**
(`"vendite.offerte_commerciali"`) e **contratto** (`"vendite.contratti"`); la
fattura non ha `emetti/`.
`emetti_post_permission`, l'azione dichiarata a mano, è ritirato: il preventivo era
l'ultimo a usarlo. Anche lo stato che il dominio scrive all'emissione viene dallo
stesso lettore (BB `stato_di_emissione` di `core/services/documento_modello`),
per tutti e cinque i documenti che si emettono: nessun `STATO_EMESSO` nei service.
Presidio: `core/tests/test_passaggio_rotte.py` (ogni «Emetti» sul modello chiede lo
stato al vocabolario, e la sua testata ce l'ha).

## 6. Dove guardare nel codice

| cosa | dove |
|---|---|
| le otto view (flusso condiviso) | `apps/documenti/api/sorgente_documenti_views.py` |
| i delta di dominio | `apps/vendite/api/<dominio>_documenti_views.py` |
| guard di contesto e allegati | `apps/documenti/api/contesto_helpers.py`, `multipart_helpers.py` |
| generazione, download, ristampa | `apps/documenti/services/document_generation_service.py` |
| rotte | `apps/vendite/api/urls_<dominio>.py` (`urls_offerte`, `urls_contratti`, `urls_ordini`, `urls_ddt`, `urls_fatture`); per i preventivi `preventivi_urls.py` |
