## 📘 Documentazione Concettuale – Funzione `script.fn_esigibilita_iva_documento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — il regime vivo dell'emittente
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il cliente del documento
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_riepilogo_iva_dettaglio](/dbzero/vendite/views/vw_ordini_riepilogo_iva_dettaglio) — il riepilogo IVA dell'ordine
> * [vendite.vw_ddt_riepilogo_iva_dettaglio](/dbzero/vendite/views/vw_ddt_riepilogo_iva_dettaglio) — il riepilogo IVA del DDT
>
> Approfondimento funzioni:
>
> * [script.fn_esigibilita_iva](/dbzero/script/funzioni/fn_esigibilita_iva) — la regola
> * [script.fn_regime_fiscale_documento](/dbzero/script/funzioni/fn_regime_fiscale_documento) — quale regime vale
> * [vendite.fn_esigibilita_iva_fattura](/dbzero/vendite/funzioni/fn_esigibilita_iva_fattura) — la fattura, col suo regime congelato
> * [vendite.fn_ricalcola_riepilogo_iva_preventivo](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_preventivo) — il riepilogo IVA del preventivo
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — dove l'esigibilità entra nella riga

---

### 🎯 Scopo Principale

Risolve le parti di un documento di vendita per la regola dell'esigibilità IVA: dall'emittente il
regime per cassa, dal billing account la scissione e la partita IVA del cliente. Poi chiede la
risposta a [fn_esigibilita_iva](/dbzero/script/funzioni/fn_esigibilita_iva).

Fattura, preventivi, ordini e DDT fanno la stessa domanda con le stesse chiavi di testata: la catena
dei collegamenti sta qui una volta sola.

---

### Il regime congelato è una fonte, non un filtro

La fattura passa il regime del suo snapshot dell'intestazione, così righe e testata dicono lo stesso
regime. I documenti senza snapshot non lo passano, e vale il regime vivo dell'emittente. Quale regime
vale lo decide
[fn_regime_fiscale_documento](/dbzero/script/funzioni/fn_regime_fiscale_documento).

Un regime che non è nel catalogo dei regimi fiscali resta «non noto»: sulla colonna viva lo impedisce
la chiave esterna, ma uno snapshot è un testo.

---

### Quello che non si vede è «non noto»

La funzione legge coi diritti di chi la chiama: un cliente che chi chiama non vede diventa «non
noto», e la risposta è «non lo so», senza esigibilità e senza scissione. Lo stesso vale per un
documento senza cliente.

---

### Chi la chiama

Il ricalcolo del riepilogo IVA del preventivo, le viste del riepilogo IVA di ordini e DDT (per codice
IVA) e [fn_esigibilita_iva_fattura](/dbzero/vendite/funzioni/fn_esigibilita_iva_fattura), che la
usano il trigger di riga della fattura e il ricalcolo del suo riepilogo.

---

### Test

* `db/pgtap/vendite/test-esigibilita-iva-per-cassa-v1.sql` — la matrice, attraverso i documenti.
* `db/pgtap/vendite/test-annotazioni-fattura-v1.sql` — il regime congelato della fattura.

---

### Note di migrazione

* 2026-10-01 — nasce con l'IVA per cassa dell'emittente.
* 2026-10-02 — la regola «congelato se c'è, altrimenti vivo» passa a
  `fn_regime_fiscale_documento`, quando le annotazioni della fattura ne diventano il secondo lettore.

---

{% include-markdown "signature-core.md" %}
