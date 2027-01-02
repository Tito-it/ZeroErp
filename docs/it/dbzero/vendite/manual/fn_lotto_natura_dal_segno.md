## 📘 Documentazione Concettuale – Funzione `vendite.fn_lotto_natura_dal_segno`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le attività, con la natura e la marca `natura_dal_segno`
> * [config.nature_doc_fiscale](/dbzero/config/tabelle/nature_doc_fiscale) — fattura e nota di credito
>
> Approfondimento funzioni:
>
> * [vendite.fn_build_fattura_key](/dbzero/vendite/funzioni/fn_build_fattura_key) — la chiave di testata, la stessa che userà la fattura
> * [vendite.fn_libera_attivita_fatturabili](/dbzero/vendite/funzioni/fn_libera_attivita_fatturabili) · [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — ritirano la marca
> * [vendite.fn_popola_fatture_rettifiche](/dbzero/vendite/funzioni/fn_popola_fatture_rettifiche) — la nota cita le fatture dei pezzi stornati
> * [vendite.fn_correzione_riprendi_attivita](/dbzero/vendite/funzioni/fn_correzione_riprendi_attivita) — la richiama quando una fattura si corregge
>
> Guide:
>
> * [La natura la dà il segno del documento](/guide/fatturazione#la-natura-la-da-il-segno-del-documento) — la regola, nel processo

---

### 🎯 Scopo Principale

Decide la natura delle attività di un lotto prima che nascano le testate: **un documento che somma negativo è una nota di credito.**
Restituisce quante attività sono diventate nota di credito.

---

### Come decide

1. **Ricomincia da capo.** Le marche già messe sul lotto si ritirano, e le attività tornano fattura: si può rieseguire.
2. **Raggruppa** le attività fattura del lotto, bloccate e non ancora fatturate, per **chiave di testata**: la stessa che userà la
   fattura, quindi i gruppi sono i documenti che nasceranno. Somma quantità per prezzo.
3. **Nei gruppi sotto zero** le attività diventano nota di credito, con la marca. La testata nasce poi nota di credito dalla chiave, col
   suo registro e la sua serie.

---

### Il segno è del documento

* Non è della commessa: una commessa può dare più documenti.
* Il documento **misto** a totale negativo è una nota di credito con dentro la riga positiva. A totale zero o positivo resta una fattura.
* ⛔ Le attività **nate** nota di credito, cioè l'accredito di un reso, sono un gruppo loro e non si toccano. Se le decidesse il segno, un
  accredito in una commessa con altri addebiti finirebbe compensato in una fattura, e perderebbe il legame con la riga che rettifica.

---

### ⭐ Perché un verbo sul lotto, e non dentro la chiave

La chiave nasce un'attività alla volta, e a quel punto il totale del documento non esiste. Calcolarlo lì vorrebbe dire ricalcolare le
chiavi di tutto il lotto per ogni attività.

---

### Quando si chiama

Nel giro della pipeline una volta per lotto, quando le attività sono già in lavorazione e prima delle testate, nella stessa
transazione. Nella correzione di una fattura numerata si richiama dopo aver ripreso le attività: il segno deve ridire ciò che la fattura
è già.

---

### La marca si ritira

La natura decisa dal segno vale per quel documento. La ritirano la liberazione dell'attività e la riemissione dalla commessa: un'attività
che torna libera è di nuovo una fattura, e il giro dopo decide da capo.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — lotto mancante o non positivo.
* `E_LOTTO_NON_TROVATO` — il lotto non esiste o non si vede.
* `E_CONFIG_MANCANTE` — nel vocabolario manca la natura fattura o quella nota di credito.

---

### Test

* `db/pgtap/vendite/test-lotto-natura-dal-segno-v1.sql` — soli storni, misto negativo, misto positivo, accredito di un reso,
  rieseguibile, liberazione, citazione delle fatture.

---

### Note di migrazione

* 2026-10-31 — nasce (regola decisa da Tid).

---

{% include-markdown "signature-core.md" %}
