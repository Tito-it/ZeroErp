## 📘 Documentazione Concettuale – Trigger Function `script.trgfn_storico_generic()`

> **Ultimo aggiornamento**: 1 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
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

`BEFORE UPDATE OR DELETE`, per riga, in fase `z90`: dopo tutti i guard e le derivazioni, così la
versione fotografa la riga come sarà salvata. Lo monta l'automazione `STORICO` su ogni tabella che ha
la shadow; non si monta a mano. All'`INSERT` non scrive niente: la nascita di una riga non è una
versione, e la prima modifica scrive anche lo stato di prima.

⚠️ «Dopo tutti» vale se ogni trigger della madre comincia con `trg_<tabella>_`: un nome con un
altro prefisso viene dopo `z90` qualunque sia la sua fase, e cambierebbe la riga dopo il confronto.
Lo presidia `storico/test-storico-niente-before-dopo-lo-storico-v1`; la regola dei nomi è in
[Linee guida Trigger](/linee-guida-trigger).

### Quando non scrive: la riga non è cambiata

Un `UPDATE` che non cambia la riga non lascia versioni. Il trigger confronta `OLD` e `NEW` senza le
colonne tecniche, che il database riscrive a ogni salvataggio
([script.fn_colonne_tecniche](/dbzero/script/funzioni/fn_colonne_tecniche): `data_update`,
`user_update`, `tx_id`), e senza le colonne generate della madre, che in un `BEFORE` non sono ancora
calcolate. Se il resto è uguale esce, e la versione aperta resta quella di prima. È il primo
controllo dopo quelli del proprietario e del registro: la sezione in cui il trigger decide se
scrivere è una sola. La `DELETE` scrive sempre.

---

### ⭐ Scrive come il proprietario

Il trigger è `SECURITY DEFINER` del proprietario, con `search_path` fissato. È lui, e non chi modifica
la tabella madre, a scrivere la shadow: l'applicazione modifica la madre e sullo storico ha la sola
lettura. Per questo:

* **in testa** controlla che la madre sia del proprietario; altrimenti solleva
  `E_SCRIPT_CHIAMATA_NON_VALIDA`. Un trigger che scrive coi privilegi del proprietario non si presta
  a una tabella d'altri;
* l'esecuzione della funzione è negata all'applicazione e a tutti gli altri ruoli: nessuno, oltre al
  proprietario, la può montare. Scattare, scatta per chiunque modifichi la madre.

---

### Che cosa scrive

* **Chiude** la versione aperta della stessa riga e dello stesso schema di origine (`valid_to`).
* Se non ce n'era una aperta, scrive la **versione iniziale**: lo stato di prima (`OLD`), con
  `valid_from` fisso al 1950-01-01.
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
  [config.storico_set_storicizza](/dbzero/config/tabelle/storico_set_storicizza): lì una versione a
  ogni modifica che cambia la riga e a ogni cancellazione. Fuori dal registro esce senza scrivere: è il caso di una
  madre appena uscita, che ha ancora il trigger finché il giro delle automazioni non lo smonta.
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

{% include-markdown "signature-core.md" %}
