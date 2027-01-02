## 📘 Documentazione Concettuale – Vista `vendite.vw_ordini_righe_iva_base`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — le righe, col prezzo e l'aliquota
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine, e chi lo emette
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_riepilogo_iva_dettaglio](/dbzero/vendite/views/vw_ordini_riepilogo_iva_dettaglio) — il riepilogo che la somma
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_totali_ordine](/dbzero/vendite/funzioni/fn_ricalcola_totali_ordine) — ne prende il lordo, per lo sconto di testata
> * [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — l'imponibile di una riga, in una sede sola
> * [config.fn_get_aliquota_iva](/dbzero/config/funzioni/fn_get_aliquota_iva) — l'aliquota di un codice IVA, secondo lo stato di chi emette

---

### 🎯 Scopo Principale

La base del riepilogo IVA di un ordine: una riga per ogni riga attiva, con l'aliquota già risolta e gli importi a precisione piena.

Non è da mostrare. Serve perché il riepilogo sommi valori non arrotondati e arrotondi una volta sola, alla fine. Le colonne che finiscono in `_full` sono quelle non arrotondate.

⛔ Non si usa per calcolare l'IVA riga per riga: l'imposta si calcola sull'imponibile sommato per aliquota.

---

### L'aliquota dipende da chi emette

Lo stesso codice IVA può valere aliquote diverse secondo lo stato di chi emette. La vista risale dall'azienda dell'ordine al suo soggetto, e chiede l'aliquota per quello stato.

⚠️ Una riga **senza codice IVA** ha l'aliquota vuota, e il riepilogo la conta con imposta zero, senza errori. Su un ordine confermato non succede: la conferma vuole l'aliquota su ogni riga. In bozza sì: davanti a un'imposta a zero, la prima cosa da
guardare sono le righe senza codice IVA.

---

### L'imponibile di riga

Quantità per prezzo, meno lo sconto percentuale. La formula sta in una funzione comune a tutti i documenti. Uno sconto assente è nessuno sconto.

Accanto escono il lordo e lo sconto della riga, separati: servono allo sconto di testata.

---

### I kit si contano una volta

Conta la riga del kit, non i suoi componenti: il suo prezzo è già la loro somma. Aggiungerli conterebbe due volte la stessa merce.

Le righe spente non ci sono.

---

### Chi vede che cosa

Gira con i permessi di chi interroga: le righe di un ordine fuori dal perimetro non compaiono.

---

### Test

* `db/pgtap/vendite/test-ordini-riepilogo-iva-totali.sql` — le esclusioni, lo sconto, i kit.
* `db/pgtap/script/test-fn-imponibile-riga-v1.sql` — la formula dell'imponibile.

---

### Note di migrazione

* 2026-09-28 — l'imponibile viene dalla funzione comune a tutti i documenti (brief-db-liste-righe-documento).

---

{% include-markdown "signature-core.md" %}
