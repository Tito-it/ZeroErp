## 📘 Documentazione Concettuale – Funzione `script.fn_doc_stato_id`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_stato_codice](/dbzero/script/funzioni/fn_doc_stato_codice) — la gemella inversa: dall'id al codice
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — la mappa: quale vocabolario
> * [script.fn_doc_azione_passaggio](/dbzero/script/funzioni/fn_doc_azione_passaggio) — la domanda intera del backend, che traduce qui lo stato chiesto
>
> Guide:
>
> * [Il modello del documento di vendita — stati e passaggi](/guide/modello-documento-di-vendita#4-stati-e-passaggi-il-vocabolario-e-la-matrice) — il vocabolario degli stati

---

### 🎯 Scopo Principale

Dal codice interno di uno stato restituisce il suo id, nel vocabolario degli stati di un documento, fra gli stati attivi.

Il codice interno è la chiave che non cambia; il codice mostrato si può cambiare.

---

### Solo gli stati attivi

Uno stato spento non è una destinazione. Un codice che il vocabolario non ha, o uno stato spento, restituisce vuoto: l'errore lo decide chi chiama (il verbo risponde «stato di destinazione non trovato»).

---

### ⭐ La sede unica della traduzione

La leggono i verbi di cambio stato dei documenti, le proiezioni di stato che arrivano a uno stato per nome, la domanda intera del backend, i costruttori dei documenti dei test e il backend. Prima la stessa traduzione era scritta in più posti.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la tabella non è nella mappa del modello.

---

### Test

* `db/pgtap/script/test-doc-stato-codice-v1.sql` — la traduzione nei due sensi e lo stato spento.
* `db/pgtap/script/test-doc-lettori-stato-e-preventivo-al-modello-v1.sql` — i lettori dello stato usati dal verbo del preventivo.

---

### Note di migrazione

* 2026-10-25 — nasce su richiesta del team backend; prende il posto della stessa traduzione scritta nei verbi.

---

{% include-markdown "signature-core.md" %}
