# API — Magazzino: il documento interno e la consultazione

## Scopo

Il lato HTTP del **motore di magazzino** (Lotto 2): il **documento interno**
con cui una persona scrive sul registro — l'**inventario** (quanto c'è a
scaffale), la **rettifica** (una correzione firmata) e il **trasferimento**
(merce spostata fra due ubicazioni o fra due magazzini dello stesso emittente,
senza documento di trasporto) — la sua
**registrazione**, e la **consultazione** di ciò che il registro dice:
disponibilità e movimenti.

Le anagrafiche dello stesso dominio (magazzini, ubicazioni, lotti) hanno la
loro pagina: [api_anagrafiche_magazzino.md](api_anagrafiche_magazzino.md).

## Contesto

Area funzionale `magazzino` (`DomainAPIView`). Il perché di ogni scelta sta in
tre documenti che questa pagina non sostituisce:

| Documento | Che cosa contiene |
| --- | --- |
| [brief-db-magazzino-lotto-2-motore.md](../../../dev/work-done/2026/brief-db-magazzino-lotto-2-motore.md) | il **modello**: la porta sul registro, la primitiva, le decisioni D-L2-* |
| [brief-db-magazzino-lotto-2-bis-be-fe.md](../../../dev/work-done/2026/brief-db-magazzino-lotto-2-bis-be-fe.md) | ciò che il BE/FE ha chiesto al DB: la capability (R-1), i codici (R-2, R-6, R-7), l'azione `registra_magazzino` (R-3) |
| [piano-be-fe-magazzino-lotto-2-motore.md](../../../dev/work-done/2026/piano-be-fe-magazzino-lotto-2-motore.md) | il piano BE/FE, le domande Q-1 … Q-5 decise da Tid |

```text
magazzino.inventari            la TESTATA: un magazzino, una data, uno stato
  └─ inventari_righe           la RIGA: una posizione contata (qta_contata >= 0)
magazzino.rettifiche           la TESTATA della correzione
  └─ rettifiche_righe          la RIGA: una correzione firmata (qta_delta <> 0) + motivo
magazzino.trasferimenti        la TESTATA: magazzino di partenza e di arrivo, una data, uno stato
  └─ trasferimenti_righe       la RIGA: una quantità spostata (qta > 0), ubicazione da e a
magazzino.movimenti            il REGISTRO: lo scrive SOLO la registrazione, mai a mano
```

🔴 **Il backend è sottile per obbligo.** Le regole vivono nel database: la
matrice degli stati `DRAFT → CONFIRM | CANCEL`, `CONFIRM → POSTED | DRAFT`
(guard di transizione, matrice in `magazzino.fn_documento_interno_transizioni`:
**si annulla solo una bozza**, un confermato passa prima da «Riapri», Q27 del
2026-12-12), il congelamento delle
righe fuori da `DRAFT` (guard di riga), la coerenza della riga con articolo,
lotto, seriale e ubicazione (`script.fn_check_riga_magazzino`), la
registrazione (`magazzino.fn_posta_inventario` / `fn_posta_rettifica` /
`fn_posta_trasferimento`). Il
service valida la forma del payload, chiama, traduce. ⛔ Nessun «rifiuta con
`E_…`» qui sotto è scritto in Python, salvo dove è detto.

⭐ **Ogni scrittura è un verbo del DB** (dal 2026-11-23,
[brief-db-magazzino-tutte-le-scritture-dal-verbo](../../../dev/work-done/2026/brief-db-magazzino-tutte-le-scritture-dal-verbo.md),
R-2): la nascita per famiglia (`magazzino.fn_aggiungi_inventario` /
`_rettifica` / `_trasferimento`, `fn_aggiungi_riga_inventario` / `_rettifica` /
`_trasferimento`) e i verbi comuni
con la famiglia come primo argomento (`fn_modifica_documento_interno`,
`fn_elimina_documento_interno`, `fn_cambia_stato_documento_interno`,
`fn_modifica_riga_documento_interno`, `fn_togli_riga_documento_interno`).
Ogni verbo controlla per prima cosa il livello `TUTTO` dell'operatore
sull'oggetto della famiglia (`E_PERMESSO_NEGATO`) e il perimetro. Le **chiavi
ammesse** in un payload le dice il DB
(`magazzino.fn_documento_interno_colonne_ammesse(famiglia, parte, gesto)`):
una chiave fuori lista è `E_MAGAZZINO_VALIDATION` (400) dal backend, prima del
verbo. ⛔ `meta` non è fra le colonne dei verbi: non si scrive più (si legge
ancora, nelle risposte).

