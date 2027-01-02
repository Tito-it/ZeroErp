## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ordini_ful_guard_consistenza`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — la tabella su cui è montata
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — la riga d'ordine
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga di bolla
>
> Approfondimento funzioni:
>
> * [vendite.fn_ordine_riga_qta_riconsegna](/dbzero/vendite/funzioni/fn_ordine_riga_qta_riconsegna) — ciò che un reso riapre
> * [script.fn_natura_e_merce](/dbzero/script/funzioni/fn_natura_e_merce) — che cosa è un onere
> * [script.fn_check_ordine_evadibile](/dbzero/script/funzioni/fn_check_ordine_evadibile) — lo stato dell'ordine, che qui non si guarda
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — evadere un ordine

---

### 🎯 Scopo Principale

Controlla che una riga di bolla possa evadere una riga d'ordine, e per quella quantità: stesso articolo, stessa unità, stesso cliente, e non più di quanto resta.

Vale per ogni strada che scrive il legame: la copia dell'ordine in bolla, la correzione della quantità evasa, un legame scritto a mano.

---

### Le regole, in ordine

1. La quantità evasa è maggiore di zero.
2. Le due righe esistono.
3. **Stesso articolo.**
4. **Stessa unità** operativa, quando c'è su tutte e due.
5. **Stesso cliente**: il billing account della bolla è quello dell'ordine. Un documento che esegue un ordine ha il cliente dell'ordine.
6. **L'onere passa intero.**
7. **Non oltre il residuo.**

Parla la prima che non torna.

---

### Il residuo conta anche i resi

Il residuo è l'ordinato, meno ciò che gli altri legami hanno già evaso, più ciò che un reso ha riaperto. Senza l'ultimo pezzo la rispedizione di una merce resa sarebbe rifiutata.

Quando si corregge un legame, la sua quantità di prima non conta: conta quella nuova.

---

### ⭐ L'onere passa una volta sola, e intero

Un onere non si evade a pezzi: entra nella prima bolla con tutta la sua quantità, e il legame è il suo «già passato». Un legame parziale è rifiutato (`E_ORD_FUL_ONERE_NON_INTERO`); una seconda copia intera la ferma il residuo.

La regola sta qui, e non nella funzione che copia l'ordine, perché valga per ogni strada.

---

### Due operatori insieme

Prima di contare, la riga d'ordine e i suoi legami si prendono in esclusiva. Due bolle create nello stesso momento sulla stessa riga si mettono in fila, e la seconda vede ciò che ha evaso la prima.

---

### ⚠️ Che cosa oggi non copre

* **La frase del residuo mostra i numeri sbagliati.** `E_QTA_SUPERA_RESIDUO` riceve più valori dei posti che ha: chi la legge trova, sotto «residuo», la quantità già evasa. Il rifiuto è giusto, la frase no; i valori veri stanno nel contesto
  dell'errore. (OR-2)
* **Lo stato dell'ordine.** Che un ordine sia evadibile lo controlla il verbo che genera la bolla, non questo guard: un legame scritto per un'altra strada verso un ordine in bozza o annullato passa. (OR-6)

---

### Codici errore

* `E_QTA_NON_POSITIVA` — quantità vuota, zero o negativa.
* `E_FULFILL_NOT_FOUND` — una delle due righe non c'è, o non è visibile.
* `E_ARTICOLO_MISMATCH`, `E_UOM_MISMATCH` — articolo o unità diversi.
* `E_DOC_CLIENTE_DIVERSO_DA_SORGENTE` — la bolla è di un altro cliente.
* `E_ORD_FUL_ONERE_NON_INTERO` — l'onere non passa intero.
* `E_QTA_SUPERA_RESIDUO` — si evade più di quanto resta.

---

### Test

* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — il tetto alla correzione.
* `db/pgtap/vendite/test-esecutivi-ba-coppia-v1.sql` — il cliente.
* `db/pgtap/vendite/test-ordine-onere-copia-push-v1.sql` — l'onere intero.
* `db/pgtap/vendite/test-resi-motore-v1.sql` — la rispedizione di un reso.

---

### Note di migrazione

* 2026-07-13 — il residuo tiene conto dei resi.
* 2026-10-09 — il cliente: prima la bolla di un cliente poteva evadere l'ordine di un altro (brief-db-esecutivi-ba-coppia).
* 2026-11-03 — l'onere passa intero (brief-db-addebito-trasporto-ordine).

---

{% include-markdown "signature-core.md" %}
