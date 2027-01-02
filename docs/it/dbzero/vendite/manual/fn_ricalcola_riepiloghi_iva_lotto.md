## 📘 Documentazione Concettuale – Funzione `vendite.fn_ricalcola_riepiloghi_iva_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le fatture del lotto
> * [vendite.fatture_riepiloghi_iva](/dbzero/vendite/tabelle/fatture_riepiloghi_iva) — i riepiloghi che si riscrivono
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_riepilogo_iva_fattura](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_fattura) — il riepilogo di una fattura
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — i totali di testata, subito dopo
> * [vendite.fn_genera_scadenze_lotto](/dbzero/vendite/funzioni/fn_genera_scadenze_lotto) — il passo dopo, che usa il totale a pagare
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — i task dello step EMESSA

---

### 🎯 Scopo Principale

Ricalcola i riepiloghi IVA e i totali di testata di tutte le fatture di un lotto. È il task `ricalcola_iva_lotto` dello step EMESSA.

---

### Una fattura alla volta, prima l'IVA e poi i totali

Per ogni fattura, in ordine di id, chiama il ricalcolo del riepilogo e subito dopo quello dei totali: il totale si compone sul
riepilogo appena scritto. Il lavoro è tutto delle due funzioni per fattura; qui c'è solo il giro sul lotto.

⚠️ Questo passo **produce il totale a pagare**: le rate vengono dopo, mai prima.

Un lotto senza fatture non è un errore: i conteggi sono a zero.

---

### La dimensione della fetta non cambia niente

`p_batch_size` divide l'elenco in fette, ma le fatture si lavorano una alla volta nella stessa transazione: il risultato, e il peso, sono
gli stessi con qualunque valore.

---

### ⚠️ Che cosa oggi non copre

* **Una fattura congelata ferma il task.** Il ricalcolo del riepilogo la rifiuta, e qui le fatture non si filtrano prima.
  `vendite.fn_genera_scadenze_lotto`, che gira nello stesso step, invece la salta e la conta (LO-5).
* **L'errore di una fattura ferma tutte le altre.** Non c'è una segnalazione per fattura: l'errore esce, e il lavoro del task torna
  indietro. Anche qui la funzione delle scadenze fa il contrario (LO-5).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto o dimensione della fetta mancanti o non positivi.
* Dalle due funzioni per fattura: i loro codici, che escono così come sono.

---

### Test

* `db/pgtap/vendite/test-ricalcola-riepiloghi-iva.sql` — il ricalcolo, per fattura e per lotto.

---

{% include-markdown "signature-core.md" %}