⭐ **Inventario, rettifica e trasferimento sono una famiglia, non tre copie**
(Q-1): le rotte, il service e il repository nascono **una volta** dalla
configurazione `FamigliaDocumentoInterno` (`db/famiglie.py`), e le differenze
sono tutte lì — la quantità (`qta_contata` / `qta_delta` / `qta`), il motivo
(solo rettifica), la descrizione di testata e il piano (solo inventario), il
vincolo di posizione unica (solo inventario), il costo di riga (non sul
trasferimento) e i **lati**. Nelle rotte sotto, `{famiglia}` è `inventari`,
`rettifiche` o `trasferimenti`.

⭐ **I lati** (dal 2026-12-12): inventario e rettifica hanno un magazzino in
testata e un'ubicazione per riga; il trasferimento ne ha **due**, partenza e
arrivo. I nomi seguono le colonne del DB, e i campi letti un prefisso per lato:

| Famiglia | Testata (payload → campi letti) | Riga (payload → campi letti) |
| --- | --- | --- |
| inventari, rettifiche | `magazzino_id` → `magazzino_codice`, `_descrizione`, `_usa_ubicazioni` | `ubicazione_id` → `ubicazione_codice` |
| trasferimenti | `magazzino_id_from` → `magazzino_from_*`; `magazzino_id_to` → `magazzino_to_*` | `ubicazione_id_da` → `ubicazione_da_codice`; `ubicazione_id_a` → `ubicazione_a_codice` |

Il **primo** lato è la partenza: il perimetro del documento. Partenza e arrivo
dello **stesso** magazzino sono ammessi: è lo spostamento fra scaffali.

🔴 **Perimetro**: testate e righe hanno la **row security** sull'emittente del
magazzino. Un documento fuori perimetro è **404**, indistinguibile
dall'inesistente (no-leak). Le viste di consultazione sono `security_invoker`:
si leggono con la connessione dell'utente, mai da un canale di sistema.

Codice: `apps/magazzino/api/views.py` (`build_documento_interno_views`),
`services/magazzino_service.py`, `services/consultazione_service.py`,
`db/magazzino_repository.py`, `db/famiglie.py`, `types.py`.

## Regole che valgono su tutte le rotte

* **Liste offset-based** (`limit`/`offset`, `{count, results}`), la lingua di
  `<ListaConfigurabile>`. `order_by` fuori whitelist è un 400 col campo;
  senza `order_dir` le colonne data (riconosciute dal nome: `data`, `data_*`,
  `*_at`, …) partono `DESC`, la colonna di default segue il verso della lista;
  senza ordinamento decide il repository (per le testate `data DESC, id DESC`).
* **`search`**: sotto la soglia del catalogo della lista il termine è ignorato,
  mai un 400.
* **Ogni lista ha il suo export sorella** `…/export/?formato=csv|xlsx`, con gli
  stessi filtri e le colonne dalla preferenza della lista (`lista_codice` letto
  dalla view della lista, presidio `test_export_lista_codice_pari`).
* **Scritture con `Idempotency-Key` obbligatoria** (`POST`, `DELETE`); i `PATCH`
  no.
* **`articolo_id` è un UUID**: un valore che non lo è risponde 400 col campo,
  mai un errore del database (`articolo_uuid`).
* **Il codice di validazione del dominio** è `E_MAGAZZINO_VALIDATION`
  (`DATO_ERRATO`, col campo nel contesto): payload, query, e i vincoli FK/CHECK
  tradotti col loro campo.

## Endpoint — il documento interno

### 1. `GET /api/v1/magazzino/{famiglia}/`

Lista delle testate (catalogo `magazzino.inventari` 70 · `magazzino.rettifiche`
73 · `magazzino.trasferimenti` 118). Filtri: `magazzino_id` (su **qualunque**
lato: un trasferimento si trova dal magazzino di partenza e da quello di
arrivo), `stato` (`DRAFT | CONFIRM | POSTED | CANCEL`,
fuori vocabolario 400), `data_da`/`data_a`, `search`. Ordinamento in
`documenti_sort_columns(f)` (`data`, `stato`, `descrizione`, `righe_count`,
`data_insert`, `user_insert`, `id`, e per ogni lato `<prefisso>_codice`,
`<prefisso>_descrizione`).

Riga (`DocumentoInternoRow`): `id`, `uid`, `data`, `stato` (grezzo: l'etichetta
è una chiave i18n del FE, nessuna tabella di stato a DB), per ogni lato il
magazzino (`magazzino_id`, `magazzino_codice`, `magazzino_descrizione`,
`magazzino_usa_ubicazioni`; sul trasferimento `magazzino_id_from` +
`magazzino_from_*` e `magazzino_id_to` + `magazzino_to_*`),
`descrizione` (`null` sulla rettifica), `righe_count`, la sorgente, `meta`,
audit.

