# Brief DB — lo schema `storico` scrivibile dall'app

> **⏭️ Chi riparte — aggiornato al 2026-12-01**
>
> **✅ Chiuso e archiviato il 2026-12-01. Non riparte nessuno: il lavoro che resta è in due brief nuovi, «aperti, non
> iniziati», in `work-in-progress/`: `brief-db-storico-documenti-dall-emissione` (giro 3) e
> `brief-db-storico-continuo-versioni-e-tabelle` (giri 4-5). La suite pgTAP intera (Tid, 2026-12-01) ha trovato due
> rossi, nessuno nuovo dello storico come difetto: un lettore mancato del giro 2, corretto qui
> (`magazzino/test-movimenti-attesi-forma-v1`), e un debito RLS estinto dal T3 di `brief-db-revisione-anagrafiche`,
> corretto lì (§33.10, `20261129-46`). Il 9d (`20261129-30`) è
> applicato, verificato (`/verifica-db`, Tid) e in `Tito-dev` con la PR #316 (2026-12-01): con lui si chiude D-S-15
> **a**. R-5, R-6 (D-S-11 b revocata) e R-7 sono decise (§5.8, Tid 2026-12-01).** Giro 1 (PR #309) e lavoro BE/FE (`62d1590ca`, PR #310) sono in `Tito-dev`. Il brief l'ha aperto D-AL **a** (Tid,
> 2026-11-27) del giro 10-quater di [brief-db-porte-aperte-dalla-sola-guc](brief-db-porte-aperte-dalla-sola-guc.md) §15.4.
> L'analisi è partita lo stesso giorno: le cinque decisioni sul **perimetro e sul flag `storicizza`** sono prese
> (D-S-1 … D-S-5, §4.1), e sono un cambio di modello; poi D-S-6 … D-S-9 e il censimento (§6).
>
> | # | Chi | Che cosa | Dove | Aspetta |
> | --- | --- | --- | --- | --- |
> | 1 | Tid | ✅ il perimetro e le classi di storicizzazione (D-S-1 … D-S-5, 2026-11-27) | §4.1 | — |
> | 2 | Tid | ✅ chi scrive lo storico e la nota (D-S-6, D-S-9, 2026-11-27); ✅ `user_insert` = l'operatore, `ruolo_sessione` = la porta (D-S-7); ✅ si ritira `fn_grant_storico_shadows` (D-S-8) | §4.1, §4.2 | — |
> | 3 | team DB | ✅ il censimento delle tabelle storicizzate, letto sulla struttura (2026-11-27) | §6 | 1 |
> | 4 | Tid | ✅ D-S-10, D-S-11 **b** (⚠️ revocata il 2026-12-01, §5.8), D-S-12, D-S-13 e la rilettura delle classi (2026-11-27) | §6 | 3 |
> | 5 | team DB | ✅ il piano dei giri, con «Garanzie ritirate» e le richieste al BE/FE (2026-11-27) | §5 | 4 |
> | 5b | Tid | ✅ R-1, R-2 **b**, R-3, R-4 (2026-11-29) | §5.8 | 5 |
> | 6 | Tid | ✅ il via del giro 1 (2026-11-29) | §5.1 | 5b |
> | 6b | team DB | ✅ giro 1 scritto e provato sullo scratch (2026-11-29) | §5.1.1 | 6 |
> | 6c | Tid | ✅ apply del giro 1, pgTAP col runner verdi, doc rigenerata (2026-11-29) | §5.1.1 | 6b |
> | 6d | Tid | ✅ commit del giro 1 (2026-11-29); ✅ push e PR #309 | §5.1.1 | 6c |
> | 6e | team DB | ✅ le richieste al BE/FE scritte, pronte per `/arrivi-db` (2026-11-29) | §5.7 | 6c |
> | 6f | team BE/FE | ✅ le richieste del §5.7: censimento fatto, `storicizza` tolta dal BE/FE, P10 revocata (Tid, 2026-11-29); due richieste nuove al team DB; commit `62d1590ca` (2026-11-29), ✅ PR #310 | §5.7.1 | 6d |
> | 6g | team DB | ✅ la risposta alle due richieste nuove (2026-11-30): l'ottava copia è `user_conferma`, il resto è testo morto; T-1 è già costruito dal 2026-08-30 | §5.7.2 | 6f |
> | 7 | Tid | ✅ il via del giro 2, D-S-14 e D-S-15 come proposte (2026-11-30) | §5.2, §5.7.2 | 6g |
> | 8 | team DB | ✅ giro 2, blocco 2a scritto e provato sullo scratch (2026-11-30) | §5.2.1 | 7 |
> | 8b | Tid | ✅ apply del 2a, `db-ci-apply`, pgTAP col runner verdi, doc rigenerata, commit (2026-11-30); ✅ push e PR #311 | §5.2.1 | 8 |
> | 8c | team BE/FE | ✅ la richiesta di D-S-15 **a**: il BE non passa più `p_user`, a **quattro** funzioni (`fn_rendi_commessa_emittibile` in più, Tid 2026-11-30); ✅ commit su `dev/backend-tid` (2026-11-30); ✅ push e PR #313 | §5.7.3, §5.7.4 | 9c-2 |
> | 9 | Tid | ✅ il via del blocco 2b, col range `20261129-01 …` (2026-11-30) | §5.2.2 | 8b |
> | 9b | team DB | ✅ blocco 2b scritto e provato sullo scratch (2026-11-30) | §5.2.2 | 9 |
> | 9c | Tid | ✅ apply del 2b su dbdev, pgTAP col runner verdi, doc rigenerata, commit (2026-11-30); ✅ push e PR #311 | §5.2.2 | 9b |
> | 9c-1 | team DB | ✅ `DEFAULT NULL` su `p_user` nelle due funzioni di revisione: via di Tid, scritto e provato sullo scratch (`20261129-15`, 2026-11-30) | §5.7.3 | 9c |
> | 9c-2 | Tid | ✅ apply del `-15` su dbdev, pgTAP col runner verdi, doc rigenerata, commit (2026-11-30); ✅ push e PR #311 | §5.7.3 | 9c-1 |
> | 9d-0 | team DB | ✅ analisi critica e piano del 9d (2026-12-01): i corpi scrivono `COALESCE(p_user, CURRENT_USER)` in 9 `INSERT` e un `SET` (18 + 1 espressioni, corretto scrivendo il 9d), che escono con le colonne di audit; una trentina di pgTAP; COMMENT al presente | §5.7.5 | 8c |
> | 9d-1 | Tid | ✅ il via del 9d e la frase del §5f (2026-12-01) | §5.7.5 | 9d-0 |
> | 9d | team DB | ✅ `p_user` dalle **quattro** firme e dai corpi, pgTAP, pagine `manual/` e §5f: scritto e provato sullo scratch (`20261129-30`, 2026-12-01) | §5.7.5 | 9d-1 |
> | 9e | Tid | ✅ apply del 9d su dbdev, pgTAP col runner verdi, doc rigenerata (2026-12-01) | §5.7.5 | 9d |
> | 9f | team DB | ✅ commit del 9d, `75831332e` (2026-12-01, su richiesta di Tid, prima della verifica) | §5.7.5 | 9e |
> | 9g | Tid | ✅ `/verifica-db` sul commit; ✅ push e PR #316, in `Tito-dev` (2026-12-01) | §5.7.5 | 9f |
> | 10 | Tid | ✅ R-5, R-6 (D-S-11 b revocata), R-7; la chiusura in due brief nuovi (2026-12-01) | §5.8 | — |
> | 10b | Tid | ✅ la suite pgTAP intera (2026-12-01): due rossi, nessuno un difetto dello storico; corretti (registro) | — | 9g |
> | 11 | team DB | ✅ i due brief nuovi, «aperti, non iniziati» (2026-12-01): [brief-db-storico-documenti-dall-emissione](../../work-in-progress/brief-db-storico-documenti-dall-emissione.md) (giro 3) e [brief-db-storico-continuo-versioni-e-tabelle](../../work-in-progress/brief-db-storico-continuo-versioni-e-tabelle.md) (giri 4-5) | §5.8 | 10 |
> | 12 | team DB | ✅ l'archiviazione in `work-done/2026/`, con `PROJECT_CONTEXT.md` e il registro dei residui (2026-12-01) | — | 10b, 11 |
>
> Decisioni aperte di Tid: nessuna. ✅ R-5, R-6 (con la revoca di D-S-11 b) e R-7 (il `tx_id` si scrive: è già così, §5.8) decise il
> 2026-12-01 (§5.8). ✅ La chiusura di questo brief in due brief nuovi, dopo la PR del 9d (Tid, 2026-12-01).
> Committato e in `Tito-dev` (PR #316): il 9d e le decisioni di R-5, R-6, R-7. Da committare: la rilettura del
> brief del 2026-12-01 e questo aggiornamento.
>
> **Brief vicini verificati** (2026-11-27, ricerca su `storico`, `trgfn_storico_generic`, `fn_ensure_storico_table`,
> `storico_set_storicizza` in `work-in-progress/`):
> * `brief-db-porte-aperte-dalla-sola-guc`: chiude le tabelle dei permessi in sola lettura per l'app, non lo storico;
>   da lì nasce questo brief (D-AL **a**). Non basta: il tema è di tutto lo schema.
> * `brief-db-revisione-anagrafiche` (§18, giro 1): ha reso continuo lo storico di indirizzi, civici e vie, e lascia
>   un debito «per la revisione di quello schema»: le pagine `storico/manual/indirizzi.md`, `indirizzi_dettaglio.md`,
>   `stradario.md` sono nel formato vecchio e dicono cose non vere (il trigger solleva l'eccezione, non la logga).
>   Quel debito è di questo schema: si riprende qui quando il brief parte. Il brief è di un'altra sessione e non si tocca.
> * `valutazione-modello-di-dominio-db`: il tipo di `data_insert` delle shadow, già chiuso (`20260920-03`, `20260921-01`).
>   Non riguarda i privilegi.
> * `integrazione-ai-sviluppo-v2`: un campo `ai_initiated` nelle tabelle `storico.*`, sviluppo futuro. Non riguarda i
>   privilegi, ma tocca le stesse tabelle: si rilegge all'analisi.
> * Aggiunti al censimento (2026-11-27): `brief-db-utility-gestite-dall-emittente` (D-U-10: la matrice
>   `config.utilities_tipi_ruolo` è di seed, quindi N per D-S-12; nessun conflitto); `brief-db-revisione-anagrafiche`
>   (documenta i titoli IVA, il loro accumulatore e `trgfn_stiva_movimenti_guard_annullo`: lo storno di T-1, §5.2, si
>   costruisce qui ma si confronta con quelle righe al giro 2).
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti script.trgfn_storico_generic dbops.fn_ensure_storico_table
> config.storico_set_storicizza`, 2026-11-27). Esito preliminare, da confermare all'analisi:
> * `storicizzazione-tabelle`: dice che l'applicazione non cancella mai una versione, «è un privilegio, non una
>   convenzione» (manca il `DELETE`: **coerente**). Sull'`UPDATE` non dice niente: da rileggere.
> * nota di dominio `dbzero/storico/_tabelle-storico`: «append-only per destinazione d'uso. Le righe non si
>   aggiornano e non si cancellano». L'`UPDATE` concesso all'app rende l'archivio riscrivibile: la nota descrive l'uso,
>   il privilegio non lo garantisce. **Da decidere** se è la nota che va corretta o il privilegio.
> * `audit-e-tracciabilita`, `automazione-db`, `catasto-delle-istanze`, `generazione-cliente`: nominano il trigger o
>   il registro; si rileggono all'analisi.
>
> Riletture del 2026-11-27, con le decisioni D-S-1 … D-S-5:
> * `storicizzazione-tabelle` §«La colonna `storicizza`»: descrive come scelta la storicizzazione «one-shot» delle
>   tabelle non registrate e l'esclusione per singolo record. **Contraddetta**: è il cambio di modello di D-S-3 e
>   D-S-4, deciso da Tid; la guida si riscrive nel giro che lo costruisce.
> * `gestione-degli-indirizzi` (righe 495 e 776): la normalizzazione e gli import «passano `storicizza = false`».
>   **Contraddetta** da D-S-4: l'eccezione passa dal DB, non dall'UPDATE dell'app. Si riscrive nello stesso giro.
> * `architettura-permessi-e-autorizzazioni` §13.2: l'audit degli override legge lo storico; il «chi» lo prende dalla
>   riga, che scrive il backend. **Coerente** col limite del modello (§1).
> * nota `dbzero/storico/_tabelle-storico`: «le righe non si aggiornano» è falso già sull'uso, perché il trigger chiude
>   `valid_to` della versione aperta (§2). **Guida indietro**: la forma della correzione è D-S-9.

## 1. Il problema, sul modello

Lo storico è l'archivio delle versioni precedenti: vale come prova di chi ha cambiato cosa e quando, e l'audit dei
permessi lo legge (`architettura-permessi-e-autorizzazioni` §13.2). Un archivio che chi lo produce può riscrivere non
prova niente.

Oggi lo scrive il trigger generico `script.trgfn_storico_generic`, agganciato a ogni tabella madre. Il trigger è
`INVOKER`: scrive coi privilegi di chi modifica la tabella madre, cioè quasi sempre l'app. Per questo l'app ha
`INSERT` e `UPDATE` sulle tabelle di `storico`: senza, la modifica della tabella madre si fermerebbe. Con quei
privilegi, però, l'app può anche scrivere nello storico **direttamente**, senza il trigger: aggiungere una versione
che non c'è stata, o cambiarne una vera.

Il modello «una scrittura = un verbo» chiude le tabelle che danno poteri. Lo storico non dà poteri, ma è la traccia
su cui si controllano: è un caso diverso, e non si chiude con la regola dei giri delle porte.

⚠️ **Il limite, come nel resto del modello (Tid, 2026-11-27, D-S-1).** Lo storico si protegge da un backend che
**sbaglia**, non da uno **manomesso**. Il «chi» di una versione lo dichiara il backend (`user_update` della riga,
la GUC di sessione), e `user_insert = current_user` dice il ruolo DB, non la persona. Chiudere i privilegi serve a
far rifiutare dal DB la scrittura sbagliata (un ORM che scrive nello storico, un UPDATE su una versione vecchia, un
flag lasciato spento), non a fare dello storico una prova contro chi controlla l'app.

Il buco più grande non sono i privilegi sullo storico, ma il flag della madre: con `UPDATE … SET storicizza = false`
l'app modifica una riga senza lasciare versione, anche con lo storico chiuso. Per questo il brief tiene insieme i
due temi.

## 2. Fatti datati

* 2026-11-26 (catalogo di dbdev, analisi del giro 10-quater): l'app ha `INSERT` e `UPDATE` su **116 tabelle di
  `storico` su 116**, nessun `DELETE`. Fra queste lo storico di override, profili, legami e scope (otto tabelle
  dell'accesso).
* `script.trgfn_storico_generic` è `INVOKER`.

Struttura, letta il 2026-11-27 dalla doc auto-generata (corpo della funzione, commenti, changeSet dei grant):

* Il trigger è `BEFORE UPDATE OR DELETE`: all'INSERT non scrive niente. Alla prima modifica scrive due versioni,
  quella «iniziale» (lo stato di prima, `valid_from = 1950-01-01`) e quella nuova.
* Esce senza scrivere se `NEW.storicizza` (UPDATE) o `OLD.storicizza` (DELETE) è falso.
* Fa sempre un `UPDATE` sullo storico: chiude la versione aperta (`SET valid_to = … WHERE valid_to IS NULL`).
  L'`UPDATE` è quindi legittimo per costruzione.
* Sulle tabelle non registrate in `config.storico_set_storicizza` rimette il flag a `false` dopo ogni UPDATE (la
  storicizzazione «one-shot»). La sync settimanale registra le tabelle con DEFAULT `true`: oggi la classe di una
  tabella la decide il default della colonna (`true` continuo, `false` storico vuoto finché qualcuno non accende il
  flag; esempi di `false`: `vendite.fatture_righe`, `magazzino.movimenti`).
* `vendite.fatture` è continua anche in bozza di lotto: la pipeline la ricalcola, il reset la cancella, e ogni DELETE
  lascia una versione.
* I privilegi dell'app sullo storico hanno **due fonti**: il loop dei grant (`20260205-41`, schema `storico` fra
  quelli senza `DELETE`) e `dbops.fn_grant_storico_shadows` (90_end, runAlways), che concede `SELECT, INSERT, UPDATE`
  sulla shadow a **ogni** ruolo non superuser con `INSERT` o `UPDATE` sulla madre (oggi il solo `zeroerp_app`: i ruoli
  batch non esistono più dal 2026-10-15), e non revoca mai. Per questo i privilegi restano anche sulle shadow delle madri già chiuse in sola lettura.

## 3. L'analisi da fare

* Chi deve poter scrivere lo storico: solo il trigger? Anche altri (backfill, `fn_storico_backfill_scope`, la sync di
  `storico_set_storicizza`, i lavori notturni)?
* Con quale privilegio scrive il trigger, se l'app non ha più `INSERT`/`UPDATE`: una funzione DEFINER chiamata dal
  trigger, il trigger stesso DEFINER, o un'altra strada. Che cosa resta vero di `user_insert = CURRENT_USER` (la
  colonna che dice chi ha generato la versione) quando scrive il proprietario.
* ✅ Perché serve l'`UPDATE`: risolto dalla struttura (§2), il trigger chiude sempre la versione aperta. Fra le
  strade c'è anche l'`UPDATE (valid_to)` di colonna.
* Le tabelle che la madre ha già chiuse in sola lettura (giri 10-bis e 10-quater): i verbi DEFINER scrivono già come
  proprietario, quindi lì l'app non ha bisogno dei privilegi sullo storico. Le due fonti dei grant (§2) però li
  lasciano: la chiusura passa dal loop dei grant (§11.8 di linee-guida-sql) e da `fn_grant_storico_shadows`.
* La nota di dominio e la guida: che cosa promettono, e se lo promettono come privilegio o come uso.
* **Il censimento delle tabelle storicizzate** (D-S-1 … D-S-5), letto sulla struttura: per ognuna chi la scrive
  (persona da un verbo, processo, tutti e due), se la versione precedente si ricostruisce altrove, e la classe che ne
  segue (continua, nessuna, continua dall'emissione). Comprende le madri con DEFAULT `false` e quelle senza registro.
* I lettori lato DB che oggi scrivono lo storico o spengono il flag girando come app (backfill, sync, job, verbi
  INVOKER): la sezione «Garanzie ritirate» del piano.
* Il debito di `brief-db-revisione-anagrafiche` sulle tre pagine `manual/` delle shadow: è debito documentale, giro
  a sé.

## 4. Le decisioni

### 4.1 Decise da Tid il 2026-11-27

Cambio di modello: revoca la storicizzazione «one-shot» e l'esclusione per record scritte come scelta nella guida
`storicizzazione-tabelle` §«La colonna `storicizza`», e l'uso di `storicizza = false` dall'app descritto in
`gestione-degli-indirizzi`.

* **D-S-1 — Che cosa garantisce lo storico.** Protegge da un backend che sbaglia, non da uno manomesso, come il
  resto del modello (§1). Il criterio della classe è il **significato del dato**, non il volume: lo storico risponde
  a «com'era prima che qualcuno lo cambiasse», e vale solo se la versione precedente non si ricostruisce altrove.
  * **dato deciso** (anagrafiche, parametri, permessi, prezzi, documenti emessi) → storico **continuo**;
  * **dato calcolato o di lavoro** (righe di fattura in un lotto DRAFT, totali ricalcolati, righe che un reset
    cancella e rigenera) → **nessuno**: la sua storia è il lotto (stato, `tx_id`, log della pipeline);
  * **dato che è già un registro append-only** (`magazzino.movimenti`, `documenti_eventi`) → **nessuno**.
* **D-S-2 — «Nessuno storico» vuol dire nessuna colonna.** Una tabella senza storico non ha `storicizza`, quindi non
  ha shadow né trigger. Il DEFAULT `false` come classe si ritira.
* **D-S-3 — La storicizzazione «one-shot» si ritira.** Il trigger non spegne più il flag dopo un UPDATE: una
  tabella storicizzata lo è sempre.
* **D-S-4 — L'eccezione per un'operazione la concede solo il DB.** L'app (interfaccia **e** processi del backend: al
  DB sono lo stesso ruolo) non spegne mai il flag. Un'operazione che riscrive dati decisi senza lasciare storia
  (migrazione, import, normalizzazione massiva) la fanno il migratore o il proprietario, compresi i job notturni,
  con il trigger sospeso come già fanno `20260805-14` e `20261123-38`. Se un giorno servirà dall'interfaccia, sarà
  un verbo DEFINER che concede l'eccezione e registra chi l'ha chiesta. I processi di calcolo non hanno bisogno
  dell'eccezione: scrivono su tabelle senza storico (D-S-1, D-S-2) o su documenti non ancora emessi (D-S-5).
* **D-S-5 — I documenti generati dai lotti si storicizzano dall'emissione.** Una fattura in bozza di lotto è un
  dato di lavoro: la pipeline la crea e la ricalcola, il reset la cancella, senza versioni. Lo storico parte quando
  il documento è emesso, e la condizione la guarda il DB (lo stato del documento), non un flag scritto dall'app.
  Il censimento (§3) dice quali altri documenti nascono da un processo e seguono la stessa regola.

* **D-S-6 — Lo storico lo scrive solo il trigger, come proprietario (strada a).** La scrittura nella shadow
  (l'`INSERT` delle versioni e l'`UPDATE` che chiude `valid_to`) gira `SECURITY DEFINER` del proprietario, nel
  trigger o in una funzione che il trigger chiama (la forma la sceglie il piano dei giri). L'app perde `INSERT` e
  `UPDATE` su tutto lo schema `storico` e tiene il `SELECT`. Scartate: (b) `INSERT` più `UPDATE (valid_to)` di
  colonna, che lascia all'app inventare versioni; (c) la chiusura sulle sole madri già in sola lettura, che ricrea
  l'asimmetria scartata da D-AL.
* **D-S-9 — La nota `_tabelle-storico`.** Si corregge nel primo giro: «le versioni non si riscrivono; il trigger
  chiude solo `valid_to` della versione aperta», e con D-S-6 la garanzia è il privilegio, non l'uso.

* **D-S-7 — `user_insert` scrive l'operatore, `ruolo_sessione` la porta del database.** ⚠️ Rivista due volte il
  2026-11-27 su osservazione di Tid (la decisione finale è in fondo a questa voce). Prima correzione: la colonna non scrive
  «il ruolo DB» in astratto, scrive l'**utente corrente** (`current_user`), che di norma **coincide con l'utente di
  connessione**: Django si collega come `zeroerp_app`, chi migra col proprio nome. Le due cose si separano in due
  casi, dentro una funzione DEFINER (l'utente corrente diventa il proprietario) e con il `SET role` dell'utente
  personale (`provisioning-db-roles`, «Un utente personale che lavora come proprietario»). Fatto datato (dbdev,
  2026-11-27, sola lettura): in `storico.soggetti`, `storico.fatture` e `storico.user_override_oggetti` compaiono
  `zeroerp_app`, `titodb`, `postgres` e anche `zeroerp_owner`, cioè versioni in cui l'utente di connessione è già
  perso. Con D-S-6 l'utente corrente sarebbe **sempre** il proprietario, e la colonna non direbbe più niente.
  ⚠️ Prima decisione, superata: la colonna scrive `session_user`, l'utente di connessione, che non cambia né con
  una DEFINER né col `SET role`.

  Seconda osservazione (Tid): nella **madre** `user_insert` e `user_update` le scrive `trgfn_audit_data_user_generic`
  con l'**operatore dell'app** (la GUC `app.jwt_user`, con ripiego su `CURRENT_USER`); nella **shadow** `user_insert`
  la scrive il trigger dello storico con `current_user`, senza leggere la GUC. Fatto datato (dbdev, 2026-11-27):
  una versione di `storico.soggetti` porta `user_insert = zeroerp_app` e nello snapshot `user_update = tid`. Lo stesso
  nome dice due cose diverse.

  **Deciso (Tid, 2026-11-27, strada b):**
  * `user_insert` della shadow scrive l'**operatore**, con la stessa regola della madre: la GUC `app.jwt_user`, e
    senza GUC l'utente di connessione (`session_user`, non `current_user`: dentro il trigger DEFINER l'utente
    corrente è sempre il proprietario). Il valore è dichiarato dal backend (D-S-1), come nella madre;
  * una colonna nuova, **`ruolo_sessione`** (`session_user`, come `maintenance.job_run_log.ruolo_sessione`), dice la
    porta del database: `zeroerp_app`, il migratore, un utente PostgreSQL;
  * la regola «l'operatore, dalla GUC o dalla connessione» sta ora in due trigger, quindi si estrae in un building
    block di `script` (regola del 2) che il trigger di audit e il trigger dello storico chiamano entrambi. Il ripiego
    del trigger di audit passa da `CURRENT_USER` a `session_user`: dentro un verbo DEFINER senza GUC oggi scrive
    `zeroerp_owner`, dopo scrive l'utente di connessione. È un cambio di comportamento della madre: si conferma al
    via del giro 1 (§5.1).

* **D-S-8 — `fn_grant_storico_shadows` si ritira, `storico` è in sola lettura per l'app.** ⚠️ Riformulata il 2026-11-27: la domanda «i ruoli
  batch» partiva da un'ipotesi falsa. I ruoli batch non esistono più dal 2026-10-15 (linee-guida-sql §11.6): un
  processo automatico gira come `zeroerp_app`. Fatto datato (catalogo di dbdev, 2026-11-27): sulle 116 shadow hanno
  privilegi solo `zeroerp_owner` (tutti) e `zeroerp_app` (`SELECT, INSERT, UPDATE`). `fn_grant_storico_shadows` è
  scritta per qualunque ruolo con `INSERT`/`UPDATE` sulla madre, ma oggi ne serve uno solo, l'app. La regola «lo
  storico dell'app è senza `DELETE`» sta in **tre** sedi: il loop `20260205-41` (`v_schemi_senza_delete`),
  `scripts/sql/provision_zeroerp.sql` (`REVOKE DELETE … IN SCHEMA storico`) e `fn_grant_storico_shadows`.
  Deciso: con D-S-6 il motivo di `fn_grant_storico_shadows` («il trigger è INVOKER, senza i privilegi fallisce
  l'UPDATE della madre») cade, e la funzione si **ritira** con il suo changeSet `runAlways` del 90_end; `storico`
  diventa uno schema in **sola lettura** per l'app nel loop dei grant e nel provisioning (le due sedi che restano,
  cambiate insieme, §11.8). Chi scrive lo storico oltre al trigger lo dice il censimento (§3): backfill, sync e job
  girano come proprietario e non hanno bisogno di grant.

### 4.2 Aperte

Nessuna sul modello: D-S-10 … D-S-13, nate dal censimento, sono decise (§6), e le classi rilette.

## 5. Il piano dei giri

Scritto il 2026-11-27, dopo D-S-1 … D-S-13 e la rilettura delle classi (§6). Ogni giro ha il suo via; i numeri dei
changeSet si prendono con `scripts/prossimo_changeset.py` al momento di scriverli. L'ordine va dal motore alle
tabelle: prima il trigger e i privilegi, poi le classi.

### 5.1 Giro 1 — il trigger scrive come proprietario, l'app legge soltanto (D-S-6 … D-S-9, R-4)

> ⚠️ Rivisto il 2026-11-29 con R-3 (§5.8): il giro 1 **non cambia la classe di nessuna tabella**. Il reset del flag e
> la lettura di `storicizza` passano al giro 2, insieme al ritiro della colonna; D-S-3 e D-S-4 si costruiscono lì.
> Entra R-4.

* Una revisione di `script.trgfn_storico_generic` (il corpo dalla doc auto-generata, o da `pg_get_functiondef` se un
  changeSet è più recente):
  * la scrittura nella shadow gira `SECURITY DEFINER` del proprietario, con `search_path` fissato (la forma, trigger
    DEFINER o funzione DEFINER chiamata dal trigger, la sceglie il giro, con `linee-guida-trigger`);
  * `user_insert` scrive l'operatore (GUC `app.jwt_user`, ripiego `session_user`) e la colonna nuova
    `ruolo_sessione` scrive `session_user` (D-S-7); il building block dell'operatore lo usano anche il trigger di
    audit delle madri e i default delle colonne; colonne e default cambiano su tutte le shadow:
    `dbops.fn_ensure_storico_table` per quelle che nasceranno, un changeSet per quelle che esistono;
  * ⚠️ spostati al giro 2 (R-3, 2026-11-29): il reset del flag (D-S-3) e la lettura di `storicizza` (D-S-4). Nel
    giro 1 il trigger li conserva come sono.
* I privilegi (D-S-6, D-S-8): `storico` diventa uno schema in sola lettura per l'app nel loop dei grant
  (`20260205-41`, il `REVOKE` sta lì, §11.8) e in `scripts/sql/provision_zeroerp.sql`, cambiati insieme; si
  ritirano `dbops.fn_grant_storico_shadows` e il suo `runAlways` del 90_end (`20260902-10`).
* R-4 (Tid, 2026-11-29): `dbops.fn_storico_arma_scope` non crea più `rls_sto_<tab>_trg_ins` e `_trg_upd`, e le due
  policy si tolgono dalle shadow esistenti. Resta la `FOR SELECT` dello scope. La funzione oggi «non disarma mai»:
  il giro dice se il ritiro sta in lei (convergenza) o in un changeSet una tantum.
* `dbops.fn_admin_merge_comune` e `fn_admin_merge_stradario` scrivono i due registri delle fusioni
  (`storico.comune_trasformazioni`, `storico.stradario_trasformazioni`, che non sono shadow): sono strumenti DBA e
  girano come proprietario; il giro verifica che nessun percorso dell'app li chiami.
* pgTAP: l'app non scrive nessuna shadow (postura), l'UPDATE della madre fatto dall'app lascia la versione con
  `user_insert` = l'operatore della GUC e `ruolo_sessione = zeroerp_app`, senza GUC l'utente di connessione, le
  shadow protette senza policy di scrittura. ⚠️ «un UPDATE con `storicizza = false` lascia comunque la versione»
  passa al giro 2 (R-3).
* Doc: la nota `_tabelle-storico` (D-S-9), la guida `storicizzazione-tabelle` (§«La colonna `storicizza`»,
  §«Di chi è»), `gestione-degli-indirizzi` (righe 495 e 776), `provisioning-db-roles` (§«Scope congelato delle
  shadow»).

#### 5.1.1 Giro 1 — scritto e applicato il 2026-11-29

Via di Tid il 2026-11-29 («puoi iniziare, prendi il primo numero disponibile»): range `20261128-39 … -51`, occupato
subito per intero. Scritto, provato sullo scratch (`prova_changeset.py`, estratto intero e catalogo identico dopo il
ROLLBACK), **non applicato, non committato**.

| ChangeSet | Che cosa |
| --- | --- |
| `20_code/script/-39` | nasce `script.fn_nome_utente_di_sessione()`: il nome di chi lavora, GUC `app.jwt_user` (con `btrim`), altrimenti `session_user` |
| `20_code/script/-40` | `trgfn_audit_data_user_generic` dal BB: ⚠️ il ripiego delle madri passa da `CURRENT_USER` a `session_user` (confermato al via) |
| `20_code/dbops/-41` | `fn_storico_arma_scope`: sola lettura per l'app (revoca INSERT, UPDATE, DELETE), `ruolo_sessione` (nasce senza default, poi `SET DEFAULT session_user`: le versioni vecchie restano NULL), `user_insert` col default del BB, i COMMENT; via le policy `_trg_ins`/`_trg_upd` (R-4: il ritiro sta **nella primitiva**, così converge anche sulle shadow di domani) |
| `20_code/script/-42` | prima `fn_storico_arma_scope_tutte()` (le shadow esistenti hanno `ruolo_sessione` prima che il trigger la scriva, nella stessa transazione), poi il trigger `SECURITY DEFINER`, `search_path = pg_catalog, pg_temp`, guard sul proprietario della madre, `user_insert` dal BB, `ruolo_sessione = session_user`; `REVOKE EXECUTE … FROM PUBLIC` |
| `20_code/dbops/-43` | `fn_ensure_storico_table`: `user_insert` nasce senza default, la forma la dà la primitiva (una sede sola) |
| `20_code/dbops/-44` | `DROP` di `dbops.fn_grant_storico_shadows`; tolto il suo runAlways `90_end/20260902-10` (la preCondition HALT pretendeva la funzione) |
| `-45 … -50` | le altre sei copie della regola dell'operatore, ritirate nel BB (regola del 2): `anagrafiche.trgfn_emittenti_fiscali_regime_conferma` (COMMENT riscritto al presente), `dbops.trgfn_coda_archiviazione`, `pagamenti.fn_conferma_sistemazione`, `pagamenti.fn_get_or_create_vendite_contabile` (testate ri-ancorate `%TYPE`), `vendite.trgfn_fatturazione_lotti_esiti_uscita`, `script.trgfn_seed_primo_impianto` |
| `90_end/-51` | il forward: `REVOKE INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA storico` e `REVOKE EXECUTE` del trigger da PUBLIC e app |
| loop `ci_apply/20260205-41` | `v_schemi_senza_delete` → `v_schemi_sola_lettura_app` (anche i privilegi di default dello schema), il trigger in `v_fn_riservate` |
| `provision_zeroerp.sql` | la terza sede: `storico` in sola lettura con i privilegi di default, il trigger fra le funzioni riservate; `provision_storico_scope.sql` non nomina più la funzione ritirata |

**Tre cose emerse scrivendo, fuori dal piano:**

* **Le copie della regola dell'operatore erano sette, non due** (D-S-7 conosceva audit e storico). Regola del 2: si
  ritirano tutte nello stesso giro (`-45 … -50`). In `fn_get_or_create_vendite_contabile` la copia era dichiarata
  («la STESSA espressione» del trigger di audit, per la chiave di riuso della contabile manuale): ora non possono più
  divergere.
* **L'app ha `CREATE` sullo schema `django`** (catalogo di dbdev, 2026-11-29), e una tabella temporanea la crea
  ovunque. Con un trigger DEFINER, una tabella sua col trigger montato avrebbe scritto nello storico come proprietario.
  Due difese: l'`EXECUTE` revocato (senza, `CREATE TRIGGER` è rifiutato: pgTAP 20 del test nuovo) e il guard in testa
  (`script.fn_is_proprietario_tabella(TG_RELID)`, letto dentro la DEFINER), con `E_SCRIPT_CHIAMATA_NON_VALIDA`.
* **`FORCE ROW LEVEL SECURITY` su una shadow fermerebbe il trigger**, che non ha più policy di scrittura. Nessuna
  shadow ce l'ha (dbdev, 2026-11-29); il test nuovo lo pretende (9), la guida lo scrive. Lo usava solo il pgTAP dello
  scope congelato, che ora fa scrivere il trigger fuori dal FORCE.

**pgTAP.** Nuovo `storico/test-storico-scritto-dal-proprietario-v1` (21: postura, colonne, comportamento come app).
Riscritti `storico/test-storico-scope-congelato-v1` (3, 7, 8, 20-22), `script/test-trgfn-audit-data-user-generic-jwt-v1`
(ripiego `session_user`, più il caso di soli spazi), `vendite/test-esigibilita-iva-per-cassa-v1` (28). Con l'estratto,
da owner sullo scratch: lo scope 23/23, l'audit 11/11, l'esigibilità 34/34, il nuovo 18/21 (12, 13 e 20 sono le
asserzioni **come app**: da owner rosse per costruzione, il verdetto è del runner dopo l'apply). Nessuna regressione su
19 pgTAP vicini (i rossi preesistenti dei registri append-only e del seed di installazione sono uguali senza e con).
Guardrail di CI verdi.

**Il lettore mancato** (trovato il 2026-11-30, da Tid col runner su dbdev). `dbops/test-storico-scope-policy-v1`
gira come app e montava il trigger dello storico su una madre costruita (i casi 30 e 31, la vista di presidio
`dbops.vw_storico_scope_da_dichiarare`). Col `REVOKE EXECUTE` del giro (forward `90_end/20261128-51`, loop dei grant)
il `CREATE TRIGGER` è rifiutato: «permesso negato per la funzione script.trgfn_storico_generic», il file si fermava al
test 30 (plan sbagliato). Il censimento del giro aveva cercato i pgTAP che **scrivono** lo storico, non quelli che
**montano** il trigger. Corretto lo stesso giorno, come deciso da Tid: i due casi passano in
`dbops/test-storico-scope-madre-costruita-v1` (nuovo, `pgtap-runner: owner`, con il motivo: monta un trigger
riservato al proprietario); il file d'origine resta come app (il resolver si prova sul percorso dell'app), plan da 37
a 35. Col runner su dbdev: 35/35 e 2/2; preambolo e testo di catalogo verdi. Gli altri pgTAP che nominano la funzione
o girano già come owner, o non montano il trigger. Il rosso non dipende dal passaggio del loop `20260205-41` a
`runAlways` (brief-db-revisione-anagrafiche §31.8): il `REVOKE` è su dbdev dalle 19:33:14 del 2026-11-29.

**Doc.** La nota `_tabelle-storico` (D-S-9, e `tx_id`: ⚠️ la diceva «chiave di correlazione», ma il trigger non la
scrive, R-7), la guida `storicizzazione-tabelle` (§«Chi scrive lo storico», nuova), `audit-e-tracciabilita` e
`contratto-guc-app` (il ripiego), `provisioning-db-roles`, `linee-guida-sql` §11.8, le pagine `manual/` di
`trgfn_storico_generic` (riscritta: era nel formato vecchio e diceva `AFTER`), `fn_storico_arma_scope`,
`fn_storico_arma_scope_tutte`, la nuova `fn_nome_utente_di_sessione`; tolta quella di `fn_grant_storico_shadows`. La
guida degli indirizzi (righe 495 e 776, `storicizza = false`) resta al giro 2, dove il comportamento cambia.

**Guide verificate del giro** (`guide_coinvolte.py --oggetti` sui dodici oggetti cambiati, 2026-11-29):
`storicizzazione-tabelle`, `audit-e-tracciabilita`, `contratto-guc-app` e la nota `_tabelle-storico` **guida
indietro**, aggiornate in questo giro; `automazione-db`, `generazione-cliente`, `gestione-dei-pagamenti`,
`emittenti-fiscali`, `Messaggi-di-Errore-e-Generazione-Log` **coerenti** (nominano i trigger, non il ripiego né i
privilegi); `gestione-degli-indirizzi` resta al giro 2. Nomi senza guida: `dbops.trgfn_coda_archiviazione` e
`vendite.trgfn_fatturazione_lotti_esiti_uscita`, dettagli interni dei loro domini; `fn_grant_storico_shadows` è
ritirata.

~~**Resta a Tid:** l'apply (dbdev, poi `db-ci-apply` per il loop), i pgTAP col runner, la rigenerazione della doc
auto-generata, il commit. Dopo l'apply, le richieste del §5.7.~~

✅ **Applicato il 2026-11-29 (Tid):** migrazione applicata, pgTAP col runner verdi (compresi i test 12, 13 e 20 del
test nuovo, che da owner erano rossi per costruzione), doc auto-generata rigenerata (c'è
`script/funzioni/fn_nome_utente_di_sessione.md`, non c'è più `dbops/funzioni/fn_grant_storico_shadows.md`, il
trigger risulta `SECURITY DEFINER`). Committato il 2026-11-29 (164 file); il pre-commit, lanciato a mano, è verde
tranne `check-i18n-keys`, rosso per una chiave d'intestazione d'altri (`amministrazione.emittenti_fiscali.col_obsoleto_dal`,
in `ui/lista_colonna.csv`), già rossa sull'albero prima del giro.

### 5.2 Giro 2 — il registro decide, la colonna si toglie (D-S-1 … D-S-4, R-1 … R-3, T-1)

> ⚠️ Rivisto il 2026-11-29 (R-1 … R-3, §5.8). Il giro fa insieme, perché separate aprono una finestra:
>
> * `config.storico_set_storicizza` diventa il seed dichiarato delle tabelle storicizzate, con la classe C/E per
>   riga: entrano le C che oggi hanno DEFAULT `false`, le N non ci sono; si ritira la sync che lo riempie dal default;
> * `fn_run_automations_storico_provision` e `fn_run_automations_storico` leggono il registro, non la colonna né la
>   shadow; il montaggio converge nei due sensi (smonta il trigger dalle non registrate);
> * il trigger non legge più `storicizza` e non fa più il reset (D-S-3, D-S-4); un'eccezione passa solo dal trigger
>   sospeso dal proprietario;
> * `storicizza` si toglie da **tutte** le madri (R-2 **b**), con i 29 CSV di `80_data` che la portano (2026-11-29),
>   le funzioni vive che la nominano (`prosrc`) e le viste; **dopo** che il BE ha tolto il campo dai modelli (§5.7);
> * le E restano trattate come C fino al giro 3.
>
> Il punto qui sotto sulle N è superato nella forma (non è la colonna a uscire per prima, è la tabella a uscire dal
> registro); resta vero che le shadow restano.

* Le tabelle N del §6 perdono `storicizza`, il trigger e la riga del registro. Le shadow **restano** con le versioni
  già scritte («lo storico sopravvive alla fonte»). ⚠️ Il trigger è generato dall'automazione: il giro verifica come
  esce (§11.5 di linee-guida-sql vieta il DDL sui trigger generati da `ci_apply`).
* ⚠️ Superato il 2026-11-30 (§5.7.2): la premessa era sbagliata, lo storno esiste dal 2026-08-30. ~~T-1:
  `anagrafiche.soggetti_titoli_iva_movimenti` è un registro, quindi l'annullo non può restare un `UPDATE`
  della riga: `anagrafiche.fn_annulla_movimento_titolo_iva` scrive un movimento di storno. Il giro legge prima
  l'accumulatore (`trgfn_soggetti_titoli_iva_movimenti_accumulatore`) e i lettori del campo d'annullo; se è un cambio
  di comportamento per il BE, entra nelle richieste (§5.7).~~ T-1 al giro 2 è solo l'uscita della tabella dal
  registro, come le altre N: nessun cambio di comportamento, per il DB né per il BE.

#### 5.2.1 Giro 2, blocco 2a — il registro decide: scritto il 2026-11-30

Via di Tid il 2026-11-30, con D-S-14 e D-S-15 come proposte. Il giro 2 si fa in **due blocchi in sequenza
obbligata**: il 2a porta il registro a unico marcatore (R-1) e chiude la finestra di R-3; il 2b toglie la colonna
(R-2 **b**). Il 2b presuppone il 2a (il trigger e le automazioni non devono più leggere la colonna prima che sparisca),
e i due insieme sarebbero un apply da centinaia di file, coi 113 pgTAP che nominano la colonna. Fra i due la colonna
c'è e tace: il BE ha già tolto ogni sua scrittura (§5.7.1).

Range `20261128-60 … -72`, occupato subito; scritto e provato sullo scratch.

✅ **Applicato il 2026-11-30 (Tid):** migrate, `db-ci-apply` (il giro delle automazioni ha smontato il trigger dalle 20 N),
pgTAP col runner verdi, compresi i quattro presidi della finestra e le asserzioni «come app» di
`test-storico-scritto-dal-proprietario-v1`; doc auto-generata rigenerata (scheda del registro con `classe`, via le
quattro routine ritirate, `maintenance/job_pgagent.md` senza i due job). Committato il 2026-11-30 (83 file); il
pre-commit, lanciato a mano, e' verde tranne `check-i18n-keys`, rosso per intestazioni di colonna delle liste che
questo giro non tocca (gia' rosso al giro 1).

| ChangeSet | Che cosa |
| --- | --- |
| `00_schema/config/-60` | `config.storico_set_storicizza.classe` (C/E, CHECK), nullable; COMMENT della tabella: il registro è l'unico marcatore |
| `20_code/script/-61` | `trgfn_storico_generic`: madre registrata → una versione sempre; non registrata → esce senza scrivere. Via la lettura di `NEW/OLD.storicizza` (D-S-4) e il reset «una tantum» (D-S-3) |
| `20_code/dbops/-62` | `fn_run_automations_storico_provision`: la shadow alle sole madri del registro; non legge più colonna né override `STORICIZZA_COL` |
| `20_code/dbops/-63` | `fn_run_automations_storico`: monta sulle registrate, **smonta** dalle altre per funzione (audit `DROP_TRIGGER_UD`); la shadow resta |
| `20_code/maintenance/-64` | ritirate `proc_sync_storico_set_storicizza(_job)`, `fn_apply_storicizza_defaults`, `proc_apply_storicizza_defaults_job` (la sync, senza colonna, avrebbe svuotato il registro) |
| `20_code/pagamenti/-65` | D-S-14: `fn_posta_contabile` scrive `user_conferma` dal BB; firma ri-ancorata, `SECURITY INVOKER` esplicito |
| `80_data/-66` | il mirror del CSV `storico_set_storicizza.csv`, riscritto: 99 righe (74 C, 25 E), le classi del §6 |
| `80_data/-67` | `DELETE` delle righe senza classe: le 20 N e i residui dei vecchi `INSERT` |
| `80_data/-71` | `DELETE` delle 20 righe N da `dbops.storico_scope_policy` (tolte anche dal CSV) |
| `85_pgagent/-68` | tolti i job `sync_storico_set_storicizza` e `apply_storicizza_weekly` |
| `90_end/-69` | `classe` NOT NULL, via `insert_manuale` (la nominano i vecchi `INSERT` di `80_data`: §11.14) |
| `90_end/-70` | ⚠️ segnaposto del 2b; tolto il 2026-11-30 (vuoto, mai applicato): il 2b ha il suo range, `STORICIZZA_COL` esce nel `20261129-13` (§5.2.2) |
| `90_end/-72` | il forward: il registro in **sola lettura per l'app**; le altre due sedi nel loop `20260205-41` e in `provision_zeroerp.sql` |
| `processi.csv` | i due processi ritirati: `attivo = f`, `obsoleto_dal` 2026-11-30, senza job né convergenza CI, sveglia spenta |

**Quattro cose emerse scrivendo, fuori dal piano:**

* **L'app scriveva il registro** (`arwd`, catalogo di dbdev 2026-11-30). Con il registro unico marcatore, togliere una
  riga spegnerebbe lo storico di una tabella: lo stesso potere del flag che D-S-4 ha tolto. Entra in
  `v_tabelle_sola_lettura_app` (tre sedi, §11.8). Nessun pgTAP lo scrive come app.
* **Le righe di mappa delle N.** Senza trigger, la loro riga in `storico_scope_policy` diventa `RIGA_SENZA_MADRE` nella
  vista di presidio: si tolgono (`-71`). Nessuna madre registrata risale allo scope attraverso una N; la shadow resta
  armata, e la sua policy legge la colonna congelata, non la mappa.
* **`STORICIZZA_COL` lo legge ancora un presidio**, `dbops.vw_marcatori_automazione_senza_esecutore` (e il suo test
  15-16): il ruolo esce dal vocabolario nel 2b, insieme a quel marcatore. Il `-70` è tornato segnaposto, col numero
  tenuto per il 2b.
* **`test-storico-indirizzi-continuo-v1` asseriva il comportamento vecchio** (16: «storicizza = false non lascia
  traccia»). Rovesciato: la versione c'è.

⚠️ **Sul database di sviluppo l'ordine conta: migrate, poi `db-ci-apply`, poi i pgTAP.** Fra il migrate e il giro delle
automazioni le 20 N tengono il trigger, che tace (`-61`), ma tre presidi li contano: `test-storico-dal-registro-v1`
7, `test-storico-scope-policy-v1` 2 e 29, `test-storico-scope-congelato-v1` 5. §11.5 vieta di smontarli da un
changeSet. In CI `ci_apply` gira prima dei pgTAP.

**pgTAP.** Nuovo `storico/test-storico-dal-registro-v1` (22, runner owner: la postura del registro, i presidi
«registrata = shadow + trigger» e «nessun trigger fuori registro», i ritiri, la convergenza nei due sensi su madri
costruite, il trigger che tace fuori registro, `storicizza = false` che non spegne niente). Riscritti:
`test-storico-scope-congelato-v1` (registro con la classe), `test-storico-automazione-colonna-fk-v1`,
`-salto-trigger-presente-v1`, `-nome-funzione-ritirato-v1` (la madre costruita si registra), `test-storico-indirizzi-continuo-v1`
(4 e 16), `test-processi-convergenza-ci` (8). Ritirati coi loro oggetti: `test-apply-storicizza-esito-v1`,
`test-storicizza-set-potatura`, `test-pgagent-storicizza-ordine-v1`.
Regressione con l'estratto su 77 pgTAP vicini (storico, automazioni, processi, giornale, `fn_posta_contabile`, i test che
spengono il flag): nessun rosso nuovo oltre ai tre della finestra; con il giro delle automazioni simulato in coda i
quattro test dello storico sono verdi (22/22, 35/35, 23/23; `test-storico-scritto-dal-proprietario-v1` 18/21 come
prima, i tre «come app»). Guardrail dei pgTAP verdi.

**Doc.** Guide `storicizzazione-tabelle` (§«Il registro: quali tabelle si storicizzano», trigger, provisioning, via
le procedure di manutenzione), `automazione-db` (§2, §3.3, §3.4, §9, §10, checklist), `gestione-degli-indirizzi`
(righe 498, 522, 779: l'app non spegne lo storico), `audit-e-tracciabilita` (§2.4); la nota `_tabelle-storico`; le
pagine `manual/` del registro (riscritta), del trigger, dei due runner e dei loro wrapper, di `fn_ensure_storico_table`
e dei processi; tolte le quattro delle routine ritirate. `maintenance/job_pgagent.md` è generata: la riallinea la
rigenerazione.

**Guide verificate** (`guide_coinvolte.py --oggetti` sugli undici oggetti del blocco, 2026-11-30):
`storicizzazione-tabelle`, `automazione-db`, `gestione-degli-indirizzi`, `audit-e-tracciabilita` e la nota
`_tabelle-storico` **guida indietro**, aggiornate in questo giro; `catasto-delle-istanze`, `generazione-cliente`,
`gestione-dei-pagamenti`, `gestione-pratiche`, `processi-automatici-classe-e-identita`, `processi-pgagent-funzionali`,
`statistiche-del-planner`, `uso-di-obsoleto`, `analisi-tracciamento-processi-e-job` **coerenti** (nominano il registro,
il trigger o i processi senza il flag; l'ultima cita `apply_storicizza_weekly` come esempio di giornale). Senza guida:
le quattro routine ritirate.

**Garanzie ritirate** (in aggiunta al §5.6):

| Garanzia | Lettori lato DB | Esito |
| --- | --- | --- |
| «il registro si deriva dal DEFAULT della colonna» | la sync e l'apply | ritirati in questo blocco |
| «una madre con la shadow ha il trigger» | `vw_storico_scope_da_dichiarare` (madri = col trigger), `fn_storico_arma_scope_tutte` (enumera per trigger) | la vista: righe N tolte dalla mappa; la convergenza dello scope non riarma più le shadow delle N, che restano armate (non disarma mai) |
| «l'app scrive il registro» | nessuno (nessuna funzione INVOKER, nessun pgTAP come app) | — |
| «`user_conferma` è l'utente del DB» | nessuno lato DB; lato BE censito (§5.7.1, punto 3) | — |

**Richiesta al team BE/FE (D-S-15 a):** «smettete di passare `p_user` alle tre funzioni». Scritta per intero, con
l'elenco chiuso dei punti del BE, nel §5.7.3 (2026-11-30). In più, per informazione: da `-65` `user_conferma` delle
distinte dice l'operatore.

#### 5.2.2 Giro 2, blocco 2b — la colonna esce: scritto il 2026-11-30

Via di Tid il 2026-11-30 («devi ripartire da qui»), range dato da Tid: `20261129-01 … -14`, occupato subito. Il
segnaposto `90_end/20261128-70` del blocco 2a (vuoto, nessun changeSet) è tolto: `STORICIZZA_COL` esce nel `-13`.
Scritto e provato sullo scratch, **non applicato, non committato**. `p_user` resta fuori: il BE lo passa ancora
(`origin/dev/backend-tid`, 2026-11-30), e la richiesta di D-S-15 **a** è nel §5.2.1.

**Il censimento** (catalogo di dbdev, 2026-11-30, nelle tre sedi):

* `pg_depend`: **119 madri** (tutte tabelle ordinarie, nessuna partizionata o ereditata; 91 DEFAULT `true` NOT NULL,
  17 DEFAULT `false` NOT NULL, 11 DEFAULT `true` nullable), **14 viste** che la proiettano e **8** che dipendono da
  quelle senza leggerla (una vista con dipendenti non cade), **2 funzioni** `RETURNS SETOF vw_indirizzi_resolved_soggetto`.
  Nessun CHECK, indice, default, trigger `UPDATE OF`, policy. Le shadow non la hanno;
* `prosrc`: la leggono `fn_crea_revisione_preventivo` (la copia), `fn_clone_catasto_from_parent_by_istanza` (la copia),
  `fn_pannello_colonne_scrivibili`, `fn_get_entita_ruolo_detail`, `fn_pgtap_scrivi_override` (elenchi di esclusione),
  `fn_pgtap_crea_ddt` (la scrive), il commento di `trgfn_template_asset_protect_file`; il presidio dei marcatori la
  cerca come colonna. Le altre funzioni con la parola nominano il registro o la storicizzazione.
  `fn_ensure_storico_table` non la crea né la legge: per le tabelle nuove non c'è niente da cambiare;
* pgTAP: 106 file la nominavano (fixture, asserzioni, pulizie);
* seed: 26 CSV con la colonna (15 caricati da un mirror vivo, 11 di magazzino solo intestazione e senza caricatore,
  `stati_pdp.csv` senza caricatore), 13 mirror con la colonna in `columns:`; due testi di seed la nominano
  (`codici_errore.csv`, la frase dell'errore del pannello; `presidi.csv`, il presidio dei marcatori);
* BE/FE (`origin/Tito-dev`, con la PR #310): nessun lettore. La doc BE la nominava in due punti.

| ChangeSet | Che cosa |
| --- | --- |
| `20_code/vendite/-01` | `fn_crea_revisione_preventivo`: la revisione non copia più la colonna; `p_user` resta |
| `20_code/script/-02` | `fn_clone_catasto_from_parent_by_istanza`: non la copia; firma ri-ancorata (l'ultimo YAML l'aveva sciolta), `SECURITY INVOKER` esplicito |
| `20_code/config/-03` | `fn_pannello_colonne_scrivibili`: via dalle colonne di sistema; COMMENT al presente |
| `20_code/script/-04` | `fn_get_entita_ruolo_detail`: via dalle colonne escluse |
| `20_code/dbops/-05`, `-06` | le fixture `fn_pgtap_crea_ddt` (non la scrive) e `fn_pgtap_scrivi_override` (via da `c_sistema`) |
| `20_code/documenti/-07` | `trgfn_template_asset_protect_file`: commento del corpo e COMMENT senza la colonna |
| `20_code/anagrafiche/-08` | le viste degli indirizzi (`vw_indirizzi_dettaglio`, `vw_indirizzi_resolved_*`, `vw_istanze_utilities_dettaglio`, `vw_istanze_dati_precontrattuali_dettaglio`, `vw_pdp`) e le due funzioni sul tipo riga: DROP e CREATE, corpi da `pg_get_viewdef`, opzioni, COMMENT e GRANT dal vivo |
| `20_code/anagrafiche/-09` | `vw_risorse_umane_dettaglio`, `vw_soggetti_ruoli_dettaglio`, `vw_dati_societari` |
| `20_code/catalogo/-10` | le tre viste di dettaglio degli articoli |
| `20_code/vendite/-11` | `vw_preventivi` e le sette viste che ne dipendono (lista e cruscotti) |
| `20_code/dbops/-12` | `vw_marcatori_automazione_senza_esecutore`: il marcatore `STORICIZZA` è la riga del registro, non la colonna; COMMENT della vista e di `marcatori_automazione_debito` allineati |
| `90_end/-13` | `STORICIZZA_COL` esce dal CHECK di `automation_overrides_cols` e dal COMMENT di `fn_get_override_col` |
| `90_end/-14` | il `DROP COLUMN` sulle madri: ciclo sulle tabelle che la hanno, verifica finale che non ne resti nessuna (tabelle e viste); il ritorno rimette tipo, NOT NULL, default e COMMENT di ciascuna |
| CSV e mirror | 26 CSV senza la colonna (campo tolto byte per byte, verificato col modulo `csv`), 13 mirror senza la voce in `columns:` (con la nota di revisione); i testi di `codici_errore.csv` e `presidi.csv` |

**Cose emerse scrivendo:**

* **Le viste erano 22, non 16.** 14 la proiettano; 8 dipendono da quelle e si ricreano tali e quali. Il precedente
  della catena degli indirizzi è `20261101-13`.
* **I COMMENT vivi di alcune viste ricreate portano storia** (rev, id, brief): `guardrail_comment_al_presente` li vede.
  Il giro li ripete identici (toglie una colonna, non riscrive i testi dei loro domini) e lo dichiara in testa a `-08`,
  `-09`, `-11`. Residuo, nel registro dei residui.
* **Un difetto del mio correttore dei pgTAP, preso e rimediato.** Su un `INSERT … SELECT` dentro `format($q$…$q$)` lo
  scanner ha letto il `$q$` di chiusura come apertura e ha cancellato un tratto di `test-resi-motore-v1`. Corretto lo
  scanner (il dollar-tag che racchiude l'`INSERT` è un confine, e un taglio lungo non si scrive), riapplicato dalla
  versione del commit a tutti gli 81 file: solo quel file era diverso, ora giusto. Due commenti in riga persi da un
  taglio (`create-gestore-indirizzo-res`, `create-soggetto-bank-branches`) rimessi a mano.

**pgTAP.** 73 file corretti in automatico (la colonna e il suo valore dalle liste di `INSERT … VALUES/SELECT`), 33 a
mano. Dove un test asseriva la colonna come contratto, l'asserzione passa al contratto nuovo, a piano invariato quando
si può:

* `test-storico-indirizzi-continuo-v1` (piano 16 → 13): 1-3 «le tre tabelle non hanno la colonna»; via «nasce acceso»
  e «resta acceso»; la 13 «`SET storicizza = false` è rifiutato (42703)», la garanzia di D-S-4;
* `test-fn-elimina-dati-societari-v1` 3a, `test-attivita-fatturabili`: `hasnt_column`;
  `test-documenti-storico-disabled` 3-4 e `test-fatture-atti-v1` 11: «fuori dal registro»;
  `test-documenti-template-asset` 19: il campo libero è `meta`;
* `test-marcatori-automazione-senza-esecutore-v1`: `t_sto` entra nel registro; 15 «una colonna `storicizza` fuori
  registro non è un marcatore», 16 «il vocabolario degli override rifiuta `STORICIZZA_COL`»;
* le madri costruite dei test dello storico perdono la colonna; `zz_pgtap_reg_flag` di `test-storico-dal-registro-v1`
  la tiene apposta (il trigger non la guarda), e il test prende la **23**, il presidio del blocco: nessuna tabella né
  vista ha la colonna;
* le pulizie che spegnevano il flag prima dei `DELETE` (già inefficaci dal 2a) e gli UPDATE neutri `SET storicizza =
  storicizza` (ora `data_update = data_update`) escono.

Regressione con l'estratto dei quattordici changeSet sullo scratch (`zeroerp_ruoli`, col 2a applicato): **254 pgTAP**
(i toccati e quelli che leggono gli oggetti cambiati), 251 verdi senza rossi nuovi; i rossi uguali prima e dopo sono di
perimetro da owner (letti: per esempio la 27 di `test-annullo-documento-con-legami-v1`). Tre non lanciabili dallo script
per forma: `test-soggetti-indirizzi-required` e `test-soggetti-ruoli-indirizzi-required` (più transazioni; lanciati a
parte, verdi come al commit, 9/9 e 6/6) e `test-documenti-numerazione-trasloco-v1` (comincia con un `DO`, non toccato:
lo vede il runner). Guardrail di CI verdi; `comment_al_presente` col debito dichiarato.

⚠️ **I mirror non si provano con l'estratto**: un `loadUpdateData` non ha SQL da estrarre. La prova è l'apply.

**Doc.** Guide `storicizzazione-tabelle`, `automazione-db` (il presidio, gli override), `presidi-e-registri-del-debito`
§3.7, `gestione-degli-indirizzi`, `riclassificazione-vie`, `configurazione-e-gestione-parametri` (le due tabelle e il
diagramma); la nota `anagrafiche/_copia-indirizzo`; 59 pagine `manual/` che la nominavano (fra colonne, governance, esempi; dove serve la classe del registro letta da dbdev), più `fn_elimina_fattura_da_lotto` (diceva le fatture «non storicizzate» e il ponte sì: è il contrario) e `trgfn_iu_clone_catasto_from_parent`, che parlavano del flag senza nominarlo. Restano false, ma non per la colonna, le righe «il trigger logga e non blocca» di `storico/manual/stradario` e `comuni`: è il debito già scritto nei brief vicini (testata); lato BE (testo, nessun codice)
`backend/core/manual/api_config_tables.md` e la voce `ConfigMetadataRepository` del catalogo BB (l'indice generato non
cambia).

**Guide verificate** (`guide_coinvolte.py --oggetti` sui 23 oggetti del blocco, 2026-11-30): `storicizzazione-tabelle`,
`automazione-db`, `presidi-e-registri-del-debito`, `gestione-degli-indirizzi` **guida indietro**, aggiornate;
`riclassificazione-vie` e `configurazione-e-gestione-parametri` (trovate cercando la colonna) **guida indietro**,
aggiornate; `audit-e-tracciabilita`, `catasto-delle-istanze`, `gestione-preventivi`, `pgtap-come-si-scrive-un-test`,
`architettura-permessi-e-autorizzazioni`, `generazione-cliente`, `gestione-commesse`, `soggetti-e-ruoli-anagrafici`,
`uso-di-obsoleto` e la nota `_tabelle-storico` **coerenti** (nominano gli oggetti, non la colonna). Senza guida:
`vw_pdp`, `vw_soggetti_ruoli_dettaglio`, `fn_get_override_col`, `trgfn_template_asset_protect_file`,
`fn_get_entita_ruolo_detail`, dettagli interni dei loro domini.

**Garanzie ritirate** (in aggiunta al §5.6 e al §5.2.1):

| Garanzia | Lettori | Esito |
| --- | --- | --- |
| «una madre ha la colonna `storicizza`» | le 22 viste, le 2 funzioni sul tipo riga, le 6 funzioni del `prosrc`, il presidio dei marcatori, le fixture | adeguati in questo blocco (`-01 … -12`) |
| «una vista di dettaglio espone `storicizza`» | BE: nessuno dopo la PR #310 (§5.7.1); il FE non la usava | — |
| «`STORICIZZA_COL` è un ruolo di override» | nessuno dopo `-12` | esce dal vocabolario (`-13`) |

~~**Resta a Tid:** l'apply su dbdev (migrate; `db-ci-apply` non serve al blocco ma non fa male), i pgTAP col runner
(il 23 di `test-storico-dal-registro-v1` è il presidio del blocco), la rigenerazione della doc auto-generata (le 22 viste
e le 119 tabelle perdono la colonna), il commit.~~ Fatto il 2026-11-30: applicato su dbdev, pgTAP col runner verdi, doc
rigenerata, committato. Restano push e PR.

**Residui** (nel registro dei residui, voce «Residui di brief-db-storico-scrivibile-dall-app»): le assegnazioni
esplicite `user_update = current_user` (D-S-15, testo morto, si tolgono quando un cantiere riscrive quelle funzioni); i
COMMENT storici delle viste ricreate da `-08`, `-09`, `-11`. E `p_user` dalle tre firme, quando il BE avrà smesso di
passarlo (§5.2.1).

<details>
<summary>Il piano di partenza del blocco (2026-11-30), superato dalla tabella sopra</summary>

* `storicizza` si toglie da **tutte** le madri, in `90_end` (i vecchi changeSet di `80_data` la pretendono con
  `preCondition` `HALT`, §11.14), con un ciclo sulle tabelle che la hanno; prima le viste che la espongono (16 su dbdev,
  2026-11-30) e le funzioni che la nominano (`fn_crea_revisione_preventivo` la copia, `fn_pannello_colonne_scrivibili`,
  `fn_clone_catasto_from_parent_by_istanza`, `fn_get_entita_ruolo_detail`, le fixture `fn_pgtap_crea_ddt` e
  `fn_pgtap_scrivi_override`, i commenti delle altre);
* i 29 CSV di `80_data` che la portano, e i loro mirror;
* il marcatore `STORICIZZA` di `vw_marcatori_automazione_senza_esecutore` passa al registro, e `STORICIZZA_COL` esce
  dal vocabolario (`90_end/-70`);
* i pgTAP che la scrivono nelle fixture (113 file la nominano, 2026-11-30), col censimento in tre sedi (pg_depend,
  prosrc, pgTAP);
* le pagine `manual/` che la elencano fra le colonne (circa 130), e `fn_ensure_storico_table` per le tabelle nuove;
* `p_user` dalle tre firme, se il BE ha già smesso di passarlo;
* lato BE: `backend/core/manual/api_config_tables.md` e la voce `ConfigMetadataRepository` del catalogo BB (§5.7.1).

</details>

### 5.3 Giro 3 — la classe E: lo storico parte dall'emissione (D-S-5, D-S-10)

⚠️ Superato in parte il 2026-12-01 (§5.8, R-5). Il registro qui sotto **esiste già**: è `script.fn_doc_stato_modello`,
ma copre solo `vendite`. L'attributo «emesso» c'è già anch'esso: lo stato non è quello `iniziale`. La regola decisa: si
scrive se `OLD` o `NEW` è emesso, e le righe orfane si scrivono. ~~La prima versione si scrive alla prima modifica dopo
l'emissione~~: si apre all'emissione. Il giro va nel brief nuovo dello storico dei documenti.

* Un attributo dello stato nei vocabolari degli stati dei documenti (`config.stati_doc_*` e gli stati di magazzino,
  template, ricevute) dice «da qui il documento è emesso»; il trigger lo legge tramite un registro (tabella → colonna
  di stato → vocabolario), non da un elenco di codici. Le righe seguono la loro testata, risalendo al padre come fa
  già `fn_storico_risolvi_scope`.
* Il giro dice che cosa succede al passaggio bozza → emesso: la prima versione si scrive alla prima modifica dopo
  l'emissione, come oggi per l'INSERT.

### 5.4 Giro 4 — le colonne di processo (D-S-11)

⚠️ Superato il 2026-12-01: D-S-11 b è revocata (§5.8, R-6), e il registro qui sotto non si costruisce. Il giro diventa
«niente versione se la riga non cambia, a parte le colonne tecniche `data_update`, `user_update` e `tx_id`», con la
costante estratta in un BB (oggi è già in `trgfn_righe_guard_esclusione_immutabile` e `fn_doc_lock_regola`). Il
`tx_id` delle versioni c'è già (R-7: lo scrive `trgfn_tx_id_managed`). Va nel brief nuovo dello storico continuo.

* Un registro (tabella, colonna) delle colonne che scrive un processo, sulla forma dei registri di
  `automazione-db`; il trigger non scrive la versione quando un UPDATE cambia solo quelle. Prime righe:
  `vendite.commesse_attivita` (lo stato di fatturazione), `anagrafiche.soggetti_titoli_iva` (il contatore del
  plafond). Il giro censisce le altre leggendo i verbi dei processi.

### 5.5 Giro 5 — le tabelle C che oggi non hanno storico (D-S-12, D-S-13)

* ⚠️ Superato il 2026-12-01 (rilettura del piano): la colonna `storicizza` non esiste più (R-2 **b**, blocco 2b).
  ~~Le 55 tabelle del pannello prendono `storicizza` DEFAULT `true`~~. Le 55 tabelle del pannello **entrano nel registro**
  `config.storico_set_storicizza` con la classe C e prendono la riga di `dbops.storico_scope_policy` (`NESSUNO` per i
  cataloghi globali). Le 8 senza `user_update` prendono prima le colonne di audit. L'elenco va riletto sulla struttura
  al via del giro: è del 2026-11-27.
* ⚠️ Superato il 2026-11-30: ~~Le madri C che oggi hanno DEFAULT `false` (`config.forme_giuridiche`, `stati_pdp`,
  `magazzino.assets`, `causali`, `pratiche.sospensioni`) passano a DEFAULT `true`, con le righe esistenti accese a
  trigger sospeso, come `20261123-38`.~~ Sono entrate nel registro con la classe C nel blocco 2a (§5.2.1): il flag non
  conta più, e non c'è niente da accendere.

### 5.6 Garanzie ritirate

Censimento lato DB sul catalogo di dbdev, 2026-11-27 (ricerca sul corpo delle funzioni e sulle viste; l'SQL
dinamico non si vede, e il giro lo rilegge).

| Garanzia che si ritira | Lettori lato DB | Esito |
| --- | --- | --- |
| «chi scrive la madre scrive anche lo storico» (INVOKER, D-S-6) | l'unica funzione che scrive una shadow è il trigger; i due `fn_admin_merge_*` scrivono i registri delle fusioni come proprietario; `dbops.fn_storico_backfill_scope` aggiorna le shadow con SQL dinamico ed è INVOKER | ✅ riverificato il 2026-11-29 sul corpo vivo di tutte le funzioni che nominano `storico`: nessun altro scrittore. Il backfill gira nel migrate, come proprietario; i `fn_admin_merge_*` sono riservati. Non ne dipendono |
| «`user_insert` della shadow è l'utente corrente del DB» (D-S-7) | `dbops.vw_storico_scope_da_dichiarare` legge lo storico; `fn_storico_risolvi_scope`, `script.fn_get_vie_discendenti`, `fn_get_snapshot_as_of`, `fn_get_record_id_as_of` leggono le shadow | ✅ confermato il 2026-11-29: nessuna funzione né vista legge `user_insert` di una shadow |
| «senza GUC `user_insert`/`user_update` delle madri sono l'utente corrente» (D-S-7, `-40` e le copie `-45 … -50`) | i pgTAP che lo asserivano (`test-trgfn-audit-data-user-generic-jwt-v1`, `test-esigibilita-iva-per-cassa-v1`, riscritti); `fn_get_or_create_vendite_contabile` (chiave di riuso: ora dallo stesso BB della colonna) | lato DB adeguati in questo giro; il lato BE è nella richiesta del §5.7 |
| «la shadow ha le policy di scrittura» (R-4) | nessuno, oltre al pgTAP dello scope congelato (riscritto) | — |
| «l'app può spegnere lo storico di una riga» (D-S-4) | nessuna funzione DB scrive `storicizza = false` (oltre al trigger) | lato DB nessun lettore; la guida degli indirizzi lo descrive, e si riscrive |
| «una tabella con DEFAULT `false` ha uno storico a richiesta» (D-S-2) | nessuno | — |
| «una fattura in bozza lascia versioni» (D-S-5) | chi legge `storico.fatture` (audit, ristampa) | da censire al giro 3, con il BE |

### 5.7 Le richieste al team BE/FE

✅ Pronte il 2026-11-29, a giro 1 applicato: il team BE/FE le legge con `/arrivi-db` dopo il push. Tutte insieme; la
prima va chiusa **prima** del via del giro 2, perché il changeSet che toglie la colonna rompe un modello che la dichiara.

* ⚠️ Riscritta il 2026-11-29 (R-2 **b**). **«Censisci i modelli, le scritture e le letture che portano
  `storicizza`, e toglili prima del giro 2»**: la colonna sparisce da tutte le madri. Un modello che dichiara il campo
  si rompe su ogni lettura; chi lo scrive per saltare lo storico (import, normalizzazioni, script) prende un errore e
  deve passare per il proprietario (D-S-4). Il caso noto è la guida degli indirizzi; non è un elenco chiuso. Il DB
  aspetta l'esito prima del changeSet che toglie la colonna.
* **«Censisci chi scrive in `storico.*`, e chi legge `user_insert`»**: dopo il giro 1 l'app non scrive più nessuna
  shadow, `user_insert` dice l'operatore (come nella madre) e la porta del DB passa in `ruolo_sessione`. L'app `storico` è uno scheletro, ma l'ORM o l'SQL grezzo
  altrove non si escludono da qui.
* (aggiunta il 2026-11-29, dal giro 1) **«Censisci chi conta su `user_insert`/`user_update` = il ruolo del database
  quando la GUC `app.jwt_user` manca»**: management command, shell Django, test che asseriscono il ruolo. Da `-40`
  il ripiego è l'utente di connessione (`session_user`), non `CURRENT_USER`: dentro un verbo DEFINER chiamato senza
  GUC non compare più `zeroerp_owner`. Lo stesso vale per le colonne «_da» dei sei trigger e funzioni di `-45 … -50`
  (`regime_fiscale_confermato_da`, `archiviato_da`, `uscita_da`, `personalizzata_da`, `user_esecuzione` delle
  sistemazioni, la chiave di riuso della contabile manuale). Non è un elenco chiuso.
* **«Censisci chi legge lo storico di un documento in bozza»** (giro 3), e l'eventuale ricaduta di T-1 sui movimenti
  del titolo IVA (giro 2).

#### 5.7.1 L'esito del BE/FE — 2026-11-29

Censimento su `dev/backend-tid` dopo il merge del giro 1 (#307), con ricerca su `backend/`, `frontend/src/` e gli
smoke. Non è un elenco chiuso: l'SQL composto a runtime (`v.*` delle viste) non nomina la colonna.

**1. `storicizza` — tolta dal BE/FE (commit `62d1590ca`, 2026-11-29).** Il DB può togliere la colonna al giro 2.

| Dove | Che cosa c'era | Esito |
| --- | --- | --- |
| `vendite/db/pipeline_repository.py`, `aggiorna_capofila_plafond` | **scrittura** `storicizza = TRUE` sulle righe di fattura spezzate dal plafond: la decisione **P10** (Tid, 2026-08-31, `brief-be-fe-iva-fase-3` §P10, «il rubinetto è per riga») | ⚠️ cambio di modello: D-S-1/D-S-2 mettono `fatture_righe` fra le N e revocano P10. **Revoca confermata da Tid il 2026-11-29.** Scrittura tolta; il perché della spezzatura resta in `meta` (`origine`, `titolo_iva_id`) |
| `anagrafiche/models.py` | il campo del modello `IdentitaDigitale` (`managed=False`) | tolto |
| repository di dettaglio: catalogo articoli, template/asset/versioni dei documenti, preventivi, ordini, DDT, resi; i tipi in `documenti/types.py` e `vendite/types.py` | **lettura** esposta nel dettaglio; il FE non la usa (nessun riferimento in `frontend/src`) | tolta dall'SELECT e dai tipi: il contratto dei dettagli perde il campo |
| test DB (`test_enti_incasso_create_db`, `test_date_consegna_righe_db`, `_ddt_consegnato`, `test_ricerca_liste_db`), la fixture di `test_preventivo_document_context_builder`, lo smoke `smoke-test-guida-inversione-preventivi.sh` | **scrittura** `storicizza = false` nelle fixture | tolta: le righe prendono il default |
| scrittori di `storicizza = false` per saltare lo storico (import, normalizzazioni) | — | nessuno nel BE |

Test dei moduli toccati e di chi li usa: 760 verdi, anche su DB reale (`ZEROERP_TEST_DB_E2E=1`).

Doc BE allineata nello stesso giro: `backend/documenti/manual/api_documenti_templates.md` (dettaglio template e
versione), `backend/vendite/manual/api_ordini.md` (dettaglio ordine), la voce `IdentitaDigitale` del catalogo BB
backend (l'indice generato non cambia). Nessuno schema OpenAPI la dichiarava (nessun serializer). ⚠️ Restano vere
fino al giro 2 e si riscrivono lì: `backend/core/manual/api_config_tables.md` e la voce
`ConfigMetadataRepository` del catalogo BB, che nominano `storicizza` fra le colonne che il pannello esclude
(l'elenco lo dà `config.fn_pannello_colonne_scrivibili`, lato DB).

**2. Chi scrive in `storico.*`, chi legge `user_insert`.** Nessuna scrittura (ORM o SQL grezzo; i test che nominano
le shadow usano cursori finti). Due lettori di `user_insert`, entrambi come «chi ha fatto la modifica»:
`core/db/permissions_audit_repository.py` (audit dei permessi) e `amm_software_repository.list_audit_log`
(`user_modifica`). Non dipendono dalla vecchia proprietà, ne beneficiano: le versioni nuove dicono l'operatore,
quelle vecchie restano col ruolo. `ruolo_sessione` non si espone (facoltativo, non richiesto).

**3. Chi conta sul ripiego al ruolo del DB.** Nel BE nessuno: nessun test asserisce `zeroerp_owner`; lo smoke
`smoke-test-jwt-audit-guc.sh` conta `zeroerp_app`, che resta il ripiego fuori da una DEFINER. ⚠️ **Richiesta al
team DB:** la doc auto-generata mostra altre copie della regola dell'operatore, oltre alle sette ritirate dal giro 1:
`COALESCE(p_user, CURRENT_USER)` in `vendite.fn_crea_revisione_preventivo`, `fn_crea_revisione_offerta`,
`fn_approva_commessa_attivita` (il BE passa `p_user = None` dalle pratiche, `pratiche/api/views.py`);
`user_conferma = COALESCE(…, current_user)` in `pagamenti.fn_posta_contabile`; `user_update = current_user` scritto
esplicito in circa quindici funzioni di `vendite` (`fn_sync_contabili_fondo_fattura`, `fn_ricalcola_totali_fattura`,
`fn_sync_fattura_critical`, …). Da verificare se il trigger di audit le sovrascrive; `user_conferma` sembra un'ottava
copia (regola del 2).

**4. Lo storico delle bozze e T-1.**
* `frontend/src/vendite/components/LottoDrawer.vue`, l'eliminazione di una fattura dal lotto: il commento motivava
  l'icona `UNDO` con «il contenuto si recupera a DB» (da una misura). Con D-S-5 una bozza non lascia versioni:
  commento riscritto, l'icona resta (la fattura in bozza la rigenera il lotto). Nessun altro lettore applicativo
  dello storico di un documento in bozza.
* T-1: il BE annulla già col contro-movimento (`titoli_iva_repository.annulla_movimento`, decisione Q7), ma legge
  dalla tabella `annullato_da_movimento_id` e `is_annullato` del movimento annullato. ⚠️ **Richiesta al team DB:** se
  il giro 2 smette di aggiornare la riga annullata, il dato va dato al BE in un'altra forma (colonna derivata o
  vista), detta nel giro. → Risposta nel §5.7.2: la riga annullata non si aggiorna già oggi, i due campi sono della
  vista.

#### 5.7.2 La risposta del team DB alle due richieste — 2026-11-30

Letta sul catalogo di dbdev (corpo vivo delle funzioni, trigger, vista), in sola lettura.

**Punto 3 — le copie della regola dell'operatore.** Il trigger di audit (`script.trgfn_audit_data_user_generic`) è
`BEFORE INSERT OR UPDATE` e **riscrive sempre** `user_update`, e `user_insert` all'INSERT, dal BB
`script.fn_nome_utente_di_sessione`. Una funzione che scrive esplicitamente queste due colonne su una tabella col
trigger scrive un valore che il trigger butta via. Struttura (2026-11-30): le sole tabelle con `user_update` senza il
trigger sono `dbops.transaction_ids` e le quattro `*.note` (`vendite`, `acquisti`, `magazzino`, `catalogo`), e
nessuna delle funzioni segnalate le scrive. Quindi:

| Che cosa | Dove | Esito |
| --- | --- | --- |
| `user_update = current_user` scritto esplicito | circa venti funzioni di `vendite` (`fn_sync_contabili_fondo_fattura`, `fn_ricalcola_totali_fattura`, `fn_sync_fattura_critical`, `fn_reset_fondi_fattura`, `fn_libera_attivita_fatturabili`, …), `dbops.fn_idempotency_prenota` | **testo morto**: non è una copia che decide, il valore lo scrive il trigger. Mente a chi legge |
| `COALESCE(p_user, CURRENT_USER)` in `user_insert`/`user_update` | `vendite.fn_crea_revisione_preventivo`, `fn_crea_revisione_offerta`, `fn_approva_commessa_attivita` | **testo morto**, e di più: il parametro `p_user` **non decide niente**, la revisione porta l'operatore della GUC. Il BE che passa `p_user = None` non perde nulla |
| `user_conferma = COALESCE(c.user_conferma, current_user)` | `pagamenti.fn_posta_contabile` (INVOKER) | **l'ottava copia, vera**: nessun trigger la riscrive. Chiamata dall'app scrive `zeroerp_app`, non l'operatore; dentro una DEFINER scriverebbe il proprietario. Va sul BB (regola del 2) |

Al margine, per il giro 2: `fn_crea_revisione_preventivo` copia `p.storicizza` nella revisione; il censimento del
giro (`prosrc`) la trova, ed è qui annotata.

**Punto 4 — T-1.** Il registro è **già** append-only, dal 2026-08-30 (`brief-db-titoli-iva-movimenti-annullo`,
`20260830-22 … -26`; il BB d'immutabilità da `20261115-84`):

* `trg_stiva_movimenti_a10_append_only_upd_dlt` rifiuta ogni `UPDATE` e `DELETE`, a chiunque;
* `fn_annulla_movimento_titolo_iva` scrive già il contro-movimento (`annulla_movimento_id`, segno opposto), e
  `trgfn_stiva_movimenti_guard_annullo` ne presidia la coerenza;
* `annullato_da_movimento_id` e `is_annullato` **non sono colonne**: li deriva `anagrafiche.vw_stiva_movimenti_dettaglio`
  da una `LEFT JOIN` sul contro-movimento. Il BE li legge da lì.

La premessa del §5.2 («l'annullo non può restare un `UPDATE`») e quella del §6 erano sbagliate già quando sono state
scritte (2026-11-27): la nota di `brief-db-revisione-anagrafiche` sul guard d'annullo lo diceva. Ne segue che il
trigger dello storico su quella tabella non ha mai potuto scrivere una versione: la classe N (Tid, 2026-11-27) è
confermata dalla struttura, e al giro 2 la tabella esce dal registro come le altre N. Nessuna richiesta al BE.

**Guide verificate** (`guide_coinvolte.py --oggetti` sugli otto oggetti letti, 2026-11-30): `audit-e-tracciabilita`,
`contratto-guc-app`, `storicizzazione-tabelle`, `gestione-dei-pagamenti`, `gestione-preventivi`,
`gestione-offerte-commerciali`, `iva-risolutore-di-riga` **coerenti** per ciò che questa risposta afferma (non
descrivono `p_user` né `user_conferma` come regola dell'operatore); si rileggono nel giro che cambia le funzioni.
Senza guida: `fn_annulla_movimento_titolo_iva`, l'accumulatore e `fn_approva_commessa_attivita`, dettagli dei loro
domini.

**Decisioni per Tid:**

* **D-S-14 — Dove si ritira l'ottava copia.** Proposta: nel giro 2, un changeSet di `fn_posta_contabile` che scrive
  `user_conferma` dal BB, come le sette di `-45 … -50`. È lo stesso tipo di cambio del giro 1 (il valore passa da
  `zeroerp_app` all'operatore), e il BE ha già detto che nessuno conta sul ruolo (§5.7.1, punto 3).
* **D-S-15 — Il testo morto.** (a) si toglie: i `user_update = current_user` espliciti escono dalle funzioni, e
  `p_user` dalle tre firme (con richiesta al BE, che smette di passarlo); (b) si lascia, e lo si scrive come debito
  nel registro dei residui. Proposta: **a** per `p_user` (un parametro che finge di decidere è un contratto falso
  verso il BE), e le assegnazioni esplicite si tolgono quando un cantiere riscrive quelle funzioni, non in un giro di
  sole pulizie.

✅ **Decise da Tid il 2026-11-30, come proposte**, insieme al via del giro 2: D-S-14 entra nel giro 2; D-S-15 **a**
per `p_user`, le assegnazioni esplicite restano debito (registro dei residui, alla chiusura del giro).

#### 5.7.3 La richiesta di D-S-15 a — `p_user` — 2026-11-30

✅ Pronta il 2026-11-30, a blocchi 2a e 2b committati: il team BE/FE la legge con `/arrivi-db` dopo il push.

**«Smettete di passare `p_user` a `vendite.fn_crea_revisione_preventivo`, `vendite.fn_crea_revisione_offerta` e
`vendite.fn_approva_commessa_attivita`.»** Il parametro non decide niente: `user_insert` e `user_update` della riga
nuova o approvata li riscrive il trigger di audit con l'operatore della GUC `app.jwt_user` (§5.7.2). Il valore che il
BE passa oggi (lo username Django, `None`, o la costante `"django_api"` delle revisioni dei preventivi) non arriva mai
sulla riga. Tenerlo è un contratto falso: chi legge il wrapper crede che l'utente lo scelga il BE.

**L'ordine è in tre passi, e il primo è del DB.** Solo `fn_approva_commessa_attivita` ha `p_user … DEFAULT NULL`
(`20260607-04`). Le due funzioni di revisione lo hanno **senza default** (`20261129-01`, `20261113-31`), quindi oggi il
BE non può smettere di passarlo. E non può nemmeno cambiare dopo il DB, perché i due wrapper lo passano **per
posizione** (`%s, %s`): con la firma a un argomento la chiamata di oggi fallisce.
1. **DB** (9c-1): `p_user` prende `DEFAULT NULL` nelle due funzioni di revisione. `CREATE OR REPLACE` aggiunge il
   default senza cambiare la firma, e la chiamata di oggi resta valida.
2. **BE**: smette di passarlo, come sotto.
3. **DB** (9d): toglie `p_user` dalle tre firme.

**Il passo 9c-1, scritto il 2026-11-30** (via di Tid): `20_code/vendite/20261129-15`. Le due funzioni di revisione
con `p_user … DEFAULT NULL`; corpi e firme (ancorate `%TYPE`) da `20261129-01` e `20261113-31`, verificati uguali al vivo
di dbdev, più una riga di rev nel corpo. `CREATE OR REPLACE` aggiunge il default e lascia COMMENT e privilegi. La
rollback non lo può togliere con `CREATE OR REPLACE` (42P13): fa DROP e CREATE coi corpi di prima, e ripete COMMENT e
GRANT all'app. Provato sullo scratch con `prova_changeset.py`: la verifica del default (due funzioni senza default,
chiamata a un argomento che risolve) passa da 0 a 4 su 4; `test-fn-crea-revisione-preventivo` (10),
`test-fn-crea-revisione-preventivo-riga-completa-v1` (8), `test-offerta-revisione-nel-lineage-v1` (9) verdi prima e
dopo; avanti più indietro, simulato, rimette default, privilegi e COMMENT di prima. Guide (`gestione-preventivi`,
`gestione-offerte-commerciali`): coerenti, non parlano di `p_user`. Pagine `manual/` delle due funzioni: la riga di
`p_user` dice che è facoltativo e non decide niente. Nessun pgTAP nuovo: il contratto dura fino al passo 9d, che toglie
il parametro.

**Il percorso, censito su `origin/dev/backend-tid` il 2026-11-30.** Elenco chiuso: sono tutte le chiamate alle tre
funzioni nel BE; il FE non le chiama.

| Funzione DB | Wrapper (repository) | Service | Chi lo chiama |
| --- | --- | --- | --- |
| `fn_crea_revisione_preventivo` | `vendite/db/preventivi_repository.py`, `crea_revisione(preventivo_id, user)`: passa `%s, %s` | `vendite/services/preventivi_service.py`, `crea_revisione`: passa la costante `"django_api"` | `vendite/api/preventivi_views.py:486` |
| `fn_crea_revisione_offerta` | `vendite/db/offerte_repository.py`, `crea_revisione(offerta_id, user=None)`: passa `%s, %s` | `vendite/services/offerte_service.py`, `OfferteService.crea_revisione(…, user=)` | `vendite/api/views_offerte.py:472`: lo username, o `None` per l'anonimo |
| `fn_approva_commessa_attivita` | `vendite/db/commesse_repository.py`, `approva_commessa_attivita(…, user=None)`: passa `p_user => %s` per nome | `vendite/services/commesse_service.py`, `approva_commessa_attivita(…, user=)` e `approva_attivita_competenza(…, user=)` | `vendite/api/views.py:2192` e `:2328`; `scripts/tests/smoke-c9-fatturazione-parte-alta.py:296` |

Cosa cambia nel BE:
* i tre wrapper non hanno più il parametro `user` e chiamano la funzione senza `p_user`;
* i due service non hanno più `user` (`approva_attivita_competenza` incluso), e le viste non lo calcolano più;
* il commento di `views_offerte.py` che cita `COALESCE(p_user, CURRENT_USER) come fallback` va riscritto: chi scrive
  la riga è il trigger di audit;
* i test che passano `user=` (`tests/services/test_commesse_service.py:1341`, `tests/services/test_offerte_service.py:1026`)
  e lo smoke `smoke-c9`.

Dopo l'esito del BE, il team DB toglie `p_user` dalle tre firme (passo 9d) e riscrive i COMMENT e le pagine `manual/`
che lo descrivono. Nessun codice d'errore cambia. ⚠️ Le firme sono **quattro**, non tre: §5.7.4.

#### 5.7.4 L'esito del BE/FE — `p_user` — 2026-11-30

Fatto su `dev/backend-tid` (passo 8c), con il 9c-1 già nel branch; committato il 2026-11-30. Il lato BE/FE di
D-S-15 **a** è chiuso: resta il 9d, del team DB.

**Una quarta funzione, che l'elenco chiuso non aveva.** `vendite.fn_rendi_commessa_emittibile(p_commessa_id,
p_righe_ids, p_user DEFAULT NULL)` riceve `p_user` dal BE e lo passa soltanto, **per posizione**, a
`fn_approva_commessa_attivita` (corpo dalla doc auto-generata). È lo stesso contratto falso. Il censimento del §5.7.3
aveva cercato le chiamate del BE alle tre funzioni, ma questa le chiama dal DB. Tid ha deciso il 2026-11-30 di
includerla in D-S-15 **a**. ⚠️ **Richiesta al team DB per il 9d:** `p_user` esce da **quattro** firme. Se esce da
`fn_approva_commessa_attivita` senza riscrivere `fn_rendi_commessa_emittibile`, la sua chiamata a tre argomenti si
rompe.

| Funzione DB | Che cosa cambia nel BE |
| --- | --- |
| `fn_crea_revisione_preventivo` | il wrapper `crea_revisione(preventivo_id)` chiama `(%s)`; il service non passa più la costante `"django_api"` |
| `fn_crea_revisione_offerta` | il wrapper e `OfferteService.crea_revisione` senza `user`; la vista non lo calcola più, commento sul `COALESCE` riscritto |
| `fn_approva_commessa_attivita` | il wrapper senza `p_user`; `approva_commessa_attivita` e `approva_attivita_competenza` senza `user`; le due viste non lo calcolano più; lo smoke `smoke-c9` |
| `fn_rendi_commessa_emittibile` | il wrapper senza `p_user`; `_rendi_commessa_emittibile` e `pr_run_commesse_push_one` senza `user`; `ddt_service.push_a_commessa` e la sua vista (`views_ddt.py`), che calcolavano `user` solo per questo |

`ordini_service.push_a_commessa` tiene `user`: lo usa anche per la pratica (`codice_flusso`), che non è di questo
giro.

**Guide verificate** (`guide_coinvolte.py --oggetti` sulle quattro funzioni, 2026-11-30): `gestione-commesse`
(l'esempio dell'orchestratore passava `p_user=utente`): **guida indietro**, corretta, data in testa al 30-11;
`gestione-offerte-commerciali` e `gestione-preventivi` **coerenti**, non parlano di `p_user`;
`fn_approva_commessa_attivita` senza guida. Nessuna voce del catalogo BB backend, nessuna pagina `manual/` del BE e nessuno schema OpenAPI nominavano `p_user`.

**Prove.** Test dei moduli toccati e di chi li usa (servizi e API di commesse, offerte, DDT, preventivi, attore delle
viste): 474 verdi. Il binding vero: `test_offerta_cambia_stato_db` con `ZEROERP_TEST_DB_E2E=1` crea una revisione
d'offerta sul DB (9/9). Per le altre tre funzioni nessun test DB le chiama. Sul catalogo di dbdev (2026-11-30, sola
lettura) le quattro firme hanno `p_user … DEFAULT NULL`, con un overload ciascuna, quindi la chiamata senza
`p_user` si risolve. Revisione del 2026-11-30 (`/verifica`): i tre wrapper senza test DB chiamati sul DB vero, in una
transazione annullata, con un id non valido, arrivano tutti al guard di dominio della funzione (nessun «function does
not exist»); 535 test dei moduli toccati più ordini verdi; ruff verde (`~/.venvs/zeroerp-tools`); mypy non è
installato nella shell, lo fa il pre-commit.

#### 5.7.5 Il passo 9d — analisi critica e piano — 2026-12-01

Letta sul catalogo di dbdev, in sola lettura, a branch allineato con `Tito-dev`, dove ci sono il 9c-1 (PR #311) e
l'8c (`abe931bbf`, PR #313). **Il prerequisito c'è**: nessun chiamante del BE passa più `p_user`, e sul vivo le
quattro funzioni hanno una firma sola ciascuna, con `p_user … DEFAULT NULL` in coda.

**Che cosa il §5.7.3 e il §5.7.4 non dicevano: il 9d non è solo una firma.** Il parametro è letto nei corpi.
* `fn_crea_revisione_preventivo` e `fn_crea_revisione_offerta` lo usano in **18** `COALESCE(p_user, CURRENT_USER)`
  (⚠️ corretto il 2026-12-01 scrivendo il 9d: il primo conteggio, 14, contava le righe e non le espressioni), in
  **9** `INSERT`, per `user_insert` e `user_update`. Le tabelle scritte sono `preventivi`, `preventivi_righe`,
  `preventivi_righe_componenti` e `preventivi_indirizzi`, `offerte_commerciali` con le sue `_eccezioni`,
  `_eccezioni_componenti`, `_utilities` e `_indirizzi`.
* `fn_approva_commessa_attivita` lo usa nel `SET user_update = COALESCE(p_user, CURRENT_USER)`.
* `fn_rendi_commessa_emittibile` lo passa soltanto, per posizione.

Tolto il parametro, quelle espressioni non compilano più. Per D-S-15 le assegnazioni esplicite «si tolgono quando un
cantiere riscrive quelle funzioni», e il 9d le riscrive, quindi **escono**: le colonne `user_insert`/`user_update`
lasciano le liste di `INSERT` e il `SET`. Sostituirle con `CURRENT_USER` scriverebbe di nuovo testo morto.

Verificato sulla struttura (2026-12-01): tutte e 10 le tabelle hanno `trgfn_audit_data_user_generic`, e le due
colonne sono `NOT NULL` con default. Chi scrive la riga lo decide il trigger, come già oggi. Non cambia nessun valore
scritto, e il debito del registro dei residui si riduce di queste quattro funzioni.

**Gli altri punti del censimento** (§5f di linee-guida-sql: chi chiama, chi verifica, cioè corpi, `pg_depend`,
pgTAP, CSV e job).
* **Chiamanti DB**: il solo `fn_rendi_commessa_emittibile` → `fn_approva_commessa_attivita`. Le altre sei funzioni
  che nominano le quattro (`fn_available_actions_offerta`/`_preventivo`, `fn_commessa_proietta_stato_emittibile`,
  `trgfn_offerte_commerciali_guard_transizione`, `dbops.fn_pgtap_porta_a_stato`) le citano solo nei commenti.
  `pg_depend` è vuoto, e nessun job pgAgent le nomina. I CSV (`codici_errore`, `messaggi_errore`) citano il nome,
  non la firma.
* **pgTAP: 31 file nominano le quattro, e circa 25 le chiamano col secondo o terzo argomento** (`'pgtap'`, `NULL`),
  anche su più righe. Due asseriscono la firma testuale `fn_crea_revisione_preventivo(bigint,text)`
  (`test-preventivo-stati-dal-vocabolario-v1`, `test-sorgente-commenti-al-presente-v1`). Col `DROP` della firma
  vecchia muoiono tutti in «function does not exist» e perdono le asserzioni successive: è la parte più lunga del
  passo. Il censimento si rifà sul nome, chiamata per chiamata, non sul grep di una riga.
* **Firme**: ⚠️ corretto il 2026-12-01. ~~`fn_approva_commessa_attivita` è a tipi nudi dal `20260607-04`~~: nello
  YAML la firma è già ancorata (`p_commessa_id vendite.commesse.id%TYPE`), e a tipi nudi era solo quella del suo
  COMMENT. L'avevo letta dal catalogo, che scioglie i `%TYPE`. Il 9d ripete le firme ancorate. `p_righe_ids` resta
  `bigint[]`, con la ragione in un commento: `%TYPE[]` non esiste.
* **COMMENT**: il `DROP` li porta via, e i quattro nuovi passano dal cancello `guardrail_comment_al_presente`, quindi
  si scrivono **al presente**. Quello di `fn_crea_revisione_offerta` (2.695 caratteri di storia, «Parametri:
  p_offerta_id, p_user») e quello di `fn_rendi_commessa_emittibile` («Madre (2026-10-12, brief-…») oggi non
  passerebbero. Il rollback li rimette identici dal vivo, come il `-15` (`comment-al-presente: ammesso`).
* **Privilegi**: `EXECUTE` a `zeroerp_app` e a `PUBLIC` (il default). Il `DROP` li porta via, e il changeSet ripete il
  `GRANT` all'app, come il rollback del `-15`.

**Una regola che il 9d contraddice, ed è voluto.** Il §5f di linee-guida-sql dice che un parametro esistente «non si
toglie», perché i chiamanti chiamano per posizione. D-S-15 **a** (Tid, 2026-11-30) l'ha deciso lo stesso, e il rischio
che la regola previene qui è chiuso: il parametro è in coda, ha avuto il default (9c-1) e i chiamanti hanno smesso
(8c). Proposta: il §5f dice in una frase come si toglie un parametro in coda, in **tre passi** (default, chiamanti,
`DROP`), con questo brief come caso. Così chi legge la regola non trova il 9d in contraddizione.

**Guide** (`guide_coinvolte.py --oggetti` sulle quattro, 2026-12-01):
* `gestione-commesse`: **coerente**. L'esempio dell'orchestratore non passa più `p_user`, l'ha corretto l'8c.
* `gestione-offerte-commerciali` e `gestione-preventivi`: **coerenti**, non parlano di `p_user`.
* `fn_approva_commessa_attivita`: nessuna guida, è un dettaglio del dominio commesse.
* Pagine `manual/` **indietro**, da riscrivere nel passo: `fn_crea_revisione_preventivo`, `fn_crea_revisione_offerta`,
  `fn_approva_commessa_attivita`. Quest'ultima dice ancora «default `CURRENT_USER`».

**Il piano del 9d.** Un changeSet, perché `fn_rendi` e `fn_approva` cambiano insieme: con la firma nuova di
`fn_approva` la chiamata a tre argomenti di `fn_rendi` si rompe.
1. `20_code/vendite/<NN>-update-fn-p-user-fuori-dalle-firme`. Il numero si prende con `prossimo_changeset.py`
   subito prima di salvare. Il changeSet contiene:
   * `DROP FUNCTION` delle quattro firme vecchie, ancorate come sul vivo;
   * `CREATE` delle quattro coi corpi del catalogo (la doc auto-generata è rigenerata dopo il `-15`), senza `p_user`
     e senza le colonne di audit nelle `INSERT` e nel `SET`, con una riga di rev;
   * COMMENT al presente e `GRANT` all'app.

   Il rollback fa `DROP` delle nuove e `CREATE` delle vecchie coi corpi di oggi, poi COMMENT dal vivo e `GRANT`.
2. pgTAP: le chiamate e le due firme testuali riscritte. Un caso nuovo, che prova sul controesempio il contratto
   rimasto: una revisione creata con `app.jwt_user` impostata porta l'operatore in `user_insert`, su testata e righe.
   Prima lo «decideva» `p_user`, adesso lo decide il trigger. Un caso per ciascuna revisione, in
   `test-fn-crea-revisione-preventivo` e `test_fn_crea_revisione_offerta`.
3. Prova con `prova_changeset.py --pgtap` sui pgTAP che nominano le quattro: una firma per nome, argomenti come
   attesi, rossi solo se già rossi prima.
4. Pagine `manual/` (le tre sopra), la frase del §5f se Tid la vuole, brief.
5. Apply, pgTAP col runner e doc rigenerata (Tid), poi `/verifica-db` in una sessione nuova e il commit.

Nessuna richiesta al BE/FE: l'8c ha già tolto tutte le chiamate col parametro. Nessun codice d'errore cambia.

**Il 9d scritto e provato — 2026-12-01** (via di Tid, con la frase del §5f). ✅ **Applicato da Tid lo stesso giorno**:
migrate su dbdev alle 09:51, pgTAP col runner verdi, doc rigenerata. Sul catalogo resta una sola firma per funzione,
senza `p_user`: `fn_crea_revisione_preventivo(bigint)`, `fn_crea_revisione_offerta(bigint)`,
`fn_approva_commessa_attivita(bigint, bigint[])`, `fn_rendi_commessa_emittibile(bigint, bigint[])`.
* **ChangeSet** `20_code/vendite/20261129-30-update-fn-p-user-fuori-dalle-firme`. Fa nell'ordine:
  * i `DROP` delle quattro firme vecchie;
  * i `CREATE` dai corpi del vivo, verificati uguali a `-15`, `20261026-32` e `20260607-04`;
  * le 9 `INSERT` e il `SET` senza colonne di audit, e `fn_rendi` che chiama `fn_approva` a due argomenti;
  * una riga di rev in ogni corpo;
  * COMMENT al presente (quello del preventivo lo era già, e si ripete identico) e `GRANT` all'app.

  Il rollback rimette firme, corpi, COMMENT dal vivo e `GRANT`. La trasformazione dei corpi l'ha fatta uno script, e
  il diff contro il vivo è letto riga per riga: solo le righe di audit, le virgole che le precedevano, le firme, i
  commenti dei parametri e la rev.
* **pgTAP.** Uno script che segue le parentesi ha trovato e riscritto **39 chiamate in 26 file**, anche quelle su più
  righe e quelle dentro `format()`. Due erano `format(… %L)`, sistemate a mano perché resterebbe un argomento in più.
  Le firme testuali `(bigint,text)` diventano `(bigint)` in due file. Casi nuovi:
  * `test-fn-crea-revisione-preventivo` 11 e `test_fn_crea_revisione_offerta` 8: con `app.jwt_user` impostata, le
    righe della revisione portano quel nome in `user_insert` e `user_update` (testata, righe e indirizzi; testata,
    eccezioni e utility). Sono verdi anche senza l'estratto, ed è giusto così: decideva già il trigger. Tengono
    fermo il contratto, non rilevano il cambio.
  * `test-fn-crea-revisione-preventivo-riga-completa-v1`: il presidio dell'elenco delle colonne copiate è
    scattato, come doveva. `user_insert` e `user_update` entrano in `_escluse` con la ragione. Senza l'estratto 7/1,
    con l'estratto 8/0.
* **Prova** sullo scratch con `prova_changeset.py`:
  * estratto eseguito per intero, catalogo identico dopo il `ROLLBACK`;
  * i **28 pgTAP** che nominano le quattro sono verdi con l'estratto. Senza l'estratto erano verdi tutti tranne tre,
    perché le firme vecchie col default accettano le chiamate nuove: `riga-completa` (l'esclusione dichiarata),
    `test-preventivo-stati-dal-vocabolario-v1` (si interrompeva) e `test-sorgente-commenti-al-presente-v1` (2
    rossi), per le firme testuali;
  * i presidi trasversali (`comment-al-presente`, `corpo-funzione-senza-commenti`, `riferimenti-morti`,
    `bersagli-non-dichiarati`, `presidi-codici-corpo-leggibile`, i due dei codici d'errore, `definer-senza-public`,
    `punti-canale-campo`) sono verdi prima e dopo. `test-sec-functions-owner-riservato-v1` ha 5 rossi identici prima
    e dopo: gira come app con una connessione vera, e la prova è da owner. Riguarda le DEFINER riservate, non
    queste quattro;
  * guardrail verdi: `forme_changeset`, `comment_al_presente`, `run_on_change`, `sql_letterali`,
    `pgtap_testo_catalogo`, `pgtap_preambolo`.
* **Doc.** Le pagine `manual/` delle due revisioni e di `fn_approva_commessa_attivita` sono riscritte: firma, niente
  riga `p_user`, chi scrive la riga, esempi. In `fn_approva` anche il «tipico chiamante», che nominava un handler
  del vecchio push. Il §5f di linee-guida-sql ha la regola dei tre passi. Guide (`guide_coinvolte.py` sui file
  cambiati): nessuna guida né nota di dominio nomina `p_user`. `gestione-commesse`, `gestione-preventivi`,
  `gestione-offerte-commerciali`, `audit-e-tracciabilita` e `contratto-guc-app` sono **coerenti**: descrivono il
  trigger di audit che scrive l'operatore.
* ✅ Corretta su richiesta di Tid (2026-12-01) la pagina `manual/` di `vendite.fn_cambia_stato_preventivo`. Era ferma
  ad aprile, e la funzione ha perso `p_user` già il 2026-10-25 (`20261025-42`, firma `(p_preventivo_id, p_stato)`).
  Firma, parametri ed esempi descrivevano ancora tre argomenti. La pagina è riscritta dal corpo vivo e dal COMMENT:
  * il verbo controlla perimetro e permesso e scrive lo stato dalla porta;
  * matrice, emissione, prezzi e annullabilità li giudicano i guard della tabella;
  * i codici d'errore sono quelli del verbo.

### 5.8 Revisione critica del piano — 2026-11-27

Riletto il piano sul corpo di `script.trgfn_storico_generic`, `dbops.fn_run_automations_storico`,
`fn_run_automations_storico_provision`, `fn_ensure_storico_table` e `fn_storico_arma_scope` (doc auto-generata) e sulla
regola `STORICO` di `dbops.automation_rules_tbl`. Le decisioni D-S-1 … D-S-13 reggono; i punti sotto sono difetti o
buchi del **piano dei giri**, e R-1 … R-4 vanno decisi prima del via del giro 1.

* **R-1 — Il giro 2 si rompe da solo.** `fn_run_automations_storico` monta il trigger su ogni madre che ha la
  **gemella** in `storico` (`has_sto`), non su quelle che hanno `storicizza`: la colonna la guarda solo il
  provisioning della shadow. Il giro 2 toglie la colonna e lascia la shadow («lo storico sopravvive alla fonte»), quindi
  il `ci_apply` successivo rimonta il trigger, e il trigger muore sulla prima riga (`NEW.storicizza` non esiste, fuori
  da ogni blocco `EXCEPTION`): ogni UPDATE della madre si ferma. Oggi la classe ha già **due marcatori** che possono
  divergere (la colonna per la shadow, la shadow per il trigger). Proposta: un marcatore solo, letto dalle due
  automazioni e dal trigger. Il candidato è il registro `config.storico_set_storicizza`, che esiste già e oggi serve
  solo al reset «one-shot» che D-S-3 ritira: «la madre è storicizzata» = «è nel registro», con una classe (C/E) per
  riga.
* **R-2 — La colonna che non si legge più tace.** Al giro 1 `storicizza` resta ma il suo valore non conta: un
  `UPDATE … SET storicizza = false` dell'app passa e non fa niente, e il §5.7 lo ammette («il DB non lo dice»). Il
  limite di D-S-1 chiede il contrario: il DB **rifiuta** la scrittura sbagliata. Strade: (a) un `CHECK (storicizza)`
  sulle madri, che fa rompere subito chi la scrive (le rotture del BE sono ammesse); (b) con R-1, la colonna si
  **toglie** da tutte le madri e la classe sta nel registro. La (b) chiude anche D-S-2 senza eccezioni: nessuna madre
  ha più la colonna.
* **R-3 — L'ordine dei giri apre una finestra.** Il giro 1 toglie il reset e smette di leggere il flag; le tabelle N
  (giro 2) ed E (giro 3) restano col trigger. Fra i due giri, le 17 madri che oggi hanno DEFAULT `false` (fra cui
  `vendite.fatture_righe` e `magazzino.movimenti`) passano da «una versione, poi silenzio» a una versione per ogni
  UPDATE, e le righe ricalcolate dalla pipeline dei lotti scrivono versioni a ogni giro. Proposta: il giro 1 fa il
  trigger DEFINER e i privilegi, e la lettura del flag si toglie **insieme** al giro 2, o dopo, che stacca il trigger
  dalle N. Il giro 3 (E) va prima di togliere la lettura del flag sulle righe dei documenti.
* **R-4 — Le policy di scrittura delle shadow.** `fn_storico_arma_scope` crea su ogni shadow protetta
  `rls_sto_<tab>_trg_ins` e `_trg_upd` con `true`, «perché la shadow la scrive il trigger», cioè l'app. Con D-S-6 le
  scrive il proprietario, che non passa dalla RLS (non c'è `FORCE`): le due policy restano lì senza servire a niente.
  La funzione è «forward-only, non disarma mai», quindi le rimette a ogni convergenza. Il piano non le nomina: vanno
  nel giro 1, nella funzione e sulle shadow esistenti.
* **R-5 — La classe E non dice su quale stato decide.** Il §5.3 non dice se conta lo stato di `OLD` o di `NEW`, e
  i due casi diversi sono tre: l'emissione (OLD in bozza, NEW emesso: nessuna versione, la prima arriva alla modifica
  successiva), il ritorno in bozza (un annullo dell'emissione, OLD emesso: deve lasciare la versione), il `DELETE` di
  un documento emesso. Le righe «risalgono al padre»: nel `DELETE` in cascata la testata può non esserci più, e serve
  un ripiego dichiarato, come quello che `fn_storico_risolvi_scope` ha già per lo scope.
* **R-6 — Le colonne di processo cambiano il significato della versione** (D-S-11). Una versione dice «la riga era
  così da `valid_from` a `valid_to`». Se il trigger salta gli UPDATE di sole colonne di processo, quelle colonne nello
  snapshot valgono al momento in cui la versione è stata scritta, non per tutto l'intervallo. Lo deve dire la nota
  `_tabelle-storico`, e il giro 4 decide se le colonne di processo si tolgono dallo snapshot. Nello stesso punto: un
  UPDATE che non cambia niente oggi lascia una versione. Il confronto OLD/NEW del giro 4 lo copre, se lo si dichiara.
* ⚠️ **Premessa sbagliata, scoperta il 2026-12-01 preparando i brief nuovi.** Ogni shadow ha il trigger
  `dbops.trgfn_tx_id_managed` (114 su 114, catalogo di dbdev), e le versioni portano il `tx_id`: per esempio le
  1.317 versioni di `storico.soggetti` degli ultimi 30 giorni lo hanno tutte. La guida `storicizzazione-tabelle` lo
  diceva già; la nota `_tabelle-storico`, corretta male nel giro 1, diceva il contrario ed è corretta il 2026-12-01.
  La decisione di Tid «il `tx_id` si scrive» è **già vera**, e non c'è lavoro.
  **R-7 — `tx_id` della shadow non lo scrive nessuno.** La colonna nasce in ogni shadow (`fn_ensure_storico_table`),
  e nessuno dei due `INSERT` del trigger la valorizza. D-S-1 dice che la storia di un dato di lavoro è il lotto
  («stato, `tx_id`, log della pipeline»). Il giro 1 riscrive proprio quegli `INSERT`: o le versioni portano il
  `tx_id`, o la colonna si dichiara inutilizzata. Lo decide Tid, ed è facoltativo.
* **R-8 — Il giro 2 tocca un oggetto di un'altra sessione.** `config.utilities_tipi_ruolo` (N per D-S-12) ha
  modifiche non committate di `brief-db-utility-gestite-dall-emittente` (CSV, guard, pgTAP, 2026-11-27). Il giro 2
  parte dopo il suo commit.
* **R-9 — La sospensione del trigger da un job.** D-S-4 ammette i job notturni del proprietario fra chi sospende il
  trigger. Il modo di `20261123-38` è un `ALTER TABLE … DISABLE TRIGGER`, cioè DDL con lucchetto esclusivo sulla madre
  per tutta la transazione: va bene in un migrate, su una tabella viva blocca l'app. Il giro 1 lo scrive nella guida
  come vincolo di D-S-4, o dice un'altra forma.
* ⚠️ Superato il 2026-11-29: ~~guida indietro, `.codex/PROJECT_CONTEXT.md` dice ancora di `storico` «nessuna
  decisione presa» e «resta senza decisione»~~. Riletto: le due righe parlano dell'**app Django** `backend/apps/storico/`
  (lo scheletro di 13 file), non dello schema DB, e per quella resta vero. Non si tocca.

**Decise da Tid il 2026-11-29:**

* **R-1 ✅** Un solo marcatore della classe: il registro `config.storico_set_storicizza`, letto dal provisioning della
  shadow, dal montaggio del trigger e dal trigger. Il registro diventa un **seed dichiarato** (il CSV, con la
  classe C/E per riga) e la sync che oggi lo riempie dal DEFAULT della colonna si ritira: una tabella è storicizzata
  perché qualcuno l'ha scritto, non perché la colonna ha un certo default. L'automazione converge nei due sensi:
  monta il trigger sulle registrate e lo **smonta** dalle altre (§11.5: lo fa l'automazione, non un changeSet).
* **R-2 ✅ strada b.** La colonna `storicizza` si toglie da **tutte** le madri; D-S-2 vale senza eccezioni.
* **R-3 ✅ come proposta (Tid, 2026-11-29)**; riportata in §5.1 e §5.2. Con R-2 la «lettura del flag» non si spegne più da sola: sparisce con la
  colonna. La finestra si chiude facendo nello **stesso giro** le tre cose che oggi stanno in giri diversi: il
  registro diventa la fonte, le N ne escono (e perdono il trigger), la colonna si toglie. I giri diventano:
  * **giro 1 — i privilegi, senza cambiare comportamento:** trigger DEFINER, `user_insert`/`ruolo_sessione`
    (D-S-7), `storico` in sola lettura per l'app, ritiro di `fn_grant_storico_shadows`. Il trigger legge ancora il
    flag e fa ancora il reset: nessuna tabella cambia classe;
  * **giro 2 — il registro decide:** il CSV del registro con le classi del §6 (le C che oggi hanno DEFAULT `false`
    entrano, le N non ci sono), le automazioni lo leggono, il trigger non guarda più colonna né reset, la colonna si
    toglie dalle madri. Le E, fino al giro 3, restano trattate come C: è il comportamento di oggi, nessuna regressione;
  * giro 3 (E), giro 4 (colonne di processo), giro 5 (le tabelle del pannello) come prima; T-1 resta un pezzo a sé.
  Cosa porta in più togliere la colonna, da censire nel giro 2: i seed di `80_data` che la portano (29 CSV,
  2026-11-29), le funzioni vive che la nominano (corpo: `prosrc`, non solo `pg_depend`), le viste che la
  espongono. Lato BE: un modello Django che dichiara il campo **si rompe su ogni lettura** quando la colonna sparisce,
  quindi il BE toglie il campo **prima** del changeSet (richiesta del §5.7, «censisci i modelli e le scritture che
  portano `storicizza`»).
* **R-4 ✅ si fa, nel giro 1 (Tid, 2026-11-29)**, dopo il chiarimento: non riguarda righe ma le due policy di
  scrittura delle shadow, oggetti di schema.
* La colonna dell'emittente nello storico (domanda di Tid, 2026-11-29): c'è già, `scope_emittente_fiscale_id`,
  congelata alla scrittura (con `origine_schema`), con RLS e indice; NULL sulle madri `NESSUNO`. Nessun lavoro.

**Stato dei punti non decisi, riletto il 2026-12-01:** ⚠️ superato lo stesso giorno dalle decisioni di Tid più sotto (R-5, R-6, R-7 decise).

* **R-5 è aperta, e va decisa prima del via del giro 3.** Il §5.3 dice ancora soltanto «la prima versione si scrive
  alla prima modifica dopo l'emissione». Mancano il ritorno in bozza, il `DELETE` di un emesso e il ripiego delle
  righe quando la testata non c'è più.
* **R-6 è aperta, e va decisa nel giro 4**: le colonne di processo restano nello snapshot o ne escono, e un UPDATE
  che non cambia niente lascia o no una versione.
* **R-7 resta facoltativa**: la nota `_tabelle-storico` dichiara già che il trigger non scrive `tx_id` (giro 1).
* **R-9 è fatta nel giro 1**: il vincolo del lucchetto sta nella guida `storicizzazione-tabelle` (§ sulla
  sospensione del trigger).

**R-5 e R-6 — analisi e proposte, 2026-12-01** (catalogo di dbdev, sola lettura). Sono proposte: decide Tid.

*Come scrive oggi il trigger* (`script.trgfn_storico_generic`, corpo vivo). All'`INSERT` non scrive niente. Al primo
`UPDATE` salva `OLD` come versione «da sempre» (`valid_from` 1950-01-01, operazione 1) e apre `NEW` (operazione 2,
`valid_to` NULL). Agli `UPDATE` successivi chiude la versione aperta e apre la nuova. Al `DELETE` chiude e apre
`OLD` con operazione 3. Scrive una versione a **ogni** `UPDATE`, anche quando non cambia niente.

*Che cosa c'è già per la classe E* (struttura, 2026-12-01):
* il registro «tabella → colonna di stato → vocabolario» che il §5.3 voleva costruire **esiste**: è
  `script.fn_doc_stato_modello` (il BB del modello del documento). Copre le testate di `vendite`: preventivi,
  offerte, contratti, ordini, DDT, resi, commesse, fatture, lotti, versioni di listino;
* tutti i suoi vocabolari hanno già la colonna **`iniziale`**, la bozza. «Il documento è emesso» si può dire
  «lo stato non è quello iniziale», senza un attributo nuovo;
* delle 25 tabelle in classe E, restano **fuori** dal BB:
  * `acquisti.ordini` e `acquisti.ddt`, che hanno i vocabolari di `vendite`, con `iniziale`;
  * `magazzino.inventari`, `rettifiche` e `trasferimenti`, e `documenti.template_documenti_versioni`, che hanno lo
    stato in un `varchar`, senza vocabolario;
  * `shop.ricevute`, che non ha uno stato: nasce emessa, quindi la sua classe è da rileggere (C?);
* la fattura: `DRAFT` è `iniziale`, poi `EMESSA`. Il fiscale si congela da `INVIATA` (`congela_fiscale`). Da
  decidere se lo storico parte dall'emissione o dal congelamento: dipende da che cosa la pipeline riscrive su una
  fattura `EMESSA` di un lotto non definitivo.

*Proposta R-5* (giro 3). Il trigger guarda **`OLD` e `NEW`**: si scrive se **almeno uno dei due è emesso**.
* **Bozza → emesso**: si apre la prima versione con `NEW`, `valid_from` = il momento dell'emissione. La bozza non si
  salva. Meglio di «alla prima modifica dopo», che salverebbe la versione emessa con `valid_from` 1950.
* **Emesso → bozza**, dove il modello lo ammette: si chiude la versione aperta e non se ne apre una nuova. La storia
  ha un buco, che è il tempo passato in bozza; la riemissione apre una versione nuova.
* **Bozza → bozza**: niente.
* **`DELETE` di un emesso**: si scrive come in classe C (operazione 3). Oggi lo ferma il guard «si cancella solo in
  bozza», ma la regola non si appoggia al guard.
* **Le righe** seguono la testata, risalendo al padre. Nel `DELETE` in cascata la testata non c'è più. Il ripiego
  proposto è **si scrive**: una versione in più costa meno di una prova persa. Da pesare il rumore che fa la
  cancellazione di una bozza con le sue righe; l'alternativa è un'informazione che la riga porta da sé.

*Proposta R-6* (giro 4). **Un solo meccanismo: «le colonne che non fanno versione».** Il trigger confronta `OLD` e
`NEW` senza quelle colonne, e se sono uguali non scrive. Le colonne sono di due tipi:
* quelle di **audit**, che dice la struttura: `data_update`, `user_update`, `tx_id`. Così un `UPDATE` che non cambia
  niente non lascia più una versione;
* quelle **di processo**, scritte nel registro di D-S-11.

Lo **snapshot resta la riga intera**. Le colonne di processo valgono al momento in cui la versione è scritta, non per
tutto l'intervallo, e lo dichiara la nota `_tabelle-storico`. Toglierle dallo snapshot perde l'informazione e
cambia la forma che leggono `fn_get_snapshot_as_of` e i lettori.

*Proposta sulla forma del lavoro.* Questo brief ha raggiunto il suo scopo: lo storico non è più scrivibile dall'app
(giro 1), la classe la decide il registro (giro 2), `p_user` è uscito (9d). Si chiude dopo `/verifica-db` e la PR
del 9d. I giri che restano vanno in brief nuovi, «aperti, non iniziati», come vuole la regola del debito residuo:
* **lo storico dei documenti dall'emissione** (giro 3, R-5). È un tema che tocca tutte le famiglie di documenti,
  quindi vuole l'ok di Tid (`AGENTS.md`). Poggia su un pezzo comune che c'è già, `fn_doc_stato_modello`, che però va
  esteso ad acquisti, magazzino e template. Ha una richiesta al BE: chi legge lo storico di una bozza;
* **lo storico continuo: che cosa fa una versione, e chi entra** (giri 4 e 5, R-6): le colonne che non fanno
  versione, e le 55 tabelle del pannello.

R-7 (il `tx_id` delle versioni) va nel secondo brief come punto facoltativo, oppure si scarta.

✅ **Deciso da Tid il 2026-12-01**: questo brief si chiude dopo `/verifica-db` e la PR del 9d, e i giri che restano
vanno nei due brief nuovi sopra. R-5, R-6 e R-7 restano aperte: Tid ha chiesto una spiegazione semplice.

✅ **Decise da Tid il 2026-12-01**, dopo la spiegazione semplice:
* **R-5 come proposta**: si scrive se `OLD` o `NEW` è emesso. Le righe che non trovano più la testata (cancellazione
  in cascata) **si scrivono**: nel dubbio si conserva la prova.
* **R-7: il `tx_id` si scrive** sulle versioni. ⚠️ Si scrive già, da `trgfn_tx_id_managed` su ogni shadow: la premessa di R-7 era sbagliata (vedi R-7 sopra), nessun lavoro.
* **R-6, la prima parte**: niente versione se la riga non è cambiata. ⚠️ Tid scarta la lista **configurata** dei
  campi che non contano («la configurazione diventerebbe troppo complicata»), e osserva che `user_update` e
  `data_update` cambiano sempre e non devono contare. Il fatto di struttura che risponde (2026-12-01): le colonne
  tecniche sono le stesse su ogni tabella, e il codice le conosce già. `script.trgfn_righe_guard_esclusione_immutabile`
  e `script.fn_doc_lock_regola` hanno entrambe la costante `data_update`, `user_update`, `tx_id`. Per il trigger dello
  storico basta questa costante, non un registro: sarebbe la **terza copia**, e per la regola del 2 si estrae in un
  BB letto da tutte e tre.
* ✅ **Confermato da Tid il 2026-12-01: D-S-11 b è revocata**, e niente registro delle colonne di processo. Il
  contatore del plafond (`soggetti_titoli_iva`) e lo stato di fatturazione di `commesse_attivita` lasciano una
  versione a ogni scrittura del processo, come oggi: è la strada **a** di D-S-11. R-6 si riduce a «niente versione se
  la riga non cambia, a parte le colonne tecniche». Senza colonne di processo cade anche la domanda sullo snapshot:
  la versione è la riga intera, e vale per tutto il suo intervallo.

## 6. Il censimento delle tabelle storicizzate — 2026-11-27

Letto sul catalogo di dbdev, in sola lettura: le madri che portano il trigger `trgfn_storico_generic`, il default di
`storicizza`, la riga nel registro, i privilegi diretti dell'app sulla madre, le funzioni che la scrivono (ricerca
sul corpo, `I:` INVOKER, `D:` DEFINER: trova l'SQL statico, non quello dinamico, ed è un punto di partenza, non un
elenco chiuso). È struttura, non popolazione: la classe la dà D-S-1 sul significato del dato.

**Fatti di struttura emersi:**

* 119 madri, 116 shadow. Cinque shadow sono condivise da due madri omonime (`acquisti`/`vendite`: `ddt`,
  `ddt_righe`, `ordini`, `ordini_righe`, `ordini_righe_fulfillment`); il commento del trigger dice «sei».
* ⚠️ Corretto il 2026-11-27: `storico.comune_trasformazioni` e `storico.stradario_trasformazioni` non sono shadow
  rimaste senza madre, sono i **registri delle fusioni** di comuni e vie, scritti da `dbops.fn_admin_merge_comune` e
  `fn_admin_merge_stradario`. Le shadow vere sono quindi 114 su 116 tabelle dello schema.
* Le madri con DEFAULT `false` (classe «a richiesta», da ritirare con D-S-2) sono 17: `config.comuni`,
  `forme_giuridiche`, `stati_pdp`, `tipi_ruoli_nature_ammesse`, `tipi_ruolo_tipi_indirizzo`,
  `tipi_soggetto_dettaglio_tipi_indirizzo`, `utilities_tipi_ruolo`; `magazzino.assets`, `causali`, `eventi_assets`,
  `movimenti`, `movimenti_attesi`; `pratiche.sospensioni`; `vendite.fatture_atti`, `fatture_indirizzi`,
  `fatture_riepiloghi_iva`, `fatture_righe`. Tutte le altre hanno DEFAULT `true` e sono nel registro.
* L'app scrive direttamente (`INSERT`/`UPDATE`/`DELETE`) su quasi tutte le madri; non ce l'ha su `dati_societari`,
  i profili e i legami d'accesso, gli override, `user_emittenti_fiscali` e tutto `magazzino`, dove scrivono solo i
  verbi DEFINER; su `identita_digitali` ha il solo `INSERT`.
* Il criterio di D-S-1 ha già un precedente scritto: il commento di `vendite.fatture_atti` («si rifà a ogni
  rigenerazione del lotto e si congela con la fattura, quindi la sua storia sarebbe rumore»).
* All'opposto, molte tabelle del pannello (`config.tabelle_gestibili`) sono dati decisi **senza** storico:
  `termini_pagamento`, `modalita_pagamento`, `valute`, `utilities`, gli `stati_doc_*`, i `tipi_*`, e altre. Il
  censimento le vede solo da qui: non hanno la colonna (D-S-13).

**Le classi proposte.** C = continuo; E = continuo dall'emissione (la bozza è lavoro, D-S-5 e D-S-10);
N = nessuno, la colonna si toglie (D-S-2); ⚠️ = dipende da una decisione aperta.

| Schema | C — continuo | E — dall'emissione | N — nessuno |
| --- | --- | --- | --- |
| `anagrafiche` | 23 madri su 24 (soggetti, clienti, fornitori, indirizzi, civici, conti, billing account, emittenti, PDP, PSP, reseller, risorse umane, vettori, catasto, dati societari, vesti, titoli IVA e ambiti); `soggetti_titoli_iva`, con il contatore del plafond fra le colonne di processo (D-S-11) | — | `soggetti_titoli_iva_movimenti`: un registro, l'annullo diventa uno storno (T-1) |
| `catalogo` | `articoli`, `articoli_componenti`, `articoli_uom_operativa` | — | — |
| `config` | parametri e override, IVA (`iva`, `_assoggettamenti`, `_natura`, `_stati`), listini tipologie, `note_stili`, `scope_policy`, `stradario`, profili, legami e override d'accesso, emittenti dell'utente; dal pannello `forme_giuridiche`, `stati_pdp` (oggi `false`) | — | i cataloghi solo di seed (`comuni`, le tre matrici `tipi_*`, `utilities_tipi_ruolo`: D-S-12) |
| `dbops` | `processi_accensione` | — | — |
| `documenti` | `template_asset`, `template_documenti` | `template_documenti_versioni` (dalla pubblicazione) | — |
| `magazzino` | `lotti`, `magazzini`, `assets`, `causali` (le ultime due oggi `false`) | `inventari`, `rettifiche`, `trasferimenti` con le righe (dalla postatura) | `movimenti`, `eventi_assets` (registri), `movimenti_attesi` (i blocchi, lavoro) |
| `pagamenti` | `sepa_mandati` | — | — |
| `pratiche` | definizioni (`template_flussi`, `regole_generazione`, `competenze_flussi`, `tipi_prestazione`), istanze (`pratiche`, `flussi`), note, `pratiche_sorgenti`, `sospensioni` (oggi `false`) | — | — |
| `shop` | — | `ricevute` | — |
| `vendite` | `articolo_regole_fatturazione`, `registri_fatturazione`, `commesse`, `commesse_sorgenti`, `attivita_consumi`, `fatturazione_lotti` (è la traccia del processo), `commesse_attivita` con lo stato di fatturazione fra le colonne di processo (D-S-11) | `fatture`, `fatture_scadenze` (D-S-5); `preventivi`, `ordini`, `ordini_righe`, `ddt`, `ddt_righe`, `ddt_righe_prelievi`, `resi`, `resi_righe`, `resi_righe_accrediti`, `resi_righe_rientri`, `resi_righe_rinunce` (D-S-10) | `attivita_fatturabili` (nasce dalla commessa, la consuma il lotto), `fatturazione_lotti_fatture`, `fatturazione_lotti_gruppi`, `fatturazione_lotti_esiti` (lavoro e registro del lotto), `fatture_righe`, `fatture_atti`, `fatture_indirizzi`, `fatture_riepiloghi_iva` (calcolate, congelate con la fattura), `ordini_righe_fulfillment`, `resi_righe_riconsegne` (derivate dai DDT) |
| `acquisti` | — | `ordini`, `ordini_righe`, `ddt`, `ddt_righe` (D-S-10) | `ordini_righe_fulfillment` |

**I punti della rilettura (Tid).** ✅ Riletti il 2026-11-27: T-1 **N**, gli altri come proposti. Le classi della tabella sono una proposta del team DB, fatta dal nome, dalla
struttura e dalle funzioni che scrivono: questi sono i punti dove la proposta è meno sicura.

* **T-1** `anagrafiche.soggetti_titoli_iva_movimenti`: N se è un registro (l'annullo diventa una riga nuova), C se
  l'annullo resta un `UPDATE` della riga. ✅ **N** (Tid, 2026-11-27): l'annullo diventa uno storno (§5.2). ⚠️ Corretto
  il 2026-11-30 (§5.7.2): lo storno c'era già dal 2026-08-30, e il registro rifiuta ogni `UPDATE`. N resta.
* **T-2** `vendite.attivita_consumi` in C: i consumi li correggono le persone, o arrivano solo da un import?
* **T-3** `vendite.attivita_fatturabili` in N: nasce dalla commessa, la consuma il lotto.
* **T-4** `vendite.fatturazione_lotti` in C (la traccia del processo), con `_fatture`, `_gruppi`, `_esiti` in N.
* **T-5** le righe del reso: `resi_righe_accrediti`, `_rientri`, `_rinunce` in E (le decide chi conferma il reso),
  `resi_righe_riconsegne` in N (deriva dal DDT di riconsegna); `ddt_righe_prelievi` in E con il DDT;
  `ordini_righe_fulfillment` in N (deriva dai DDT).
* **T-6** `pratiche.pratiche` e `pratiche.flussi` in C: un'istanza di workflow non ha una bozza, e i cambi di stato
  sono fatti, anche quando li fa un trigger. `pratiche.sospensioni` in C (oggi DEFAULT `false`).
* **T-7** `magazzino.assets` in C (oggi DEFAULT `false`), `eventi_assets` in N (è il registro degli eventi).
* **T-8** `config.comuni` in N: è un catalogo di seed e ha già il suo modello nel tempo (le trasformazioni dei comuni).
* **T-9** `shop.ricevute` in E: se una ricevuta nasce già emessa, E coincide con C.
* **T-10** `config.utilities_tipi_ruolo` in N: è di seed per D-U-10 di
  `brief-db-utility-gestite-dall-emittente` (brief vicino, stessi oggetti).

**Le decisioni che il censimento apre (Tid):**

* **D-S-10 — «Dall'emissione» vale per tutti i documenti, non solo per quelli dei lotti.** ✅ Deciso da Tid il
  2026-11-27, come proposto. La bozza di un ordine,
  di un DDT, di un reso, di un inventario è lavoro come la bozza di una fattura: le righe si correggono, i totali si
  ricalcolano. Proposta: **sì**. Lo storico parte quando il documento esce dalla bozza; la condizione la dà lo stato
  del documento (un attributo dello stato nel vocabolario, non un elenco di codici nel trigger). Il preventivo ha già
  le sue revisioni (`fn_crea_revisione_preventivo`): il censimento non le tocca. Le righe ⚠️ di D-S-10 nella
  tabella sopra passano in E.
* ⚠️ **Revocata da Tid il 2026-12-01 (§5.8, R-6): si torna alla strada a, nessun registro delle colonne di processo.**
  **D-S-11 — Le colonne scritte da un processo su una riga decisa.** ~~✅ Deciso da Tid il 2026-11-27: strada **b**.~~ `commesse_attivita` (lo stato di
  fatturazione, scritto da emissione e liberazione del lotto), `soggetti_titoli_iva` (l'accumulatore del plafond):
  oggi ogni scrittura del processo lascia una versione della riga. (a) va bene così; (b) un registro delle colonne di
  processo, e il trigger non scrive la versione quando cambiano solo quelle. Proposta: **b**, sulla forma dei
  registri di `automazione-db` («si scrive nei registri ciò che la struttura non dice»). Nello stesso punto:
  `soggetti_titoli_iva_movimenti` è un registro (N) se l'annullo diventa una riga nuova, C se resta un `UPDATE`.
* **D-S-12 — I cataloghi di seed.** ✅ Deciso da Tid il 2026-11-27, come proposto. Un catalogo che cambia solo con una migrazione ha la storia nel repository (il
  CSV e i suoi commit): N. Uno che l'utente modifica dal pannello è un dato deciso: C. Proposta: questa regola, e la
  stessa vale per le tabelle che nasceranno.
* **D-S-13 — Il censimento al contrario.** ✅ Deciso da Tid il 2026-11-27, come proposto: le 55 tabelle del
  pannello senza storico entrano in questo brief (C), le 8 senza `user_update` prendono prima le colonne di audit. Le tabelle di dati decisi che oggi **non** hanno storico (le tabelle del
  pannello sopra, e quelle di altri domini). Proposta: in questo brief le tabelle del pannello, che hanno già un
  elenco (`config.tabelle_gestibili`); le altre si guardano dominio per dominio quando un cantiere le tocca.

  Fatto di struttura (catalogo di dbdev, 2026-11-27): `config.tabelle_gestibili` ha 64 tabelle modificabili dal
  pannello (`pannello = true`); **55 non hanno `storicizza`**, 9 sì (`forme_giuridiche`, `iva`,
  `iva_assoggettamenti`, `iva_natura`, `note_stili`, `stati_pdp`, `magazzino.causali`, `pratiche.template_flussi`,
  `pratiche.tipi_prestazione`). Delle 55, **8 non hanno nemmeno `user_update`** (`config.categoria_accisa`,
  `classi_utenze`, `modalita_addebito_trasporto`, `stati_doc_fiscale`, `stati_doc_ordini`, `stati_sdi`,
  `tipi_utenze`, `vendite.stati_commessa`): una versione direbbe che cosa è cambiato, non chi. Le altre 31 righe del
  registro sono `pannello = false` (solo tendina): per D-S-12 sono N se cambiano solo con una migrazione. Fuori dal
  pannello, un esempio di dato deciso senza storico: `vendite.listini`.

## Piano

- [x] Quando partire (Tid): l'analisi parte il 2026-11-27
- [x] Il perimetro e il flag `storicizza`, D-S-1 … D-S-5 (Tid, 2026-11-27)
- [x] D-S-6 strada a, D-S-9 come proposta (Tid, 2026-11-27)
- [x] D-S-7: `user_insert` l'operatore, `ruolo_sessione` la porta (Tid, 2026-11-27, strada b)
- [x] D-S-8, si ritira `fn_grant_storico_shadows` (Tid, 2026-11-27)
- [x] Il censimento delle tabelle storicizzate, letto sulla struttura (§6, 2026-11-27)
- [x] D-S-10 e D-S-12 come proposte (Tid, 2026-11-27)
- [x] D-S-11 strada b (Tid, 2026-11-27)
- [x] D-S-13 come proposta (Tid, 2026-11-27)
- [x] La rilettura delle classi: T-1 N, le altre come proposte (Tid, 2026-11-27)
- [x] Il piano dei giri, con «Garanzie ritirate» e le richieste al BE/FE (§5, 2026-11-27)
- [x] La revisione critica del piano (§5.8, 2026-11-27)
- [x] R-1, R-2 strada b (Tid, 2026-11-29)
- [x] R-3, R-4 (Tid, 2026-11-29)
- [x] Il via del giro 1 (Tid, 2026-11-29)
- [x] Giro 1 scritto e provato sullo scratch (§5.1.1, 2026-11-29)
- [x] Giro 1 — apply, pgTAP col runner verdi, doc rigenerata (Tid, 2026-11-29)
- [x] Giro 1 — commit (2026-11-29)
- [x] Giro 1 — push e PR #309 (Tid, 2026-11-30)
- [x] Giro 1 — le richieste al BE/FE scritte (§5.7, 2026-11-29)
- [x] Le richieste del §5.7: l'esito del BE/FE (§5.7.1, PR #310, 2026-11-30)
- [x] La risposta del team DB alle due richieste nuove (§5.7.2, 2026-11-30)
- [x] D-S-14 e D-S-15 come proposte (Tid, 2026-11-30)
- [x] Il via del giro 2 (Tid, 2026-11-30)
- [x] Giro 2, blocco 2a — scritto e provato sullo scratch (§5.2.1, 2026-11-30)
- [x] Giro 2, blocco 2a — apply, `db-ci-apply`, pgTAP col runner verdi, doc rigenerata (Tid, 2026-11-30)
- [x] Giro 2, blocco 2a — commit (2026-11-30)
- [x] Giro 2, blocco 2a — push (Tid, 2026-11-30)
- [x] Giro 2, blocco 2a — PR #311 (Tid, 2026-11-30)
- [x] La richiesta di D-S-15 a al team BE/FE scritta, con l'elenco chiuso (§5.7.3, 2026-11-30)
- [x] 9c-1: `DEFAULT NULL` su `p_user` nelle due funzioni di revisione, scritto e provato (`20261129-15`, 2026-11-30)
- [x] 9c-1: apply, pgTAP col runner verdi, doc rigenerata (Tid), commit (2026-11-30)
- [x] Il BE/FE smette di passare `p_user`, a quattro funzioni (§5.7.4, `abe931bbf`, PR #313, 2026-11-30)
- [x] Il via del blocco 2b, range `20261129-01 …` (Tid, 2026-11-30)
- [x] Giro 2, blocco 2b — scritto e provato sullo scratch (§5.2.2, 2026-11-30)
- [x] Giro 2, blocco 2b — apply, pgTAP col runner verdi, doc rigenerata (Tid, 2026-11-30)
- [x] Giro 2, blocco 2b — commit (2026-11-30)
- [x] Blocchi 2a e 2b e passo 9c-1 — push e PR #311 (Tid, 2026-11-30)
- [x] 9d — analisi critica e piano (§5.7.5, 2026-12-01)
- [x] 9d — il via, e la frase del §5f (Tid, 2026-12-01)
- [x] 9d — `p_user` dalle **quattro** firme e dai corpi, pgTAP, pagine `manual/`: scritto e provato sullo scratch (`20261129-30`, §5.7.5, 2026-12-01)
- [x] 9d — apply su dbdev, pgTAP col runner verdi, doc rigenerata (Tid, 2026-12-01)
- [x] 9d — commit `75831332e` (2026-12-01, su richiesta di Tid, prima di `/verifica-db`)
- [x] 9d — `/verifica-db` sul commit; push e PR #316, in `Tito-dev` (Tid, 2026-12-01)
- [x] La suite pgTAP intera, prima di archiviare (Tid, 2026-12-01)
  - ✍️ 2026-12-01, rosso trovato dalla suite: `magazzino/test-movimenti-attesi-forma-v1`, test 2, voleva il trigger dello storico su `movimenti_attesi`, che il giro 2 ha tolto (classe N). Il test è riscritto: nove generati e **nessun** trigger dello storico, così presidia la classe. Verde con `testpgtap.sh` (15/15)
- [x] R-5, R-6 (D-S-11 b revocata) e R-7 (Tid, 2026-12-01, §5.8)
- [x] La chiusura: questo brief si chiude dopo la PR del 9d, i giri che restano in due brief nuovi (Tid, 2026-12-01)
- [x] I due brief nuovi, «aperti, non iniziati», con le decisioni prese (2026-12-01): `brief-db-storico-documenti-dall-emissione`, `brief-db-storico-continuo-versioni-e-tabelle`
- [x] Questo brief in `work-done/2026/`, dopo la suite pgTAP (2026-12-01)
- [x] Giro 3 — la classe E (§5.3): passato a `brief-db-storico-documenti-dall-emissione` (2026-12-01)
- [x] Giri 4 e 5 — niente versione se la riga non cambia, le 55 tabelle del pannello (§5.4, §5.5): passati a `brief-db-storico-continuo-versioni-e-tabelle` (2026-12-01)

## Registro

| Data | Chi | Che cosa |
| --- | --- | --- |
| 2026-11-27 | DB | Brief aperto, non iniziato, da D-AL **a** (Tid) del giro 10-quater di `brief-db-porte-aperte-dalla-sola-guc` |
| 2026-11-27 | DB + Tid | Analisi avviata: struttura letta (§2), limite del modello (§1), D-S-1 … D-S-5 decise (§4.1), aperte D-S-6 … D-S-9 |
| 2026-11-27 | DB + Tid | D-S-6 **a** e D-S-9 decise; D-S-7 corretta su osservazione di Tid e riverificata su dbdev (utente corrente = di norma utente di connessione), proposta `session_user`; D-S-8 da rivedere |
| 2026-11-27 | DB + Tid | D-S-7 decisa (`session_user`); D-S-8 riformulata: i ruoli batch non esistono più, sulle shadow scrivono solo app e proprietario; proposta: si ritira `fn_grant_storico_shadows`, `storico` in sola lettura per l'app |
| 2026-11-27 | DB + Tid | D-S-8 decisa: si ritira `fn_grant_storico_shadows`, `storico` in sola lettura per l'app. Parte il censimento |
| 2026-11-27 | DB | Censimento delle 119 madri storicizzate (§6): classi proposte, aperte D-S-10 … D-S-13 |
| 2026-11-27 | DB + Tid | D-S-10 e D-S-12 decise come proposte; D-S-11 da rispiegare |
| 2026-11-27 | DB + Tid | D-S-11 decisa: strada b, il registro delle colonne di processo |
| 2026-11-27 | DB + Tid | D-S-13 decisa: le 55 tabelle del pannello prendono lo storico; tabella delle classi aggiornata con D-S-10 … D-S-13 |
| 2026-11-27 | DB + Tid | Classi rilette (T-1 N); corretto il §6 sui due registri delle fusioni; scritto il piano dei giri (§5) con «Garanzie ritirate» e le richieste al BE/FE |
| 2026-11-27 | DB + Tid | D-S-7 rivista (strada b): `user_insert` della shadow = l'operatore come nella madre, `ruolo_sessione` nuova = `session_user`; la regola dell'operatore diventa un BB usato anche dall'audit |
| 2026-11-27 | DB | Revisione critica del piano sul corpo di trigger e automazioni (§5.8): R-1 … R-9; R-1 … R-4 da decidere prima del via del giro 1 |
| 2026-11-29 | DB + Tid | R-1 deciso (il registro unico marcatore, seed dichiarato); R-2 strada b (via `storicizza` da tutte le madri); proposto il nuovo ordine dei giri (R-3); R-4 da chiarire |
| 2026-11-29 | DB + Tid | R-3 come proposta (giro 1 solo privilegi, giro 2 registro + ritiro colonna) e R-4 nel giro 1; §5.1, §5.2, §5.7 riscritti |
| 2026-11-29 | DB | Giro 1 scritto (`20261128-39 … -51`, loop, provisioning, pgTAP, doc) e provato sullo scratch; le copie della regola dell'operatore erano sette (regola del 2); guard sul proprietario della madre perché l'app ha CREATE su `django` |
| 2026-11-29 | DB + Tid | Giro 1 applicato da Tid: pgTAP verdi col runner, doc rigenerata; richieste al BE/FE pronte (§5.7). Resta il commit; il giro 2 aspetta l'esito del BE sul campo `storicizza` |
| 2026-11-29 | DB | Giro 1 committato (164 file, commit locale); restano push e PR |
| 2026-11-30 | DB + Tid | Il lettore mancato del giro 1: `test-storico-scope-policy-v1` montava come app il trigger riservato; i casi 30 e 31 passano in `test-storico-scope-madre-costruita-v1` (runner owner), verdi col runner (§5.1.1). Committato col giro T13 di brief-db-revisione-anagrafiche |
| 2026-11-30 | DB | Ripreso il brief: giro 1 e lavoro BE/FE in `Tito-dev` (PR #309, #310). Risposta alle due richieste del BE (§5.7.2): l'ottava copia è `user_conferma` di `fn_posta_contabile`, il resto è testo morto riscritto dal trigger di audit; T-1 era già costruito dal 2026-08-30, il §5.2 partiva da una premessa sbagliata. Aperte D-S-14, D-S-15 |
| 2026-11-30 | DB + Tid | D-S-14 e D-S-15 decise come proposte, via del giro 2. Blocco 2a scritto e provato (`20261128-60 … -72`, §5.2.1): registro unico marcatore con la classe, trigger e automazioni dal registro, ritiro di sync e apply, registro in sola lettura per l'app, righe di mappa delle N tolte, D-S-14. Il blocco 2b (la colonna) è §5.2.2 |
| 2026-11-30 | Tid | Blocco 2a applicato: migrate, `db-ci-apply`, pgTAP col runner verdi, doc rigenerata. Committato (83 file); restano push e PR, la richiesta di `p_user` al BE/FE e il via del 2b |
| 2026-11-30 | DB + Tid | Via del blocco 2b, range `20261129-01 …` (Tid). Scritto e provato (§5.2.2): censimento nelle tre sedi (119 madri, 22 viste, 2 funzioni sul tipo riga, 6 funzioni dal corpo, 106 pgTAP, 26 CSV), `-01 … -14`, pgTAP riscritti, regressione su 254 pgTAP senza rossi nuovi, guide e doc. Tolto il segnaposto `20261128-70`. `p_user` resta, il BE lo passa ancora |
| 2026-11-30 | Tid | Blocco 2b applicato: migrate su dbdev, pgTAP col runner verdi, doc rigenerata. Committato; restano push e PR, la richiesta di `p_user` al BE/FE e il via del giro 3 |
| 2026-11-30 | DB | La richiesta di `p_user` al BE/FE scritta nel §5.7.3, con l'elenco chiuso dei punti del BE (censiti su `origin/dev/backend-tid`): tre wrapper, due service, tre viste, due test, uno smoke. Corretto il «caso noto» del §5.2.1: non era `pratiche/api/views.py`, i chiamanti sono tutti in `vendite`. Le due funzioni di revisione hanno `p_user` senza default: prima del BE serve un passo DB (9c-1, `DEFAULT NULL`) |
| 2026-11-30 | DB + Tid | Via del passo 9c-1 (Tid). Scritto e provato `20261129-15`: `p_user DEFAULT NULL` nelle due funzioni di revisione, rollback con DROP e CREATE; pagine `manual/` allineate. Aspetta l'apply |
| 2026-11-30 | Tid | Passo 9c-1 applicato: migrate su dbdev, pgTAP col runner verdi, doc rigenerata. Committato con la richiesta del §5.7.3; restano push e PR, poi il BE/FE |
| 2026-12-01 | DB | Branch allineato (8c in `Tito-dev`, PR #313). Analisi critica e piano del 9d (§5.7.5): `p_user` è letto nei corpi (14 `COALESCE` nelle due revisioni, uno in `fn_approva`) e quelle assegnazioni escono con le colonne di audit, perché lo decide il trigger su tutte e 10 le tabelle; circa 25 pgTAP lo passano; COMMENT al presente; `fn_approva` a tipi nudi. Il §5f di linee-guida-sql («un parametro non si toglie»): proposta di una frase sui tre passi. Rilettura del piano: §5.5 superato in parte (la colonna non c'è più), R-5 e R-6 aperte, R-9 fatta nel giro 1. Piano a spunta allineato alle PR #311 e #313 |
| 2026-12-01 | DB + Tid | Via del 9d e della frase del §5f (Tid). Scritto e provato `20261129-30` (§5.7.5): quattro firme senza `p_user`, le colonne di audit fuori da 9 `INSERT` e un `SET`, COMMENT al presente; 39 chiamate in 26 pgTAP, due firme testuali, `_escluse` del presidio delle colonne copiate, due casi nuovi sull'operatore della sessione; 28 pgTAP e i presidi trasversali verdi sullo scratch; tre pagine `manual/` e il §5f. Corretti due fatti dell'analisi: 18 `COALESCE` (non 14), e la firma di `fn_approva` era già ancorata. Aspetta l'apply |
| 2026-12-01 | DB + Tid | Riscritta la pagina `manual/` di `fn_cambia_stato_preventivo` (firma a due argomenti dal `20261025-42`; regole e codici d'errore dal corpo vivo). Entra nel commit del 9d |
| 2026-12-01 | Tid | 9d applicato: migrate su dbdev, pgTAP col runner verdi, doc rigenerata; sul catalogo le quattro firme senza `p_user`. D-S-15 **a** chiusa. Restano `/verifica-db`, il commit, push e PR |
| 2026-12-01 | DB | 9d committato su richiesta di Tid (`75831332e`, 42 file: changeSet, 28 pgTAP, quattro pagine `manual/`, doc rigenerata, §5f, brief, PROJECT_CONTEXT); pre-commit e guardrail dei changeSet verdi a mano. Restano `/verifica-db`, push e PR |
| 2026-12-01 | DB | Analisi di R-5 e R-6 (§5.8): il registro della classe E c'è già (`script.fn_doc_stato_modello`, con `iniziale` in ogni vocabolario) ma copre solo `vendite`; proposte su emissione, ritorno in bozza, `DELETE` e righe (R-5), e sulle «colonne che non fanno versione» (R-6). Proposta: chiudere il brief dopo la PR del 9d, con i giri 3 e 4-5 in due brief nuovi |
| 2026-12-01 | Tid | Deciso: questo brief si chiude dopo `/verifica-db` e la PR del 9d; i giri 3 e 4-5 vanno in due brief nuovi. R-5, R-6, R-7 aperte |
| 2026-12-01 | Tid | R-5 decisa (le righe orfane si scrivono), R-7 decisa (il `tx_id` si scrive). R-6: niente versione se la riga non cambia, senza lista configurata; le colonne tecniche sono una costante del codice (già in due funzioni). Da confermare la revoca di D-S-11 b |
| 2026-12-01 | Tid | Confermata la revoca di D-S-11 b: nessun registro delle colonne di processo. R-6 = niente versione se la riga non cambia, a parte `data_update`, `user_update`, `tx_id`. Nessuna decisione aperta |
| 2026-12-01 | DB | Rilettura del brief su richiesta di Tid: corretti testata (R-7 decisa, cosa è da committare), riga 4 (D-S-11 b revocata), riga 9d-0 (i numeri), il blocco «Stato dei punti non decisi» e il §5.3 marcati superati, i giri 3-5 del piano rimandati ai due brief nuovi |
| 2026-12-01 | Tid | `/verifica-db` sul 9d fatta; push e PR #316, mergiata in `Tito-dev` (con `75831332e`, `01874b0d9` e le decisioni di R-5, R-6, R-7 in `22175895c`). Resta la chiusura: suite pgTAP intera, i due brief nuovi, l'archiviazione |
| 2026-12-01 | DB | R-7 partiva da una premessa sbagliata: le 114 shadow hanno `trgfn_tx_id_managed` e le versioni portano il `tx_id`. Corretta la nota `_tabelle-storico` (due frasi, scritte male nel giro 1). Il `tx_id` esce dal lavoro dei brief nuovi |
| 2026-12-01 | DB | Preparati i due brief nuovi, «aperti, non iniziati»: `brief-db-storico-documenti-dall-emissione` (giro 3, R-5; decisioni aperte D-E-0 … D-E-3) e `brief-db-storico-continuo-versioni-e-tabelle` (giri 4-5, R-6; decisione aperta D-C-0, il via e l'ordine). Resta l'archiviazione dopo la suite pgTAP |
| 2026-12-01 | DB + Tid | La suite pgTAP intera (Tid) trova un lettore mancato del giro 2: `magazzino/test-movimenti-attesi-forma-v1` voleva il trigger dello storico su una tabella in classe N. Il censimento del 2b cercava la colonna `storicizza` (106 pgTAP), non il nome del trigger. Test riscritto per presidiare l'assenza; verde 15/15. Va nel commit di chiusura |
| 2026-12-01 | DB + Tid | La suite pgTAP intera: oltre a `test-movimenti-attesi-forma-v1` (corretto qui), un rosso del T3 di `brief-db-revisione-anagrafiche`, il debito RLS del PDP estinto, corretto lì (§33.10, `20261129-46`, via di Tid). Nessun altro rosso. **Brief chiuso e archiviato** in `work-done/2026/` |
