## 📘 Documentazione Concettuale – Funzione `script.fn_stato_cessazione_id`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_stato_per_colonna_id](/dbzero/script/funzioni/fn_stato_per_colonna_id) — la logica comune delle sei porte
> * [script.fn_stato_emissione_id](/dbzero/script/funzioni/fn_stato_emissione_id) — la porta gemella dell'emissione
> * [script.fn_doc_stato_codice](/dbzero/script/funzioni/fn_doc_stato_codice) — dall'id al codice
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita#4-stati-e-passaggi-il-vocabolario-e-la-matrice) — gli stati con un significato

---

### 🎯 Scopo Principale

Restituisce l'id dello stato di cessazione di un documento, cioè lo stato che il suo vocabolario marca con la colonna `cessazione`.

Un contratto cessa quando finisce il suo corso, alla sua data di fine: lo porta lì il verbo della cessazione, o il job delle scadenze. Quale stato sia la cessazione lo dice il vocabolario, così nessuno scrive `'CESSATO'` nel codice.

---

### Una porta col nome sopra la logica comune

È una delle sei porte degli stati con un significato (emissione, annullo, cessazione, accettazione, rifiuto, scadenza): una riga sopra `script.fn_stato_per_colonna_id`, che fa la lettura. La famiglia è voluta: il nome dice quale significato si chiede, e il messaggio d'errore nomina la porta usata.

---

### Le risposte

* Vuoto se il documento **non cessa**: tutti tranne il contratto, il cui vocabolario è l'unico ad avere la colonna.
* Al massimo uno stato di cessazione per vocabolario, ed è attivo (indice unico parziale e vincolo sul vocabolario).
* Riceve la testata del documento, non il vocabolario. Una tabella fuori dalla mappa: `E_SCRIPT_CHIAMATA_NON_VALIDA`.

---

### Chi la legge

Il verbo della cessazione e il job dei contratti scaduti (la destinazione), la regola dei canoni maturati (che genera i canoni anche dei contratti cessati, fino alla loro data di fine) e il backend, per mandare la cessazione al suo verbo.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — testata fuori dalla mappa del modello (dalla logica comune).

---

### Test

`db/pgtap/script/test-doc-stati-dal-vocabolario-v1.sql` — il contratto risponde lo stato marcato, le altre testate vuoto; un secondo stato di cessazione è rifiutato dal vocabolario.

---

### Note di migrazione

* 2026-10-31 — nasce con la colonna `cessazione`, sopra la logica comune, al posto del nome di stato scritto nel codice e nel backend.

---

{% include-markdown "signature-core.md" %}
