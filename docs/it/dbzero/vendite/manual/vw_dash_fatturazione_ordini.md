## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_fatturazione_ordini`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) · [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — il documento
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le attività nate dalle sue righe
> * [config.stati_doc_ordini](/dbzero/config/tabelle/stati_doc_ordini) — lo stato e il suo significato
>
> Approfondimento viste:
>
> * [vendite.vw_dash_fatturazione_documenti](/dbzero/vendite/views/vw_dash_fatturazione_documenti) — l'unione delle aree, da cui si legge
> * [vendite.vw_dash_fatturazione_ddt](/dbzero/vendite/views/vw_dash_fatturazione_ddt) — la bolla, che porta ciò che è già spedito
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_ordini_da_pushare](/dbzero/vendite/funzioni/fn_list_ordini_da_pushare) — gli ordini da mandare in commessa, con lo stesso criterio
> * [vendite.fn_ordine_riga_qta_riconsegna](/dbzero/vendite/funzioni/fn_ordine_riga_qta_riconsegna) — la merce resa da rispedire
> * [script.fn_segment_key](/dbzero/script/funzioni/fn_segment_key) — la chiave che lega la riga alla sua attività
> * [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — la formula del valore
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — perché ordini e bolle non si sommano
> * [Gestione ordini](/guide/gestione-ordini) — quando fattura un ordine

---

### 🎯 Scopo Principale

Gli ordini nei cruscotti della fatturazione: una riga per ordine, con quanto vale, quanto è già passato in commessa e perché il resto è fermo.

---

### ⭐ Chi fattura cambia tutto

Ogni ordine dice quando si fattura: alla **conferma**, alla **spedizione** o alla **consegna**. Nel primo caso fattura l'ordine; negli altri due fatturano le sue
bolle. Da questo dipendono due cose.

**Il motivo.** Un ordine che fattura con le bolle non andrà mai in commessa da sé. Segnalarlo come «non mandato» sarebbe un falso allarme perpetuo, con un'azione che
il sistema rifiuta. Il suo motivo è `IN_ATTESA_DDT`, che è fisiologico: l'ordine resta nel serbatoio, perché è aperto, e non entra nel backlog, perché non c'è
niente da fare su di lui.

**Il valore.** Un ordine che fattura alla conferma vale per intero. Un ordine che fattura con le bolle vale solo **ciò che resta da spedire**: quello che è partito lo
porta la bolla. Merce resa che va rispedita torna fra ciò che resta.

Un ordine da 1.000 euro che fattura alla consegna, spedito a metà, mostra 500, e la bolla gli altri 500. A valore pieno il serbatoio ne conterebbe 1.500 per una
fattura da 1.000.

⚠️ Con la conferma la misura ridotta sarebbe un errore: un ordine tutto spedito e non ancora in commessa varrebbe zero, e la bolla non compenserebbe, perché non
fatturerà mai.

---

### Quando una riga è passata avanti

Quando la sua attività di commessa è **emessa**. È lo stesso criterio che toglie la riga da quelle da mandare. Un'attività in commessa ma non emessa vuol dire che la riga è
ancora ferma.

Contano solo le righe attive. L'ordine è passato avanti quando lo sono tutte, e ne ha almeno una.

---

### Perché è fermo

* `DOC_BOZZA` — è ancora in bozza;
* `IN_ATTESA_DDT` — lo fattura la bolla;
* `PUSH_NON_ESEGUITO` — fattura alla conferma, e nessuna riga è andata in commessa;
* `PUSH_PARZIALE` — ne è andata solo una parte.

⚠️ **L'evasione non dice niente sulla commessa.** Un ordine risulta evaso per ciò che hanno spedito le bolle: può essere evaso e avere ancora righe da mandare in
commessa.

Il mese è quello della data dell'ordine, che una competenza sua non ce l'ha.

---

### ⚠️ Che cosa oggi non copre

* **Lo sconto di riga non arriva in commessa.** Qui il valore è scontato, ma l'invio manda in commessa il prezzo **pieno**, e la fattura nasce da quello. Una riga da 100
  con il 10% di sconto vale 90 in questa vista e 100 fra le commesse. Nessun errore lo segnala (TR-1).

---

### Per ordinare per numero

Anno, serie e progressivo sono quelli dell'ordine. Il progressivo è il numero nudo del registro: il codice come testo non dà l'ordine quando le cifre
aumentano.

---

### Chi vede che cosa

Ogni operatore vede gli ordini delle sue aziende.

---

### Test

* `db/pgtap/vendite/test-vw-dash-fatturazione-v1.sql` — l'area dentro l'unione.
* `db/pgtap/vendite/test-vw-dash-fatturazione-ordini-trigger-v1.sql` — chi fattura, e il motivo.
* `db/pgtap/vendite/test-vw-dash-fatturazione-ordini-residuo-v1.sql` — ciò che resta da spedire.

---

### Note di migrazione

* 2026-07-18 — motivo e valore dipendono da chi fattura.
* 2026-09-28 — la formula del valore passa nella sua sede unica.

---

{% include-markdown "signature-core.md" %}
