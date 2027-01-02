## 📘 Documentazione Concettuale – Tabella `vendite.resi_righe_riconsegne`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la riga di reso
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga della bolla che rispedisce
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — la gemella: ciò che non si rispedirà
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — lo stesso legame, per l'ordine
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_riconsegnare](/dbzero/vendite/views/vw_resi_da_riconsegnare) — la coda
> * [vendite.vw_resi_righe_dettaglio](/dbzero/vendite/views/vw_resi_righe_dettaglio) — lo stato della riconsegna, anche delle righe chiuse
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_ddt_riconsegna](/dbzero/vendite/funzioni/fn_genera_ddt_riconsegna) — la scrive
> * [vendite.fn_ddt_riga_correggi_qta_evasa](/dbzero/vendite/funzioni/fn_ddt_riga_correggi_qta_evasa) — ne corregge la quantità
> * [vendite.fn_ddt_riga_ritira_legami](/dbzero/vendite/funzioni/fn_ddt_riga_ritira_legami) — la toglie
> * [vendite.trgfn_resi_riconsegne_guard](/dbzero/vendite/funzioni/trgfn_resi_riconsegne_guard) — non più di quanto reso
> * [vendite.trgfn_ddt_riga_legame_guard](/dbzero/vendite/funzioni/trgfn_ddt_riga_legame_guard) — il legame non si tocca a mano
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso e la riconsegna

---

### 🎯 Scopo Principale

Le riconsegne di una riga di reso: quale riga di bolla la rispedisce al cliente, e per quanti pezzi.

Una quantità resa si può rispedire in più volte, con più bolle: una riga della tabella per ognuna. È lo stesso disegno del legame fra ordine e bolla.

---

### Lo stato si calcola

Non c'è una colonna di stato. Dice tutto il confronto fra la quantità resa, quella rispedita e quella a cui si è rinunciato: da riconsegnare, parziale, completata, o chiusa con una rinuncia. Lo mostrano la coda e il dettaglio delle righe di reso.

---

### Due legami per la stessa bolla

Se dietro il reso c'è un ordine, la bolla di riconsegna ha anche il legame con l'ordine, che ne richiude il residuo. Qui si legge a quale **reso** va attribuita la merce rispedita, là lo stato dell'**ordine**.

---

### Le regole

* La riga di reso dev'essere per riconsegna (`E_RESO_RICONSEGNA_TIPO_NON_VALIDO`).
* Rispedito e rinunciato, insieme, non superano la quantità resa (`E_RESO_RICONSEGNA_SUPERA_RESO`).
* La stessa riga di reso sta una volta sola sulla stessa riga di bolla.
* Si inserisce e si cambia solo con la **bolla** in bozza (`E_RIGA_DOC_NON_BOZZA`). Conta lo stato della bolla di riconsegna, non quello del reso, che è già confermato.

---

### ⛔ Chi la scrive

Nasce con la bolla di riconsegna. Dopo, non la cambia nessuno a mano (`E_DDT_LEGAME_EVASIONE_SOLO_DA_VERBO`):

* la **quantità** la corregge il verbo che cambia insieme la riga di bolla;
* si **toglie** quando si toglie la riga dalla bolla in bozza, o quando la bolla si annulla. La quantità torna allora da riconsegnare.

Finché ne esiste una, il reso non si annulla.

---

### Perimetro

La vede chi opera per l'azienda del reso.

---

### Test

* `db/pgtap/vendite/test-resi-motore-v1.sql` — la riconsegna in due volte, e il reso che non si annulla più.
* `db/pgtap/vendite/test-ponte-riconsegna-copre-riga-v1.sql` — il legame copre tutta la riga di bolla.
* `db/pgtap/vendite/test-resi-rinunce-fondamenta-v1.sql` — il tetto al netto delle rinunce.
* `db/pgtap/rls/test-rls-resi-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-07-13 — nasce col reso di vendita (brief-db-resi-vendita).
* 2026-07-26 — il tetto tiene conto delle rinunce (brief-db-chiusura-riconsegna-reso-definitivo).

---

{% include-markdown "signature-core.md" %}