### 2. `POST /api/v1/magazzino/{famiglia}/`

Crea la **bozza**. Payload: il magazzino di ogni lato (obbligatorio:
`magazzino_id`, sul trasferimento `magazzino_id_from` e `magazzino_id_to`; sono
gli argomenti del verbo di nascita), `data` (assente =
oggi, DEFAULT del DB; `null` è un 400; un inventario di oggi si registra da
domani, rotta 7), `descrizione` (solo inventario, al più
255 caratteri). ⛔ La provenienza (`sorgente_*`) il DB la ammette alla nascita,
ma non è un dato dell'operatore: dall'API è un 400; la passa al repository chi
fa nascere un documento da un altro. Un magazzino inesistente, spento,
ritirato (dal 2026-12-11) o fuori perimetro è 400 col campo del suo lato (`magazzino_id`, `magazzino_id_from`, `magazzino_id_to`): è la traduzione di un dato di
form, prima che il DB risponda con una FK senza contesto. ⚠️ **Il magazzino si
sceglie qui e basta**: decide il perimetro e se le righe chiedono l'ubicazione,
e a DB è lucchettato (`E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE`, R-4). ⭐ Un
trasferimento **da un magazzino a sé stesso** sposta merce fra due scaffali, e
nasce solo se quel magazzino usa le ubicazioni: altrimenti il DB lo rifiuta alla
nascita, `E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI` (400, campo
`magazzino_id_to`, dal 2026-12-12), perché non si potrebbe mai registrare. Il
backend non lo ricontrolla: il magazzino spento o ritirato lo ferma prima, il
resto è del guard della testata. Risposta: il dettaglio.

### 3. `GET /api/v1/magazzino/{famiglia}/{id}/`

Il dettaglio: la riga della lista, più

* `famiglia` — il codice di URL;
* **`capabilities`** — il blob di `script.fn_available_actions_inventario` /
  `_rettifica` / `_trasferimento`, **trasportato intatto** (R-1). Chiavi: `stato_codice`,
  `available_actions[]` (le transizioni richiedibili — `conferma`, `riapri`,
  `annulla` — ciascuna con `target_state`, `label_key`,
  `requires_confirm`, `enabled`, `reason`, `reason_key`, `manuale`; icona e
  colore li sceglie il frontend dal `key`), `can_change_state`,
  `can_edit_testata`, `can_edit_righe`, `can_delete`, la terna **`can_registra`
  · `can_registra_reason` · `can_registra_reason_key`** con i suoi
  `can_registra_reason_valori` (i segnaposto della frase: per la merce che manca
  articolo e magazzino, per il seriale fuori posto il seriale e dove risulta), e
  `stato_info_key`
  (la nota degli stati chiusi, `null` altrove);
* `piano_riepilogo` — solo inventario: `n_righe`, `n_con_delta`,
  `n_invariate`, `n_non_contate`, `n_non_postabili`.

⛔ Il backend non deduce niente di tutto questo: le azioni vengono dalla
matrice che il guard fa rispettare, la terna di «Registra» dal primo motivo
della check che le due `fn_posta_*` sollevano. `stato_info_key` sta **solo**
sotto `capabilities`. 404 `E_MAG_DOCUMENTO_NON_TROVATO`.

### 4. `PATCH /api/v1/magazzino/{famiglia}/{id}/`

La testata, per delta: `data` (`null` è un 400), `descrizione` (solo
inventario, al più 255 caratteri; `null` la toglie). Un payload senza campi è
un 400. ⛔ Non lo stato (rotta 6), non il magazzino. ⭐ **Solo in `DRAFT`**:
fuori, il verbo risponde `E_MAG_DOCUMENTO_TESTATA_CONGELATA` (409). ⚠️ La Q-2
(«testata libera in ogni stato», 2026-09-18) è superata dal P-5b del brief dei
verbi: il vincolo è del DB, il backend traduce. `data` decide la data dei
movimenti **alla registrazione**; sull'inventario dice di quale giorno è la
conta, che vale alla **chiusura** di quel giorno (dal 2026-12-10). Risposta: il dettaglio.

### 5. `DELETE /api/v1/magazzino/{famiglia}/{id}/`

Elimina una bozza (verbo `fn_elimina_documento_interno`; le righe vanno con
lei). Fuori da `DRAFT` il DB risponde `E_MAG_DOCUMENTO_NON_ELIMINABILE` (409).
Risposta `{id, eliminato: true}`: il verbo risponde o solleva.

