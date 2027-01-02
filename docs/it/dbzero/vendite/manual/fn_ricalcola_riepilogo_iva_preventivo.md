## 📘 Documentazione Concettuale – Funzione `vendite.fn_ricalcola_riepilogo_iva_preventivo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_riepiloghi_iva](/dbzero/vendite/tabelle/preventivi_riepiloghi_iva) — il riepilogo che scrive
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — le righe da cui parte
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_totali_preventivo](/dbzero/vendite/funzioni/fn_ricalcola_totali_preventivo) — chi la chiama, e ne ricava i totali
> * [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — l'imponibile di una riga
> * [config.fn_get_aliquota_iva](/dbzero/config/funzioni/fn_get_aliquota_iva) — l'aliquota, secondo lo stato dell'emittente
> * [script.fn_esigibilita_iva_documento](/dbzero/script/funzioni/fn_esigibilita_iva_documento) — esigibilità e scissione dei pagamenti
> * [vendite.fn_ricalcola_riepilogo_iva_fattura](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_fattura) — la gemella della fattura
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — la testata e i suoi totali

---

### 🎯 Scopo Principale

Rifà da capo il riepilogo IVA di un preventivo: una riga per codice IVA, con imponibile, imposta e arrotondamento.

Restituisce quante righe di riepilogo ha tolto e quante ne ha messe. Si può ripetere quante volte si vuole: cancella e riscrive.

---

### ⭐ Si arrotonda la somma, mai la riga

L'imponibile di ogni riga resta a precisione piena. Si sommano le righe con lo stesso codice IVA, si arrotonda **la somma** a due decimali, e
l'imposta si calcola sulla somma arrotondata. È la regola fiscale (DPR 633/72, art. 21, e DM 24/12/93): arrotondare riga per riga sposta
qualche centesimo, e il preventivo non tornerebbe con la fattura.

La differenza fra la somma piena e quella arrotondata resta nella colonna dell'arrotondamento.

---

### L'imponibile di riga ha una sede sola

Lo calcola `script.fn_imponibile_riga`, la stessa funzione delle viste delle righe. Sconto assente vuol dire nessuno sconto.

---

### L'aliquota dipende dallo stato di chi emette

Un codice IVA può avere un'aliquota diversa per lo stato dell'azienda che emette. Lo stato si ricava dal soggetto dell'emittente del
preventivo; se per quello stato non c'è un'aliquota sua, vale quella base. È la stessa regola della fattura: senza, il totale del
preventivo e quello della fattura potrebbero divergere.

---

### Esigibilità e scissione dei pagamenti

Escono per codice IVA dalla regola comune ai documenti, con l'emittente e il cliente del preventivo: la stessa delle righe di fattura. La
natura invece resta vuota, perché la riga di preventivo non la porta.

---

### ⚠️ Una riga senza aliquota si può salvare

In bozza una riga può non avere ancora il codice IVA. Entra nel riepilogo con l'imponibile pieno e **imposta zero**. Non è un buco: un
preventivo così non si emette, perché l'emissione rifiuta una riga con un prezzo e senza aliquota (`E_PREV_RIGA_IVA_MANCANTE`).

---

### Chi la chiama

Di norma nessuno a mano: la catena parte dal trigger delle righe, passa dal ricalcolo dei totali e arriva qui. ⚠️ Chiamata da sola
aggiorna il riepilogo ma non i totali della testata: per tutti e due si chiama `vendite.fn_ricalcola_totali_preventivo`.

Gira coi diritti di chi la chiama.

---

### ⚠️ Che cosa oggi non copre

* **Le righe con quantità negativa restano fuori.** Il riepilogo somma solo le righe attive con quantità maggiore di zero. Il preventivo però
  ammette una riga negativa, e la mostra col suo importo: il totale del documento risulta più alto della somma delle righe che si vedono,
  senza un avviso (PR-1).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — identificativo del preventivo assente, zero o negativo.

---

### Test

* `db/pgtap/vendite/test-fn-ricalcola-riepilogo-iva-preventivo-v1.sql` — raggruppamento per codice IVA, arrotondamento sulla somma, totali
  coerenti.
* `db/pgtap/vendite/test-riepilogo-iva-equivalenza-cross-doc.sql` — stesso risultato di ordini e bolle a parità di righe.
* `db/pgtap/vendite/test-preventivi-guard-emissione-iva.sql` — la riga senza aliquota si salva e non si emette.

---

### Note di migrazione

* 2026-05-02 — nasce al posto dell'arrotondamento per riga.
* 2026-08-29 — una riga senza aliquota si può salvare: prima il ricalcolo faceva fallire l'inserimento. Nello stesso giro nasce il divieto
  all'emissione.
* 2026-10-01 — esigibilità e scissione dalla regola comune; prima restavano vuote (brief-db-esigibilita-iva-per-cassa-emittente).

---

{% include-markdown "signature-core.md" %}
