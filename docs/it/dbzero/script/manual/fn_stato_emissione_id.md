## 📘 Documentazione Concettuale – Funzione `script.fn_stato_emissione_id`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_stato_per_colonna_id](/dbzero/script/funzioni/fn_stato_per_colonna_id) — la logica comune delle sei porte
> * [script.fn_doc_azione_passaggio](/dbzero/script/funzioni/fn_doc_azione_passaggio) — la domanda intera sul passaggio, che riconosce l'emissione
> * [script.fn_doc_stato_codice](/dbzero/script/funzioni/fn_doc_stato_codice) — dall'id al codice
> * [script.fn_stato_abortito_id](/dbzero/script/funzioni/fn_stato_abortito_id) — la porta gemella dell'annullo
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — §7, l'emissione

---

### 🎯 Scopo Principale

Restituisce l'id dello stato di emissione di un documento, cioè lo stato che il suo vocabolario marca con la colonna `emissione`.

Un documento che si stampa si emette solo da «Emetti», che produce numero e PDF insieme. Per rifiutare l'emissione sul cambio di stato generico bisogna sapere **quale** stato è l'emissione: lo dice il vocabolario, così nessuno scrive `'EMESSO'` nel codice.

---

### Una porta col nome sopra la logica comune

È una delle sei porte degli stati con un significato (emissione, annullo, cessazione, accettazione, rifiuto, scadenza): una riga sopra `script.fn_stato_per_colonna_id`, che fa la lettura. La famiglia è voluta: il nome dice quale significato si chiede, e il messaggio d'errore nomina la porta usata.

---

### Quali documenti si emettono

* Hanno la colonna `emissione` i vocabolari di preventivo, offerta, contratto, ordine, bolla e **reso**. Per il reso l'emissione è la **conferma**: la funzione restituisce lo stato confermato, e il verbo di conferma del reso lo legge da qui.
* Non hanno la colonna commessa, fattura e lotto di fatturazione, e la versione di listino: per loro la risposta è vuota.
* Al massimo uno stato di emissione per vocabolario, ed è attivo (indice unico parziale e vincolo sul vocabolario).
* Riceve la testata del documento, non il vocabolario. Una tabella fuori dalla mappa: `E_SCRIPT_CHIAMATA_NON_VALIDA`.

---

### Chi la legge

Il backend (il cambio di stato generico rifiuta l'emissione di qualunque documento, senza un nome di stato scritto per documento), la domanda intera sul passaggio, i verbi e i guard di cambio stato dei documenti (fra cui la conferma del reso), i job e le proiezioni che chiedono «dall'emissione in poi» (cessazione dei contratti scaduti, chiusura dei preventivi scaduti, canoni maturati, stato d'evasione dell'ordine, revisione dell'offerta).

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — testata fuori dalla mappa del modello (dalla logica comune).

---

### Test

* `db/pgtap/script/test-doc-stati-dal-vocabolario-v1.sql` — su ogni testata lo stato marcato dal vocabolario.
* `db/pgtap/script/test-doc-lettori-stato-e-preventivo-al-modello-v1.sql` — il preventivo e il reso (lo stato confermato) hanno l'emissione; commessa e fattura rispondono vuoto.

---

### Note di migrazione

* 2026-10-25 — nasce con la colonna `emissione` del vocabolario, al posto dei nomi di stato di emissione scritti nel codice.
* 2026-10-31 — la lettura passa alla logica comune `script.fn_stato_per_colonna_id`.

---

{% include-markdown "signature-core.md" %}
