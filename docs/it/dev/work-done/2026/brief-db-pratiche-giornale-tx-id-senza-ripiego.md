# Brief DB — Pratiche: il giornale delle sospensioni senza `tx_id` inventato

## ⏭️ Chi riparte — aggiornato al 2026-11-29

**Archiviato il 2026-11-29.** Nessuno riparte da qui: il debito che resta, il `tx_id` di una riga
aggiornata (D-2 strada B), è in
[brief-db-tx-id-segue-ultima-modifica](../../work-in-progress/brief-db-tx-id-segue-ultima-modifica.md).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione BE | Il caso, i fatti, la richiesta | §1-§3 | — |
| 2 | ✅ team DB | Ripresa: verifica dei fatti contro la doc auto-gen (2026-11-29) | §6 | 1 |
| 3 | ✅ Tid | D-1: strada B, tutte le funzioni del giornale su una via sola (2026-11-29) | §6 | 2 |
| 4 | ✅ team DB | Il changeSet, il pgTAP, le pagine `manual/` (2026-11-29) | §7 | 3 |
| 5 | ✅ Tid | Apply di `20261128-28` e pgTAP verdi (2026-11-29) | §7.5 | 4 |
| 6 | ✅ team DB | Il censimento dei lettori di `pratiche.giornale.tx_id` nel backend e nel frontend, con l'ok di Tid (2026-11-29) | §7.4 | 4 |
| 7 | ✅ Tid | D-2: strada B (2026-11-29) | §7.6 | — |
| 8 | ✅ team DB | Chiusura: il brief nuovo del BB, l'archiviazione (2026-11-29) | §8 | 7 |

**Decisioni aperte di Tid:** nessuna. **Da committare:** il changeSet, il pgTAP, 13 pagine `manual/`, questo
brief archiviato e il brief nuovo (§8).

> **Chi scrive:** sessione BE (`dev/backend-tid`), 2026-10-26. **A chi:** team DB.
> **Origine:** verifica nata da una domanda di Tid sulle novità di Django 6.1 (`UUID7`). Il DB usa già
> `uuidv7()` come default delle colonne; le uniche due generazioni di UUID fuori da quella regola sono
> queste. Tid, 2026-10-26: brief separato.
> **Brief vicini verificati:** [gestione-pratiche-come-procedere](../../work-in-progress/gestione-pratiche-come-procedere.md) riga
> «Part B audit giornale (append-only)», aperta lato team DB: stesso giornale, tema diverso (chi può
> scrivere/modificare le righe, non il loro `tx_id`). Nessun brief aperto tocca il `tx_id` del giornale.
>
> **Guide verificate** (2026-11-29, `scripts/guide_coinvolte.py` sugli oggetti e poi sul changeSet e sul
> pgTAP del giro):
>
> * [gestione-pratiche](../../../guide/gestione-pratiche.md): **coerente**. Nomina il `tx_id` come correlazione,
>   non descrive come le funzioni del giornale lo scrivono;
> * [audit-e-tracciabilita](../../../guide/audit-e-tracciabilita.md): **coerente** sul giornale (l'albero del
>   `tx_id` mette `pratiche.giornale.tx_id` fra le «voci di giornale correlate», ora vero anche per gli
>   eventi di aggiornamento). ⚠️ Le righe 111-113 («ogni INSERT e UPDATE genera un `tx_id`») le smentisce il
>   BB, non questo giro: §7.6;
> * [tx_id_implementation_guide](../../../guide/tx_id_implementation_guide.md): **coerente**: descrive l'uscita
>   anticipata e chiede di non impostare `tx_id` a mano negli `INSERT`, che è la via unica del §2;
> * [automazione-db](../../../guide/automazione-db.md), [generazione-cliente](../../../guide/generazione-cliente.md):
>   **coerenti**, nominano solo il BB;
> * le altre che lo script elenca sul changeSet (uso-di-obsoleto, gestione-pratiche-configurazione,
>   risorse-umane-e-accessi, pgtap-come-si-scrive-un-test, i messaggi di errore e le guide che nominano
>   `script.fn_log_and_raise_error`) escono per gli oggetti di contorno: le fixture del test e il corpo di
>   `fn_log_evento_dominio`, che il giro non cambia. **Coerenti**, il tema non le tocca.

## 1. Il caso

