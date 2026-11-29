# Brief DB — Il `tx_id` di una riga è la transazione della sua ultima scrittura

## ⏭️ Chi riparte — aggiornato al 2026-11-29

**Riparte: nessuno. Chiuso e archiviato il 2026-11-29 (Tid).** I due seguiti sono voci del registro dei
residui (§9): la richiesta al team BE/FE del §4.2 e il debito vivo di D-7 (§8).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ team DB | Il caso, la storia delle decisioni, il modello deciso, i lettori noti | §1-§4 | — |
| 2 | ✅ Tid | D-3, D-4, D-5, D-6, il via, D-7 strada a (2026-11-29) | §5 | 1 |
| 3 | ✅ team DB | Il censimento, il changeSet, i pgTAP, le guide; D-7: la regola e il cancello (2026-11-29) | §4, §5, §6, §7 | 2 |
| 4 | ✅ Tid | L'apply di `20261128-33`, i pgTAP del §6.1, la doc auto-generata (2026-11-29) | §6 | 3 |
| 5 | ✅ team DB | La chiusura: i seguiti nel registro dei residui, l'archiviazione (2026-11-29) | §9 | 4 |

**Decisioni aperte di Tid:** nessuna. **Da committare:** niente, il commit di chiusura porta tutto il giro.

> **Chi scrive:** team DB, 2026-11-29. **Origine:** D-2 di
> [brief-db-pratiche-giornale-tx-id-senza-ripiego](brief-db-pratiche-giornale-tx-id-senza-ripiego.md)
> §7.6, archiviato lo stesso giorno: è il debito che quel brief lascia.
>
> **Brief vicini verificati:**
>
> * [brief-db-storico-scrivibile-dall-app](../../work-in-progress/brief-db-storico-scrivibile-dall-app.md): riscrive gli `INSERT` del
>   trigger dello storico (giro 1) e ha la voce R-7 sul `tx_id` delle shadow. Tema diverso (chi scrive lo
>   storico), stessa colonna. ⚠️ R-7 dice che il `tx_id` della shadow «non lo scrive nessuno»: le 114 shadow
>   con la colonna hanno tutte il trigger `dbops.trgfn_tx_id_managed` (`pg_trigger` su dbdev, 2026-11-29),
>   quindi lo assegna il trigger all'`INSERT` della versione. Da dire a chi riprende quel brief;
> * il [registro dei residui](../../work-in-progress/registro-residui-aperti.md), voce «`zeroerp_log` in CI non ha `USAGE` su
>   `dbops`»: in CI il `tx_id` di sessione è la sentinella `uuid_nil`. Non cambia il modello di questo brief,
>   ma rende muta in CI ogni prova che si appoggi al canale: il pgTAP di qui registra gli id da sé (§6).
>
> **Guide verificate** (2026-11-29, `scripts/guide_coinvolte.py --oggetti dbops.trgfn_tx_id_managed`):
>
> * [audit-e-tracciabilita](../../../guide/audit-e-tracciabilita.md): **coerente** con B. Le righe 111-113 e il
>   §5.2 descrivono già il `tx_id` come transazione dell'ultima modifica: è il codice a essere indietro;
> * [automazione-db](../../../guide/automazione-db.md): **coerente** («a ogni riga inserita/modificata»);
> * [tx_id_implementation_guide](../../../guide/tx_id_implementation_guide.md): **guida indietro**, ✅
>   aggiornata nel giro (2026-11-29): l'introduzione, la Fase 0 (chi esce e chi no, il costo), le fasi 1 e 5, le
>   regole 7 e 8, la best practice della ricerca per `tx_id`, il diagramma;
> * [generazione-cliente](../../../guide/generazione-cliente.md): **coerente**, nomina il trigger e basta.
>
> Rilancio sul giro (2026-11-29, `--oggetti dbops.trgfn_tx_id_managed dbops.fn_idempotency_prenota
> dbops.coda_lavori dbops.idempotency_keys`), le altre sei:
>
> * [operazioni-che-non-si-ripetono](../../../guide/operazioni-che-non-si-ripetono.md): **coerente**, non dice
>   niente del `tx_id` della chiave;
> * [Messaggi-di-Errore-e-Generazione-Log](../../../guide/Messaggi-di-Errore-e-Generazione-Log.md): **coerente**
>   col giro («`tx_id` attraversa i registri scritti nella stessa transazione»). ⚠️ Il suo esempio di guard
>   che passa `NEW.tx_id` al log è la forma di D-7 (§5): si rilegge se D-7 si apre;
> * [emittenti-fiscali](../../../guide/emittenti-fiscali.md), [fatturazione](../../../guide/fatturazione.md),
>   [gestione-code-di-lavoro](../../../guide/gestione-code-di-lavoro.md),
>   [processi-automatici-classe-e-identita](../../../guide/processi-automatici-classe-e-identita.md): **coerenti**,
>   nominano `dbops.coda_lavori` e non il suo `tx_id`.
>
> Per D-7 (2026-11-29, `--oggetti script.fn_log_and_raise_error script.fn_log_error_only
> script.fn_raise_primo_motivo_se_presente`): la guida degli errori è **guida indietro**, ✅ aggiornata (il
> parametro `p_tx_id`, la regola, l'esempio). Le altre otto (pgagent, tracciamento processi, configurazione,
> fatturazione, commesse, messaggi-audit, presidi, storicizzazione) sono **coerenti**: nessuna dice di passare
> al log il `tx_id` di una riga.
>
> Rilancio sui file del giro (changeSet e pgTAP nuovo, 2026-11-29): emergono altre tredici guide e note,
> per gli oggetti di contorno (`config.parameters`, `script.uuid_nil`, `script.trgfn_storico_generic`, le
> fixture del pgTAP). **Coerenti**: quelle che parlano del `tx_id` lo dicono generato dal trigger, o
> «la transazione che ha prodotto il cambiamento» (`dbzero/storico/_tabelle-storico`), che è ciò che B
> rende vero anche per lo snapshot.

