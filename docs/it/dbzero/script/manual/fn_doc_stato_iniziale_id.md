## 📘 Documentazione Concettuale – Funzione `script.fn_doc_stato_iniziale_id`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_stato_iniziale_id](/dbzero/script/funzioni/fn_stato_iniziale_id) — la regola dello stato iniziale, per chi ha il vocabolario
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — la mappa: dalla testata al vocabolario
> * [script.fn_stato_emissione_id](/dbzero/script/funzioni/fn_stato_emissione_id) — una gemella che riceve anche lei la testata
>
> Guide:
>
> * [Il modello del documento di vendita — nascere](/guide/modello-documento-di-vendita#3-nascere-lo-stato-iniziale) — lo stato iniziale

---

### 🎯 Scopo Principale

Restituisce lo stato in cui nasce un documento, a partire dalla sua testata.

---

### Chi ha il documento chiede qui

Lo stato iniziale lo dice il vocabolario, con la colonna `iniziale`, e lo legge `script.fn_stato_iniziale_id`, che però vuole il vocabolario. Chi ha in mano il documento non deve sapere quale vocabolario gli corrisponde: chiede qui, con la testata, e la funzione trova il vocabolario nella mappa del modello. La regola resta una sola: questa funzione trova il vocabolario e chiede lo stato iniziale all'altra.

Vuoto se il vocabolario non dichiara uno stato iniziale. Nessuno scrive il nome della bozza per dire «lo stato in cui si nasce».

---

### Chi la legge

* Il backend, per esempio per lo stato d'arrivo di «riporta in bozza» del lotto.
* I verbi e i guard che confrontano lo stato del documento con la bozza: il ritorno in bozza del lotto, la cancellazione ammessa solo in bozza, i legami delle righe della bolla.
* I costruttori dei documenti dei test, che portano avanti un documento dallo stato in cui è nato.

Chi ha il vocabolario e non un documento della mappa resta su `script.fn_stato_iniziale_id`: il trigger della nascita, che vale anche per i documenti d'acquisto, e il passaggio da preventivo a ordine, per lo stato delle righe dell'ordine.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — nessuna tabella, o una tabella fuori dalla mappa del modello.

---

### Test

* `db/pgtap/script/test-doc-stato-iniziale-id-v1.sql` — lo stato iniziale per ogni testata della mappa, uguale a quello del vocabolario, e la tabella fuori mappa.

---

### Note di migrazione

* 2026-10-27 — nasce su richiesta del team backend, per «riporta in bozza» del lotto.

---

{% include-markdown "signature-core.md" %}
