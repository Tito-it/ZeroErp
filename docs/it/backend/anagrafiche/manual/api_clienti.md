# API Clienti

> Dominio: `anagrafiche` · Base view: `DomainAPIView` (`area_funzionale = "anagrafiche"`)
> Codice: `apps/anagrafiche/api/views_clienti.py` · Service: `apps/anagrafiche/services/clienti_service.py`

## Scopo

Gestione dei **clienti** (pricing v5 STADIO 2). Un cliente è la catena
**istanza utility → billing account (BA) → cliente**: il BA è il ponte commerciale
(categoria cliente, fatturazione, valuta), il cliente porta i parametri operativi
(pagamento, PA/split, garanzia, servizio da fatturare). La creazione compone l'intera
catena in **una transazione atomica**; l'aggiornamento è delegato a una **funzione madre
DB** atomica.

Glossario: **cliente = billing_account** (mai "soggetto": il soggetto anagrafico è
un'altra entità, legata via `soggetti_ruoli`).

## Endpoint

| Metodo | Path | Azione |
| --- | --- | --- |
| `GET` | `/api/v1/anagrafiche/clienti/` | Lista paginata (search + filtri, scope emittente) |
| `POST` | `/api/v1/anagrafiche/clienti/` | Crea cliente completo (istanza + BA + cliente) |
| `GET` | `/api/v1/anagrafiche/clienti/form-defaults/` | I valori che il form di un cliente nuovo propone (il tipo di garanzia) |
| `GET` | `/api/v1/anagrafiche/clienti/altre-forniture/?soggetto_id=` | Le forniture non chiuse che un soggetto ha già con l'azienda di lavoro |
| `GET` | `/api/v1/anagrafiche/clienti/{id}/` | Dettaglio completo |
| `PATCH` | `/api/v1/anagrafiche/clienti/{id}/` | Aggiorna campi editabili + categoria BA |
| `GET` | `/api/v1/anagrafiche/clienti/{id}/reseller/lookup/` | I reseller che il cliente può prendere (picker) |
| `POST` | `/api/v1/anagrafiche/clienti/{id}/reseller/` | Dà o toglie il reseller del cliente (`Idempotency-Key`) |
| `GET` | `/api/v1/anagrafiche/clienti/export/?formato=csv\|xlsx` | Export lista (DEF-1) |

> Gli endpoint di invito/accesso portale
> (`/{id}/invita-portale/`, `/{id}/stato-accessi/`, `/{id}/disattiva-portale/`;
> quelli dello shop sono ritirati il 2026-12-04) sono documentati in
> [api_invito_portale_shop.md](/backend/core/manual/api_invito_portale_shop). La **categoria
> cliente** (lookup per il pricing) è in [api_categorie_clienti.md](/backend/anagrafiche/manual/api_categorie_clienti).

---

## Lista — `GET /clienti/`

Endpoint di ricerca (`is_search_endpoint = True`, throttling). Paginazione offset-based
via `parse_list_params`.

| Query param | Tipo | Note |
| --- | --- | --- |
| `search` | str | Ricerca libera sulle colonne che il catalogo della lista `anagrafiche.clienti` accende per l'operatore (le decide il catalogo, non il codice: `ricerca_full` nella configurazione della lista). Sotto 3 caratteri non filtra (nessun 400). Vale anche per l'export |
| `utility_id` | int | Filtra per utility |
| `stato_cliente_id` | int | Filtra per stato cliente |
| `da_verificare` | bool | `true` / `false`: i clienti il cui soggetto, nato da un'iscrizione, è (o non è) ancora da verificare. Assente = tutti. Anche ordinabile (`order_by=da_verificare`) e nell'export (dal 2026-12-08, R-B7-1 del brief-db-accessi-area-clienti) |
| `limit`/`offset`/`order_by`/`order_dir` | — | Paginazione/ordinamento standard |

**Scope emittente (RLS).** La lista restituisce solo i clienti i cui BA appartengono agli
emittenti fiscali autorizzati per l'operatore (`PermissionResolver.get_emittenti_sr_ids`
→ filtro applicativo su `emittenti_fiscali_billing_account.emittente_soggetto_ruolo_id`).
Difesa-in-profondità sommata alla RLS DB.

Risposta: envelope di lista `{count, results}` (`pagina_con_totale`, [api.md §Paginazione](../../../dev/api.md)).

