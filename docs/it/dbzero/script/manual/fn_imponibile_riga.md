## 📘 Documentazione Concettuale – Funzione `script.fn_imponibile_riga`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_righe_dettaglio](/dbzero/vendite/views/vw_preventivi_righe_dettaglio) — le righe del preventivo
> * [vendite.vw_ordini_righe_dettaglio](/dbzero/vendite/views/vw_ordini_righe_dettaglio) — le righe dell'ordine
> * [vendite.vw_ddt_righe_dettaglio](/dbzero/vendite/views/vw_ddt_righe_dettaglio) — le righe del DDT
> * [vendite.vw_ordini_righe_iva_base](/dbzero/vendite/views/vw_ordini_righe_iva_base) — la base del riepilogo IVA dell'ordine
> * [vendite.vw_ddt_righe_iva_base](/dbzero/vendite/views/vw_ddt_righe_iva_base) — la base del riepilogo IVA del DDT
> * [vendite.vw_dash_fatturazione_preventivi](/dbzero/vendite/views/vw_dash_fatturazione_preventivi) — il cruscotto dei preventivi
> * [vendite.vw_dash_fatturazione_ordini](/dbzero/vendite/views/vw_dash_fatturazione_ordini) — il cruscotto degli ordini
> * [vendite.vw_dash_fatturazione_ddt](/dbzero/vendite/views/vw_dash_fatturazione_ddt) — il cruscotto dei DDT
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_riepilogo_iva_preventivo](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_preventivo) — il riepilogo IVA del preventivo
> * [vendite.trgfn_fatture_righe_importo](/dbzero/vendite/funzioni/trgfn_fatture_righe_importo) — l'importo della riga di fattura
> * [script.fn_arrotonda_importo](/dbzero/script/funzioni/fn_arrotonda_importo) — l'arrotondamento, che è di chi consuma
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — l'importo della riga di fattura

---

### 🎯 Scopo Principale

La sede unica dell'imponibile di una riga di documento: quantità per prezzo, meno lo sconto in
percentuale, a precisione piena.

Le viste delle righe, i riepiloghi IVA, i cruscotti e la riga di fattura la chiamano tutti: una
lista non può mostrare un importo mentre il riepilogo IVA ne somma un altro.

---

### ⛔ Senza prezzo o senza quantità, nessun valore

| Caso | Risultato |
| --- | --- |
| quantità e prezzo presenti | quantità per prezzo, ridotto dello sconto |
| prezzo o quantità mancanti | nessun valore (nullo), mai zero |
| sconto mancante | nessuno sconto |
| sconto 100 | zero, un valore vero |

Una riga senza prezzo, come quella di un DDT di solo trasporto, non vale zero: non ha valore. Uno
zero sarebbe indistinguibile da una riga che vale davvero zero, e un totale lo sommerebbe come se
fosse giusto. È la ragione per cui la sede dev'essere una sola.

---

### ⚠️ Nessun arrotondamento qui

L'arrotondamento è politica di chi consuma:

| Chi | Che cosa fa col risultato |
| --- | --- |
| le viste delle righe | arrotonda a due decimali per mostrare, e passa il pieno a chi aggrega |
| il riepilogo IVA | somma il pieno e arrotonda la somma, mai la riga |
| la riga di fattura | arrotonda con [fn_arrotonda_importo](/dbzero/script/funzioni/fn_arrotonda_importo) e i parametri configurati |

---

### La forma serve le viste

È pura e scritta in SQL semplice: nelle viste il pianificatore la sostituisce con l'espressione, e
nel piano non compare la chiamata. Non rifiuta i valori nulli, perché lo sconto mancante è un caso
normale che deve dare l'imponibile pieno. I parametri non sono ancorati alle colonne di una tabella:
serve righe di documenti diversi, con precisioni diverse del prezzo.

L'ordine delle operazioni (prima quantità per prezzo, poi lo sconto) è quello delle copie che ha
sostituito: non cambia il valore, ma la scala del numero che esce, cioè come appare a video un valore
non arrotondato.

---

### Test

* `db/pgtap/script/test-fn-imponibile-riga-v1.sql` — la formula sui valori, le viste che dipendono
  dalla funzione, e nessuna copia della formula scritta a mano rimasta negli schemi `vendite` e
  `script`.

---

### Note di migrazione

* 2026-09-28 — nasce come sede unica di una formula scritta a mano in otto oggetti del database e
  nel backend; le copie del database si ritirano nello stesso giro.

---

{% include-markdown "signature-core.md" %}
