## 📘 Documentazione Concettuale – Trigger function `script.trgfn_storico_generic`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.storico_set_storicizza](/dbzero/config/tabelle/storico_set_storicizza) — il registro: quali madri, e in che classe
>
> Approfondimento funzioni:
>
> * [dbops.fn_storico_emesso](/dbzero/dbops/funzioni/fn_storico_emesso) — per la classe E: il documento era emesso, o lo diventa
> * [dbops.fn_storico_segui_testata](/dbzero/dbops/funzioni/fn_storico_segui_testata) — per la classe E: le righe aprono e chiudono con la testata
> * [script.fn_nome_utente_di_sessione](/dbzero/script/funzioni/fn_nome_utente_di_sessione) — chi ha prodotto la versione, per nome
> * [dbops.fn_storico_risolvi_scope](/dbzero/dbops/funzioni/fn_storico_risolvi_scope) — l'emittente congelato nella versione
> * [dbops.fn_storico_arma_scope](/dbzero/dbops/funzioni/fn_storico_arma_scope) — la forma della shadow in cui scrive
> * [dbops.fn_run_automations_storico](/dbzero/dbops/funzioni/fn_run_automations_storico) — chi lo monta
> * [script.fn_is_proprietario_tabella](/dbzero/script/funzioni/fn_is_proprietario_tabella) — il controllo in testa
>
> Guide:
>
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — il modello, e la sezione «Chi scrive lo storico»

---

### 🎯 Scopo Principale

È il trigger unico dello storico: alla modifica o alla cancellazione di una riga di una tabella
storicizzata scrive la versione nella sua shadow `storico.<tabella>`. Una funzione sola per tutte le
tabelle, che ricevono la differenza (il nome della colonna che nella shadow punta alla riga) come
argomento del trigger.

---

### Quando scatta

`AFTER UPDATE OR DELETE`, per riga: dopo che la riga è scritta. La versione è la riga com'è
salvata, finita da tutti i `BEFORE` in qualunque ordine si chiamino, e con le colonne generate
calcolate. Lo monta l'automazione `STORICO` su ogni tabella che ha la shadow; non si monta a mano.
All'`INSERT` non scrive niente: la nascita di una riga non è una versione, e la prima modifica
scrive anche lo stato di prima.

⚠️ Montata `BEFORE` (la finestra fra il migrate che porta la funzione e il giro delle automazioni
che rimonta il trigger, o un montaggio a mano) la funzione si comporta come prima: le colonne
generate restano fuori dal confronto e sono vuote nella versione. Le colonne fuori dal confronto
le dà [script.fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto),
lo stesso elenco dei guard `BEFORE` che confrontano la riga. Lo segnala il pgTAP
`storico/test-storico-dopo-la-scrittura-v1`.

⚠️ Una cancellazione a cascata storicizza la figlia **dopo** il padre: le azioni delle FK accodano
i trigger `AFTER` della figlia alla fine dell'istruzione. Lo scope della figlia si risolve
dall'archivio del padre, che ha già la versione della cancellazione.

