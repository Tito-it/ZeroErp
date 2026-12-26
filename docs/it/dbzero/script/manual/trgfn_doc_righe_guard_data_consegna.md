## 📘 Documentazione Concettuale – Trigger function `script.trgfn_doc_righe_guard_data_consegna`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — montata con il documento `ORDINE_VENDITA`
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — montata con il documento `PREVENTIVO`
>
> Approfondimento funzioni:
>
> * [script.fn_data_consegna_ammessa](/dbzero/script/funzioni/fn_data_consegna_ammessa) — la regola, e perché esiste
> * [script.fn_doc_date_consegna_anteriori](/dbzero/script/funzioni/fn_doc_date_consegna_anteriori) — il lettore che decide quali date giudicare
> * [script.fn_doc_etichetta](/dbzero/script/funzioni/fn_doc_etichetta) — il nome del documento nel messaggio
> * [script.trgfn_doc_testata_guard_data_consegna_righe](/dbzero/script/funzioni/trgfn_doc_testata_guard_data_consegna_righe) — il lato opposto, dalla testata
>
> Guide:
>
> * [Gestione degli ordini](/guide/gestione-ordini) — le date di consegna dell'ordine

---

### 🎯 Scopo Principale

Il guard di riga delle date di consegna: una data di consegna anteriore alla data del documento si rifiuta. Non
contiene il predicato: chiede al lettore quali date della riga sono fuori regola e solleva la prima.

---

### Il lettore decide quali date giudicare

L'elenco delle colonne di consegna e il predicato stanno in
[fn_doc_date_consegna_anteriori](/dbzero/script/funzioni/fn_doc_date_consegna_anteriori). In un aggiornamento
giudica solo le date cambiate, oppure tutte se la riga torna attiva o cambia testata; una riga spenta non si
giudica. Una data vuota resta ammessa, e la stessa data del documento pure.

Il montaggio passa il documento e la colonna della riga verso la sua testata. Il guard è `BEFORE INSERT OR
UPDATE` nella fascia `_a10_`: prima parlano il lock fuori bozza (la riga non si tocca) e, sulle righe d'ordine, il
guard della riga già spedita. Un rifiuto di immutabilità viene prima di uno sul valore.

---

### ⭐ La regola non spegne un pulsante

Riguarda un valore che l'operatore scrive. Il frontend la anticipa mettendo come minimo del calendario la data del
documento, che ha già in mano. La frase non porta il numero di riga: in un aggiornamento in blocco la data è una per
tutte.

---

### Codici errore

* `E_DOC_RIGA_DATA_CONSEGNA_ANTERIORE` (`DATO_ERRATO`) — una data di consegna prima della data del documento. Il
  campo è la colonna fuori regola; la frase dice il documento, la data di consegna e la data del documento.

---

### Test

* `db/pgtap/vendite/test-data-consegna-vs-data-documento-v1.sql` — riga e testata, nei due versi.

---

### Note di migrazione

* 2026-10-13 — nasce dal collaudo delle date di consegna, insieme al guard di testata.
* 2026-12-23 — il nome del documento nel messaggio arriva da `script.fn_doc_etichetta`: quando la testata non c'è
  è la parola del documento e l'id («Ordine #12»), non più il codice del documento riscritto.

---

{% include-markdown "signature-core.md" %}
