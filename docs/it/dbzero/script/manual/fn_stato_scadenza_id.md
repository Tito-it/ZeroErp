## 📘 Documentazione Concettuale – Funzione `script.fn_stato_scadenza_id`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_stato_per_colonna_id](/dbzero/script/funzioni/fn_stato_per_colonna_id) — la logica comune delle sei porte
> * [vendite.fn_chiudi_preventivi_scaduti](/dbzero/vendite/funzioni/fn_chiudi_preventivi_scaduti) — il job che porta il preventivo nello stato di scadenza
> * [script.fn_doc_stato_codice](/dbzero/script/funzioni/fn_doc_stato_codice) — dall'id al codice
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita#4-stati-e-passaggi-il-vocabolario-e-la-matrice) — gli stati con un significato

---

### 🎯 Scopo Principale

Restituisce l'id dello stato di scadenza di un documento, cioè lo stato che il suo vocabolario marca con la colonna `scadenza`: quello in cui arriva quando la sua validità finisce senza risposta del cliente.

Quale stato sia la scadenza lo dice il vocabolario, così nessuno scrive `'SCADUTO'` nel codice.

---

### Una porta col nome sopra la logica comune

È una delle sei porte degli stati con un significato (emissione, annullo, cessazione, accettazione, rifiuto, scadenza): una riga sopra `script.fn_stato_per_colonna_id`, che fa la lettura. La famiglia è voluta: il nome dice quale significato si chiede, e il messaggio d'errore nomina la porta usata.

---

### Le risposte

* Vuoto se il documento **non scade**: tutti tranne il preventivo, il cui vocabolario è l'unico ad avere la colonna.
* Al massimo uno stato di scadenza per vocabolario, ed è attivo (indice unico parziale e vincolo sul vocabolario).
* Riceve la testata del documento, non il vocabolario. Una tabella fuori dalla mappa: `E_SCRIPT_CHIAMATA_NON_VALIDA`.

---

### Chi la legge

Il job della scadenza dei preventivi, per la destinazione. La revisione del preventivo e la sua capability, che da uno scaduto ripropongono il documento, leggono la stessa colonna dalla riga del vocabolario che hanno già in mano.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — testata fuori dalla mappa del modello (dalla logica comune).

---

### Test

`db/pgtap/vendite/test-preventivo-scadenza-v1.sql` — il preventivo risponde lo stato marcato, un altro documento vuoto.

---

### Note di migrazione

* 2026-10-31 — nasce con la colonna `scadenza` e il job della scadenza dei preventivi, sopra la logica comune.

---

{% include-markdown "signature-core.md" %}
