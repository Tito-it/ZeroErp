# API Registri di numerazione — la superficie di SCRITTURA

## Scopo

I registri (`vendite.registri_fatturazione`) sono i sezionali che assegnano il
numero ai documenti. Questa pagina documenta **quali campi si possono scrivere,
con quale verbo e perché** — non l'intero CRUD, che sta in
[brief-be-fe-crud-registri-di-numerazione](/dev/work-done/2026/brief-be-fe-crud-registri-di-numerazione).

> ⭐ **Perché proprio questa tabella, e perché una pagina sua.** L'elenco dei
> campi scrivibili è l'unica cosa che separa un registro da un contatore rotto:
> ogni campo che entra nella **chiave del contatore** — la serie, la politica di
> reset — se cambiato dopo il primo numero fa ripartire il progressivo da 1 su
> una chiave nuova, contro numeri che esistono già.
> ⛔ E l'esclusione di un campo **va motivata dove si legge**: fino al
> 2026-09-08 `reset_policy` era esclusa da entrambi i verbi con la motivazione
> «è inchiodata dal CHECK», scaduta il giorno stesso in cui fu scritta. La
> conseguenza non è stata un errore, ma una politica **accesa nel database e
> irraggiungibile dall'applicazione**, per una settimana e senza che niente
> diventasse rosso.

## Endpoint

| Metodo | Path | Cosa fa |
| --- | --- | --- |
| `GET` | `/api/v1/vendite/registri/` | Lista (ricerca, ordinamento, paginazione; filtri `emittente_soggetto_ruolo_id`, `famiglia_documento`, `attivo`, `recuperabile`) |
| `GET` | `/api/v1/vendite/registri/<id>/` | Dettaglio + contatori + motivi di blocco |
| `POST` | `/api/v1/vendite/registri/` | Creazione (emittente nel payload, **verificato** contro lo scope) |
| `PATCH` | `/api/v1/vendite/registri/<id>/` | Modifica delle sole colonne ammesse |
| `POST` | `/api/v1/vendite/registri/<id>/attivo/` | Accende / spegne — verbo suo, è la **riattivazione** |
| `GET` | `/api/v1/vendite/registri/<id>/recupero-numeri/punti/` | ⭐ Dal 2026-12-25. I punti da cui si può ripartire su un contatore (`anno` obbligatorio, 0 = numerazione continua; `serie`) |
| `GET` | `/api/v1/vendite/registri/<id>/recupero-numeri/insieme/` | Che cosa libera un punto (`numero_da`): lotti, fatture, contatori prima e dopo, motivi, avvisi |
| `POST` | `/api/v1/vendite/registri/<id>/recupero-numeri/` | Il gesto del recupero dei numeri di fattura: `Idempotency-Key` obbligatoria, azione `recupera_numeri_fatture` |
| `GET` | `/api/v1/vendite/registri/recuperi-numeri/` | ⭐ Dal 2026-12-25. La lista dei recuperi fatti (`vendite.recuperi_numeri`): ricerca, ordinamento, finestra |
| `GET` | `/api/v1/vendite/registri/recuperi-numeri/export/` | La stessa lista in CSV o XLSX (`formato`) |

Sede della verità: `_CAMPI_CREATE` / `_CAMPI_UPDATE` in
`apps/vendite/db/registri_repository.py`. ⛔ Le due tuple **sono** il presidio:
per i campi qui sotto marcati «nessun guard» non c'è nessun trigger che
rifiuti, quindi allargarle non produce un errore — produce un contatore rotto.

## ⭐ Il recupero dei numeri di fattura (2026-12-25)

Le tre rotte `recupero-numeri/` stanno in `apps/vendite/api/views_recupero_numeri.py`
(service `recupero_numeri_service.py`, repository `recupero_numeri_repository.py`), e
sono l'unica via per cui un contatore scende. Contratto: `brief-db-fattura-numerata-non-inviata`
§9 e §13.3; guida: [fatturazione](../../../guide/fatturazione.md), «Recuperare i numeri di fatture non inviate».

- ⛔ **L'applicazione non decide che cosa è liberabile.** La domanda la fanno
  `vendite.fn_recupero_fatture_punti_di_partenza` e `vendite.fn_recupero_fatture_insieme`, e la
  risposta esce com'è; `insieme` aggiunge solo `fatture` e `lotti`, cioè i nomi a video degli id
  di `fatture_ids` e `lotti_ids`.
- ⚠️ **Il perimetro delle due letture è sul registro**, a carico del service (la tabella non ha
  la RLS): fuori scope → 404 `E_VENDITE_NOT_FOUND`. Il gesto non ripete perimetro né permesso:
  `vendite.fn_recupera_numeri_fatture` li controlla su registro, lotti e fatture.
