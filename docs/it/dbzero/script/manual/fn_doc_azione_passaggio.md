## 📘 Documentazione Concettuale – Funzione `script.fn_doc_azione_passaggio`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_passaggio](/dbzero/script/funzioni/fn_doc_passaggio) — la riga del passaggio nella matrice, da cui escono manuale e azione
> * [script.fn_doc_stato_id](/dbzero/script/funzioni/fn_doc_stato_id) — traduce il codice dello stato chiesto nel suo id
> * [script.fn_stato_emissione_id](/dbzero/script/funzioni/fn_stato_emissione_id) — lo stato di emissione, che il cambio stato generico non raggiunge
> * [script.fn_doc_azioni_permesse](/dbzero/script/funzioni/fn_doc_azioni_permesse) — la gemella: tutti i passaggi permessi da uno stato, invece di uno
>
> Guide:
>
> * [Il modello del documento di vendita — chi può](/guide/modello-documento-di-vendita#6-chi-puo-il-permesso-sul-passaggio) — la regola del permesso sul passaggio

---

### 🎯 Scopo Principale

Dice al backend che cosa chiede il passaggio di un documento dallo stato in cui si trova allo stato richiesto: se il passaggio è nella matrice, se è manuale e quale azione di processo chiede.

Il backend la chiama per rispondere «non hai il permesso» prima di aprire la transazione, con le stesse regole del verbo che poi cambierà lo stato.

---

### Una domanda intera, una riga

Riceve la testata (una delle tabelle della mappa del modello), l'id del documento e il codice dello stato richiesto, e restituisce una riga con:

* lo stato in cui il documento si trova e lo stato richiesto (vuoto se il codice non è uno stato attivo del vocabolario);
* se lo stato richiesto è quello di **emissione**: lì si arriva solo dal verbo dell'emissione, il cambio stato generico lo rifiuta;
* se il passaggio è **nella matrice**; se non c'è, manuale e azione restano vuoti e il guard del documento lo rifiuterà;
* se è **manuale** (un passaggio di processo non si chiede a mano) e l'**azione** che chiede.

Manuale e azione vengono dalla stessa lettura che usa il verbo, così la risposta anticipata e il rifiuto del database non divergono.

---

### ⛔ Non decide

Non dice sì o no: il backend applica la regola del verbo (un'azione → il permesso dell'azione; nessuna azione → il livello sul documento). La funzione gira con i diritti di chi chiama: se il documento non esiste o chi chiama non lo vede, non restituisce nessuna riga.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la tabella passata non è una testata della mappa del modello.

---

### Test

* `db/pgtap/script/test-doc-lettori-stato-e-preventivo-al-modello-v1.sql` — la riga del passaggio per documento e stato chiesto.

---

### Note di migrazione

* 2026-10-25 — nasce su richiesta del team backend, per il rifiuto anticipato del cambio stato.

---

{% include-markdown "signature-core.md" %}
