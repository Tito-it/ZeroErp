## 📘 Documentazione Concettuale – Funzione `script.fn_stato_abortito_id`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_stato_per_colonna_id](/dbzero/script/funzioni/fn_stato_per_colonna_id) — la logica comune delle sei porte
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — la mappa: da una testata al suo vocabolario
> * [script.fn_doc_stato_codice](/dbzero/script/funzioni/fn_doc_stato_codice) — dall'id al codice, per i verbi che prendono il codice
> * [script.fn_stato_emissione_id](/dbzero/script/funzioni/fn_stato_emissione_id) — la porta gemella dell'emissione
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — §8, l'annullo

---

### 🎯 Scopo Principale

Restituisce l'id dello stato d'annullo di un documento, cioè lo stato che il suo vocabolario marca con la colonna `is_abortito`.

Annullare un documento vuol dire portarlo nel suo stato d'annullo. Quale sia lo dice il vocabolario, così nessuno scrive `'ANNULLATO'` nel codice per dire «lo stato d'annullo».

---

### Una porta col nome sopra la logica comune

È una delle sei porte degli stati con un significato (emissione, annullo, cessazione, accettazione, rifiuto, scadenza): una riga sopra `script.fn_stato_per_colonna_id`, che fa la lettura. La famiglia è voluta: il nome dice quale significato si chiede, e il messaggio d'errore nomina la porta usata.

---

### Le risposte

* Lo stato marcato `is_abortito`: al massimo uno per vocabolario, ed è attivo (indice unico parziale e vincolo sul vocabolario).
* Vuoto se il vocabolario non lo dichiara, o non ha la colonna: il documento non si annulla.
* Riceve la testata del documento, non il vocabolario. Una tabella fuori dalla mappa: `E_SCRIPT_CHIAMATA_NON_VALIDA`.
* I verbi di stato prendono il **codice** dello stato: chi lo passa a un verbo lo traduce con `script.fn_doc_stato_codice`.

---

### Chi la legge

I verbi d'annullo dei documenti di vendita, il verbo di cambio stato della bolla (per riconoscere l'annullo di una bolla emessa, che storna i movimenti di magazzino) e il backend, che manda l'annullo chiesto dal cambio di stato al verbo d'annullo.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — testata fuori dalla mappa del modello (dalla logica comune).

---

### Test

`db/pgtap/script/test-doc-stati-dal-vocabolario-v1.sql` — su ogni testata lo stato marcato dal vocabolario; la marca spostata sposta la risposta.

---

### Note di migrazione

* 2026-10-25 — nasce col modello del documento di vendita, al posto dei nomi di stato d'annullo scritti nei verbi.
* 2026-10-31 — la lettura passa alla logica comune `script.fn_stato_per_colonna_id`.

---

{% include-markdown "signature-core.md" %}
