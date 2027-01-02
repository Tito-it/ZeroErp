## 📘 Documentazione Concettuale – Vista `vendite.vw_ordini_riepilogo_iva_dettaglio`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine, che ne porta i totali
> * [config.iva](/dbzero/config/tabelle/iva) — i codici IVA
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_righe_iva_base](/dbzero/vendite/views/vw_ordini_righe_iva_base) — le righe che somma
> * [vendite.vw_preventivi_riepilogo_iva_dettaglio](/dbzero/vendite/views/vw_preventivi_riepilogo_iva_dettaglio) — il riepilogo del preventivo, che è congelato
> * [vendite.vw_ddt_riepilogo_iva_dettaglio](/dbzero/vendite/views/vw_ddt_riepilogo_iva_dettaglio) — il riepilogo della bolla
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_totali_ordine](/dbzero/vendite/funzioni/fn_ricalcola_totali_ordine) — ne fa i totali di testata
> * [script.fn_esigibilita_iva_documento](/dbzero/script/funzioni/fn_esigibilita_iva_documento) — esigibilità e scissione dei pagamenti

---

### 🎯 Scopo Principale

Il riepilogo IVA di un ordine: una riga per codice IVA e aliquota, con imponibile, imposta, arrotondamento e totale.

È ciò che mostrano il dettaglio dell'ordine e la stampa, ed è da qui che vengono i totali di testata. Un ordine senza righe attive non ha riepilogo.

---

### Si calcola ogni volta

Se cambia una riga, il riepilogo cambia con lei. Sulla testata restano scritti solo i totali. Il preventivo invece congela il suo, perché è un'offerta e deve restare confrontabile nel tempo; l'ordine è un documento di lavoro.

Non c'è un id: una riga si riconosce da ordine, codice IVA e aliquota.

---

### Si arrotonda una volta sola, alla fine

1. Si sommano gli imponibili pieni delle righe con lo stesso codice IVA e la stessa aliquota.
2. Si arrotonda la **somma** a due decimali. Lo scarto non si butta: sta in `arrotondamento`, e il totale pieno resta ricostruibile.
3. L'imposta si calcola sull'imponibile già arrotondato.

Arrotondare riga per riga accumulerebbe l'errore. La regola è la stessa su tutti i documenti, e un test controlla che non si separino.

⚠️ Un'aliquota che non si conosce dà **imposta zero**, non un errore. Il perché va cercato nella vista di base.

---

### Natura, esigibilità e scissione

* La **natura** è sempre vuota: nasce col documento fiscale. Le colonne ci sono perché la forma sia la stessa degli altri riepiloghi.
* **Esigibilità** e **scissione dei pagamenti** escono per codice IVA, con l'azienda e il cliente dell'ordine, dalla stessa regola delle righe di fattura. Sono calcolate al momento.

---

### Chi vede che cosa

Gira con i permessi di chi interroga: di un ordine fuori dal perimetro non mostra niente.

---

### Test

* `db/pgtap/vendite/test-ordini-riepilogo-iva-totali.sql` — la somma per aliquota, i centesimi, i totali di testata.
* `db/pgtap/vendite/test-riepilogo-iva-equivalenza-cross-doc.sql` — la stessa regola su tutti i documenti.

---

### Note di migrazione

* 2026-10-01 — esigibilità e scissione non sono più sempre vuote (brief-db-esigibilita-iva-per-cassa-emittente).

---

{% include-markdown "signature-core.md" %}