---

## Creazione — `POST /clienti/`

Compone la catena **istanza → BA → cliente** in **una `transaction.atomic()`** (via
`crea_cliente`). Se un qualsiasi step fallisce, nulla viene committato (no orfani).

**Payload**

| Campo | Obblig. | Note |
| --- | --- | --- |
| `soggetto_id` | ✅ | UUID del soggetto (ruolo CLIENTE get-or-create) |
| `utility_id` | ✅ | Utility del cliente; per creazione manuale deve avere `richiede_pdp = false` |
| `ba_categoria_cliente_id` | ✅¹ | Categoria cliente sul BA. Obbligatoria quando si crea un **nuovo** BA (nessun default implicito) |
| `istanza_utility_id` | — | Istanza pre-esistente (flusso pratiche); se assente ne crea una fittizia |
| `billing_account_id` | — | BA pre-esistente da riusare; se assente lo crea |
| `indirizzo_dettaglio_id`, `ba_fatturazione_ordini`, `ba_parent_account_id` | — | Dati istanza/BA opzionali |
| `termine_pagamento_id`, `modalita_pagamento_id` | — | Parametri pagamento |
| `servizio_da_fatturare` | — | Booleano JSON; se la chiave è presente non può essere `null` né `"true"`/`1` (400) |
| `garanzia_tipo` | — | Il `codice_interno` di un tipo di [`config.tipi_garanzia`](/dbzero/config/manual/tipi_garanzia). Assente o `null`: il DB scrive il tipo proposto (parametro `GARANZIA_TIPO_PROPOSTO`, lo stesso di `GET /clienti/form-defaults/`) |
| `garanzia_importo` | — | Importo della garanzia |
| `contatto`, `indirizzi` | — | Contatto + indirizzi inline (opzionali, da drawer). Gli indirizzi del **primo** cliente sono del ruolo; se il soggetto è già cliente, della sola fornitura nuova |
| `indirizzi[].tutte_le_forniture` | — | Booleano JSON (altro → 400 col campo). `true`: l'indirizzo si scrive su ogni fornitura non chiusa del soggetto **con la stessa azienda**. Assente o `false`: solo sulla nuova. Quali sono le altre lo dice `GET /clienti/altre-forniture/` |

¹ Solo se `billing_account_id` è assente (BA nuovo). Se il BA è pre-esistente la categoria
è già sul BA e il valore qui è ignorato.

Le chiavi ammesse sono **solo** quelle della tabella: una chiave fuori contratto
(anche `tipo_gg_scadenza_ft`, `nr_giorni_scadenza` e le sei chiavi ritirate qui sotto)
→ `400 E_ANAG_VALIDAZIONE` (2026-10-20: prima la creazione le scartava in silenzio).

### ⛔ Sei chiavi che il cliente NON accetta più (2026-08-29, cantiere IVA `I0`/`I8`; inviate → 400)

Fino a quella data il payload portava anche `iva_id`, `cliente_pa`,
`split_payment`, `codice_cig`, `codice_cup`, `codice_commessa`. **Non esistono
più su `anagrafiche.clienti`**: la colonna è stata rimossa e sono salite dove il
dato appartiene.

| Cosa | Dove sta adesso | Perché |
| --- | --- | --- |
| `iva_id` | ⛔ **nessuna sede sul cliente** | L'IVA non appartiene al cliente. La decide il **risolutore** (`vendite.fn_resolve_iva_riga`), che guarda articolo, uso della fornitura e i **titoli documentati** del soggetto |
| `cliente_pa` · `split_payment` | `anagrafiche.soggetti` | Sono attributi del **soggetto**, non del suo ruolo di cliente: lo stesso soggetto è PA in ogni rapporto |
| `codice_cig` · `codice_cup` · `codice_commessa` | `vendite.contratti` | Un CIG appartiene all'**atto**, non all'anagrafica: un cliente può avere più contratti, ognuno col suo |

⚠️ **E `iva_id` sul cliente era già un difetto prima di essere spostato**: veniva
riempito con un default di parametro e **letto da nessuno**. Il campo prometteva
una scelta che non aveva effetto.

📌 Storia completa: [Fase 1 del cantiere IVA](../../../dev/work-done/2026/brief-be-fe-iva-risolutore-e-regime-cliente.md)
(slice `S1`, `S2`, `S3`).