- Il corpo del gesto: `anno`, `serie`, `numero_da`, `motivo`, `fatture_attese` (i `fatture_ids`
  dell'insieme che l'operatore ha confermato, senza riordino). Il service rifiuta la sola forma
  (400 `E_VENDITE_VALIDATION`); il motivo vuoto lo rifiuta il verbo.
- ⭐ **`dichiarata_nessuna_copia`** (booleano, facoltativo, assente = `false`): l'operatore dichiara che nessun cliente ha
  più una copia di quelle fatture. Serve quando gli `avvisi` dell'insieme portano `PDF_USCITO`; senza, il verbo rifiuta con
  `E_RECUPERO_COPIA_NON_DICHIARATA`. ⚠️ Può succedere anche se la domanda mostrata non aveva l'avviso, perché il PDF è
  uscito dopo: si rilegge l'insieme e si chiede la dichiarazione. Resta nella traccia, con chi l'ha fatta.
- La `serie` è un pezzo della chiave del contatore: letture e gesto la passano com'è, spazi
  compresi; assente o vuota è il contatore senza serie.
- Rifiuti del verbo: `E_PERMESSO_NEGATO`, `E_RECUPERO_MOTIVO_OBBLIGATORIO`,
  `E_RECUPERO_CONTATORE_NON_TROVATO`, `E_RECUPERO_REGISTRO_NON_DI_FATTURE`,
  `E_RECUPERO_SEQUENZA_NON_INTERA` (chi chiama non vede tutte le fatture della coda),
  `E_RECUPERO_INSIEME_CAMBIATO` (si rilegge la domanda e si conferma di nuovo),
  `E_RECUPERO_COPIA_NON_DICHIARATA` (un PDF è uscito e manca la dichiarazione), e il primo
  motivo della domanda.
- Le due letture sollevano `E_RECUPERO_CONTATORE_NON_TROVATO` e
  `E_RECUPERO_REGISTRO_NON_DI_FATTURE`. Gli altri impedimenti non sono errori: escono con
  `200`, `liberabile: false` e la ragione in `motivi`.

**Le risposte** (sotto `data`)

| Rotta | Campi |
| --- | --- |
| `punti/` | `registro` (`id`, `codice`, `descrizione`), `anno`, `serie`, `punti`: dall'ultimo numero all'indietro, ognuno nella forma della domanda. Elenco vuoto = niente da liberare; l'ultimo può essere il punto che ferma, coi suoi motivi |
| `insieme/` | La forma della domanda, più `registro`, `anno`, `serie`, `fatture` (`id`, `anno`, `serie`, `numero`, `data`, `totale_doc`, `registro_id`, `registro_codice`, `cliente`, `lotto_id`) e `lotti` (`id`, `codice`, `tipo_lotto`, `competenza_mese`) |
| `POST` | `recupero_id`, `numero_da`, `lotti_ids`, `fatture_ids`, `contatori`, `avvisi` |

La **forma della domanda**: `numero_da`, `liberabile`, `lotti_ids`, `fatture_ids`, `contatori`, `motivi`, `avvisi`.

- ⚠️ `numero_da` è il numero da cui si parte **davvero**: chiesto a metà di un lotto, scende al primo numero di quel
  lotto. Al gesto si manda questo, coi `fatture_ids` della stessa risposta.
- `contatori`, per ogni contatore coinvolto: `progressivo_id`, `registro_id`, `registro_codice`, `anno`, `serie`,
  `last_numero` → `last_numero_nuovo`, `ultima_data` → `ultima_data_nuova` (vuota se non resta nessuna fattura
  numerata).
- `motivi` hanno la forma delle `fn_check_*`; `avvisi` portano `avviso`, `avviso_key`, `dettaglio`, `valori`. A
  `t()` si passano i `valori`, non il `dettaglio`.

**Dopo il recupero** le fatture sono bozze vuote e senza numero, e i loro PDF sono superati. Il lotto torna in
bozza e si può annullare: una fattura già stampata non si cancella, esce dal lotto vuota
(`fatture_conservate` in [api_reset_lotto_draft](api_reset_lotto_draft.md)).

**Per quali registri vale** lo dice `script.fn_check_registro_recuperabile`, letta in lista e in dettaglio come
`can_recuperare_numeri`. Il drawer mostra «Recupera numeri» solo col valore vero, e la scelta del registro in Tool
fatturazione chiede la lista con `recuperabile=true`. Non dice se c'è qualcosa da liberare: quello è `punti/`.

### La lista dei recuperi fatti (K-20, 2026-12-25)

