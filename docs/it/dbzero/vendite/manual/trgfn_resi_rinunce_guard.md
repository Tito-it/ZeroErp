## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_resi_rinunce_guard`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — la tabella che protegge
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la quantità resa
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — l'altra uscita, che consuma la stessa quantità
> * [config.tipi_reso](/dbzero/config/tabelle/tipi_reso) — se il reso è per riconsegna
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_resi_riconsegne_guard](/dbzero/vendite/funzioni/trgfn_resi_riconsegne_guard) — il gemello delle riconsegne
> * [vendite.fn_resi_riga_residuo_riconsegna](/dbzero/vendite/funzioni/fn_resi_riga_residuo_riconsegna) — lo stesso conto, per chi legge
> * [vendite.trgfn_ordini_ful_guard_consistenza](/dbzero/vendite/funzioni/trgfn_ordini_ful_guard_consistenza) — la regola sorella, sull'ordine

---

### 🎯 Scopo Principale

Impedisce di rinunciare a più merce di quanta ne sia stata resa per essere riconsegnata.

---

### Le regole

1. La quantità è positiva.
2. La riga di reso è **per riconsegna**: a una merce a credito, che non doveva tornare, non c'è niente a cui rinunciare.
3. Rispedito e rinunciato, insieme, non superano la quantità resa.

---

### ⭐ La stessa regola, dai due lati

Rispedire e rinunciare sono le due uscite della stessa quantità. Il gemello `vendite.trgfn_resi_riconsegne_guard` fa lo stesso conto quando si rispedisce. Se uno dei due guardasse solo la sua tabella, su una riga da 10 con 7 rinunciati si potrebbero rispedire 10 pezzi. Si cambiano insieme.

Il conto è scritto qui e non preso da `vendite.fn_resi_riga_residuo_riconsegna` perché in modifica deve escludere la riga che sta cambiando: è lo stesso conto su un insieme diverso.

---

### 🔒 Il lucchetto

Blocca la riga di reso, le sue riconsegne e le sue rinunce. È la riga di reso a mettere in fila una rinuncia e una riconsegna che arrivano insieme, e protegge anche chi scrive senza passare dalle operazioni del reso.

---

### Codici errore

* `E_QTA_NON_POSITIVA` — quantità vuota, zero o negativa.
* `E_RESO_RICONSEGNA_TIPO_NON_VALIDO` — la riga di reso non è per riconsegna. È lo stesso codice del gemello.
* `E_RESO_RINUNCIA_SUPERA_RESO` — si rinuncerebbe a più di quanto resta.

---

### Test

* `db/pgtap/vendite/test-resi-rinunce-fondamenta-v1.sql` — la rinuncia oltre ciò che resta, e quella ripetuta, che è ammessa.

---

### Note di migrazione

* 2026-07-26 — nasce con le rinunce (brief-db-chiusura-riconsegna-reso-definitivo).

---

{% include-markdown "signature-core.md" %}
