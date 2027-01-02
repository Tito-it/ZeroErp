## 📘 Documentazione Concettuale – Vista `vendite.vw_ddt_riepilogo_iva_dettaglio`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla
> * [config.iva](/dbzero/config/tabelle/iva) — i codici IVA
>
> Approfondimento viste:
>
> * [vendite.vw_ddt_righe_iva_base](/dbzero/vendite/views/vw_ddt_righe_iva_base) — le righe che somma, e quali restano fuori
> * [vendite.vw_preventivi_riepilogo_iva_dettaglio](/dbzero/vendite/views/vw_preventivi_riepilogo_iva_dettaglio) — il riepilogo del preventivo, che è congelato
>
> Approfondimento funzioni:
>
> * [script.fn_esigibilita_iva_documento](/dbzero/script/funzioni/fn_esigibilita_iva_documento) — esigibilità e scissione dei pagamenti

---

### 🎯 Scopo Principale

Il riepilogo IVA di una bolla: una riga per codice IVA e aliquota, con imponibile, imposta, arrotondamento e totale.

Una bolla senza prezzi non ha riepilogo: nessuna riga, non righe a zero.

---

### ⚠️ Si calcola ogni volta, e non si unisce a quello del preventivo

Se cambia una riga della bolla, il riepilogo cambia con lei. Quello del preventivo ha quasi le stesse colonne ma legge una copia congelata.

⛔ Le due viste non vanno unificate. Il preventivo congela perché è un'offerta, e deve restare confrontabile nel tempo. La bolla ricalcola perché è un documento logistico che fino alla fattura può ancora muoversi. Il congelamento definitivo è della fattura.

---

### Si arrotonda una volta sola, alla fine

1. Si sommano gli imponibili pieni delle righe con lo stesso codice IVA e la stessa aliquota.
2. Si arrotonda la **somma** a due decimali. Lo scarto non si butta: sta in `arrotondamento`, e il totale pieno resta ricostruibile.
3. L'imposta si calcola sull'imponibile già arrotondato.

Arrotondare riga per riga accumulerebbe l'errore.

⚠️ Un'aliquota che non si conosce dà **imposta zero**, non un errore. Il perché va cercato nella vista di base.

---

### Natura, esigibilità e scissione

* La **natura** è sempre vuota: nasce col documento fiscale. Le colonne ci sono perché la forma sia la stessa degli altri riepiloghi.
* **Esigibilità** e **scissione dei pagamenti** escono per codice IVA, con l'azienda e il cliente della bolla, dalla stessa regola delle righe di fattura. Sono calcolate al momento. Senza cliente sono vuote.

---

### Chi vede che cosa

Gira con i permessi di chi interroga: di una bolla fuori dal perimetro non mostra niente.

---

### Test

* `db/pgtap/vendite/test-ddt-riepilogo-iva.sql` — la somma e l'arrotondamento, lo sconto, le righe escluse, la bolla senza prezzi.

---

### Note di migrazione

* 2026-10-01 — esigibilità e scissione non sono più sempre vuote (brief-db-esigibilita-iva-per-cassa-emittente).

---

{% include-markdown "signature-core.md" %}
