## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_fatturazione_preventivi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) · [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — il documento
> * [config.stati_doc_preventivi](/dbzero/config/tabelle/stati_doc_preventivi) — lo stato e il suo significato
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_smistamento_righe](/dbzero/vendite/views/vw_preventivi_smistamento_righe) — dove è finita ogni riga
> * [vendite.vw_dash_fatturazione_documenti](/dbzero/vendite/views/vw_dash_fatturazione_documenti) — l'unione delle aree, da cui si legge
>
> Approfondimento funzioni:
>
> * [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — la formula del valore
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — le lenti viste dall'operatore
> * [Gestione preventivi](/guide/gestione-preventivi) — lo smistamento delle righe

---

### 🎯 Scopo Principale

I preventivi nei cruscotti della fatturazione: una riga per preventivo, con quanto vale, quanto è già passato avanti e perché il resto è fermo.

Di un preventivo rivisto c'è **solo la revisione attiva**.

---

### Quando una riga è passata avanti

Una riga accettata va in un ordine oppure direttamente in commessa. È passata avanti quando non è più **residua**: lo dice la vista dello smistamento, che è la
sede della regola. Nel ramo della commessa conta solo un'attività emessa.

Il preventivo è passato avanti quando lo sono tutte le sue righe, e ne ha almeno una. Uno accettato può essere passato avanti solo in parte, e restare
fermo: lo stato del documento da solo non basta a dirlo.

---

### Perché è fermo

* `DOC_BOZZA` — è ancora in bozza;
* `IN_ATTESA_ACCETTAZIONE` — è emesso, e aspetta il cliente;
* `RIGA_RESIDUA` — è accettato, con righe non ancora smistate.

Il significato dello stato viene dal vocabolario, non dal nome dello stato. Un preventivo annullato o rifiutato non ha un motivo, ed esce dai confronti.

---

### Il suo mese

È il mese di competenza scritto all'accettazione, quando c'è. Altrimenti il mese in cui comincia la validità, e se manca quello della data.

---

### Il valore

L'imponibile delle righe, con lo sconto della riga.

---

### ⚠️ Che cosa oggi non copre

* **Lo sconto di riga non arriva in commessa.** Qui il valore è scontato, ma l'invio diretto manda in commessa il prezzo **pieno**, e la fattura nasce da quello. Una riga
  da 100 con il 10% di sconto vale 90 in questa vista e 100 fra le commesse. Nessun errore lo segnala (TR-1).

---

### Per ordinare per numero

Anno, serie e progressivo sono sempre vuoti: il preventivo prende il codice dal catalogo dei formati, non da un registro. Le colonne ci sono perché l'unione le chiede
a ogni area.

---

### Chi vede che cosa

Ogni operatore vede i preventivi delle sue aziende.

---

### Test

* `db/pgtap/vendite/test-vw-dash-fatturazione-v1.sql` — l'area dentro l'unione.
* `db/pgtap/vendite/test-vw-dash-preventivi-revisione-attiva.sql` — la sola revisione attiva.

---

### Note di migrazione

* 2026-09-28 — la formula del valore passa nella sua sede unica.

---

{% include-markdown "signature-core.md" %}