## 1. Il caso

Su un `UPDATE` che non scrive `tx_id`, `NEW.tx_id` è il valore vecchio. `dbops.trgfn_tx_id_managed` lo
trova valorizzato ed esce subito (uscita anticipata, `work-done/2026/brief-db-tx-id-uscita-anticipata.md`).
La riga tiene la transazione in cui è **nata**, mentre `data_update` e `user_update` dicono l'ultima
modifica. Provato sullo scratch il 2026-11-29: una pratica aggiornata nella transazione 2 tiene il `tx_id`
della 1. Era così anche prima dell'uscita anticipata: la `COALESCE` finale teneva il valore vecchio.

Nessuna decisione l'aveva scelto. Chi se n'è accorto ci ha girato intorno:

* il giornale pratiche copiava il `tx_id` della riga aggiornata, e legava gli eventi alla transazione di
  nascita. Corretto da `20261128-28`;
* `dbops.fn_idempotency_prenota` e `IdempotencyStore` (backend) scrivono `tx_id = NULL` nel loro `UPDATE`
  apposta, perché il trigger riassegni l'id corrente;
* la guida dell'audit indaga un'anomalia partendo da `data_update`, `user_update` e `tx_id` come «l'ultima
  modifica»: oggi il terzo porta alla nascita.

### 1.1 La storia: B non revoca una decisione, la ripristina

Ricostruita con git il 2026-11-29:

| Data | Commit | Il trigger, su un `UPDATE` |
| --- | --- | --- |
| 2025-07-08 | `e03eba0f22` (v1) | `NEW.tx_id := v_new_tx_id` in coda: **sovrascrive sempre**, anche un valore passato. L'obiettivo scritto nella guida di allora: «ogni riga coinvolta in un'operazione condivida lo stesso `tx_id`» |
| 2025-08-14 | `bbb46dcb41` (v2) | Uguale |
| 2025-09-22 | `013f9f7d0b` («Fix - rename trigger») | Entra `IF NEW.tx_id IS NOT NULL THEN RETURN NEW`: il valore vecchio viene preso per un valore passato, e la riga **tiene la nascita** |
| 2026-07-24 | uscita anticipata | Il controllo si sposta in testa. Il test «il valore fornito si conserva» prova solo l'`INSERT` |

Lo scopo della regola del 2025-09-22, detto da Tid il 2026-11-29: **un `tx_id` passato serve a far portare
lo stesso id a tutte le righe di una transazione, anche se stanno su tabelle diverse.** Nessun documento ha
mai deciso «il `tx_id` è la nascita»: è un effetto collaterale di quella regola sull'`UPDATE`. B torna
all'idea di luglio 2025 e conserva lo scopo di settembre (§2).

## 2. Il modello deciso (D-2 strada B, Tid 2026-11-29)

**Il `tx_id` di una riga è la transazione della sua ultima scrittura**, come `data_update` e `user_update`.
**Una regola sola, senza eccezioni per tabella** (D-5, D-6).

⭐ **La proprietà che si tiene: tutte le righe scritte nella stessa transazione, su qualunque tabella,
portano lo stesso `tx_id`.** Era lo scopo del `tx_id` passato (§1.1). Con B diventa vera anche per gli
`UPDATE`: oggi una riga aggiornata nella transazione 2 porta l'id della 1, mentre le righe inserite nella
stessa transazione portano il 2. Il ramo nuovo assegna lo stesso id di sessione degli `INSERT`.

* `INSERT`: come oggi. Un `tx_id` passato dal chiamante si tiene; se manca, l'id di sessione registrato.
* `UPDATE` che **non cambia** `tx_id` (`NEW.tx_id IS NOT DISTINCT FROM OLD.tx_id`): il trigger riassegna l'id
  della transazione in corso, con la stessa regola del ramo `NULL` (registro, bypass, sentinella).
* `UPDATE` che scrive un `tx_id` **diverso** dal vecchio: si tiene, come oggi (chi lo scrive esplicito sa
  quale transazione dichiara).

## 3. Che cosa non cambia

