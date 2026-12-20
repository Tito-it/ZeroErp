## 📘 Documentazione Concettuale – Funzione `script.fn_stato_iniziale_id`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_stato_iniziale_id](/dbzero/script/funzioni/fn_doc_stato_iniziale_id) — la stessa domanda per testata, per chi ha in mano un documento della mappa
> * [script.trgfn_doc_stato_iniziale](/dbzero/script/funzioni/trgfn_doc_stato_iniziale) — il trigger della nascita, che la legge dal vocabolario del suo montaggio
> * [script.fn_stato_per_colonna_id](/dbzero/script/funzioni/fn_stato_per_colonna_id) — la lettura degli altri stati con un significato, per testata
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita#3-nascere-lo-stato-iniziale) — §3, nascere: lo stato iniziale

---

### 🎯 Scopo Principale

Restituisce l'id dello stato in cui un documento nasce, letto dal suo vocabolario degli stati con la colonna `iniziale`.

È la sede unica della regola: nessuno scrive `'DRAFT'` o `'BOZZA'` nel codice per dire «lo stato in cui si nasce».

---

### ⭐ Riceve il vocabolario, non la testata

Gli altri stati con un significato si chiedono per testata, passando dalla mappa del modello. Lo stato iniziale no: lo chiede anche il trigger della nascita, che è montato pure sulle testate d'acquisto, fuori dalla mappa, e riceve il vocabolario come argomento del montaggio. Per questo la funzione legge direttamente il vocabolario.

Chi ha in mano una testata della mappa usa `script.fn_doc_stato_iniziale_id`, che trova il vocabolario e delega qui.

---

### Vuoto contro errore

* **Vocabolario mancante, o senza la colonna `iniziale`**: il chiamante è rotto, `E_SCRIPT_CHIAMATA_NON_VALIDA`.
* **Vocabolario che non dichiara lo stato iniziale**: vuoto, e decide il chiamante. Il trigger della nascita, per esempio, ne fa un errore che ferma ogni creazione di quel documento.
* Che lo stato iniziale sia al massimo uno lo garantisce l'indice unico parziale del vocabolario.

---

### Chi la legge

Il trigger della nascita dei documenti, il suo gemello per testata, la regola del blocco fuori bozza (che riconosce la bozza dallo stato iniziale) e il push del preventivo a ordine, per lo stato in cui nascono le righe dell'ordine.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — vocabolario mancante o senza la colonna `iniziale`.

---

### Test

* `db/pgtap/script/test-doc-stato-iniziale-id-v1.sql` — lo stato iniziale per vocabolario e per testata.
* `db/pgtap/script/test-trgfn-doc-stato-iniziale-v1.sql` — la nascita dei documenti che la legge.

---

### Note di migrazione

* 2026-10-24 — nasce col trigger della nascita, al posto dei nomi di stato iniziale scritti nei verbi e nei normalize.

---

{% include-markdown "signature-core.md" %}
