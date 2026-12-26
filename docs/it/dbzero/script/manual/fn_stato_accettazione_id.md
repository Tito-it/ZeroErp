## 📘 Documentazione Concettuale – Funzione `script.fn_stato_accettazione_id`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_stato_per_colonna_id](/dbzero/script/funzioni/fn_stato_per_colonna_id) — la logica comune delle sei porte
> * [script.fn_stato_rifiuto_id](/dbzero/script/funzioni/fn_stato_rifiuto_id) — la porta dell'esito negativo del cliente
> * [script.fn_doc_stato_codice](/dbzero/script/funzioni/fn_doc_stato_codice) — dall'id al codice
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita#4-stati-e-passaggi-il-vocabolario-e-la-matrice) — gli stati con un significato

---

### 🎯 Scopo Principale

Restituisce l'id dello stato di accettazione di un documento, cioè lo stato che il suo vocabolario marca con la colonna `accettazione`.

Preventivo e offerta si accettano quando il cliente dice sì, e da lì partono i passaggi agli altri documenti: la commessa e l'ordine dal preventivo, il contratto e l'ordine dall'offerta. Quale stato sia l'accettazione lo dice il vocabolario, così nessuno scrive `'ACCETTATO'` o `'ACCETTATA'` nel codice.

---

### Una porta col nome sopra la logica comune

È una delle sei porte degli stati con un significato (emissione, annullo, cessazione, accettazione, rifiuto, scadenza): una riga sopra `script.fn_stato_per_colonna_id`, che fa la lettura. La famiglia è voluta: il nome dice quale significato si chiede, e il messaggio d'errore nomina la porta usata.

---

### Le risposte

* Vuoto se il documento **non si accetta**: tutti tranne preventivo e offerta, il cui vocabolario non ha la colonna.
* L'accettazione non chiude il documento: dal preventivo accettato si va avanti quando è smistato tutto.
* Al massimo uno stato di accettazione per vocabolario, ed è attivo (indice unico parziale e vincolo sul vocabolario).
* Riceve la testata del documento, non il vocabolario. Una tabella fuori dalla mappa: `E_SCRIPT_CHIAMATA_NON_VALIDA`.

---

### Chi la legge

Il push del preventivo verso commessa e ordine (la lista dei preventivi da smistare e il passaggio a ordine), il guard e la proiezione dello stato del preventivo, e il backend al posto dei nomi di stato scritti nei service. Chi ha già in mano la riga del vocabolario (le capability di preventivo e offerta, i passaggi dall'offerta) legge la colonna `accettazione` direttamente.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — testata fuori dalla mappa del modello (dalla logica comune).

---

### Test

`db/pgtap/script/test-doc-stati-dal-vocabolario-v1.sql` — preventivo e offerta rispondono lo stato marcato, le altre testate vuoto; uno stato di accettazione spento è rifiutato dal vocabolario.

---

### Note di migrazione

* 2026-10-31 — nasce con la colonna `accettazione`, sopra la logica comune, al posto dei nomi di stato scritti nel codice e nel backend.

---

{% include-markdown "signature-core.md" %}