* Lo storico: le shadow assegnano il loro `tx_id` all'`INSERT` della versione, già giusto. Lo snapshot
  (`jsonb` della riga) porta il `tx_id` della riga: con B, nella versione nuova sarà quello della modifica.
  Il trigger `tx_id` della sorgente (`trg_<t>_gen_tx_id_ins_upd`) ordina prima di `trg_<t>_z90_storico_*`,
  ma va verificato su tutte le tabelle (§6). ✅ Verificato il 2026-11-29: lo storico
  (`script.trgfn_storico_generic`) è `BEFORE UPDATE OR DELETE` e fotografa `NEW`, quindi l'ordine conta; su
  dbdev, su ogni tabella che ha entrambi i trigger, quello del `tx_id` viene prima in `COLLATE "C"`. Le
  tabelle con storico e senza trigger `tx_id` sono cataloghi di `config` senza la colonna. Lo presidia il
  test 12 del pgTAP nuovo.
* Il giornale pratiche: da `20261128-28` le sue righe nascono da `INSERT` senza `tx_id`.

## 4. Chi legge il `tx_id` contando sulla nascita

### 4.0 Garanzie ritirate

| Oggetto | La proprietà che i lettori davano per scontata | Chi la dava |
| --- | --- | --- |
| `<tabella tracciata>.tx_id`, scritto da `dbops.trgfn_tx_id_managed` | «il `tx_id` di una riga è quello della transazione che l'ha creata» | Nessuna decisione: un effetto collaterale (§1.1). Il censimento qui sotto cerca chi ci contava |

### 4.1 Lato DB — il censimento (2026-11-29, corpo vivo su dbdev)

Cercati nel corpo vivo di funzioni e viste (`pg_proc.prosrc`, `pg_get_viewdef`) i riferimenti a `tx_id`, e
in `db/pgtap` i file che nominano `tx_id` e fanno `UPDATE`.