### 6. `POST /api/v1/magazzino/{famiglia}/{id}/stato/`

Payload `{"stato": "CONFIRM" | "CANCEL" | "DRAFT"}`, scritto dal verbo
`fn_cambia_stato_documento_interno`. La matrice la applica il
guard: una transizione non ammessa è `E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA`
(409). `CANCEL` vale solo da `DRAFT`: su un confermato è un 409, e la
capability non propone «Annulla» (si riapre, poi si annulla). ⛔ **`POSTED` non si chiede qui**: è fuori vocabolario (400) prima di
arrivare al DB, dove prenderebbe `E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE`,
un TECNICO. Risposta: il dettaglio.

### 7. `POST /api/v1/magazzino/{famiglia}/{id}/registra/`

🔴 **La registrazione: l'unico gesto irreversibile del dominio.** Una sola
`SELECT` su `fn_posta_<famiglia>`: il database è la transazione, e il service
non apre un `atomic()` attorno a una scrittura sola.

Il permesso è controllato **due volte**, e nessuna delle due è di troppo:
l'endpoint ha `post_permission = registra_magazzino` (area Magazzino,
`pericolosa`), e il verbo a DB lo richiede di nuovo come prima riga
(`script.fn_guard_azione`, [brief dei verbi](../../../dev/work-done/2026/brief-db-magazzino-verbi-con-permesso.md)).
⚠️ Una riga a catalogo non è un permesso: finché l'azione non è assegnata a un
profilo, solo i super admin registrano (fail-closed).

I rifiuti vengono dalla check, nell'ordine: documento non in `CONFIRM`
(`E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA`), senza righe
(`E_MAG_DOCUMENTO_SENZA_RIGHE`), il giorno non ancora finito (solo inventario:
la data è oggi o nel futuro, `E_MAG_INVENTARIO_GIORNO_APERTO`), una riga non
postabile (**il codice della riga**, cioè il primo motivo di
`fn_check_riga_magazzino`: per esempio `E_MAG_LOTTO_OBBLIGATORIO`,
`E_MAG_UBICAZIONE_OBBLIGATORIA`, `E_MAG_ARTICOLO_NON_GESTITO`), sul trasferimento le domande di
riga sono tre: nello stesso magazzino le due ubicazioni
(`E_MAG_TRASFERIMENTO_STESSA_POSIZIONE`), poi la partenza e l'arrivo; il giorno
chiuso (un inventario registrato ha già contato un articolo del documento a
quella data o dopo, in ogni magazzino che il documento tocca,
`E_MAG_REGISTRO_CHIUSO`), la merce. Per l'inventario: una differenza toglie più
di quanto la posizione ha adesso (`E_MAG_GIACENZA_INSUFFICIENTE`). Per rettifica e
trasferimento (dal 2026-12-12): i movimenti che la registrazione scriverebbe,
nel suo ordine (nel trasferimento l'uscita prima dell'entrata), ognuno sulla
giacenza di adesso più ciò che i precedenti hanno spostato — la merce che manca
o è bloccata per altri (`E_MAG_GIACENZA_INSUFFICIENTE`, `E_MAG_MERCE_BLOCCATA`;
i blocchi non contano sulla rettifica né fra scaffali dello stesso magazzino) e
il seriale fuori posto (`E_MAG_ASSET_POSIZIONE_INCOERENTE`). È la stessa check
della capability: «Registra» è già spento col motivo prima del clic. Rifiuta **tutto** il documento: nessun movimento
scritto, il documento resta in `CONFIRM`.

⚠️ Dopo la registrazione di un inventario gli **articoli contati** non accettano
più, in quel magazzino, movimenti con la sua data o una precedente: vale anche
per rettifiche, bolle e resi. Gli articoli non contati restano liberi.

Risposta: `movimenti[]` (`movimento_id`, `riga_id`, `qta` **firmata**, il verso
della causale), `n_movimenti`, `documento` (il dettaglio, ora `POSTED`).

### 8. `GET /api/v1/magazzino/inventari/{id}/piano/` — solo inventario

Il **piano**: che cosa la registrazione scriverà, posizione per posizione
(`magazzino.fn_inventario_piano`, lista `magazzino.inventario_piano` 72).
Nessun vincolo di stato: in `DRAFT` è un'anteprima. Filtri: `search` (nessun
400 sotto soglia). Ordinamento in `PIANO_SORT_COLUMNS`; senza: articolo, poi la
catena della posizione (ubicazione, lotto, seriale).