**Permesso**: oltre al livello `TUTTO` su `cliente`, serve `TUTTO` su `contatto` e su `indirizzo` (`post_figli_scritti`), anche se il corpo non ne porta: la nascita li scrive comunque. Senza, `403 E_PERMESSO_NEGATO`.

**Errori**

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_PERMESSO_NEGATO` | 403 | Manca la scrittura su `contatto` o `indirizzo` |
| `E_ANAG_VALIDAZIONE` | 400 | Chiave fuori contratto; `soggetto_id`/`utility_id`/`ba_categoria_cliente_id` mancanti; `servizio_da_fatturare` o `indirizzi[].tutte_le_forniture` non booleani; `modalita_pagamento_id`/`termine_pagamento_id` non interi o oltre il tipo, `garanzia_importo` non numerico, `garanzia_tipo` non stringa o più lungo di 40 caratteri (col campo; fino al 2026-12-01 erano `E_DATABASE`, e in nascita un `garanzia_tipo` non stringa si scartava). `garanzia_tipo` si legge com'è: il valore ammesso lo giudica il DB (righe sotto); utility con PDP in creazione manuale |
| `E_PADRE_INESISTENTE` | 400 | `termine_pagamento_id`, `modalita_pagamento_id`, `stato_cliente_id` o `garanzia_tipo` non esistono nei loro cataloghi (col campo; dal 2026-12-01, prima `E_DATABASE`; per `garanzia_tipo` dal 2026-12-03, prima `E_CLIENTE_GARANZIA_TIPO_INESISTENTE`, ritirato) |
| `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` | 409 | Il tipo di garanzia è ritirato (`obsoleto_dal`): resta sui clienti che lo hanno, non si sceglie. Vale anche per il tipo **proposto**, se l'installazione lo ritira senza cambiare il parametro |
| `E_ANAG_NOT_FOUND` | 404 | `istanza_utility_id` pre-esistente non trovato |
| `E_BILLING_ACCOUNT_NOT_FOUND` | 404 | `billing_account_id` pre-esistente inesistente o fuori perimetro (dal 2026-11-27, il codice del DB per lo stesso caso; prima `E_ANAG_NOT_FOUND`) |
| `E_BA_ADMIN_GLOBALE_VIETATO` | 403 | Creazione BA senza un emittente fiscale di lavoro (super admin in «Tutti gli emittenti») con emittenti presenti: scegliere l'emittente in alto |
| `E_ANAG_DUPLICATO` | 409 | Esiste già un cliente per il billing account (`uq_clienti_billing_account`, dal 2026-10-08: un cliente per BA, un'istanza ha tanti clienti quanti BA) |
| `E_ISTANZA_CONTO_GIA_PRESENTE` | 409 | Istanza pre-esistente la cui utility ha già il suo billing account, senza indicarlo: il cliente si aggancia a quel BA, passandone l'id. Campo `istanza_utility_id`; il messaggio porta il codice dell'istanza e quello del conto. Lo dice il guard del DB (dal 2026-12-26; prima `E_ANAG_DUPLICATO`, dal vincolo `uq_billing_instance_utility` tradotto dal service). Solo se chi agisce vede quel conto |
| `E_INDIRIZZO_RUOLO_TIPO_GIA_PRESENTE` | 400 | Istanza pre-esistente che ha già un altro indirizzo di quel tipo, o su cui vive un altro cliente non chiuso che cambierebbe indirizzo. Campo `tipo_indirizzo_codice_interno`. Si passa con `tutte_le_forniture: true` o con un'istanza nuova. Il drawer non manda istanze esistenti |
| `E_PDP_OCCUPATO` | 409 | Il punto di prelievo dell'istanza ha già un altro cliente in un giorno del periodo, anche sullo stesso billing account. Campo `istanza_utility_id`; quando cambia solo il periodo, `data_attivazione` o `data_chiusura`. Il messaggio porta il punto e il conto del cliente presente (dal 2026-12-26; prima il vincolo `ex_clienti_no_overlap_stesso_pdp`, cioè `E_DATABASE`). Solo se chi agisce vede quel cliente |
| `E_ISTANZA_EMITTENTI_DIVERSI` / `E_ISTANZA_FITTIZIA_PIU_UTILITY` | 409 | Istanza pre-esistente che ha già un billing account di un'altra azienda, oppure istanza fittizia che ne ha già uno di un'altra utility. Solo se chi agisce vede quel billing account |
| `E_MODIFICA_RISERVATA_AMMINISTRATORE` | 403 | Gli stessi casi (le tre righe qui sopra), quando il billing account o il cliente è di un'azienda che chi agisce non vede: il messaggio non lo dice ([permessi §6.5](/guide/architettura-permessi-e-autorizzazioni), dal 2026-12-26). Il `SUPER_ADMIN` legge i codici sopra |
| `E_ANAG_VALIDAZIONE` | 400 | Billing account pre-esistente di un'altra istanza o di un'altra utility: la coppia istanza+utility è l'identità del BA |
| `E_UTILITY_NON_GESTITA` | 400 | L'azienda a cui nasce legato il billing account non gestisce l'utility (`fk_emittenti_fiscali_ba_utility_gestita`, campo `utility_id`; dal 2026-11-29) |

Risposta `200`: `{ id, istanza_utility_id, billing_account_id, soggetto_ruolo_id }`.

---

## Valori proposti — `GET /clienti/form-defaults/`

I valori che il form di un cliente **nuovo** propone. Oggi una chiave:

| Campo | Note |
| --- | --- |
| `garanzia_tipo` | Il `codice_interno` del tipo di garanzia proposto |

Lo legge `anagrafiche.fn_garanzia_tipo_proposto`, la funzione del DEFAULT della colonna,
**con lo stesso `p_chi`** (`anagrafiche.clienti.garanzia_tipo`): il parametro
`GARANZIA_TIPO_PROPOSTO` con la cascata degli override di sessione (utente, gruppo, azienda,
funzione). Il form mostra lo stesso tipo che il DB scrive per una creazione che non lo
indica. ⛔ Non passa da `GET /core/parameters/defaults/`: quel lettore non conosce il
livello «funzione», e un override per funzione darebbe due tipi diversi.

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_CONFIG_MANCANTE` | 500 | Il parametro manca o è vuoto |
| `E_DEFAULT_ERRATO` | 500 | Il parametro nomina un tipo che il catalogo non ha |