| Lettore | Che cosa legge | Esito |
| --- | --- | --- |
| `dbops.fn_idempotency_prenota` | scrive `tx_id = NULL` nel suo `UPDATE` perché il trigger riassegni | **Non ne dipende**: con B il `NULL` diventa superfluo ma dà lo stesso risultato (test 5 del pgTAP nuovo). Resta com'è: toglierlo non cambia niente |
| `script.vw_giornale_entita` (sorgenti `vendite.event_log`, `fatturazione_lotti_log`, `fatturazione_lotti_task_runs`, `fatture_log`) | espone il `tx_id` di ogni registro come filo | **Non ne dipende**, per D-4 e D-5: il filo è l'ultima scrittura della riga di registro |
| Le viste `*_dettaglio` di `anagrafiche` e `catalogo`, `vendite.vw_preventivi`, `dbops.vw_marcatori_automazione_senza_esecutore` | espongono la colonna, o ne leggono la presenza | **Non ne dipendono**: nessuna join fra il `tx_id` di due tabelle; mostrano l'ultima scrittura, come `data_update` |
| `script.trgfn_storico_generic` | fotografa `NEW` in un `BEFORE UPDATE` | **Ne beneficia**, purché scatti dopo il trigger del `tx_id` (§3, test 12) |
| `pratiche.trgfn_*_giornale_*`, `pratiche.fn_log_evento_dominio` | dal `20261128-28` non passano il `tx_id` al giornale | **Non ne dipendono** (`pratiche/test-giornale-tx-id-via-unica`, verde con l'estratto) |
| I guard che passano `NEW.tx_id` a `script.fn_log_and_raise_error` (la gran parte dei `trgfn_*_guard_*`), e i verbi che leggono il `tx_id` della riga prima di aggiornarla e lo passano al log (`vendite.fn_attiva_versione_listino`, `fn_clona_versione_listino`, `fn_elimina_versione_listino`, `fn_programma_chiusura_versione_listino`, `fn_varia_prezzi_versione_listino`, `fn_rettifica_riga_listino`, `fn_snapshot_indirizzi_fattura`, `catalogo.trgfn_articoli_uom_operativa_guard_base`, `anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore`) | danno all'errore il `tx_id` della riga | ⚠️ **Già sbagliati oggi su un `UPDATE`, e B non li corregge tutti**: è D-7 (§5) |

**La strada che scrive `tx_id` a mano e che il vincolo del §5 temeva.** Censiti il 2026-11-29 i ruoli con
`UPDATE` su almeno una tabella tracciata, su dbdev e sullo scratch: `postgres`, `titodb`, `zeroerp_owner`,
`zeroerp_app`. Tutti hanno `USAGE` su `config` e `script`, `SELECT` su `config.parameters` e
`dbops.transaction_ids`, `EXECUTE` su `dbops.fn_get_or_create_session_tx_id` e `script.uuid_nil`.
`zeroerp_log` e `zeroerp_job` non aggiornano tabelle tracciate. Le sole funzioni che scrivono via
`dblink` (`dbops.fn_get_or_create_session_tx_id`, `script.fn_log_error_only`,
`maintenance.fn_job_run_log_failure`) mandano `INSERT`. **Il vincolo regge sulla struttura**: il canale di
log non arriva mai al ramo nuovo.

### 4.2 Lato applicativo (richiesta al team BE/FE)

Censisci i lettori del `tx_id` di una tabella operativa che contano su «è la transazione di nascita della
riga»: un filtro per `tx_id`, un deep-link (`?tx_id=` dal registro degli errori al giornale trasversale),
una correlazione con il `request_log`. File noti, l'elenco non è chiuso: `apps/core/services/idempotency_store.py`,
`apps/vendite/db/vendite_repository.py` (ricerca del giornale trasversale), `apps/core/db/dbops_repository.py`,
`frontend/src/amministrazione/views/ErrorLogListView.vue`, `frontend/src/vendite/views/GiornaleListView.vue`.

⚠️ **Un ripiego che rompe la proprietà del §2** (letto il 2026-11-29). `IdempotencyStore._resolve_tx_id`
passa all'`UPDATE` l'id di sessione del DB, ed è giusto. Se la `SELECT dbops.fn_get_or_create_session_tx_id()`
fallisce, ripiega però sul `request_id` o su un `uuid4()`. È un valore diverso dal vecchio, quindi B lo
tiene come fa oggi, e la chiave porta un id che non è della transazione né del registro. Va deciso col
BE: togliere il ripiego e scrivere `tx_id = NULL`, come fa già `mark_failed`, così che lo assegni il trigger.

## 5. Decisioni (Tid, 2026-11-29)

* **D-3 — Il costo su ogni `UPDATE`.** ✅ **Si accetta.** Oggi un `UPDATE` non paga niente, perché esce in
  testa. Con B ogni `UPDATE` che non cambia `tx_id` rifà la lettura di `config.parameters` e del registro.
  Una lettura per transazione (una GUC «già verificato») si progetta solo se un giorno il costo si sente.
* **D-4 — La ricerca per transazione.** ✅ **Si accetta.** «Le righe di questa transazione» vuol dire «le
  righe la cui ultima scrittura è di questa transazione», come per `data_update` e `user_update`. Le righe
  nate lì e cambiate dopo si trovano dallo storico.
* **D-5 — Le tabelle che registrano un evento** (`dbops.coda_lavori`, aggiornata dal worker in transazioni
  sue). ✅ **Nessuna eccezione:** anche lì il `tx_id` è l'ultima scrittura. «Quale richiesta ha messo il
  lavoro in coda» è un'altra informazione: se servirà, avrà una colonna sua.
* **D-6 — Gli `UPDATE` delle migrazioni.** ✅ **Nessuna eccezione.** Liquibase gira senza canale
  (`myapp.log_with_dblink=off`), quindi una bonifica scrive la sentinella `uuid_nil`, cioè «toccata da una
  transazione non tracciata». È vero: l'ultima scrittura è della migrazione.
* **Il caso che B non vede**, scritto perché non sorprenda: un `UPDATE` che riscrive apposta lo **stesso**
  `tx_id` che la riga ha già non si distingue da uno che non lo scrive, e riceve l'id della transazione in
  corso.

E un vincolo da rispettare, non da decidere: la sessione remota del canale di log ha permessi sul solo
schema `dbops`, ed è il motivo dell'uscita anticipata. Le sue scritture sono `INSERT` col `tx_id` già dato,
che restano sul ramo dell'uscita; se ne fa anche di `UPDATE`, il ramo nuovo non deve toccare `config` o
`script` da quella sessione. Si verifica nell'analisi. ✅ Verificato il 2026-11-29 (§4.1): il canale scrive
solo `INSERT`, e il suo ruolo non ha `UPDATE` sulle tabelle tracciate.

### D-7 — Il `tx_id` che un guard dà all'errore

> ✅ **Decisa da Tid il 2026-11-29: strada a.** Fatto nello stesso giorno:
>
> * la regola, nelle sue due sedi: [linee-guida-sql](../../../linee-guida-sql.md) §5 (la riga `p_tx_id` della
>   tabella «Che cosa passare a `fn_log_and_raise_error`» e il paragrafo sotto) e la
>   [guida degli errori](../../../guide/Messaggi-di-Errore-e-Generazione-Log.md), parametri di
>   `fn_log_and_raise_error` ed esempio (che aveva anche cinque argomenti, la forma vietata da
>   `log-cinque-argomenti`);
> * il presidio: `scripts/guardrail_forme_changeset.py`, regola `log-tx-id-della-riga`, sui changeSet dal
>   `20261128-34`. Il quinto argomento di `fn_log_and_raise_error`, `fn_log_error_only`,
>   `fn_raise_primo_motivo_se_presente` e `script.fn_log` è ammesso solo se è `NULL`, il tx_id di un
>   involucro che lo inoltra (`p_tx_id`, o `$5` in una funzione `LANGUAGE sql`), o
>   `dbops.fn_get_or_create_session_tx_id()`. Provato su un controesempio costruito (ferma `NEW.tx_id`,
>   lascia passare le forme ammesse); verde sul perimetro. Sulla storia intera trova 1622 chiamate (fatto
>   datato, 2026-11-29), quasi tutte `NEW.tx_id`;
> * **il debito vivo si corregge per famiglia**, quando un cantiere riapre quelle funzioni: è il cancello a
>   ricordarlo, perché un changeSet che ne ricrea una col `tx_id` di riga si ferma. ⚠️ Il primo conteggio
>   («144 candidate in dieci schemi», con una ricerca per parola) è superato: il censimento esatto è al §8,
>   **151 funzioni in nove schemi**, letto applicando la regola del cancello al corpo vivo. Non serve un
>   brief: come il debito dei COMMENT (§5d), la regola e il cancello bastano. Il debito sta nel
>   [registro dei residui](../../work-in-progress/registro-residui-aperti.md); se Tid vuole una bonifica d'insieme, è un brief suo.
>
> Il testo qui sotto è l'analisi che ha portato alla decisione.

**Il fatto.** `script.fn_log_error_only` scrive in `dbops.error_log` il `tx_id` che riceve, e solo se è
`NULL` prende quello della transazione. Molti guard gli passano `NEW.tx_id`, e alcuni verbi il `tx_id` della
riga letto prima di aggiornarla. La guida degli errori dice che il `tx_id` di un errore è il filo della
transazione in cui è successo. Su un `UPDATE` non lo è:

* **un guard che scatta prima del trigger del `tx_id`** (fase `a…`, che ordina prima di
  `…_gen_tx_id_…`) vede ancora il valore vecchio, oggi come con B: l'errore porta la transazione della
  scrittura precedente della riga, e il deep-link «Giornale di questa transazione» porta lì;
* **un guard che scatta dopo** (nome senza fase, `trg_<t>_guard_…`): oggi porta la nascita, con B la
  transazione in corso. B lo corregge;
* **un verbo che legge `tx_id` dalla riga** (i verbi del listino del §4.1) passa la scrittura precedente,
  oggi come con B.

All'`INSERT` non succede: `NEW.tx_id` è `NULL` prima del trigger, e il log prende la transazione.

**Non è un effetto di B**, che non peggiora nessun caso: è lo stesso difetto del giornale chiuso da
`20261128-28` (chi copia il `tx_id` di una riga come «la transazione di questo evento»), sulla famiglia degli
errori. Le strade, da decidere:

* **a. I guard e i verbi passano `NULL`**, e il log prende la transazione. Una regola sola; tocca ogni guard
  che passa `NEW.tx_id`, cioè un tema trasversale: si fa per famiglia quando un cantiere riapre quei
  guard, con un presidio di forma come il test 9 del giornale;
* **b. Il trigger del `tx_id` scatta prima di tutti i guard** (nome con fase `a00`): anche un guard `a…`
  vede l'id della transazione in corso. Tocca il modello del nome nel framework e una rinomina su tutte le
  tabelle tracciate (§11.5 delle linee guida SQL: niente DDL sui trigger generati in un changeSet), e lascia
  sbagliati i verbi;
* **c. Si lascia**, e la guida degli errori dice che su un `UPDATE` il `tx_id` di un errore di guard può
  essere quello della scrittura precedente.

Raccomandata **a**: è la stessa regola già decisa per il giornale («chi scrive il registro non passa il
`tx_id`»), e non dipende dall'ordine dei trigger. Se Tid la sceglie, è un brief suo, perché tocca molti
domini.

## 6. Le prove previste

⚠️ **Corretto il 2026-11-29, scrivendo il pgTAP:** «bypass acceso e GUC non registrata → la sentinella» del
primo punto è sbagliato. Col bypass il trigger usa la GUC così com'è, senza verificarla. Le due prove
giuste sono separate: senza bypass e con la GUC non registrata → la sentinella; col bypass e senza GUC →
la sentinella (test 8 e 9 del §6.1).

* pgTAP sul BB con tre transazioni simulate: id registrati in `dbops.transaction_ids` e pubblicati a turno
  nella GUC `dbops.tx_id` (come `pratiche/test-giornale-tx-id-via-unica`), quindi verde anche in CI:
  `INSERT` nella 1, `UPDATE` nella 2 → la riga porta la 2; `UPDATE` con un `tx_id` esplicito diverso → lo
  tiene; bypass acceso e GUC non registrata → la sentinella, come oggi;
* la proprietà del §2, provata da sola: nella transazione 2 un `INSERT` su una tabella e un `UPDATE` su
  un'altra, nata nella 1 → le due righe portano lo stesso id, il 2;
* l'ordine dei trigger: su ogni tabella con storico, il trigger `tx_id` scatta prima di quello dello storico
  (forma, `COLLATE "C"` sui `tgname`);
* il censimento del §4.1 come elenco nel brief, ciascun lettore con l'esito;
* `dbops/test-tx-id-coerenza-non-registrato` e i test dell'uscita anticipata, riletti: chi asserisce «il
  valore fornito è conservato tale e quale» su un `UPDATE` va riscritto nello stesso giro.

### 6.1 Le prove fatte (2026-11-29)

`scripts/prova_changeset.py` su `20261128-33`, sullo scratch, un pgTAP alla volta:

| pgTAP | Senza l'estratto | Con l'estratto |
| --- | --- | --- |
| `dbops/test-tx-id-ultima-scrittura-v1` (nuovo, 12) | 6 ok / 6 rossi: i casi che il giro cambia (2, 3, 6, 8, 9, 11) | ✅ 12 / 12 |
| `dbops/test-tx-id-coerenza-non-registrato` (12) | 11 ok / 1 rosso: il test 11, riscritto sul testo nuovo dell'uscita | ✅ 12 / 12 |
| `pratiche/test-giornale-tx-id-via-unica` (9) | 9 / 9 | ✅ 9 / 9 |
| `dbops/test-idempotency-prenota-v1` (31) | 31 / 31 | ✅ 31 / 31 |
| `dbops/test-coda-lavori` (57) | 57 / 57 | ✅ 57 / 57 |

Catalogo identico prima e dopo ogni prova. Cancelli della CI (`guardrail_*`, licenza): verdi.

* ⭐ **Il test 11 del vecchio file passava a vuoto.** Cercava il testo `IF NEW.tx_id IS NOT NULL THEN`, che
  con l'uscita nuova non c'è più: `strpos` dà 0, e `0 < n` è vero. Ora cerca il testo vivo e chiede che ci
  sia (`> 0`).
* Il pgTAP nuovo: i test 2 e 3 sono la regola e la proprietà del §2; i 4, 7 e 10 sono il valore esplicito
  che si tiene; il 6 è il limite dichiarato (stesso valore riscritto); il 12 è l'ordine dei trigger, con lo
  `skip` motivato su un database senza automazioni.
* Il test del giornale non asseriva il `tx_id` della pratica: resta verde. Due suoi commenti dicevano che la
  pratica «tiene il suo» e sono stati riscritti.

## 7. Il giro (2026-11-29)

* [x] Il censimento dei lettori, dei ruoli e del canale di log (§4.1) — 2026-11-29
* [x] `20_code/dbops/20261128-33-update-trgfn-tx-id-managed-ultima-scrittura-mctit.yaml`: l'uscita in testa
  esce all'`INSERT` con `tx_id` valorizzato o all'`UPDATE` con `tx_id` diverso dal vecchio; il resto del
  corpo è invariato. Corpo di partenza dal catalogo (dbdev e scratch identici); attributi vivi invariati;
  COMMENT al presente; rollback = corpo e COMMENT di prima — 2026-11-29
* [x] pgTAP: il nuovo `dbops/test-tx-id-ultima-scrittura-v1`; il test 11 di
  `dbops/test-tx-id-coerenza-non-registrato`; i commenti di `pratiche/test-giornale-tx-id-via-unica` —
  2026-11-29
* [x] Guida `tx_id_implementation_guide`; `manual/` di `dbops.trgfn_tx_id_managed` e di
  `pratiche.trgfn_sospensioni_giornale_riattivazione` (diceva che la sospensione tiene il `tx_id` di chi
  l'ha scritta prima) — 2026-11-29
* [x] L'apply e i pgTAP del §6.1 sul database applicato (Tid): `20261128-33` `EXECUTED` su dbdev, corpo
  vivo con l'uscita nuova — 2026-11-29
* [x] La doc auto-generata di `dbops.trgfn_tx_id_managed`, rigenerata dopo l'apply (Tid) — 2026-11-29
* [x] Il debito vivo di D-7: censimento esatto (§8) e voce nel registro dei residui — 2026-11-29
* [ ] La richiesta al BE/FE del §4.2, all'arrivo del giro (`/arrivi-db`)
* [x] D-7 strada a (Tid): la regola in `linee-guida-sql` §5 e nella guida degli errori, il cancello
  `log-tx-id-della-riga` dal `20261128-34`; il debito vivo per famiglia — 2026-11-29

## 8. Il debito vivo di D-7: chi passa al log un `tx_id` di riga (2026-11-29)

**Come si è letto.** Su dbdev, dopo l'apply di `20261128-33`: la regola `log-tx-id-della-riga` di
`scripts/guardrail_forme_changeset.py` (le stesse funzioni `_argomenti` e `TX_AMMESSO_RE`) applicata al
`prosrc` vivo di ogni funzione che chiama una funzione di log, fuori dagli schemi di sistema. È un **fatto
datato**: l'elenco cala a ogni cantiere che riapre una di queste funzioni, e per rileggerlo si rifà la stessa
passata. Esclusi come involucri `script.fn_log` e `script.log`, che inoltrano il loro `$5`.

**151 funzioni in nove schemi.** Le forme trovate: `NEW.tx_id` (quasi tutte, nei guard di riga),
`OLD.tx_id`, `CASE WHEN TG_OP … NEW.tx_id ELSE OLD.tx_id END`, una variabile `v_tx_id` letta dalla riga
prima della scrittura (i verbi del listino, `fn_snapshot_indirizzi_fattura`), e `(<riga jsonb> ->> 'tx_id')::uuid`
nei building block generici che leggono la riga come `jsonb` (i lucchetti fuori bozza, i guard
dell'emittente, i guard delle unità di misura).

**La correzione, quando un cantiere ne riapre una:** il quinto argomento diventa `NULL::uuid`. Se la
funzione legge `tx_id` solo per passarlo al log, quella lettura si toglie insieme. Il pgTAP della funzione
non cambia, perché nessuno asserisce il `tx_id` dell'errore (cercato il 2026-11-29 in `db/pgtap`: lo nomina
solo `dbops/test-indici-letture-trasversali-v1`, per l'indice).

* **`vendite`** (60): `fn_attiva_versione_listino`, `fn_clona_versione_listino`, `fn_elimina_versione_listino`, `fn_programma_chiusura_versione_listino`, `fn_rettifica_riga_listino`, `fn_snapshot_indirizzi_fattura`, `fn_varia_prezzi_versione_listino`, `trgfn_attivita_guard_contratto`, `trgfn_attivita_guard_listino_riga`, `trgfn_commesse_attivita_guard_tipo_doc_emittibile`, `trgfn_commesse_guard_transizione`, `trgfn_contratti_freeze_listino_versione`, `trgfn_contratti_guard_transizione_stato`, `trgfn_ddt_guard_causale_emissione`, `trgfn_ddt_guard_cliente_sorgente`, `trgfn_ddt_guard_indirizzi_obbligatori`, `trgfn_ddt_guard_magazzino`, `trgfn_ddt_guard_transizione`, `trgfn_ddt_guard_transizione_approvazione`, `trgfn_ddt_riga_legame_guard`, `trgfn_ddt_righe_guard_riga_evasa`, `trgfn_ddt_righe_prelievi_guard`, `trgfn_doc_guard_annullo_con_legami`, `trgfn_doc_indirizzi_guard_cliente`, `trgfn_doc_righe_lock_fuori_bozza`, `trgfn_doc_testata_lock_fuori_bozza`, `trgfn_fatturazione_lotti_guard_stato_job`, `trgfn_fatture_guard_data_numerata`, `trgfn_fatture_guard_numero_fiscale`, `trgfn_fatture_guard_stato`, `trgfn_fatture_guard_uscita_draft`, `trgfn_fatture_righe_guard_riga_capofila`, `trgfn_listini_guard_spegnimento_storia`, `trgfn_listini_guard_tipologia_utility`, `trgfn_listini_righe_comp_guard_immutabilita_v5`, `trgfn_listini_righe_guard_stato`, `trgfn_listini_righe_guard_uom_periodo`, `trgfn_listini_versioni_guard_per_stato`, `trgfn_listini_versioni_guard_transizione_stato`, `trgfn_listini_versioni_guard_uom_periodo`, `trgfn_offerte_commerciali_default_revisione_radice`, `trgfn_offerte_commerciali_guard_transizione`, `trgfn_ordini_guard_transizione`, `trgfn_ordini_righe_guard_data_consegna_spedita`, `trgfn_ordini_righe_guard_onere_senza_data_consegna`, `trgfn_preventivi_guard_annullamento`, `trgfn_preventivi_guard_transizione`, `trgfn_promo_articoli_guard_data_driven`, `trgfn_resi_accrediti_guard`, `trgfn_resi_guard_cliente_ddt`, `trgfn_resi_guard_magazzino`, `trgfn_resi_guard_transizione`, `trgfn_resi_riconsegne_guard`, `trgfn_resi_righe_guard_origine_coerente`, `trgfn_resi_righe_guard_quantita`, `trgfn_resi_righe_rientri_guard`, `trgfn_resi_rinunce_guard`, `trgfn_riga_documento_guard_listino_provenienza`, `trgfn_v_ddt_protect_num`, `trgfn_v_resi_protect_num`;
* **`anagrafiche`** (34): `trgfn_bank_branches_guard_iban_conti`, `trgfn_bank_branches_guard_unica_per_paese`, `trgfn_billing_account_guard_normalize`, `trgfn_billing_account_guard_soggetto_coerenza_istanza`, `trgfn_billing_account_link_ef`, `trgfn_categorie_clienti_listini_guard_listino`, `trgfn_clienti_guard_stato_date`, `trgfn_clienti_sync_stato_pdp`, `trgfn_clienti_sync_utility_from_ba`, `trgfn_contatti_guard_contesto_soggetto`, `trgfn_contatti_guard_predefinito`, `trgfn_conti_bancari_guard_iban_filiale`, `trgfn_conti_legami_guard_predefinito`, `trgfn_dati_societari_guard_forma_giuridica`, `trgfn_dati_societari_guard_tipo_soggetto`, `trgfn_guard_istanza_del_ruolo`, `trgfn_indirizzi_guard_tipo_ruolo_tipi_indirizzo`, `trgfn_indirizzi_soggetti_guard_tipo_indirizzo`, `trgfn_pdp_set_default_stato`, `trgfn_soggetti_guard_cambio_natura`, `trgfn_soggetti_guard_cf_piva_obbligatori`, `trgfn_soggetti_guard_dati_societari_required`, `trgfn_soggetti_guard_filiali_unica_per_paese`, `trgfn_soggetti_guard_forma_giuridica_natura`, `trgfn_soggetti_guard_id_fiscale_immutabile`, `trgfn_soggetti_guard_regime_pa`, `trgfn_soggetti_guard_sesso_policy`, `trgfn_soggetti_ruoli_guard_natura_ammessa`, `trgfn_soggetti_titoli_iva_ambiti_guard`, `trgfn_soggetti_titoli_iva_guard_ambito`, `trgfn_soggetti_titoli_iva_guard_coerenza`, `trgfn_soggetti_titoli_iva_guard_tipo_soggetto`, `trgfn_soggetti_titoli_iva_movimenti_accumulatore`, `trgfn_stiva_movimenti_guard_annullo`;
* **`script`** (15): `trgfn_default_emittente_fiscale`, `trgfn_doc_guard_emittente_ba`, `trgfn_doc_guard_listino_con_righe`, `trgfn_doc_guard_listino_documento`, `trgfn_doc_righe_guard_data_consegna`, `trgfn_doc_testata_guard_data_consegna_righe`, `trgfn_guard_riferimento_stesso_emittente`, `trgfn_prevent_modification_generic`, `trgfn_righe_guard_articolo_ammesso`, `trgfn_righe_guard_erogazione_obbligatoria`, `trgfn_righe_guard_erogazione_perimetro`, `trgfn_righe_guard_esclusione_immutabile`, `trgfn_righe_guard_esclusione_senza_dati`, `trgfn_righe_guard_periodicita_canone`, `trgfn_righe_guard_quantita_per_fonte`;
* **`pratiche`** (11): `trgfn_flussi_guard_chiusura_prematura`, `trgfn_flussi_guard_definizione`, `trgfn_flussi_guard_esito_classe`, `trgfn_flussi_guard_esito_completato`, `trgfn_flussi_guard_pratica_terminale`, `trgfn_pratiche_guard_pin_immutabile`, `trgfn_pratiche_sorgenti_guard_coerenza_flusso`, `trgfn_template_flussi_figli_guard_immutabile`, `trgfn_template_flussi_guard_immutabile`, `trgfn_template_flussi_guard_modalita_esito`, `trgfn_workflow_definizioni_guard`;
* **`catalogo`** (9): `trgfn_articoli_componenti_block_modifica_struttura`, `trgfn_articoli_componenti_guard_componente`, `trgfn_articoli_guard_flags_struttura_bom_attiva`, `trgfn_articoli_guard_iva_bom_attiva`, `trgfn_articoli_guard_onere_natura`, `trgfn_articoli_guard_struttura_se_usato`, `trgfn_articoli_uom_operativa_guard_base`, `trgfn_uom_guard_listini_attivi`, `trgfn_uom_guard_storia`;
* **`pagamenti`** (8): `trgfn_vendite_contabili_guard_chiusura`, `trgfn_vendite_contabili_guard_transizione`, `trgfn_vendite_contabili_guard_validazione`, `trgfn_vendite_contabili_righe_guard_contenuto`, `trgfn_vendite_contabili_righe_guard_distinta_finale`, `trgfn_vendite_contabili_righe_guard_rata`, `trgfn_vendite_contabili_righe_guard_stato_dati`, `trgfn_vendite_contabili_righe_guard_transizione`;
* **`config`** (7): `trgfn_parameter_overrides_fk_surrogate_dispatch`, `trgfn_parameter_overrides_guard_ammette_override`, `trgfn_parameter_overrides_guard_tipo_valore`, `trgfn_parameters_fk_surrogate_dispatch`, `trgfn_parameters_guard_ammette_override`, `trgfn_parameters_guard_tipo_valore`, `trgfn_tipi_titolo_iva_tipi_soggetto_dettaglio_guard_ritiro`;
* **`magazzino`** (5): `trgfn_documento_interno_guard_transizione`, `trgfn_documento_interno_righe_guard_testata`, `trgfn_magazzini_guard_usa_ubicazioni`, `trgfn_movimenti_guard_verso`, `trgfn_trasferimenti_guard_stesso_emittente`;
* **`documenti`** (2): `trgfn_documenti_generati_guard_file_principale`, `trgfn_guard_formato_ammesso`;

## 9. Chiusura (2026-11-29)

* Il modello del §2 è vivo: `20261128-33` applicato su dbdev da Tid, i pgTAP del §6.1 verdi, la doc
  auto-generata di `dbops.trgfn_tx_id_managed` rigenerata.
* D-7 è decisa (strada a) e fatta: la regola in `linee-guida-sql` §5 e nella guida degli errori, il cancello
  `log-tx-id-della-riga`.
* Archiviato su richiesta di Tid, con due seguiti che non bloccano il modello e diventano voci del
  [registro dei residui](../../work-in-progress/registro-residui-aperti.md):
  * **«Il `tx_id` che un guard dà all'errore: 151 funzioni lo prendono dalla riga»** (DB, per famiglia),
    con l'elenco al §8;
  * **«I lettori applicativi del `tx_id` contano sulla nascita della riga?»** (BE/FE): la richiesta del §4.2,
    col ripiego di `IdempotencyStore._resolve_tx_id`. Si fa all'arrivo del giro (`/arrivi-db`); se un lettore
    chiede qualcosa al DB, la richiesta torna al team DB.