Riga (`PianoRigaRow`): `chiave_riga` (`articolo|ubicazione|lotto|asset`, la
chiave per la lista: `riga_id` è `null` sulle non contate), `riga_id`,
articolo, ubicazione, lotto, seriale (id + codice), `qta_contata`,
`qta_sistema`, `delta`, `causale_codice_interno`, **`esito`**
(`INV_INIZIALE | RETT_POS | RETT_NEG | INVARIATA | NON_CONTATA |
NON_POSTABILE`), e la coppia **`posting_blocco_reason` ·
`posting_blocco_reason_key`**, valorizzata sulle `NON_POSTABILE` (api.md
§Capability di riga).

⭐ `qta_sistema` è la giacenza a registro **alla chiusura del giorno
dell'inventario**, non quella di adesso (dal 2026-12-10): i movimenti dei giorni
dopo non cambiano né lei né `delta`.

⭐ `NON_CONTATA` è merce **a registro** in una posizione che il conteggio non
ha nominato (D-L2-n): la registrazione la lascia com'è.

Export: `…/piano/export/`. Sulla rettifica la rotta non esiste.

### 9. `GET /api/v1/magazzino/{famiglia}/{id}/righe/`

Le righe della testata (liste `magazzino.inventario_righe` 71 ·
`magazzino.rettifica_righe` 74 · `magazzino.trasferimento_righe` 119). `search` senza 400 sotto soglia; senza
ordinamento, l'ordine di digitazione (`id ASC`).

Riga (`RigaDocumentoInternoRow`): `id`, la FK col nome **fisico** della
famiglia (`inventario_id` / `rettifica_id` / `trasferimento_id`), articolo
(`articolo_id`, codice, descrizione, `articolo_requires_lotto`,
`articolo_requires_serial`), la quantità col nome fisico (`qta_contata` /
`qta_delta` / `qta`), `qta_sistema` (solo inventario, la scrive la
registrazione: la giacenza alla chiusura del suo giorno), `motivo` (solo
rettifica), `costo_unitario` (non sul trasferimento), l'ubicazione di ogni lato
(`ubicazione_id` + `ubicazione_codice`; sul trasferimento `ubicazione_id_da` /
`_a` + `ubicazione_da_codice` / `ubicazione_a_codice`), lotto, seriale (id +
codice), `meta`, audit.

Export: `…/righe/export/`.

### 10. `POST /api/v1/magazzino/{famiglia}/{id}/righe/`

Payload: `articolo_id`, la quantità della famiglia (obbligatori, decimali
esatti: sono gli argomenti del verbo di nascita), `motivo` (rettifica, al più
64 caratteri), `costo_unitario` (vuoto = alla media corrente del registro; non
sul trasferimento), l'ubicazione di ogni lato (`ubicazione_id`; sul
trasferimento `ubicazione_id_da` e `ubicazione_id_a`), `lotto_id`, `asset_id`. Fuori da `DRAFT` il
guard di riga risponde `E_MAG_DOCUMENTO_RIGHE_CONGELATE` (409). Risposta: la
riga, come la legge la rotta 9.

⚠️ **La riga incoerente passa** (Q-3): senza lotto su un articolo che lo
chiede, o su un articolo non gestito a magazzino, la riga si salva in bozza — è
un fatto del conteggio — e il piano la dichiara `NON_POSTABILE`. Un rifiuto qui
sarebbe una regola più stretta del modello, scritta fuori dal DB. Il form la
mostra prima con la rotta 12.

Vincoli tradotti col campo: `qta_contata >= 0`, `qta_delta <> 0`, `qta > 0`
(trasferimento), ubicazioni da e a distinte (campo `ubicazione_id_a`), costo non
negativo, quantità unitaria con un seriale (`E_MAGAZZINO_VALIDATION`); due righe
d'inventario sulla **stessa posizione** (articolo, ubicazione, lotto, seriale)
sono `E_MAG_INVENTARIO_RIGA_POSIZIONE_DUPLICATA` col campo `articolo_id` (R-2).
⛔ La rettifica non ha il vincolo: due correzioni sulla stessa posizione sono
due fatti.

### 11. `PATCH` · `DELETE /api/v1/magazzino/{famiglia}/{id}/righe/{riga_id}/`

Parziale, stesse chiavi della rotta 10 (`null` esplicito azzera un campo
facoltativo: togliere il lotto; un payload senza campi è un 400). Il
guard risponde fuori da `DRAFT`. La coppia (documento, riga) è la risorsa: una
riga di un altro documento è 404 `E_MAG_DOCUMENTO_RIGA_NON_TROVATA` (R-7). Il
`PATCH` risponde con la riga; il `DELETE` (con `Idempotency-Key`) con
`{riga_id, eliminata: true}`.