Due funzioni trigger su `pratiche.sospensioni` scrivono nel giornale passando un `tx_id` con ripiego:

| Funzione | Trigger | Evento |
| --- | --- | --- |
| `pratiche.trgfn_sospensioni_giornale_ins` | `AFTER INSERT` | `SOSPENSIONE_REGISTRATA` |
| `pratiche.trgfn_sospensioni_giornale_riattivazione` | `trg_sospensioni_z90_giornale_riattivazione_upd`, `AFTER UPDATE OF data_fine` | `SOSPENSIONE_CHIUSA` |

```sql
INSERT INTO pratiche.giornale (pratica_id, flusso_id, azione, origine, dettaglio, tx_id)
VALUES (..., COALESCE(NEW.tx_id, gen_random_uuid()));
```

Il manuale della prima lo segnala già come difetto latente
([trgfn_sospensioni_giornale_ins](/dbzero/pratiche/manual/trgfn_sospensioni_giornale_ins) § «Il fallback
sul `tx_id` è una rete che non dovrebbe servire»): un id inventato qui non correla niente, e se il `BEFORE`
che valorizza `sospensioni.tx_id` sparisse il difetto si presenterebbe come righe di giornale non
correlabili, **non come errore**.

## 2. Il modello

* `pratiche.giornale` ha il suo trigger `trg_giornale_gen_tx_id_ins_upd`
  (`dbops.trgfn_tx_id_managed`, `BEFORE INSERT OR UPDATE`). Il BB, con `NEW.tx_id` NULL, assegna l'id di
  sessione **registrato** in `dbops.transaction_ids`; con `NEW.tx_id` valorizzato esce subito e lo tiene
  così com'è (uscita anticipata, rev 2026-07-24).
* Quindi il ripiego è peggio che ridondante: un `gen_random_uuid()` arriva al giornale **valorizzato**, il BB
  lo accetta senza verificarlo, e la riga porta un id che non esiste nel registro. Senza il ripiego, la
  stessa riga avrebbe ricevuto dal BB l'id giusto.
* ⚠️ **Fatto sbagliato, corretto al §6 (2026-11-29).** **Simmetria:** le altre 12 funzioni che scrivono in `pratiche.giornale` (`trgfn_pratiche_giornale_*`,
  `trgfn_flussi_giornale_*`, `trgfn_note_*`, `trgfn_allegati_*`, `fn_log_evento_dominio`) non passano
  `tx_id`: lo lascia assegnare al BB. Le due funzioni delle sospensioni sono le sole copie divergenti
  (verificato sulla doc `docs/it/dbzero/pratiche/funzioni/`, 2026-10-26; nessun altro
  `COALESCE(NEW.tx_id, …uuid…)` in tutto `dbzero`).

## 3. La richiesta

