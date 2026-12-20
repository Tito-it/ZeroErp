## 📘 Documentazione Concettuale – Funzione `script.fn_doc_scrivi_stato`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio) — la prima metà del verbo: il permesso, prima di scrivere
> * [script.trgfn_doc_stato_solo_dal_verbo](/dbzero/script/funzioni/trgfn_doc_stato_solo_dal_verbo) — la porta che questa funzione apre
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — la mappa: quale colonna porta lo stato
>
> Guide:
>
> * [Il modello del documento di vendita — il verbo](/guide/modello-documento-di-vendita#5-chi-cambia-lo-stato-il-verbo) — chi cambia lo stato

---

### 🎯 Scopo Principale

È la seconda metà del verbo di stato: scrive lo stato di un documento attraverso la porta, e passa da tutti i guard di sempre.

---

### La porta per quel documento, e poi com'era

Apre la porta solo per quella testata e quel documento (una variabile della transazione con l'identificativo interno della tabella e l'id del documento), scrive lo stato nella colonna che dice la mappa, e rimette la porta com'era. La scrittura passa da tutti i guard del documento: la matrice, le condizioni d'uscita dalla bozza, il numero, i legami.

La porta si rimette com'era, non si chiude: un verbo che cambia due documenti (il reso e poi la sua bolla) non lascia aperta quella del primo, e una scrittura annidata non chiude quella di chi l'ha chiamata.

---

### ⭐ Non è riservata, e non serve che lo sia

La porta chiede anche che chi scrive sia il proprietario della tabella: chiamata da un verbo che gira coi diritti del proprietario passa, chiamata dall'applicazione si ferma alla porta.

Il permesso lo controlla prima la prima metà del verbo. I passaggi di processo li scrive, con questa sola, il verbo che ne è la causa: le proiezioni di stato, la conferma e l'annullo del reso, le chiusure automatiche dei documenti scaduti.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — testata fuori mappa, id o stato mancanti, oppure nessuna riga toccata (il documento non esiste).

---

### Test

* `db/pgtap/script/test-doc-verbo-comune-e-porta-v1.sql` — la porta aperta per un documento solo e rimessa com'era, il rifiuto dall'applicazione.
* I test «stati dal vocabolario» di preventivo e ordine — i verbi che scrivono attraverso la porta.

---

### Note di migrazione

* 2026-10-25 — nasce col verbo comune del modello del documento.

---

{% include-markdown "signature-core.md" %}
