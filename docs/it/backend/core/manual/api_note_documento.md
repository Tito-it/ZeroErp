# API — note di documento (building block, sette domini)

## Scopo

Il CRUD delle **note partizionate** appese a un documento: preventivo, offerta,
contratto, ordine, DDT, fattura, reso. **Un solo contratto**, sette montaggi — qui e'
descritto una volta, e le pagine di dominio dicono solo cosa cambia da loro.

⚠️ **Non sono le note di catalogo o di pratica.** `/api/v1/catalogo/…/note/` e
`/api/v1/pratiche/{id}/note/` esistono, ma sono altri endpoint con altre regole:
questa pagina copre **solo** i sette domini montati su
`apps/core/api/partitioned_note_views.make_note_views`.

## Contesto

Le view nascono dalla factory `make_note_views(...)` (core); ogni dominio passa
il proprio repository (`apps/vendite/db/note_repositories.py`) e il proprio
`model_permission`. Il service e' `PartitionedNoteService`, **istanziato per
richiesta** — il repository, che non ha stato, resta condiviso.

A database la tabella e' partizionata per `target_tipo`: una partizione per
dominio, vincoli e trigger ereditati dalla parent. Il `target_tipo` e' un codice
di `config.tipi_entita` (FK del padre) e il confine della partizione: lo decide
il DB, il backend non ne tiene una whitelist. Dal 2026-10-25 (lotto 3 di
brief-db-grammatica-unica-documenti) ordine, DDT e offerta usano i codici del
catalogo delle entità, e il valore di `target_tipo` nelle risposte cambia con
loro (`ORDINE` → `ORDINE_VENDITA`, `DDT` → `DDT_VENDITA`, `OFFERTA` →
`OFFERTA_COMMERCIALE`). Le rotte non cambiano; nello schema OpenAPI cambiano i
nomi dei componenti, che nascono dal codice
(`PartitionedNote_DDT_VENDITA_CreateRequest`…).

## 1. La matrice

Sostituire `<dominio>` e `{id}` con la riga giusta:

| dominio | path | `target_tipo` | partizione | righe ancorabili |
|---|---|---|---|---|
| preventivo | `/api/v1/vendite/preventivi/{preventivo_id}/note/` | `PREVENTIVO` | `vendite.note_preventivo` | righe preventivo |
| offerta | `/api/v1/vendite/offerte/{offerta_id}/note/` | `OFFERTA_COMMERCIALE` | `vendite.note_offerte_commerciali` | eccezioni offerta (`vendite.offerte_commerciali_eccezioni`) |
| contratto | `/api/v1/vendite/contratti/{contratto_id}/note/` | `CONTRATTO` | `vendite.note_contratto` | righe contratto |
| ordine | `/api/v1/vendite/ordini/{ordine_id}/note/` | `ORDINE_VENDITA` | `vendite.note_ordini` | righe ordine |
| DDT | `/api/v1/vendite/ddt/{ddt_id}/note/` | `DDT_VENDITA` | `vendite.note_ddt` | righe DDT |
| fattura | `/api/v1/vendite/fatture/{fattura_id}/note/` | `FATTURA` | `vendite.note_fatture` | `vendite.fatture_righe` |
| reso | `/api/v1/vendite/resi/{reso_id}/note/` | `RESO_VENDITA` | `vendite.note_resi` | righe reso (dal 2026-12-09) |

Ogni dominio espone **due** rotte:

* `GET` / `POST` `…/{id}/note/` — lista e creazione;
* `GET` / `PATCH` / `DELETE` `…/{id}/note/{note_id}/` — dettaglio, modifica
  parziale, cancellazione.

## 2. Lista — `GET …/{id}/note/`

| query param | default | note |
|---|---|---|
| `target_riga_id` | — | filtra le note **di una riga**; vuoto = tutte |
| `solo_in_stampa` | `false` | `true` tiene le sole note con `in_stampa = true` |
| `limit` | 25 | max 200; fuori da 1..200 → 400 `E_VALIDATION_INPUT` (`limit_fuori_limiti_1_200`) |
| `offset` | 0 | negativo → 400 (`offset_negativo`) |

`limit`/`offset` li legge `pagina_da_query`: un valore non intero è un 400
`E_VALIDATION_INPUT` (`limit_invalid`/`offset_invalid`). ⛔ `page`/`page_size`
in query sono un 400 `E_VALIDATION_INPUT` dal 2026-10-21 (prima erano il
contratto di questa lista).

Risposta: `data: {count, results}`, envelope di lista `{count, results}` (`pagina_con_totale`, [api.md §Paginazione](../../../dev/api.md)).
Fino al 2026-11-24 portava anche `page`, `page_size` e `total_pages`
(`envelope_da_offset`, ritirato).

⭐ **`solo_in_stampa` sta a `false` di default, ed e' la scelta giusta**:
l'endpoint serve il drawer dell'operatore, che a video vede sempre tutte le
note, anche quelle interne. Chi prepara un documento da stampare passa `true`.
Fino al 2026-12-08 il filtro era `include_invisible` (default `true`), sul flag
`visibile` ritirato con `solo_stampa` (D-RD-21 di
brief-db-righe-documento-posizione-descrizione-note).

⚠️ La `GET` e' `is_search_endpoint`: vale il throttling di ricerca.

## 3. Creazione — `POST …/{id}/note/`

⛔ **`Idempotency-Key` obbligatoria** (`require_idempotency_key=True`): senza
header la richiesta viene rifiutata. Una nota e' un'operazione che il doppio
click duplicherebbe in silenzio, e una nota doppia non da' errore a nessuno —
per questo il presidio e' in ingresso e non a valle.