1. In entrambe le funzioni **togliere `tx_id` dalla lista colonne e dai `VALUES`** dell'`INSERT INTO
   pratiche.giornale`, come nelle altre 12. Il `tx_id` lo assegna `trg_giornale_gen_tx_id_ins_upd`.
2. Non sostituire `gen_random_uuid()` con `uuidv7()` né con `NEW.tx_id` nudo: il primo lascia il difetto
   (id non registrato), il secondo mantiene una seconda via di assegnazione accanto al BB. La via è una.
3. Aggiornare i due manuali: tabella «Che cosa scrive» (riga `tx_id` → «assegnato da
   `dbops.trgfn_tx_id_managed` sul giornale») e rimuovere la sezione ⚠️ sul ripiego, sostituendola con una
   nota di manutenzione datata.

## 4. Verifiche (pgTAP)

> ⚠️ **Il secondo punto è superato dal §7.2 (2026-11-29).** Sulla chiusura il `tx_id` della riga di giornale
> **non** coincide con quello della sospensione: la sospensione aggiornata tiene la transazione di chi l'ha
> scritta prima. Coincide con la transazione dell'evento. Il terzo punto si prova senza spegnere trigger: una
> sospensione con un `tx_id` fuori registro.

* Con `dbops.tx_id` di sessione registrato: `INSERT` di una sospensione e poi la riattivazione
  (`data_fine` da NULL a valorizzata) → le due righe di giornale hanno `tx_id` uguale all'id di sessione e
  presente in `dbops.transaction_ids`.
* Il `tx_id` della riga di giornale coincide con quello della sospensione che l'ha generata, nello stesso
  giro.
* Il caso che il ripiego copriva: la sospensione con `tx_id` NULL (BEFORE della sospensione in bypass, o
  disabilitato nel test) → la riga di giornale riceve comunque un id dal BB del giornale, **non** un UUID
  fuori registro.

## 5. Cosa NON entra

* ⚠️ **Superato dal §7.4 (2026-11-29).** **Ricaduta BE/FE: nessuna.** Il backend non legge né scrive `giornale.tx_id` delle sospensioni in modo
  diverso dalle altre righe.
* La «Part B audit giornale» (append-only) del tracker: resta dov'è.
* Le osservazioni sul `WHEN` di `trg_sospensioni_z90_giornale_riattivazione_upd` (correzione di una
  `data_fine` già impostata che non lascia traccia) già scritte nel suo manuale: tema separato, non
  toccato qui.

## 6. Ripresa del 2026-11-29 — la simmetria non c'è

Verifica sulla doc auto-gen `docs/it/dbzero/pratiche/funzioni/` (rigenerata dopo l'ultimo changeSet sulle
funzioni del giornale) e sul changelog.

**Il caso del §1 resta vero.** Le due funzioni delle sospensioni non sono state toccate da nessun changeSet
dopo `20260306-15-create-trgfn-sospensioni-giornale-mctit.yaml`: portano ancora `COALESCE(NEW.tx_id,
gen_random_uuid())`, e il manuale di `trgfn_sospensioni_giornale_ins` ha ancora la sezione ⚠️.

**Il fatto della simmetria (§2) è sbagliato.** Le altre 12 funzioni che scrivono nel giornale non lasciano
il `tx_id` al BB:

| Forma | Funzioni |
| --- | --- |
| `coalesce(NEW.tx_id, dbops.fn_get_or_create_session_tx_id())` | 9: le 4 `trgfn_pratiche_giornale_*`, `trgfn_flussi_giornale_ins` e `_stato`, le 2 `trgfn_note_*_giornale` |
| `NEW.tx_id` nudo | `trgfn_flussi_giornale_assegnazione` (nata il 2026-06-18, dopo il `coalesce`; corretto al §7.1 dal corpo vivo) |
| `dbops.fn_get_or_create_session_tx_id()` diretta | `fn_log_evento_dominio` |
| `tx_id` non passato: lo assegna il BB | `trgfn_allegati_pratiche_giornale`, `trgfn_allegati_flussi_giornale` |

La forma delle 10 nasce da `20260304-19-update-trgfn-giornale-tx-id-coalesce-mctit.yaml`, con un motivo
scritto: «resilienza quando il trigger standard `trgfn_tx_id_managed` non è ancora applicato alla tabella».
Le sospensioni sono nate due giorni dopo, con `gen_random_uuid()` al posto di quella chiamata.

**Che cosa cambia per la richiesta.** Il §3.1 chiede «come nelle altre 12», ma le altre 12 non hanno una
forma sola, e la maggioranza ha proprio la seconda via di assegnazione che il §3.2 esclude («la via è
una»). Il ripiego delle 10 è più mite di quello delle sospensioni, ma è dello stesso genere:
`fn_get_or_create_session_tx_id` restituisce l'id della GUC **senza** guardare il registro, quindi la riga di
giornale scavalca il controllo `W_TXID_NOT_REGISTERED` e l'interruttore di bypass che il BB applica. Il motivo
del 2026-03-04 (il trigger del BB non ancora installato) va riletto sul modello di oggi: il trigger
`trg_giornale_gen_tx_id_ins_upd` esiste sulla tabella, e se è un trigger generato da `ci_apply` (§11.5 delle
linee guida SQL) va detto se c'è una finestra, fra `!provision` e `ci_apply`, in cui il giornale riceve righe.

### D-1 — Il perimetro (decide Tid)

* **A. Le sole due funzioni delle sospensioni**, come la forma degli allegati: si toglie `tx_id` dall'`INSERT`.
  Chiude il difetto del §1 e lascia le 10 col loro ripiego, da registrare come residuo.
* **B. Tutte le funzioni del giornale su una via sola** (raccomandata): le 2 delle sospensioni, le 10 col
  `coalesce` e `fn_log_evento_dominio` lasciano il `tx_id` al BB. È la regola del §3.2 applicata a tutte le
  copie, non solo alle due più sbagliate; prima si verifica la finestra di `ci_apply` detta sopra.

Costo, ordine di grandezza: A è un changeSet con due funzioni, un pgTAP, due manuali. B è lo stesso
changeSet con 12 funzioni (i corpi dalla doc auto-gen, cambia una riga ciascuno), lo stesso pgTAP esteso a un
paio di eventi in più, e i manuali che nominano il ripiego.

## 7. Il giro del 2026-11-29 — strada B

### 7.1 Che cosa cambia

Un changeSet,
`db/changelog/migrations_v2/20_code/pratiche/20261128-28-update-trgfn-giornale-tx-id-via-unica-mctit.yaml`:
le **12** funzioni che passavano un `tx_id` al giornale non lo passano più. Lo assegna il trigger del
giornale. Le due degli allegati erano già così e non si toccano (14 scrittori in tutto, tutti nello schema
`pratiche`: nessuna funzione di altri schemi scrive nel giornale, letto da `pg_proc` su dbdev).

* I corpi sono quelli vivi (`pg_get_functiondef` su dbdev), con una differenza sola: `tx_id` esce dalla lista
  colonne e dalla `VALUES`, e una riga di commento sopra l'`INSERT` dice perché. Il rollback rimette i corpi
  vivi tali e quali. Lo YAML l'ha scritto uno script dai corpi vivi, che controlla che in ogni funzione
  cambino esattamente quelle due cose.
* `fn_log_evento_dominio` si ri-ancora (linee-guida-sql §5g): parametri, `RETURNS` e `DECLARE` su
  `pratiche.giornale.*%TYPE`. Resta `text` per `p_tipo_evento`, con la ragione sulla riga: `giornale.azione`
  è `varchar(50)`, e ancorarla cambierebbe la firma (§5f). Le funzioni trigger non hanno parametri, e
  l'unica variabile (`trgfn_note_flussi_giornale`) è già ancorata.
* `SECURITY INVOKER` diventa esplicito sulle 12: è il default, e gli attributi vivi (INVOKER, VOLATILE,
  PARALLEL UNSAFE, COST 100, nessun `SET`, proprietario e privilegi) restano quelli.

**Il motivo del 2026-03-04 non regge sul modello.** Il trigger `tx_id` del giornale nasce da `ci_apply`, ma
nella prima passata nessun changeSet scrive pratiche, flussi, note, sospensioni o allegati (nessun seed di
`80_data` lo fa): nessuna riga di giornale nasce prima del trigger.

### 7.2 Che cosa si è scoperto: gli eventi di aggiornamento correlavano alla transazione sbagliata

Il ripiego non era solo una seconda via. Su un `UPDATE` la riga sorgente porta già il suo `tx_id`, quello di
chi l'ha scritta prima, e il suo trigger esce subito (uscita anticipata). Provato sullo scratch il
2026-11-29: una pratica aggiornata nella transazione 2 tiene il `tx_id` della 1. Le funzioni che copiavano
`NEW.tx_id` scrivevano quindi `STATO_CAMBIATO`, `ASSEGNAZIONE_CAMBIATA`, `PRIORITA_CAMBIATA`,
`FLUSSO_STATO_CAMBIATO`, `FLUSSO_ASSEGNAZIONE_CAMBIATA` e `SOSPENSIONE_CHIUSA` con la transazione che aveva
**creato** la riga, non con quella del cambio. Dopo il giro ogni riga di giornale porta la transazione in cui
l'evento accade.

### 7.3 La prova

`db/pgtap/pratiche/test-giornale-tx-id-via-unica.sql`,
9 asserzioni. Il test registra tre id in `dbops.transaction_ids` e li pubblica a turno nella GUC di sessione:
sono le sue tre transazioni, e il test gira uguale senza canale di log, quindi anche in CI.

`scripts/prova_changeset.py` sullo scratch, da owner, 2026-11-29:

| pgTAP | senza il changeSet | col changeSet |
| --- | --- | --- |
| `pratiche/test-giornale-tx-id-via-unica` (nuovo) | 3 ok / 6 not ok | 9 ok / 0 |
| `pratiche/test-fn-log-evento-dominio` | 6 / 0 | 6 / 0 |
| `pratiche/test-trigger-giornale-pratiche` | 6 / 0 | 6 / 0 |
| `pratiche/test-trigger-giornale-flussi` | 6 / 0 | 6 / 0 |
| `pratiche/test-sospensioni-tempi` | 22 / 0 | 22 / 0 |
| `pratiche/test-sospensioni-anti-overlap-data-futura` | 12 / 0 | 12 / 0 |
| `pratiche/test-coda-lavoro-presa-carico` | 13 / 0 | 13 / 0 |
| `rls/test-rls-pratiche-satelliti` | 12 / 0 | 12 / 0 |

I sei rossi senza il changeSet sono il difetto, uno per uno: stato e priorità con l'id della transazione 1, le
due righe delle sospensioni con l'id fuori registro, il giornale con due righe fuori registro, e il presidio
di forma che elenca esattamente le 12 funzioni. Un controllo usa-e-getta nella stessa prova (non è un file
del progetto) ha verificato una sola `fn_log_evento_dominio` con argomenti e risultato identici al vivo, gli
attributi delle 14 funzioni invariati e i 14 scrittori del giornale. Catalogo identico prima e dopo. I
pgTAP esistenti asseriscono solo `tx_id IS NOT NULL`: nessuno è scritto sul contratto di prima.

Guardrail sul changeSet e sul pgTAP: preambolo, testo di catalogo, forme dei changeSet, `runOnChange`, DDL
sui trigger generati: tutti verdi.

Le pagine `manual/` riscritte al presente, con la data: le 12 funzioni e `pratiche.giornale`. Quella di
`trgfn_sospensioni_giornale_ins` perde la sezione ⚠️ sul ripiego e prende una nota di manutenzione datata
(§3.3).

### 7.4 Garanzie ritirate

| Oggetto | La proprietà che un lettore poteva dare per scontata | Lettori lato DB |
| --- | --- | --- |
| `pratiche.giornale.tx_id` | «è il `tx_id` della riga sorgente» (della pratica, del flusso, della nota, della sospensione) | nessuno. `trgfn_sospensioni_riattiva` legge il giornale ma non quella colonna; le viste che nominano «giornale» (`dbops.vw_processi_programmazione*`, `maintenance.vw_job_run_da_superuser`) parlano d'altro; nessuna dipendenza in `pg_depend` sulla colonna |

La proprietà nuova è quella che il manuale del giornale già prometteva: la transazione in cui l'evento è
stato scritto.

> ✅ **Censimento fatto dal team DB con l'ok di Tid (2026-11-29), esito sotto.**

**Richiesta al team BE/FE (chiusa):** censisci i lettori di `pratiche.giornale.tx_id` che contano su «uguale al `tx_id`
della pratica, del flusso, della nota o della sospensione che ha prodotto la riga», per esempio un confronto o
una join fra le due colonne. Dopo il giro le righe di aggiornamento portano la transazione del cambio. I file
candidati, trovati solo dal nome (la sessione DB non legge `backend/`), sono `apps/pratiche/db/pratiche_repository.py`,
`apps/pratiche/api/views.py`, `apps/pratiche/types.py` e i test di `apps/pratiche/tests/`. L'elenco non è
chiuso: la ricerca è sulla colonna.

**Esito (ricerca su `tx_id` e su `pratiche.giornale` in `backend/apps` e `frontend/src`, 2026-11-29):**

| Lettore | Che cosa fa con `giornale.tx_id` | Dipende dalla proprietà ritirata? |
| --- | --- | --- |
| `PraticheRepository.get_giornale_pratica` → `ApiPraticaGiornale` (`GET pratiche/<id>/giornale/`) | lo seleziona e lo restituisce, senza confronti né join su di esso | no: espone il valore, qualunque sia la transazione |
| `apps/pratiche/types.py` | il tipo della riga (`tx_id: str \| None`) | no |
| test `test_pratiche_api`, `test_pratiche_service` | valori finti (`tx-001`, `abc-123`) passati da un mock | no |
| frontend `src/pratiche/` | non nomina `tx_id` | no |
| giornale trasversale (`GiornaleListView`, `?tx_id=`) | cerca per `tx_id` nelle sue sorgenti | no: nessuna vista con `tx_id` legge lo schema `pratiche` (`pg_views` su dbdev) |

Nessun lettore conta su «uguale al `tx_id` della riga sorgente». Nessuna ricaduta BE/FE.

### 7.5 L'apply

✅ Tid, 2026-11-29: `20261128-28` applicato, pgTAP verdi.

### 7.6 D-2 — Il `tx_id` di una riga aggiornata

> ✅ **Deciso da Tid il 2026-11-29: strada B.** Il lavoro è in
> [brief-db-tx-id-segue-ultima-modifica](../../work-in-progress/brief-db-tx-id-segue-ultima-modifica.md).

**Il fatto.** Su un `UPDATE` che non scrive `tx_id`, `NEW.tx_id` è il valore vecchio, e
`dbops.trgfn_tx_id_managed` esce subito. La riga tiene la transazione in cui è **nata**. Provato sullo scratch
il 2026-11-29. Era così anche prima dell'uscita anticipata (la `COALESCE` finale teneva il valore vecchio).
Nessuna decisione l'ha scelto: né il brief dell'uscita anticipata (`work-done/2026/brief-db-tx-id-uscita-anticipata.md`,
che parla solo dei costi) né la guida del `tx_id`. È un effetto collaterale.

**Chi dice il contrario, o ci gira intorno:**

* `audit-e-tracciabilita.md`, righe 111-113: «ogni INSERT e UPDATE genera un `tx_id`… due record modificati
  nella stessa transazione lo condividono». E il §5.2, «Investigare un'anomalia», parte da `data_update`,
  `user_update` e `tx_id` del record come i tre appigli **dell'ultima modifica**: oggi i primi due parlano
  dell'ultima modifica, il terzo della nascita;
* `dbops.fn_idempotency_prenota` (e `IdempotencyStore` nel backend) scrive `tx_id = NULL` nel suo `UPDATE`,
  apposta perché il trigger riassegni l'id della transazione in corso: una strada che si è già accorta
  del comportamento e lo aggira da sé;
* questo brief ha corretto il giornale, che copiava il `tx_id` della riga aggiornata.

**Che cosa non cambia in nessuna delle due strade:** lo storico scrive il suo `tx_id` all'`INSERT` dello
snapshot, quindi lì la transazione del cambio è giusta già oggi; il giornale, da questo giro, idem.

**Le due strade:**

* **A. Il `tx_id` di una riga è la sua transazione di nascita.** Si tiene il comportamento e si corregge la
  guida (righe 111-113 e il passo 1 del §5.2: la transazione dell'ultima modifica si legge dallo storico o
  dal giornale). Costo: la sola guida, in questo brief. Resta l'incoerenza fra `data_update`/`user_update`
  (l'ultima modifica) e `tx_id` (la nascita), e restano le strade che lo aggirano a mano.
* **B. Il `tx_id` di una riga è la transazione della sua ultima scrittura** (raccomandata, ✅ scelta). Il BB, su un
  `UPDATE` che non cambia `tx_id` (`NEW.tx_id = OLD.tx_id`), riassegna l'id della transazione in corso; chi
  scrive un `tx_id` diverso, esplicito, lo tiene (uscita anticipata come oggi). Le tre colonne di audit
  tornano a dire la stessa cosa, la guida è già giusta, il `tx_id = NULL` dell'idempotenza diventa
  superfluo. Costo: un brief suo, perché tocca tutte le tabelle tracciate: il BB, la lettura del registro
  su ogni `UPDATE` (quella che l'uscita anticipata aveva tolto), il censimento di chi legge `tx_id` contando
  sulla nascita, e le strade come la sessione del canale di log, che non ha permessi su `config` e `script`.

## 8. Chiusura (2026-11-29)

* Il difetto del §1 e la sua famiglia (§6) sono chiusi da `20261128-28`, applicato da Tid con i pgTAP verdi.
* Nessuna ricaduta BE/FE (§7.4).
* Il debito che resta è D-2 strada B: un lavoro sul BB `dbops.trgfn_tx_id_managed` che vale per tutte le
  tabelle tracciate. Va nel brief nuovo
  [brief-db-tx-id-segue-ultima-modifica](../../work-in-progress/brief-db-tx-id-segue-ultima-modifica.md),
  aperto, non iniziato, con le decisioni attese (D-3, D-4).
* La suite pgTAP di chiusura la lancia Tid: questa sessione ha provato i nove file del perimetro con
  `scripts/prova_changeset.py` (§7.3).

