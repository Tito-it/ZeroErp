## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_resi_riconsegne_guard`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — la tabella che protegge
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — l'altra uscita, che consuma la stessa quantità
> * [config.tipi_reso](/dbzero/config/tabelle/tipi_reso) — se il reso è per riconsegna
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_resi_rinunce_guard](/dbzero/vendite/funzioni/trgfn_resi_rinunce_guard) — il gemello delle rinunce
> * [vendite.fn_resi_riga_residuo_riconsegna](/dbzero/vendite/funzioni/fn_resi_riga_residuo_riconsegna) — lo stesso conto, per chi legge
> * [vendite.trgfn_ordini_ful_guard_consistenza](/dbzero/vendite/funzioni/trgfn_ordini_ful_guard_consistenza) — la regola sorella, sull'ordine
> * [vendite.trgfn_ddt_riga_legame_guard](/dbzero/vendite/funzioni/trgfn_ddt_riga_legame_guard) — chi può cambiare o togliere il legame

---

### 🎯 Scopo Principale

Impedisce di rispedire al cliente più merce di quanta ne abbia resa per essere riconsegnata.

---

### Le regole

1. La quantità è positiva.
2. La riga di reso è **per riconsegna**: su una riga a credito non c'è niente da rispedire.
3. Rispedito e rinunciato, insieme, non superano la quantità resa.

---

### ⭐ Perché conta anche le rinunce

Rispedire e rinunciare sono le due uscite della stessa quantità. Se questo controllo guardasse solo le riconsegne, su una riga da 10 con 7 rinunciati lascerebbe rispedire 10 pezzi: 17 usciti su 10 resi.

Per questo la regola si presidia dai **due lati**, qui e in `vendite.trgfn_resi_rinunce_guard`. Uno solo non basta, e si cambiano insieme.

Il conto è scritto qui e non preso da `vendite.fn_resi_riga_residuo_riconsegna` perché in modifica deve escludere la riga che sta cambiando.

---

### 🔒 Il lucchetto

Blocca la riga di reso, le sue riconsegne e le sue rinunce. È la riga di reso a mettere in fila una riconsegna e una rinuncia che arrivano insieme.

---

### Codici errore

* `E_QTA_NON_POSITIVA` — quantità vuota, zero o negativa.
* `E_RESO_RICONSEGNA_TIPO_NON_VALIDO` — la riga di reso non è per riconsegna.
* `E_RESO_RICONSEGNA_SUPERA_RESO` — si rispedirebbe più di quanto resta.

---

### Test

* `db/pgtap/vendite/test-resi-rinunce-fondamenta-v1.sql` — la riconsegna oltre ciò che resta, al netto delle rinunce.
* `db/pgtap/vendite/test-resi-motore-v1.sql` — la riconsegna in due volte.

---

### Note di migrazione

* 2026-07-13 — nasce col reso di vendita (brief-db-resi-vendita).
* 2026-07-26 — conta anche le rinunce (brief-db-chiusura-riconsegna-reso-definitivo).

---

{% include-markdown "signature-core.md" %}