---

## Altre forniture — `GET /clienti/altre-forniture/?soggetto_id=<uuid>`

Le forniture che un indirizzo dato «per tutte» cambierebbe: il drawer del cliente nuovo le nomina e
chiede se l'indirizzo vale anche per loro. Permesso `view` sul cliente. Risposta: collezione intera
`{count, results}`, ogni riga con `cliente_id`, `ba_codice`, `utility_id`, `utility_descrizione`,
`stato_codice_interno`, `stato_descrizione`.

Le regole sono quelle di `anagrafiche.fn_crea_cliente`: la sola azienda a cui nascerebbe legato il
cliente (`script.fn_get_ba_nuovo_emittente_sr_id`), e le sole forniture il cui **stato** non è chiuso
(`anagrafiche.fn_stati_cliente_chiusi`). Elenco vuoto: nessuna domanda, anche se il soggetto è cliente
di un'altra azienda. `soggetto_id` mancante: `400 E_ANAG_VALIDAZIONE`; non un uuid:
`400 E_VALIDATION_INPUT`.

---

## Dettaglio — `GET /clienti/{id}/`

Dettaglio completo: campi cliente + BA (`ba_codice`, `ba_categoria_cliente_id`/codice/
descrizione, `ba_fatturazione_ordini`, `ba_parent_account_id`, validità), istanza,
soggetto (ragione sociale, CF, P.IVA), descrizioni FK (utility, stato, modalità/
termine pagamento; `garanzia_tipo_codice` e `garanzia_tipo_descrizione` dal catalogo dei
tipi di garanzia, anche per un tipo ritirato che il cliente tiene) e **stato-evento corrente** (`data_evento_stato`, `tipo_evento_stato`)
risolto data-driven dalla fn DB. `404 E_ANAG_NOT_FOUND` se inesistente o **fuori scope**
emittente (identico a inesistente, fail-closed RLS).

