## 📘 Documentazione Concettuale – Vista `vendite.vw_ddt_righe_iva_base`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — le righe, col prezzo e l'aliquota
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla, e chi la emette
>
> Approfondimento viste:
>
> * [vendite.vw_ddt_riepilogo_iva_dettaglio](/dbzero/vendite/views/vw_ddt_riepilogo_iva_dettaglio) — il riepilogo che la somma
>
> Approfondimento funzioni:
>
> * [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — l'imponibile di una riga, in una sede sola
> * [config.fn_get_aliquota_iva](/dbzero/config/funzioni/fn_get_aliquota_iva) — l'aliquota di un codice IVA, secondo lo stato di chi emette

---

### 🎯 Scopo Principale

La base del riepilogo IVA di una bolla: una riga per ogni riga valorizzata, con l'aliquota già risolta e gli imponibili a precisione piena.

Non è da mostrare. Serve perché il riepilogo sommi valori non arrotondati e arrotondi una volta sola, alla fine: arrotondare riga per riga e poi sommare dà un totale diverso. Le colonne che finiscono in `_full` sono quelle non
arrotondate.

---

### L'aliquota dipende da chi emette

Lo stesso codice IVA può valere aliquote diverse secondo lo stato di chi emette. La vista risale dall'azienda della bolla al suo soggetto, e chiede l'aliquota per quello stato.

L'azienda sulla bolla c'è sempre. Può invece mancare lo **stato** del suo soggetto: in quel caso l'aliquota si chiede senza stato, e la riga non sparisce.

⚠️ Una riga **senza codice IVA** ha l'aliquota vuota, e il riepilogo la conta con imposta zero, senza errori. Su una bolla emessa non succede: l'emissione vuole l'aliquota su ogni riga con un prezzo. In bozza sì: davanti a un'imposta a
zero, la prima cosa da guardare sono le righe senza codice IVA.

---

### ⚠️ Le righe senza prezzo non ci sono

Entrano solo le righe attive, con una quantità e **con un prezzo scritto**. Una riga senza prezzo compare sulla bolla ma non nel riepilogo, e niente lo segnala. È voluto: un imponibile non si inventa.

Sono senza prezzo le righe di una bolla di solo trasporto, e quelle di una riconsegna con un ordine dietro, che il prezzo lo leggono dall'ordine. Quando il totale di una bolla non torna con l'elenco delle sue righe, la prima domanda è quante non hanno un
prezzo.

---

### I kit si contano una volta

Conta la riga del kit, non i suoi componenti: il suo prezzo è già la loro somma. Aggiungerli conterebbe due volte la stessa merce.

---

### Chi la legge

La legge il riepilogo. Gira con i permessi di chi interroga: le righe di una bolla fuori dal perimetro non compaiono.

---

### Test

* `db/pgtap/vendite/test-ddt-riepilogo-iva.sql` — le esclusioni, lo sconto, i kit.
* `db/pgtap/script/test-fn-imponibile-riga-v1.sql` — la formula dell'imponibile.

---

### Note di migrazione

* 2026-09-28 — l'imponibile viene dalla funzione comune a tutti i documenti (brief-db-liste-righe-documento).

---

{% include-markdown "signature-core.md" %}
