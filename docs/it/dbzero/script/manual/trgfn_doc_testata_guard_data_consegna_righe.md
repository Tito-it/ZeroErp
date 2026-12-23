## 📘 Documentazione Concettuale – Trigger function `script.trgfn_doc_testata_guard_data_consegna_righe`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — montata con il documento `ORDINE_VENDITA`
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — montata con il documento `PREVENTIVO`
>
> Approfondimento funzioni:
>
> * [script.fn_data_consegna_ammessa](/dbzero/script/funzioni/fn_data_consegna_ammessa) — la regola, e perché esiste
> * [script.fn_doc_date_consegna_anteriori](/dbzero/script/funzioni/fn_doc_date_consegna_anteriori) — il lettore che trova le righe fuori regola
> * [script.fn_doc_etichetta](/dbzero/script/funzioni/fn_doc_etichetta) — il nome del documento nel messaggio
> * [script.trgfn_doc_righe_guard_data_consegna](/dbzero/script/funzioni/trgfn_doc_righe_guard_data_consegna) — il lato della riga
>
> Guide:
>
> * [Gestione degli ordini](/guide/gestione-ordini) — le date di consegna dell'ordine

---

### 🎯 Scopo Principale

La data del documento non si sposta oltre le date di consegna già scritte sulle sue righe attive. È il lato opposto
del guard di riga: senza, la regola si aggirerebbe dalla testata.

---

### Il lato della testata

Un esempio: righe con la consegna il 20, poi la data dell'ordine spostata al 25. Il guard di riga non vede niente,
perché le righe non cambiano; questo guard sì. Le righe e le colonne da guardare le dice
[fn_doc_date_consegna_anteriori](/dbzero/script/funzioni/fn_doc_date_consegna_anteriori); le righe spente non
contano. Retrodatare il documento passa sempre.

Il guard è `BEFORE UPDATE` e scatta solo quando la data della testata cambia, nella fascia `_a10_`. Fuori bozza la
data del documento è già ferma per il lock della testata, che parla prima: in pratica il guard lavora sulle bozze.

---

### Codici errore

* `E_DOC_DATA_OLTRE_CONSEGNA_RIGHE` (`DATO_ERRATO`), campo `data` — la frase dice la data chiesta e la consegna più
  bassa fra quelle che resterebbero prima, cioè il limite oltre cui la data del documento non va.

---

### Test

* `db/pgtap/vendite/test-data-consegna-vs-data-documento-v1.sql` — riga e testata, nei due versi.

---

### Note di migrazione

* 2026-10-13 — nasce dal collaudo delle date di consegna, insieme al guard di riga.
* 2026-12-23 — il nome del documento nel messaggio arriva da `script.fn_doc_etichetta`: quando la testata non c'è
  è la parola del documento e l'id («Ordine #12»), non più il codice del documento riscritto.

---

{% include-markdown "signature-core.md" %}