Dal 2026-12-19 anche il **reseller** del billing account (brief-db-reseller §6.5):
`ba_reseller_id`, `ba_reseller_codice`, `ba_reseller_descrizione`, `ba_reseller_obsoleto_dal`
(la riga di `anagrafiche.resellers`, anche ritirata: il cliente la tiene, il picker non la
propone più; tutte `null` se il cliente non ha reseller), e la capability del pulsante
«Cambia reseller» (api.md §«Capability di riga», famiglia 1): `can_cambia_reseller`,
`can_cambia_reseller_reason`, `_reason_key`, `_dettaglio`, dal primo motivo di
`anagrafiche.fn_check_ba_reseller_modificabile` — la stessa check che il guard del billing
account solleva. Oggi la check non emette `reason_key` (richiesta al team DB, brief §6.6.2).

---

## Aggiornamento — `PATCH /clienti/{id}/`

Aggiorna i campi editabili del cliente e/o la categoria cliente sul BA. Delega diretta al
service (no `handle_post_json`, vedi api.md §PATCH).

**Semantica transazionale (fix analisi-fix-transazioni #1, 2026-07-08).** La categoria vive
sul BA, i campi editabili sul cliente: le **due scritture** sono fuse in **un'unica**
`SELECT anagrafiche.fn_update_cliente(...)` (funzione madre, `SECURITY INVOKER`), atomica
per costruzione. Prima erano due UPDATE separati in autocommit → il fallimento del secondo
lasciava la categoria BA committata su uno stato parziale.

**Campi editabili** (delta: solo le chiavi presenti vengono scritte; chiave presente con
valore vuoto/`null` → campo azzerato dove nullable):
`modalita_pagamento_id`, `termine_pagamento_id`, `servizio_da_fatturare`,
`garanzia_tipo`, `garanzia_importo`, più `ba_categoria_cliente_id` (scritto sul BA;
`null` = non toccarla). Qualsiasi altra chiave la rifiuta la funzione madre:
`400 E_CAMPO_NON_AMMESSO`, col campo. L'elenco ha una sede sola, la funzione: il backend non
ne tiene una copia (2026-12-01, T3 di `brief-db-revisione-anagrafiche` §33.6.1; fino a quel
giorno rispondeva `E_ANAG_VALIDAZIONE` prima di arrivare al database). Le stringhe
vuote sono **normalizzate a NULL** lato BE per i campi che lo ammettono.

**Errori**

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_ANAG_NOT_FOUND` | 404 | Cliente inesistente o fuori scope emittente |
| `E_ANAG_VALIDAZIONE` | 400 | `ba_categoria_cliente_id` non intero positivo; `servizio_da_fatturare` non booleano; `modalita_pagamento_id`/`termine_pagamento_id` non interi o oltre il tipo, `garanzia_importo` non numerico, `garanzia_tipo` non stringa o più lungo di 40 caratteri (col campo; fino al 2026-12-01 erano `E_DATABASE`, e in nascita un `garanzia_tipo` non stringa si scartava). `garanzia_tipo` si legge com'è: il valore ammesso lo giudica il DB (righe sotto); **oppure nessun campo da aggiornare** (il cliente esiste → validazione, non not-found)⁴ |
| `E_PADRE_INESISTENTE` | 400 | `termine_pagamento_id`, `modalita_pagamento_id`, `stato_cliente_id` o `garanzia_tipo` non esistono nei loro cataloghi (col campo; dal 2026-12-01, prima `E_DATABASE`; per `garanzia_tipo` dal 2026-12-03, prima `E_CLIENTE_GARANZIA_TIPO_INESISTENTE`, ritirato) |
| `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` | 409 | Il tipo di garanzia è ritirato (`obsoleto_dal`): resta sui clienti che lo hanno, non si sceglie. Vale anche per il tipo **proposto**, se l'installazione lo ritira senza cambiare il parametro |
| `E_CAMPO_NON_AMMESSO` | 400 | Chiave fuori dai campi editabili: la rifiuta `anagrafiche.fn_update_cliente` (dal 2026-12-01; prima `E_ANAG_VALIDAZIONE` dal service) |

⁴ Contratto aggiornato il 2026-07-08 (review): il caso "niente da aggiornare" era `404
E_ANAG_NOT_FOUND`; poiché l'esistenza è già garantita dal guard, ora è `400
E_ANAG_VALIDAZIONE`.

Risposta `200`: `{ "updated": true }`.

---

## Reseller del cliente — `GET /clienti/{id}/reseller/lookup/`, `POST /clienti/{id}/reseller/`

Il reseller sta sul **billing account** del cliente e si dà solo **dopo** la nascita (D-R-29):
il form di creazione non lo chiede. Nessuna regola nel backend: quali reseller si possono dare
e quando lo decide il DB. Guida: [Generazione cliente](/guide/generazione-cliente),
§«Il reseller del cliente».

**Picker** — `GET …/reseller/lookup/`, permesso `view` sul cliente. Risposta
`{ "results": [{ "id", "codice", "descrizione" }] }` da `anagrafiche.fn_resellers_proponibili`:
i reseller dell'azienda del billing account, accesi e non ritirati alla data operativa, per
codice. Il reseller che il cliente ha già, se ritirato, non torna: lo mostra il dettaglio.
`404 E_ANAG_NOT_FOUND` se il cliente non c'è o è fuori perimetro.

**Verbo** — `POST …/reseller/`, `Idempotency-Key` obbligatoria, permesso **`change`** sul
cliente (`post_accesso = "change"`: modifica un cliente che c'è, come il `PATCH`). Corpo
`{ "reseller_id": <id> }` per darlo, `{ "reseller_id": null }` per toglierlo; la chiave è
obbligatoria (un corpo vuoto non vuol dire «toglilo»). Chiama
`anagrafiche.fn_assegna_reseller_billing_account`, che scrive la **famiglia intera** del
billing account (padre e figli) in un'istruzione. Risposta `200`:
`{ "billing_account_aggiornati": <n> }` (0 se avevano già quel reseller).

**Errori**

| Codice | HTTP | Quando |
| --- | --- | --- |
| `E_ANAG_NOT_FOUND` | 404 | Cliente inesistente o fuori scope emittente |
| `E_ANAG_VALIDAZIONE` | 400 | `reseller_id` mancante, non intero positivo (anche booleano o testo), o chiave fuori contratto (col campo) |
| `E_BA_RESELLER_CON_STORIA` | 409 | Il cliente ha già documenti (anche in bozza): il reseller non si cambia più, nemmeno verso nessuno. Il dettaglio lo dice prima (`can_cambia_reseller`) |
| `E_BA_RESELLER_ALTRA_AZIENDA` | 400 | Il reseller è di un'altra azienda (al COMMIT) |
| `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` | 409 | Il reseller è ritirato |
| `E_ATTIVO_PADRE_NON_ATTIVO` | 409 | Il reseller è spento (al COMMIT) |
| `E_ALBERO_RESELLER_MISTO` | 400 | La famiglia del billing account avrebbe reseller diversi |

---

## Utility per creazione manuale — rotta ritirata

⛔ `GET /utilities/manual-lookup/` è ritirata dal 2026-12-01: nessun chiamante, superata dai lookup ricchi
(`billing-account/lookup/`, `istanze-utility/lookup/`)
([brief-be-endpoint-senza-porta](../../../dev/work-done/2026/brief-be-endpoint-senza-porta.md) §2).

## Export — `GET /clienti/export/?formato=csv|xlsx`

Export della lista (DEF-1) che rispetta ordine/visibilità/permessi colonne della
configurazione lista utente + i filtri applicati (search/utility/stato tradotti in
etichette leggibili). Hard cap 10.000 righe. Vedi [api_soggetti.md](/backend/anagrafiche/manual/api_soggetti)
per il pattern export condiviso.

---

## Note di dominio

- **Pagamento**: unico meccanismo termine di catalogo + modalità
  (`termine_pagamento_id`, `modalita_pagamento_id`); la coppia legacy
  `tipo_gg_scadenza_ft`/`nr_giorni_scadenza` non è più nel contratto.
- **Garanzia**: il tipo viene dal catalogo `config.tipi_garanzia` (FK su `codice_interno`;
  l'installazione aggiunge e ritira tipi dal pannello di configurazione). Il backend legge
  la sola forma; quali valori esistono lo dice il DB. Guida:
  [Generazione cliente](/guide/generazione-cliente).
- **Categoria cliente** = dimensione commerciale del pricing, vive sul BA
  (`billing_account.categoria_cliente_id`, NOT NULL). Non ha default implicito in creazione.
- **Stati cliente** (`config.stati_cliente`): il cliente nasce ATTIVO; sospensione/
  riattivazione/chiusura sono eventi data-driven (`fn_get_evento_stato_corrente_cliente`).
