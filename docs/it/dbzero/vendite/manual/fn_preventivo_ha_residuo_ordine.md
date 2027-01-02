## 📘 Documentazione Concettuale – Funzione `vendite.fn_preventivo_ha_residuo_ordine`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_righe_smistabili_ordine](/dbzero/vendite/views/vw_preventivi_righe_smistabili_ordine) — quali righe contano: il predicato sta lì
>
> Approfondimento funzioni:
>
> * [vendite.fn_preventivo_ha_residuo_commessa](/dbzero/vendite/funzioni/fn_preventivo_ha_residuo_commessa) — la gemella dei servizi
> * [vendite.fn_push_preventivo_a_ordine](/dbzero/vendite/funzioni/fn_push_preventivo_a_ordine) — lo smistamento verso l'ordine
> * [vendite.fn_preventivo_proietta_stato_smistamento](/dbzero/vendite/funzioni/fn_preventivo_proietta_stato_smistamento) — accettato o evaso, dai due residui
> * [script.fn_available_actions_preventivo](/dbzero/script/funzioni/fn_available_actions_preventivo) — il pulsante «Genera ordine»
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — lo smistamento

---

### 🎯 Scopo Principale

Dice se il preventivo ha ancora merce da portare in un ordine, cioè se «Genera ordine» avrebbe effetto.

È la metà «merce» di una coppia: i servizi li guarda `vendite.fn_preventivo_ha_residuo_commessa`. Una riga va da una parte sola, secondo la
sua natura di vendita. I servizi ricorrenti non c'entrano: sul preventivo non entrano.

---

### ⭐ Il predicato non sta qui

La funzione chiede soltanto se la vista delle righe smistabili ha almeno una riga per questo preventivo. È la stessa vista da cui lo
smistamento copia le righe: il pulsante acceso e l'ordine generato parlano delle stesse righe.

---

### Che cosa se ne fa chi la chiama

* la capability del preventivo accende «Genera ordine»;
* la proiezione dello stato porta il preventivo a `EVASO` quando non resta residuo né qui né sui servizi, e lo riporta accettato quando uno
  dei due ne ha di nuovo, per esempio all'annullo dell'ordine.

⚠️ **Lo stato del documento non si guarda qui**: che si smisti solo da accettato lo decide chi chiama. Un preventivo senza merce, o che non
esiste, risponde semplicemente che non c'è residuo.

---

### Test

* `db/pgtap/script/test-fn-available-actions-preventivo-genera-ordine-v1.sql` — il pulsante acceso e spento.
* `db/pgtap/vendite/test-annullo-commessa-v1.sql` — la merce e i servizi dello stesso preventivo, uno indipendente dall'altro.

---

### Note di migrazione

* 2026-10-12 — il passaggio a evaso, prima del backend, è della proiezione nel database (brief-db-annullo-a-valle-riapre-a-monte).

---

{% include-markdown "signature-core.md" %}
