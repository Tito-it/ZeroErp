## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_commesse_attivita_guard_prezzo_rettifica`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la tabella su cui è montato
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la riga di fattura da cui il prezzo è copiato
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — l'accredito che la rettifica esegue
>
> Approfondimento funzioni:
>
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — crea la rettifica
> * [vendite.trgfn_commesse_attivita_guard_quantita_immutabile](/dbzero/vendite/funzioni/trgfn_commesse_attivita_guard_quantita_immutabile) — il gemello sulla quantità

---

### 🎯 Scopo Principale

Impedisce di cambiare il prezzo di una riga di rettifica, e il suo blocco. Quel prezzo non è un dato da tenere aggiornato: è una
citazione della riga di fattura che la rettifica corregge.

---

### ⭐ Una citazione non si aggiorna

Quando `vendite.fn_accredita_riga_reso` crea la rettifica, **copia** il prezzo dalla riga di fattura: non lo ricalcola e non lo rilegge
dal listino. È la condizione perché la nota di credito corrisponda al documento che dichiara di correggere. Cambiarlo vorrebbe dire
accreditare al cliente un importo diverso da quello che gli è stato fatturato.

---

### Blocca il cambiamento, non la scrittura

Riscrivere lo stesso valore passa: è ciò che permette alla madre delle righe di ripassare su una riga già scritta.

---

### ⚠️ Vale in qualunque stato, a differenza del gemello

Il guard sulla quantità agisce solo su righe già emesse, perché protegge **un fatto già uscito**. Questo protegge **una citazione**, che è
sbagliata anche prima di uscire. Anzi soprattutto prima: è lì che il riallineamento, la variazione eccezionale e lo sblocco del prezzo la
toccherebbero.

---

### Perché sta nel database

Quel prezzo il backend lo scrive direttamente sulla riga, senza passare da una funzione madre. Un controllo applicativo sarebbe una
convenzione: chiunque scrivesse la colonna per un'altra strada lo aggirerebbe senza accorgersene.

---

### ⛔ Nessuna porta di manutenzione

Il gemello sulla quantità riconosce la porta del reset del lotto. Questo **no**, deliberatamente: il reset riporta indietro lo stato di
emissione e non tocca il prezzo, quindi non incontra mai questo guard. Una porta di servizio sul prezzo di una nota di credito deve
essere una decisione, non un'eredità copiata dal guard accanto.

`prezzo_da_riallineare` non è fra le colonne protette: è un segnale, non il prezzo.

---

### Codici errore

* `E_COMMESSA_ATTIVITA_PREZZO_RETTIFICA_IMMUTABILE` — cambia il prezzo, o il suo blocco, su una rettifica. Il contesto porta i valori
  vecchi e nuovi di tutti e due.

---

### Test

* `db/pgtap/vendite/test-rettifica-non-annullabile-e-prezzo-immutabile-v1.sql` — il prezzo fermo sulla rettifica.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il guard parla prima degli altri della tabella.

---

### Note di migrazione

* 2026-08-21 — nasce (brief-design-note-credito-resi).

---

{% include-markdown "signature-core.md" %}
