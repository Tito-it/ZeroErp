## 📘 Documentazione Concettuale – Funzione `script.fn_stato_rifiuto_id`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_stato_per_colonna_id](/dbzero/script/funzioni/fn_stato_per_colonna_id) — la logica comune delle sei porte
> * [script.fn_stato_accettazione_id](/dbzero/script/funzioni/fn_stato_accettazione_id) — la porta dell'esito positivo del cliente
> * [script.fn_doc_stato_codice](/dbzero/script/funzioni/fn_doc_stato_codice) — dall'id al codice
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita#4-stati-e-passaggi-il-vocabolario-e-la-matrice) — gli stati con un significato

---

### 🎯 Scopo Principale

Restituisce l'id dello stato di rifiuto di un documento, cioè lo stato che il suo vocabolario marca con la colonna `rifiuto`: quello in cui arriva quando il cliente dice no.

Quale stato sia il rifiuto lo dice il vocabolario, così nessuno scrive `'RIFIUTATO'` o `'RIFIUTATA'` nel codice.

---

### Una porta col nome sopra la logica comune

È una delle sei porte degli stati con un significato (emissione, annullo, cessazione, accettazione, rifiuto, scadenza): una riga sopra `script.fn_stato_per_colonna_id`, che fa la lettura. La famiglia è voluta: il nome dice quale significato si chiede, e il messaggio d'errore nomina la porta usata.

---

### Le risposte

* Vuoto se il documento **non si rifiuta**: tutti tranne preventivo e offerta, il cui vocabolario non ha la colonna.
* Il rifiuto non è il contrario dell'accettazione: un documento scaduto, superato o annullato ha anch'esso un esito negativo, ma non è stato rifiutato dal cliente.
* La motivazione del rifiuto non la chiede questa colonna: la chiede la riga del passaggio nella matrice degli stati.
* Al massimo uno stato di rifiuto per vocabolario, ed è attivo (indice unico parziale e vincolo sul vocabolario).
* Riceve la testata del documento, non il vocabolario. Una tabella fuori dalla mappa: `E_SCRIPT_CHIAMATA_NON_VALIDA`.

---

### Chi la legge

Il backend, quando registra il no del cliente, al posto del nome di stato scritto nel service. Nel database nessuna funzione la chiama: chi ha già in mano la riga del vocabolario (il guard del cambio di stato dell'offerta, che nel rifiuto scrive la data del rifiuto) legge la colonna `rifiuto` direttamente.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — testata fuori dalla mappa del modello (dalla logica comune).

---

### Test

`db/pgtap/vendite/test-offerta-guard-dal-vocabolario-v1.sql` — offerta e preventivo rispondono lo stato marcato, gli altri documenti vuoto.

---

### Note di migrazione

* 2026-11-13 — nasce con la colonna `rifiuto`, sopra la logica comune, al posto del nome di stato scritto nel backend.

---

{% include-markdown "signature-core.md" %}