`GET /api/v1/vendite/registri/recuperi-numeri/` e `…/export/` leggono `vendite.vw_recuperi_numeri`: una riga per
recupero, col registro e il contatore, la coda liberata (`numero_da` … `numero_a`), i conti dell'insieme, il motivo
e chi lo ha confermato. È la lista configurabile `vendite.recuperi_numeri`, di sola lettura: a video è il tab
«Recuperi di numeri» di Tool fatturazione (`RecuperiNumeriTab.vue`). Il pulsante «Recupera numeri» del tab apre il
gesto facendo scegliere il registro (`GET /registri/?famiglia_documento=FATTURA`) e il contatore (il dettaglio).

- **Parametri**: `search` (le colonne cercate le dichiara il catalogo: registro, descrizione del registro, motivo,
  utente), `order_by` / `order_dir`, `limit` / `offset`. L'export prende gli stessi, senza finestra, più `formato`
  (`csv` di default, `xlsx`; un altro valore è 400 `E_UI_EXPORT_FORMAT_INVALID`). Non ci sono altri filtri.
- **Ordinamento**: whitelist `RECUPERI_ORDER_COLS` del repository, cioè le colonne che il seed dà per ordinabili
  (tutte tranne `motivo` e `registro_descrizione`). Senza `order_by`, o con una colonna fuori whitelist, l'ordine è
  quello di partenza: dal recupero più recente (`data_recupero` discendente, poi `recupero_id`).
- **Perimetro**: quello dell'azienda emittente, due volte. La vista è `security_invoker` e passa dalla RLS di
  `vendite.recuperi_numeri`; il repository aggiunge lo scope applicativo su `emittente_soggetto_ruolo_id`.
  ⚠️ La lista non è multi-emittente: chi vede più aziende senza averne scelta una riceve il 422 del cancello di
  perimetro (`lista_codice` sulla view, lo stesso per lista ed export).
- **Permesso**: il livello di lettura sull'area `vendite`. L'azione `recupera_numeri_fatture` serve al gesto, non
  a leggerne la traccia.
- **Risposta**: l'envelope delle liste (`data.count`, `data.results`, `meta.ordinamento`); le righe portano le
  colonne della vista coi nomi della vista.

## I campi, per verbo

| Campo | CREATE | UPDATE | Perché |
| --- | :---: | :---: | --- |
| `codice`, `descrizione` | ✅ | ✅ | Etichette, non entrano in nessuna chiave |
| `famiglia_documento`, `utility_id` | ✅ | ⛔ | Cambiarle sposta il registro di **slot** (`uq_..._famiglia_emittente_utility`): è una creazione, non una modifica |
| `serie_default` | ✅ | ⛔ | Entra nella **chiave del contatore**, e il mirror CSV la riscrive a ogni migrate. ⚠️ Si **legge** in maschera (spiega da dove viene la serie dei numeri) ma non si scrive |
| `reset_policy` | ✅ | ⛔ | ⭐ Dal 2026-09-08. Idem: è l'asse `anno` della chiave del contatore — vedi sotto |
| `prefisso`, `suffisso`, `lunghezza_numero` | ✅ | ✅ | ⭐ In update **dal 2026-09-01**: a rifiutare è il trigger `trg_registri_fatturazione_a10_guard_forma_numero_upd` sul registro che ha già consegnato un numero, e il client sa in anticipo quali righe sono bloccate da `forma_blocco_reason`. ⭐ **Dal 2026-12-22** a forma bloccata `lunghezza_numero` si può ancora **aumentare** (mai diminuire): il drawer tiene acceso il solo campo delle cifre e lo manda solo se aumentato; ogni altro cambio resta `E_REGISTRO_FORMA_NUMERO_IMMUTABILE` |
| `politica_data_documento`, `limite_emissione_*` | ✅ | ✅ | Solo su famiglie che **ammettono le regole fiscali**: fuori di lì il backend li riporta al neutro prima dell'INSERT, perché il `CHECK` li rifiuterebbe con un messaggio che parla di un campo mai mostrato |
| `emittente_soggetto_ruolo_id` | (nel payload) | ⛔ | Lo dà il contesto. In creazione arriva nel corpo ma **non è creduto sulla parola**: deve stare nello scope dell'operatore, o la creazione è un modo di scrivere fuori perimetro su una tabella senza RLS |
| `id`, `uid` | ⛔ | ⛔ | Identità |

## ⭐ `reset_policy` — la politica del contatore

```text
ANNUALE   il progressivo riparte da 1 a ogni anno         (default della colonna)
NESSUNA   un secchio solo: la numerazione non riparte mai
```

`chk_registri_fatturazione_reset` ammette **questi due e solo questi**
(changeSet `20260901-06`), e `vendite.fn_get_next_progressivo` ramifica davvero:
sotto `NESSUNA` la chiave del contatore porta `anno = 0`, cioè un secchio unico.

⛔ **`MENSILE` non esiste e non torna**: nessun documento porta il mese in
chiave, quindi un contatore che discriminasse per mese consegnerebbe numeri che
il documento non è in grado di ospitare — è l'asimmetria del
[brief chiave del contatore §1](/dev/work-done/2026/brief-db-registri-numerazione-chiave-del-contatore).

