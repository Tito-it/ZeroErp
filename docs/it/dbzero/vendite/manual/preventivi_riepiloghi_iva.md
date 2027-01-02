## 📘 Documentazione Concettuale – Tabella `vendite.preventivi_riepiloghi_iva`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la testata, che ne somma i valori
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — le righe da cui si calcola
> * [vendite.fatture_riepiloghi_iva](/dbzero/vendite/tabelle/fatture_riepiloghi_iva) — la gemella della fattura
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_riepilogo_iva_dettaglio](/dbzero/vendite/views/vw_preventivi_riepilogo_iva_dettaglio) — il riepilogo da mostrare
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_riepilogo_iva_preventivo](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_preventivo) — l'unica che la scrive
> * [vendite.fn_ricalcola_totali_preventivo](/dbzero/vendite/funzioni/fn_ricalcola_totali_preventivo) — i totali della testata
> * [script.fn_esigibilita_iva_documento](/dbzero/script/funzioni/fn_esigibilita_iva_documento) — esigibilità e scissione dei pagamenti
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — la testata e i suoi totali

---

### 🎯 Scopo Principale

È il riepilogo IVA di un preventivo: per ogni codice IVA l'imponibile, l'imposta e l'arrotondamento.

---

### ⭐ Perché una tabella e non un conto al volo

L'IVA si calcola sull'imponibile sommato per aliquota e arrotondato una volta (DPR 633/72, art. 21, e DM 24/12/93), non riga per riga.
Tenere il risultato in un posto solo dà a tutti lo stesso numero: i totali della testata, la schermata, la stampa. E tenerlo con la stessa
regola della fattura evita che, a parità di righe, preventivo e fattura differiscano di qualche centesimo.

---

### Che cosa dice ogni riga

* **Imponibile**: la somma delle righe con quel codice IVA, arrotondata a due decimali.
* **Imposta**: l'aliquota applicata all'imponibile già arrotondato. L'aliquota può dipendere dallo stato dell'azienda che emette.
* **Arrotondamento**: la differenza fra la somma a precisione piena e quella arrotondata. Non è un errore: serve a far quadrare i conti.
* **Esigibilità** e **scissione dei pagamenti**: escono dalla regola comune ai documenti, da chi emette e dal cliente.
* **Natura**: sempre vuota, perché la riga di preventivo non la porta. La colonna c'è per avere la stessa forma della fattura.
* Il **codice IVA** può mancare: è una riga di bozza a cui nessuno ha ancora dato l'aliquota. Ha imposta zero, e il preventivo così non si
  emette.

La chiave è la combinazione di codice IVA, natura, esigibilità e scissione: per lo stesso preventivo una combinazione compare una volta
sola.

---

### ⛔ Non si scrive a mano

La riempie solo il ricalcolo, che cancella e riscrive tutto il riepilogo del preventivo a ogni modifica delle righe. Un valore corretto a mano
sparirebbe alla riga successiva.

Per questo non ha uno storico: si ricostruisce sempre dalle righe. Cancellare il preventivo cancella il suo riepilogo.

---

### ⚠️ Che cosa oggi non copre

* **Le righe con quantità negativa non ci sono.** Il ricalcolo prende solo quelle maggiori di zero, e il totale risulta più alto della somma
  delle righe che si vedono (PR-1).

---

### Test

* `db/pgtap/vendite/test-fn-ricalcola-riepilogo-iva-preventivo-v1.sql` — raggruppamento, arrotondamento, totali.
* `db/pgtap/vendite/test-riepilogo-iva-equivalenza-cross-doc.sql` — lo stesso risultato di ordini e bolle.
* `db/pgtap/rls/test-rls-preventivi-satelliti.sql` — il perimetro delle aziende.

---

### Note di migrazione

* 2026-05-02 — nasce: prima l'IVA si arrotondava riga per riga, nella vista e nel ricalcolo dei totali.
* 2026-10-01 — esigibilità e scissione si calcolano; prima restavano vuote (brief-db-esigibilita-iva-per-cassa-emittente).

---

{% include-markdown "signature-core.md" %}
