## 📘 Documentazione Concettuale – Funzione `vendite.fn_resi_riga_residuo_riconsegna`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la quantità resa
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — ciò che è stato rispedito
> * [vendite.resi_righe_rinunce](/dbzero/vendite/tabelle/resi_righe_rinunce) — ciò a cui si è rinunciato
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_riconsegnare](/dbzero/vendite/views/vw_resi_da_riconsegnare) — la coda delle riconsegne
> * [vendite.vw_resi_righe_dettaglio](/dbzero/vendite/views/vw_resi_righe_dettaglio) — il residuo sulla riga di reso
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_ddt_riconsegna](/dbzero/vendite/funzioni/fn_genera_ddt_riconsegna) — rispedisce fino a questo numero
> * [vendite.fn_chiudi_riconsegna_reso](/dbzero/vendite/funzioni/fn_chiudi_riconsegna_reso) — chiude fino a questo numero
> * [vendite.fn_resi_da_accreditare](/dbzero/vendite/funzioni/fn_resi_da_accreditare) — ne ricava se l'accredito è dovuto
> * [vendite.fn_ordine_riga_qta_riconsegna](/dbzero/vendite/funzioni/fn_ordine_riga_qta_riconsegna) — un'altra domanda, dal nome simile

---

### 🎯 Scopo Principale

Dice quanta merce di una riga di reso resta da lavorare, cioè da rispedire al cliente o da dichiarare definitiva.

È la quantità resa, meno quella già rispedita, meno quella a cui si è rinunciato. È il punto unico di questo conto per tutti quelli che lo **leggono**.

---

### ⚠️ Da non confondere con `vendite.fn_ordine_riga_qta_riconsegna`

| Funzione | La domanda |
| --- | --- |
| questa | quanto resta da lavorare su **questa riga di reso**? |
| `vendite.fn_ordine_riga_qta_riconsegna` | quanta merce resa pesa ancora sul residuo di **quella riga d'ordine**? |

La seconda toglie le rinunce ma **non** le riconsegne: la merce rispedita è già contata come evasa dal legame con l'ordine, e toglierla di nuovo la conterebbe due volte.

---

### È solo un conto

* **Non filtra** lo stato del reso, se la riga è attiva, né il tipo di reso: quei filtri li mette chi la chiama.
* **Una riga che non c'è vale zero**, non un errore: la leggono delle viste, su righe che possono sparire nel frattempo.
* **Non è mai negativa.** Che rispedito e rinunciato non superino il reso lo garantiscono i controlli delle due tabelle; qui si evita solo che un'incoerenza esca come numero negativo.

Un identificativo mancante o non valido invece è un errore di chi chiama.

---

### ⭐ Perché i due controlli non la usano

`vendite.trgfn_resi_riconsegne_guard` e `vendite.trgfn_resi_rinunce_guard` rifanno lo stesso conto per conto loro, ed è voluto: in modifica devono **escludere la riga che sta cambiando**, e questa funzione, pensata per leggere, non lo sa fare. Chi cambia il conto lo cambia in tre posti.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — riga di reso mancante o non valida.

---

### Test

* `db/pgtap/vendite/test-resi-rinunce-fondamenta-v1.sql` — il conto, la riga che non c'è, il parametro sbagliato.
* `db/pgtap/vendite/test-resi-rinunce-scenario-v1.sql` — zero dopo la chiusura, di nuovo pieno dopo la riapertura.

---

### Note di migrazione

* 2026-07-26 — nasce con le rinunce: lo stesso conto era scritto in più posti (brief-db-chiusura-riconsegna-reso-definitivo).

---

{% include-markdown "signature-core.md" %}