**Nel corpo della POST è opzionale.** Ometterlo, o mandarlo vuoto, significa
*«non l'ho scelto»* e decide il **default della colonna**: il backend toglie la
chiave invece di mandare un `NULL`, che il `NOT NULL` respingerebbe parlando di
un campo obbligatorio invece che di una scelta che il modello non chiede.

⚠️ **In PATCH è rifiutato** — `400 E_VENDITE_VALIDATION` «Campi non ammessi in
modifica del registro.» (`validate_allowed_keys` su `_CAMPI_UPDATE`, come ogni
chiave fuori elenco) — e questa è la parte che conta: cambiare la politica
su un registro che ha già consegnato numeri **sposta il secchio sotto il
contatore**. Il progressivo riparte da 1 su una chiave nuova e sbatte contro i
numeri già scritti, con un errore che parla del numero e non nomina la causa.
⛔ **Nessun trigger lo rifiuta**: `_CAMPI_UPDATE` è l'unico presidio, ed è la
ragione per cui `test_reset_policy_si_crea_ma_non_si_modifica` esiste.

## Errori tradotti

I vincoli DB non arrivano al client come violazioni nude: `registri_service.py`
li traduce, perché un `23505` senza frase manda a cercare una riga che nella
lista delle attive c'è eccome.

| Vincolo | Cosa dice il messaggio |
| --- | --- |
| `uq_..._famiglia_emittente_utility` | Lo slot è occupato — **anche da un registro spento**: si riattiva quello che c'è, non se ne crea un altro |
| `uq_..._prefisso_suffisso` | Due sezionali dello stesso emittente non possono produrre numeri della stessa forma (accende il campo `prefisso`) |
| `chk_..._reset` | I due valori ammessi, `ANNUALE` e `NESSUNA` — ⚠️ **non** un divieto applicativo: questo è il messaggio di un vincolo del *database*, e nominare la whitelist del backend manderebbe a cercare un permesso invece del valore ammesso |
| `chk_..._famiglia_regole_fattura` | I campi fiscali sono ammessi solo sulla famiglia FATTURA |

## Test

| File | Cosa presidia |
| --- | --- |
| `apps/vendite/tests/services/test_registri_service.py` | Le due tuple per verbo, la normalizzazione del payload, i neutri fiscali, `reset_policy` (crea/non modifica, vuoto → default) |
| `apps/vendite/tests/api/test_recupero_numeri_api.py` | Le tre rotte del recupero: parametri, idempotenza, JWT, l'azione dichiarata, 403 senza azione, le letture col solo livello di lettura. La lista dei recuperi e il suo export: parametri inoltrati, formato non valido, stesso `lista_codice` |
| `apps/vendite/tests/services/test_recupero_numeri_service.py` | La forma del corpo del gesto: che cosa si rifiuta col campo, che cosa viaggia com'è |
| `apps/vendite/tests/db/test_recupero_numeri_db.py` | Sul database provvisto: le firme vere, la forma della domanda, il gesto riuscito, i rifiuti del verbo, la dichiarazione quando un PDF è uscito, il registro fuori perimetro. La lista dopo un recupero: la riga, ogni ordinamento nei due versi, la ricerca colonna per colonna, il rifiuto senza utente |

⚠️ **BUCO DICHIARATO (verificato il 2026-09-08): non esiste un
`test_registri_api.py`.** Le rotte dei registri non hanno copertura a livello
API — né sulle rotte, né sul cancello di perimetro, né sulla forma
dell'envelope. Tutto il presidio sta al livello di **service**, cioè sotto il
punto in cui vivono l'autenticazione, il permesso e la serializzazione.
⛔ Non è una svista da riempire con un file di smoke: è la stessa classe di
buco che il 2026-09-08 ha lasciato passare l'envelope sbagliato del lookup
famiglie — dove il test c'era, ma guardava lo **status** e non la **forma**.
Il gemello `apps/vendite/tests/api/test_famiglie_api.py` è il modello da
seguire quando si colmerà.

## Riferimenti

- Repository: `apps/vendite/db/registri_repository.py` — `_CAMPI_CREATE` / `_CAMPI_UPDATE`
- Service: `apps/vendite/services/registri_service.py` — normalizzazione + traduzione vincoli
- View: `apps/vendite/api/views_registri.py`
- Frontend: `frontend/src/amministrazione/components/RegistroNumerazioneDrawer.vue`
- Modello e decisioni: [brief chiave del contatore](/dev/work-done/2026/brief-db-registri-numerazione-chiave-del-contatore) · [brief CRUD registri](/dev/work-done/2026/brief-be-fe-crud-registri-di-numerazione)
