## 📘 Documentazione Concettuale – Funzione `vendite.fn_contributo_arrotondamento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_arrotondamenti_scope](/dbzero/vendite/tabelle/fatture_arrotondamenti_scope) — il saldo a cui il contributo va
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — chi lo calcola
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — chi lo storna
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il riporto dell'arrotondamento, con un esempio

---

### 🎯 Scopo Principale

Dice quanto una fattura ha chiesto in più o in meno del dovuto per effetto dell'arrotondamento: precedente più
attuale. È positivo se ha chiesto di più, negativo se ha chiesto di meno; un importo vuoto vale zero.

È lo stesso numero che si legge sulla fattura come differenza fra il totale a pagare e la somma di totale documento
e fondi.

---

### ⚠️ Non basta l'attuale

Una fattura può avere l'arrotondamento attuale a zero e un contributo diverso da zero: quando il riporto delle altre
la rende già tonda. Chi guarda il solo attuale la salta, e il saldo dell'ambito resta sbagliato. Per questo la somma
sta in una funzione sola.

---

### Test

* `vendite/test-arrotondamento-riporto-v1.sql` — la somma, i casi vuoti, il saldo che ne nasce, il legame.
* `vendite/test-arrotondamento-ambito-idempotenza-v1.sql` — lo storno di una fattura che ha solo il riporto.

---

{% include-markdown "signature-core.md" %}
