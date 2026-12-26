## 📘 Documentazione Concettuale – Funzione `vendite.fn_prezzi_legame_fuori_perimetro_conta`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_prezzi_legame_oltre_la_fine](/dbzero/vendite/funzioni/fn_prezzi_legame_oltre_la_fine) — i prezzi nel perimetro
> * [script.fn_check_legame_distinta_chiudibile](/dbzero/script/funzioni/fn_check_legame_distinta_chiudibile) — l'unica che la legge
> * [script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro) — chi legge il numero
>
> Guide:
>
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) §6.5 — una modifica che tocca un'altra azienda

---

### 🎯 Scopo Principale

Quanti prezzi bundle di un legame di distinta vanno oltre una data di fine **in listini che chi agisce non vede**. È il
complemento di `vendite.fn_prezzi_legame_oltre_la_fine`, che rende i prezzi nel perimetro.

---

### ⚠️ Il numero non si mostra

La distinta è comune a tutte le aziende, i listini no: la chiusura toccherebbe anche quei prezzi, e per questo si ferma. Che
ci siano, e quanti, non spetta a chi non li vede. La check mette il numero in un motivo e lo passa da
`script.fn_motivo_fuori_perimetro`: lo leggono il SUPER_ADMIN che ha scelto un'azienda di lavoro e i processi.

Con la data vuota risponde zero.

---

### Test

* `db/pgtap/catalogo/test-chiudi-legame-con-prezzi-v1.sql` (15-17) — il prezzo di un'altra azienda ferma la chiusura, e il
  lettore della finestra non ne dice niente.

---

{% include-markdown "signature-core.md" %}