Campi accettati (whitelist del service; il repository ne applica una piu'
stretta):

| campo | note |
|---|---|
| `testo`, `testo_md` | il contenuto |
| `anchor_tipo`, `posizione`, `seq` | dove e in che ordine si aggancia |
| `target_riga_id` | ancora la nota a una **riga**; assente = nota di testata |
| `in_stampa` | `true` (default) = esce nella stampa del documento; `false` = nota interna. A video si vede sempre |
| `id_stile`, `id_lingua` | se assenti, li risolve il sistema (§5) |
| `meta` | metadati liberi |

## 4. Dettaglio, modifica, cancellazione

* **GET** `…/note/{note_id}/` — dettaglio. La coppia `(note_id, target_id)` viene
  verificata: chiedere la nota di un altro documento non da' la nota, da' 404.
  E' lo stesso anti-tampering degli endpoint documentali;
* **PATCH** — aggiornamento parziale. ⛔ **`target_riga_id` e' immutabile**: una
  nota non trasloca da una riga a un'altra. Si cancella e si riscrive, cosi'
  l'audit dice cosa e' successo;
* **DELETE** — **hard delete**, risposta `{"deleted": true}`; 404 se non c'e'
  gia' piu'.

**In risposta** ogni nota porta anche `target_kit_key` (dal 2026-12-11): la
chiave del kit di una nota con `anchor_tipo = KIT`, cioè della testa di un kit
in fattura, che non è una riga in tabella; `null` su tutte le altre. ⛔ In
ingresso non si accetta, e `anchor_tipo` ammette solo `DOCUMENTO` e `RIGA`: le
note di kit le scrive solo la generazione della fattura.

## 5. Stile e lingua di default — chiave naturale, non id

Se `id_stile` / `id_lingua` non arrivano, il service li risolve dai parametri di
sistema `NOTE_DEFAULT_STILE` e `NOTE_DEFAULT_LINGUA`.

⭐ **Quei parametri contengono la chiave naturale, non l'id numerico**:
`codice_interno` per `config.note_stili`, `codice_iso` per `config.lingue`.
Motivo: l'id auto-incrementale cambia a ogni re-seed, il codice no — e un
default che punta all'id sbagliato dopo un re-seed e' un difetto che si vede
solo in stampa, tardi.

## 6. Codici errore

| codice | HTTP | quando |
|---|---|---|
| `E_NOTA_VALIDATION` | 400 | payload fuori whitelist o non valido — compresa, in creazione, l'incoerenza `anchor_tipo` / `target_riga_id`, che il service intercetta prima del DB; ripiego per i vincoli non mappati |
| `E_NOTA_PARENT_NOT_FOUND` | 404 | il documento padre non esiste (lista, creazione) |
| `E_NOTA_NOT_FOUND` | 404 | nota inesistente, o appartenente a un altro documento (dettaglio, PATCH, DELETE) |
| `E_NOTA_RIGA_INCOERENTE` | 400 | `target_riga_id` di una riga che non appartiene al documento |
| `E_NOTA_CHECK_VIOLATION` | 400 | vincolo `chk_note_*` o di partizione violato a DB: ripiego per ciò che la validazione del service non ha già fermato |
| `E_PADRE_INESISTENTE` | 400 | riferimento inesistente (stile, lingua, tipo, riga), col campo: lo dice il DB prima della FK (dal 2026-12-03; prima `E_NOTA_FK`) |

`E_NOTA_CHECK_VIOLATION` nasce dalla traduzione degli `IntegrityError` di
PostgreSQL. Solo i vincoli **ereditati dalla parent table** (`chk_note_*`)
valgono identici per tutte le partizioni; i vincoli di coerenza e testo sono
**locali** a ogni partizione, con nomi propri che non seguono un prefisso solo
(`offnote`, `ordini_note`, `ordnote`…). La mappa del service li copre tutti da
una tabella per partizione (`_VINCOLI_PARTIZIONE`). Fino al 2026-10-07 copriva
solo preventivo e contratto, e per offerta, ordine, DDT e fattura i vincoli
locali cadevano sul ripiego `E_NOTA_VALIDATION` (F-7, chiuso). Le FK (testata,
riga, tipo, stile, lingua) non hanno voci dal 2026-12-03: la chiave che il
padre non ha la rifiuta il DB prima della FK, `E_PADRE_INESISTENTE` col campo
(brief-db-padre-inesistente-prima-della-fk). Presidio:
`core/tests/db/test_note_vincoli_mappati_db.py` legge i vincoli veri delle
partizioni da `pg_constraint` e fallisce, nei due versi, su un CHECK non
mappato o su una voce che non nomina niente, e su una FK che il DB non copre
prima della FK.

## 7. Permessi

`area_funzionale = "vendite"` piu' `model_permission` **per dominio**
(`("vendite","preventivo")`, `("vendite","contratto")`, …): il permesso e' di
**livello oggetto** (v2), non di sola area. Chi puo' vedere gli ordini ma non i
contratti non legge le note dei contratti.

## 8. Dove guardare nel codice

| cosa | dove |
|---|---|
| factory delle due view | `apps/core/api/partitioned_note_views.py` |
| service (validazione, default, mappa errori) | `apps/core/services/partitioned_note_service.py` |
| repository per dominio | `apps/vendite/db/note_repositories.py` |
| montaggio delle 14 rotte | `apps/vendite/api/note_views.py` + `urls_*.py` |
