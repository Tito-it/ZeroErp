## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_righe_guard_normalize`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la tabella su cui è montato
> * [vendite.fatture_riepiloghi_iva](/dbzero/vendite/tabelle/fatture_riepiloghi_iva) — raggruppa per i campi che qui si derivano
> * [config.iva](/dbzero/config/tabelle/iva) · [config.iva_natura](/dbzero/config/tabelle/iva_natura) — il codice IVA e la natura
>
> Approfondimento funzioni:
>
> * [vendite.fn_esigibilita_iva_fattura](/dbzero/vendite/funzioni/fn_esigibilita_iva_fattura) — esigibilità e scissione della riga
> * [script.fn_esigibilita_iva](/dbzero/script/funzioni/fn_esigibilita_iva) — la regola
> * [config.fn_get_aliquota_iva](/dbzero/config/funzioni/fn_get_aliquota_iva) — l'aliquota, con l'eccezione per stato
> * [vendite.fn_ricalcola_riepilogo_iva_fattura](/dbzero/vendite/funzioni/fn_ricalcola_riepilogo_iva_fattura) — rifà le stesse derivazioni prima di aggregare
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — da dove viene il codice IVA

---

### 🎯 Scopo Principale

Completa ogni riga di fattura a ogni scrittura: eredita dalla testata il billing account destinatario, se manca, e deriva il **trattamento
IVA** dal codice della riga, dal cliente e da chi emette.

---

### Che cosa scrive

| Campo | Regola |
| --- | --- |
| billing account destinatario | quello della testata, solo se la riga non ne dice uno |
| natura | quella del codice IVA; vuota quando il codice ha un'aliquota maggiore di zero |
| aliquota | quella del codice IVA, con l'eventuale eccezione per lo **stato dell'emittente** |
| esigibilità e scissione | scissione del cliente, regime dell'emittente (quello **congelato nell'intestazione**, se c'è), partita IVA del cliente, codice IVA |

Il primo è un valore proposto. Gli altri sono **derivati**: un valore scritto a mano viene sostituito.

---

### ⭐ L'aliquota si riallinea finché la riga si scrive

Non è una fotografia scattata una volta: il trigger la riscrive a **ogni** scrittura, e diventa una fotografia solo quando il documento
smette di essere scritto. Dal congelamento in poi le righe non si toccano più, quindi resta ferma per costruzione.

⚠️ Lo stato dell'emittente si ricava con lo stesso percorso del ricalcolo dei riepiloghi. Se i due divergessero, riga e riepilogo dello
stesso documento porterebbero aliquote diverse, e nessuno se ne accorgerebbe finché non quadrasse un totale.

---

### ⭐ Esigibilità e scissione sono una derivazione pura

Si riscrivono sempre, tutte e due. Con l'IVA per cassa anche la differita è **dedotta** dal regime dell'emittente, e una colonna non sa dire
chi l'ha scritta: riempire solo il vuoto lascerebbe valori superati quando cambiano il regime o il cliente di una bozza. Una differita
scelta a mano, se mai servirà, avrà una colonna sua.

⛔ **Se il cliente non si risolve, escono vuote tutte e due**: «non scissa» sarebbe un'**affermazione** su un documento che potrebbe andare a
una Pubblica Amministrazione. Il vuoto dice «non determinato», ed è vero.

---

### ⭐ Perché qui e non in chi scrive la riga

I riepiloghi IVA **raggruppano** per codice IVA, natura, esigibilità e scissione. Se due righe della stessa fattura portassero valori diversi,
la stessa aliquota si spezzerebbe in **due riepiloghi**, e la fattura direbbe due cose sul proprio regime. Derivandoli qui, il valore non
dipende da quale percorso ha scritto la riga.

---

### ⚠️ Che cosa oggi non copre

* **Togliere il codice IVA.** Senza codice, natura e aliquota non si toccano e restano quelle vecchie: in bozza la riga mostra un'aliquota che
  non ha più. L'emissione la ferma (FA-7).

---

### Test

* `db/pgtap/vendite/test-fatture-righe-esigibilita-split.sql` — la coppia derivata dal cliente, mai scelta a mano.
* `db/pgtap/vendite/test-esigibilita-iva-per-cassa-v1.sql` — il regime dell'emittente.

---

### Note di migrazione

* 2026-08-29 — congela anche l'aliquota.
* 2026-08-30 — riempie esigibilità e scissione, che nessuno scriveva.
* 2026-10-01 — la coppia si riscrive sempre, e guarda il regime dell'emittente; prima una differita scritta a mano sopravviveva, e senza
  cliente restavano i valori che c'erano (brief-db-esigibilita-iva-per-cassa-emittente).

---

{% include-markdown "signature-core.md" %}