### 12. `GET /api/v1/magazzino/righe/motivi/`

L'**anteprima** del form di riga: `script.fn_check_riga_magazzino` così com'è,
la stessa funzione che il piano e la primitiva usano — ciò che si vede è ciò che
verrà scritto. Parametri: `magazzino_id`, `articolo_id` (obbligatori),
`lotto_id`, `asset_id`, `ubicazione_id`. Risposta `{"motivi": [...]}`; `[]` =
nessun motivo. Il frontend la tratta come best-effort: non blocca il salvataggio.

## Endpoint — i lookup del form di riga

Envelope `{"results": [...]}` (api.md §L'envelope di un lookup). ⛔ Sono
lookup **dedicati**, dentro l'area `magazzino`, e non il lookup generico: il
filtro per padre non è nel suo contratto.

| # | Rotta | Che cosa |
| --- | --- | --- |
| 13 | `GET /api/v1/magazzino/magazzini/{id}/ubicazioni/lookup/` | le ubicazioni **in uso** del magazzino: attive e non ritirate (dal 2026-12-11) |
| 14 | `GET /api/v1/magazzino/lotti/lookup/?articolo_id=&magazzino_id=&search=` | i lotti **attivi** dell'articolo, dell'emittente del magazzino (`articolo_id` e `magazzino_id` obbligatori; dal 2026-11-22 il lotto è dell'azienda, come il seriale) |
| 15 | `GET /api/v1/magazzino/assets/lookup/?articolo_id=&magazzino_id=` | i seriali **attivi** dell'articolo, dell'emittente del magazzino (entrambi obbligatori) |

Il picker dell'**articolo** non è qui: è il lookup del catalogo col filtro
`gestito_a_magazzino` (R-5, [api_catalogo.md](../../catalogo/manual/api_catalogo.md)),
che il form di riga chiama con i soli articoli gestiti.

## Endpoint — la consultazione

Sola lettura per costruzione: sul registro si scrive solo dalla porta
(`fn_scrivi_movimento`), che l'app non può chiamare.

### 16. `GET /api/v1/magazzino/disponibilita/`

Per (articolo, magazzino), da `vw_disponibilita` (lista
`magazzino.disponibilita` 75). Filtri: `magazzino_id`, `articolo_id`,
`solo_negativa` (disponibile sotto zero: le promesse che una rettifica ha reso
non più mantenibili, D-L2-d), `solo_con_giacenza`, `search`. Ordinamento in `DISPONIBILITA_SORT_COLUMNS`; senza: articolo,
magazzino.

Riga: `chiave_riga` (`articolo|magazzino`), articolo (con `requires_lotto` /
`requires_serial`), magazzino, `giacenza`, **`bloccata` (negativa)**,
`disponibile`, `n_blocchi`. ⭐ `disponibile = giacenza + bloccata`: la formula
è **in colonne** nella vista, il backend non somma niente.

Export: `…/disponibilita/export/`.

### 17. `GET /api/v1/magazzino/disponibilita/articoli/`

Per articolo, somma sui magazzini visibili (`vw_disponibilita_articolo`, lista
`magazzino.disponibilita_articoli` 76, colonne sue). Stessi filtri meno
`magazzino_id`; riga con `n_magazzini`. Export: `…/articoli/export/`.

### 18. `GET /api/v1/magazzino/disponibilita/blocchi/?articolo_id=&magazzino_id=`

Il drill-down di `n_blocchi` (D-L2-j): gli attesi `APERTA` **in uscita** su
(articolo, magazzino), con quantità, data prevista, causale, sorgente, soggetto
decodificato e nota. Non paginato: `{"results": [...]}`.

### 18-bis. `POST /api/v1/magazzino/disponibilita/blocchi/` — apri un blocco manuale

Il blocco manuale (Lotto 3): una promessa di merce, scritta dal verbo
`magazzino.fn_apri_blocco` con una sola `SELECT`. Permesso `blocca_merce`
(`post_permission`, richiesto di nuovo dal verbo a DB), `Idempotency-Key`
obbligatoria.

Corpo: `magazzino_id`, `articolo_id` (UUID), `qta` (decimale) obbligatori;
`soggetto_ruolo_id` e `nota` facoltativi, ma almeno uno dei due serve. Risposta
`{"blocco_id": n}`. ⛔ Ogni altra chiave è un 400 `E_MAGAZZINO_VALIDATION`
che la nomina, `lotto_id`, `asset_id` e `ubicazione_id` comprese (dal
2026-12-10): un blocco riserva una quantità dell'articolo nel magazzino, niente
di più fine. Payload malformato: 400
`E_MAGAZZINO_VALIDATION` col campo; i rifiuti di merito sono i codici del verbo.

### 18-ter. `POST /api/v1/magazzino/disponibilita/blocchi/{blocco_id}/libera/`

Libera il blocco (verbo `magazzino.fn_libera_blocco`: autore, momento, nota).
Stesso permesso `blocca_merce`, `Idempotency-Key` obbligatoria. Corpo
`{"nota": "…"}` (facoltativa). Risposta `{"blocco_id": n, "liberato": true}`.
Un blocco inesistente (`E_MAG_BLOCCO_NON_TROVATO`) o non più aperto
(`E_MAG_BLOCCO_GIA_CHIUSO`) risponde col codice del DB. Un blocco si chiude in due
modi: lo libera una persona, da qui, o lo consuma l'uscita della merce verso il suo
beneficiario.

### 19. `GET /api/v1/magazzino/movimenti/`

Il registro (lista `magazzino.movimenti` 77). Filtri: `magazzino_id`,
`articolo_id`, `causale_id`, `data_da`/`data_a` (su `data_mov`, giorni **dell'azienda** (fuso `SYSTEM_FUSO_ORARIO`, confini calcolati dal DB col BB `predicato_giorno_operativo`, dal 2026-10-09), `data_a` incluso; il floor
standard lo applica il frontend), `sorgente_tipo` (`config.sorgenti.codice_interno`:
`INVENTARIO`, `RETTIFICA`, `TRASFERIMENTO`, …: il tipo del documento), **`inventario_id` / `rettifica_id` /
`trasferimento_id`** (i movimenti nati dalle righe di quel documento: è il
deep-link dal documento `POSTED`; al più uno), `search`. Senza ordinamento: `data_mov DESC, id DESC`.

Riga (`MovimentoRow`): `id`, `data_mov`, articolo, magazzino, `qta` (firmata),
`costo_unitario`, causale (`codice`, `descrizione`, `segno`), ubicazione, lotto,
seriale, sorgente (`sorgente_codice_interno`, `sorgente_riga`, `sorgente_uid`),
`transfer_uid`, `storno_di_movimento_id`, audit.

Export: `…/movimenti/export/`.

## Codici errore

| codice | classe | quando |
| --- | --- | --- |
| `E_MAGAZZINO_VALIDATION` | DATO_ERRATO | payload o query rifiutati dal BE, FK/CHECK tradotti — col campo (R-6) |
| `E_MAG_DOCUMENTO_NON_TROVATO` | NON_TROVATO | la testata non c'è o è fuori perimetro (404 no-leak) |
| `E_MAG_DOCUMENTO_RIGA_NON_TROVATA` | NON_TROVATO | la riga non c'è, o è di un altro documento (R-7) |
| `E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA` | CONFLITTO_STATO | la matrice non ammette il passaggio (anche `CANCEL` da `CONFIRM`, dal 2026-12-12); anche «registra» fuori da `CONFIRM` |
| `E_MAG_DOCUMENTO_TESTATA_CONGELATA` | CONFLITTO_STATO | modificare la testata fuori da `DRAFT` (il verbo, dal 2026-11-23) |
| `E_MAG_DOCUMENTO_RIGHE_CONGELATE` | CONFLITTO_STATO | scrivere una riga fuori da `DRAFT` |
| `E_MAG_DOCUMENTO_NON_ELIMINABILE` | CONFLITTO_STATO | eliminare fuori da `DRAFT` |
| `E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE` | CONFLITTO_STATO | cambiare un magazzino della testata dopo la nascita (R-4; sul trasferimento partenza e arrivo; il BE non lo manda mai) |
| `E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE` | CONFLITTO_STATO | cambiare la provenienza (`sorgente_*`) dopo la nascita (il BE non la manda mai) |
| `E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO` | DATO_ERRATO | alla scrittura della riga (nascita e modifica, dal 2026-12-12: il guard della tabella delle righe), un'ubicazione di riga che non è del magazzino del suo lato: il campo è quello del lato (`ubicazione_id`, `ubicazione_id_da`, `ubicazione_id_a`) |
| `E_MAG_TRASFERIMENTO_EMITTENTI_DIVERSI` | DATO_ERRATO | aprire un trasferimento fra magazzini di due aziende diverse |
| `E_MAG_TRASFERIMENTO_STESSA_POSIZIONE` | DATO_ERRATO | alla registrazione, una riga di un trasferimento nello stesso magazzino senza le due ubicazioni |
| `E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI` | DATO_ERRATO | aprire un trasferimento da un magazzino a sé stesso quando quel magazzino non usa le ubicazioni: non si registrerebbe mai (il guard della testata, dal 2026-12-12). Campo `magazzino_id_to`, l'ultimo scelto nel dialog |
| `E_MAG_MERCE_BLOCCATA` | CONFLITTO_STATO | alla registrazione di un trasferimento fra due magazzini, la merce in uscita è bloccata per altri |
| `E_MAG_ASSET_POSIZIONE_INCOERENTE` | CONFLITTO_STATO | alla registrazione di rettifica o trasferimento, il seriale non è dove il movimento lo cerca |
| `E_MAG_DOCUMENTO_SENZA_RIGHE` | NON_ESEGUIBILE | registrare un documento vuoto |
| `E_MAG_INVENTARIO_GIORNO_APERTO` | CONFLITTO_STATO | registrare un inventario di oggi o di un giorno futuro |
| `E_MAG_REGISTRO_CHIUSO` | CONFLITTO_STATO | registrare un documento con la data di un giorno che un inventario registrato ha già contato, per un suo articolo |
| `E_MAG_GIACENZA_INSUFFICIENTE` | CONFLITTO_STATO | alla registrazione, un'uscita maggiore della merce che c'è: la differenza negativa dell'inventario, lo scarico della rettifica, la partenza del trasferimento |
| `E_MAG_BLOCCO_SOLO_ARTICOLO` | DATO_ERRATO | il verbo chiamato con un lotto, un seriale o un'ubicazione: dall'API non si raggiunge (rotta 18-bis) |
| `E_MAG_INVENTARIO_RIGA_POSIZIONE_DUPLICATA` | DATO_ERRATO | stessa posizione due volte nell'inventario, campo `articolo_id` (R-2) |
| `E_PERMESSO_NEGATO` | NON_PERMESSO | registrare senza l'azione `registra_magazzino`; aprire o liberare un blocco senza `blocca_merce`; scrivere un documento interno (testata, righe, stato) senza il livello `TUTTO` sull'oggetto della famiglia (il verbo) |
| i codici della riga | DATO_ERRATO | alla registrazione, il primo motivo di `fn_check_riga_magazzino` (`E_MAG_LOTTO_OBBLIGATORIO`, `E_MAG_UBICAZIONE_OBBLIGATORIA`, `E_MAG_ARTICOLO_NON_GESTITO`, `E_MAG_LOTTO_DI_ALTRO_EMITTENTE`, …): passano **com'è**, con la frase e il campo del catalogo |
| `E_RIFERIMENTO_DI_ALTRO_EMITTENTE` | DATO_ERRATO | salvare una riga col lotto o il seriale di un'altra azienda, o inesistente (no-leak): lo dice il guard della tabella delle righe, campo `lotto_id` o `asset_id`. Il BE lo traduce sul campo e non ricontrolla; i lookup propongono solo lotti e seriali dell'azienda del magazzino |
| `E_MAG_DOCUMENTO_POSTED_SOLO_DA_OPERAZIONE` | TECNICO | la porta `POSTED` aperta fuori dal verbo: dall'API non si raggiunge (rotta 6) |

## Presidi

`apps/magazzino/tests/services/test_magazzino_service.py` (unit, mock del
repository), `tests/api/test_magazzino_api.py` (rotte, parametri, gate di
`registra/`, coppie lista/export), `tests/db/test_documento_interno_db.py` (DB
provvisto: la catena del primo carico, la capability che segue la matrice del
guard, i tre motivi di «Registra» spento, il duplicato di posizione, il pinning
dei **nomi** del blob, le chiavi lette dal BE uguali alle colonne ammesse dal
DB, la testata congelata, il rifiuto del verbo senza livello, il trasferimento
su sé stesso che vuole le ubicazioni, alla nascita e allo spegnimento),
`tests/services/test_scritture_repository.py` (i verbi chiamati dal
repository), `tests/db/test_stati_documento_interno.py` (il
vocabolario degli stati pinnato sul `CHECK`). Smoke:
`backend/scripts/tests/smoke-magazzino-inventario-primo-carico.py` (12 passi,
rollback; prova anche il verbo dal percorso reale come `zeroerp_app`).
Trasversali: `test_liste_configurabili_seed`, `test_perimetro_emittente_copertura`,
`test_export_lista_codice_pari`.

⚠️ Il frontend della barra del drawer non ha un test che la monti: regge sul
pinning dei nomi lato BE e sul
[collaudo a video](../../../dev/work-in-progress/collaudo-in-app-magazzino.md) (Parte I).
