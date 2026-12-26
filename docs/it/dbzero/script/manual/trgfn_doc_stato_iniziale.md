## 📘 Documentazione Concettuale – Trigger function `script.trgfn_doc_stato_iniziale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — l'etichetta del documento che il rifiuto mostra
>
> Approfondimento funzioni:
>
> * [script.fn_stato_iniziale_id](/dbzero/script/funzioni/fn_stato_iniziale_id) — lo stato iniziale, letto dal vocabolario del montaggio
> * [script.trgfn_doc_stato_solo_dal_verbo](/dbzero/script/funzioni/trgfn_doc_stato_solo_dal_verbo) — la porta: dopo la nascita lo stato cambia solo dal verbo
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita#3-nascere-lo-stato-iniziale) — §3, nascere: lo stato iniziale

---

### 🎯 Scopo Principale

Fa nascere ogni documento nel suo stato iniziale: se lo stato non è detto lo mette, se è lo stato iniziale lo lascia passare, se è un altro stato rifiuta la creazione.

Gli stati successivi si raggiungono con i passaggi del documento (emetti, conferma, accetta…), che controllano le loro condizioni. Un documento che nascesse già avanti salterebbe quei controlli: una bolla nata emessa, numerata e senza righe.

---

### Le tre risposte

* **Nessuno stato scritto**: il database mette lo stato iniziale.
* **Lo stato iniziale**: passa.
* **Un altro stato**: `E_DOC_STATO_INIZIALE_NON_VALIDO`. L'errore è tecnico: nessuna maschera crea un documento già avanti, quindi lo commette solo un programma. La frase nomina il documento con la sua etichetta e i due stati con la loro descrizione.

Chi ha bisogno di un documento già avanti lo crea nello stato iniziale e lo porta avanti coi passaggi, nella stessa transazione.

---

### Dove si dichiara lo stato iniziale

Nel vocabolario degli stati di ogni documento, colonna `iniziale`: uno stato solo per vocabolario. Il trigger lo legge con `script.fn_stato_iniziale_id`, che riceve il vocabolario e non la testata.

---

### Dove è montato

Su ogni testata che ha un vocabolario degli stati: i documenti di vendita della mappa del modello e le testate d'acquisto, che stanno fuori dalla mappa. Per questo il montaggio dice due cose, la colonna di stato della testata e il suo vocabolario, invece di chiederle alla mappa.

Il trigger è `BEFORE INSERT`, fascia `_a05_`: il primo che scatta alla creazione, perché altri trigger leggono lo stato (il numero della bolla e del reso, lo snapshot di categoria del contratto).

Un montaggio sbagliato, o un vocabolario che non dichiara lo stato iniziale, ferma ogni creazione di quel documento con `E_SCRIPT_CHIAMATA_NON_VALIDA`, che nomina il vocabolario: è un difetto del seed, e si vede subito.

Le righe dell'ordine hanno uno stato loro e non sono testate: il trigger non le copre, e chi le crea legge lo stato iniziale con `script.fn_stato_iniziale_id`.

---

### Codici errore

* `E_DOC_STATO_INIZIALE_NON_VALIDO` — il documento nasce in uno stato che non è l'iniziale (tecnico).
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — montaggio sbagliato, o vocabolario senza stato iniziale.

---

### Test

`db/pgtap/script/test-trgfn-doc-stato-iniziale-v1.sql` — le tre risposte; il montaggio si ricava dal catalogo (ogni testata con una chiave verso un vocabolario che ha la colonna `iniziale`), quindi una testata nuova senza il trigger fa rosso.

---

### Note di migrazione

* 2026-10-24 — nasce col modello del documento di vendita: prima un documento poteva nascere in qualunque stato.

---

{% include-markdown "signature-core.md" %}
