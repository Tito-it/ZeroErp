## 📘 Documentazione Concettuale – Funzione `script.uuid_nil`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [dbops.fn_get_or_create_session_tx_id](/dbzero/dbops/funzioni/fn_get_or_create_session_tx_id) — la restituisce quando il canale di log è spento o non risponde
> * [dbops.trgfn_tx_id_managed](/dbzero/dbops/funzioni/trgfn_tx_id_managed) — la scrive come `tx_id` di una riga quando non c'è una transazione registrata
> * [script.fn_canale_log_stringa](/dbzero/script/funzioni/fn_canale_log_stringa) — dice se il canale è acceso
>
> Guide:
>
> * [Implementazione del tx_id](/guide/tx_id_implementation_guide) — il `tx_id`, il canale e la sentinella

---

### 🎯 Scopo Principale

Restituisce l'uuid fatto di soli zeri, la sentinella del `tx_id`: il valore che una riga tracciata
porta quando la sua transazione non ha potuto essere registrata.

---

### La sentinella del `tx_id`

Ogni scrittura su una tabella tracciata porta un `tx_id`, generato e registrato sul canale di log fuori
transazione. Quando il canale è spento (come nelle migrazioni, col makefile e in CI) o non risponde,
il `tx_id` non si può generare, e la scrittura **non si blocca**: prende la sentinella, con un
`WARNING`.

Una riga con la sentinella dice quindi «scritta senza una transazione registrata»: non porta a nessuna
voce del giornale delle transazioni. Un uuid tutto zeri non nasce mai da un generatore casuale, e non
si confonde con un `tx_id` vero.

---

### Chi la usa

* `dbops.fn_get_or_create_session_tx_id`, quando il canale è spento o la generazione fallisce;
* `dbops.trgfn_tx_id_managed`, il trigger del `tx_id`, quando la transazione di sessione non c'è o non è
  registrata.

Chi deve riconoscere una riga scritta senza transazione confronta con questa funzione, invece di
ricopiare il valore.

---

### Test

* `db/pgtap/script/test-canale-log-v1.sql` — con il canale spento o irraggiungibile il `tx_id` è la
  sentinella, e la scrittura riesce.
* `db/pgtap/dbops/test-tx-id-coerenza-non-registrato.sql` — un `tx_id` non registrato diventa la
  sentinella, con un avviso, senza bloccare la scrittura.

---

{% include-markdown "signature-core.md" %}
