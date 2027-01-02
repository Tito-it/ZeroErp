## 📘 Documentazione Concettuale – Funzione `vendite.fn_esigibilita_iva_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — emittente, cliente e intestazione congelata
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — dove la coppia si scrive
>
> Approfondimento funzioni:
>
> * [script.fn_esigibilita_iva](/dbzero/script/funzioni/fn_esigibilita_iva) — la regola
> * [script.fn_esigibilita_iva_documento](/dbzero/script/funzioni/fn_esigibilita_iva_documento) — raccoglie le parti di un documento e chiede alla regola
> * [vendite.fn_regime_fiscale_fattura](/dbzero/vendite/funzioni/fn_regime_fiscale_fattura) — il regime della fattura
> * [vendite.trgfn_fatture_righe_guard_normalize](/dbzero/vendite/funzioni/trgfn_fatture_righe_guard_normalize) — la chiede a ogni scrittura di una riga
> * [vendite.fn_ricalcola_riepilogo_iva_fattura](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_fattura) — la richiede prima di aggregare
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga)

---

### 🎯 Scopo Principale

Dà la coppia **esigibilità e scissione dei pagamenti** di una riga di fattura, per un codice IVA: legge dalla testata chi emette, chi paga e il
regime, e passa tutto alla regola unica.

Non decide niente da sé: la regola è `script.fn_esigibilita_iva`, la stessa dei documenti a monte.

---

### ⭐ Il regime è quello che la testata stampa

La testata stampa il regime che la fotografia dell'intestazione ha congelato. Se le righe leggessero quello di oggi, un cambio di regime con
la fattura in bozza farebbe dire una cosa alla testata e un'altra alle righe. Da quando la fotografia c'è, le righe la seguono; prima, vale il
regime dell'azienda.

Il regime lo dà `vendite.fn_regime_fiscale_fattura`, la stessa funzione delle annotazioni in stampa: l'annotazione non può guardare un regime
diverso da quello con cui le righe sono state calcolate.

⚠️ Scissione e partita IVA del **cliente** si leggono invece dall'anagrafica di oggi, finché la fattura è viva.

---

### Quando non si sa

Senza un cliente risolto, per esempio per una fattura che non si trova, la coppia è vuota: «non determinato», non «immediata, non scissa».

---

### Test

* `db/pgtap/vendite/test-esigibilita-iva-per-cassa-v1.sql` — le righe seguono il regime della testata, e il ricalcolo le riallinea.

---

### Note di migrazione

* 2026-10-01 — nasce con l'IVA per cassa dell'emittente (brief-db-esigibilita-iva-per-cassa-emittente).
* 2026-10-02 — il regime passa alla funzione comune con le annotazioni.

---

{% include-markdown "signature-core.md" %}