⛔ Un altro trigger `AFTER` della madre non deve riscrivere la propria tabella: lo storico
scriverebbe come aperta una versione intermedia
([Linee guida Trigger](/linee-guida-trigger#before-e-after-che-cosa-vede-il-trigger)).

### Quando non scrive: la riga non è cambiata

Un `UPDATE` che non cambia la riga non lascia versioni. Il trigger confronta `OLD` e `NEW` senza le
colonne tecniche, che il database riscrive a ogni salvataggio
([script.fn_colonne_tecniche](/dbzero/script/funzioni/fn_colonne_tecniche): `data_update`,
`user_update`, `tx_id`); le colonne generate ci sono, calcolate. Se il resto è uguale esce, e la versione aperta resta quella di prima. È il primo
controllo dopo quelli del proprietario e del registro: la sezione in cui il trigger decide se
scrivere è una sola. La `DELETE` scrive sempre.

⚠️ Il confronto è fra le due righe in `jsonb`, e ne eredita l'uguaglianza: in una colonna `numeric`
senza scala fissa `1.0` e `1.00` sono lo stesso valore, quindi un cambio della sola scala non lascia
versioni. I guard che confrontano la riga allo stesso modo si comportano uguale.

---

### ⭐ Scrive come il proprietario

Il trigger è `SECURITY DEFINER` del proprietario, con `search_path` fissato. È lui, e non chi modifica
la tabella madre, a scrivere la shadow: l'applicazione modifica la madre e sullo storico ha la sola
lettura. Per questo:

* **in testa** controlla che la madre sia del proprietario; altrimenti solleva
  `E_SCRIPT_CHIAMATA_NON_VALIDA`. Un trigger che scrive coi privilegi del proprietario non si presta
  a una tabella d'altri;
* l'esecuzione della funzione è negata all'applicazione e a tutti gli altri ruoli: nessuno, oltre al
  proprietario, la può montare. Scattare, scatta per chiunque modifichi la madre. È la regola di ogni
  funzione trigger `SECURITY DEFINER` ([linee guida SQL §11.8](/linee-guida-sql)); il controllo in
  testa resta come seconda difesa.

---

### Che cosa scrive

* **Chiude** la versione aperta della stessa riga e dello stesso schema di origine (`valid_to`).
* Se non ce n'era una aperta, scrive la **versione iniziale**: lo stato di prima (`OLD`), con
  `valid_from` fisso al 1950-01-01 («da sempre»); per la classe E, dalla nascita della riga.
* Scrive la **versione nuova**: `NEW` per una modifica, `OLD` per una cancellazione, con `valid_from`
  adesso e `valid_to` vuoto.

Ogni versione porta:

* `origine_schema`, lo schema della madre: due madri omonime (`acquisti.ddt`, `vendite.ddt`)
  scrivono nella stessa shadow, e la chiusura guarda anche questo;
* `scope_emittente_fiscale_id`, l'emittente della riga in quel momento, risolto una volta e mai più
  ricalcolato;
* `user_insert`, l'**operatore**, con la stessa regola della madre: il nome che il backend dichiara,
  altrimenti l'utente di connessione;
* `ruolo_sessione`, l'**utente di connessione**: la porta del database da cui è passata la
  scrittura.

---

### Il registro decide

* Scrive solo per le madri registrate in
  [config.storico_set_storicizza](/dbzero/config/tabelle/storico_set_storicizza). Fuori dal registro esce senza
  scrivere: è il caso di una madre appena uscita, che ha ancora il trigger finché il giro delle automazioni non lo smonta.
* In **classe C** (continua) scrive una versione a ogni modifica che cambia la riga e a ogni cancellazione.
* In **classe E** (i documenti) scrive solo se il documento era emesso o lo diventa, e «emesso» lo dice
  `dbops.fn_storico_emesso` dallo stato della testata, risalendo dalla riga; se non si sa dire, conta come emesso:
  * bozza che resta bozza: niente;
  * bozza che diventa emessa: si apre la prima versione, per la testata e per ogni sua riga; la bozza non si salva;
  * emessa che torna bozza: si chiude la versione aperta, della testata e delle righe, e non se ne apre una nuova;
  * emessa che resta emessa, e la cancellazione di un emesso: come in classe C.
* Nessuna colonna della riga lo spegne: le madri non hanno una colonna che accenda o spenga lo
  storico, e il trigger non riscrive la riga.
* Un'operazione che deve riscrivere dati senza lasciare versioni la fa il proprietario, col trigger
  sospeso sulla tabella.

---

### Gli errori

Un errore nella scrittura della shadow ferma la scrittura della madre: una modifica senza la sua
versione non passa. I codici sono `E_SNAPSHOT_ID_NOT_FOUND`, `E_SNAPSHOT_CLOSE_ERROR`,
`E_SNAPSHOT_INIT_INSERT_ERROR` ed `E_SNAPSHOT_FINAL_INSERT_ERROR`, tutti con lo schema e la tabella
nel contesto.

---

### Test

* `db/pgtap/storico/test-storico-scritto-dal-proprietario-v1.sql` — la funzione è `SECURITY DEFINER`
  e non eseguibile da altri; l'applicazione non scrive nessuna shadow; l'aggiornamento della madre
  fatto dall'applicazione lascia la versione con l'operatore e la porta del database.
* `db/pgtap/storico/test-storico-scope-congelato-v1.sql` — scope congelato, omonime, cancellazione a
  cascata.
* `db/pgtap/storico/test-storico-dall-emissione-v1.sql` — la classe E: niente versioni in bozza, la prima all'emissione
  per testata e righe, la chiusura al ritorno in bozza.

---

{% include-markdown "signature-core.md" %}
