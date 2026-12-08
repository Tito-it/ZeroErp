## 📘 Documentazione Concettuale – Trigger function `pratiche.trgfn_workflow_definizioni_guard_intestazione_ferma`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.workflow_definizioni](/dbzero/pratiche/tabelle/workflow_definizioni) — dove è montato: le edizioni del workflow
>
> Approfondimento funzioni:
>
> * [pratiche.trgfn_workflow_definizioni_guard](/dbzero/pratiche/funzioni/trgfn_workflow_definizioni_guard) — le transizioni di stato, che parlano dopo
> * [pratiche.trgfn_template_flussi_guard_immutabile](/dbzero/pratiche/funzioni/trgfn_template_flussi_guard_immutabile) — la struttura dell'edizione, cioè i template

---

### 🎯 Scopo Principale

Fuori da `BOZZA` l'**intestazione** di un'edizione di workflow non cambia
(`E_DEFINIZIONE_PUBBLICATA_IMMUTABILE`): tipo di prestazione, emittente, versione, preset di origine e versione
di origine. Le pratiche fissano un'edizione e ne leggono l'identità: un'edizione pubblicata che cambiasse
intestazione cambierebbe sotto le pratiche che la usano.

`descrizione` e `meta` restano correggibili sempre, anche su un'edizione pubblicata: sono testo di
presentazione.

---

### ⭐ Chi parla prima

È montata col trigger `trg_workflow_definizioni_a03_guard_intestazione_ferma_upd`, prima dell'aggiornamento delle
sole colonne dell'intestazione: un aggiornamento che tocca solo `descrizione` o `meta` non la fa scattare.

La fase a03 è quella delle regole che non si sciolgono: un'edizione non torna mai in bozza, quindi nessuno stato
riapre l'intestazione. Per questo parla prima della chiave inesistente (a09) e delle transizioni
([pratiche.trgfn_workflow_definizioni_guard](/dbzero/pratiche/funzioni/trgfn_workflow_definizioni_guard), a10):
se la stessa scrittura cambia l'intestazione di un'edizione pubblicata, porta una chiave inesistente e chiede una
transizione vietata, risponde l'intestazione ferma.

Lo stato che conta è quello di partenza.

---

### Codici errore

* `E_DEFINIZIONE_PUBBLICATA_IMMUTABILE` — modifica dell'intestazione di un'edizione non in bozza.

---

### Test

* `pratiche/test-workflow-definizioni-fase1` — l'intestazione immutabile fuori dalla bozza (test 5b); il test
  5b-bis: intestazione cambiata, chiave inesistente e transizione vietata nella stessa scrittura, e risponde
  l'intestazione ferma.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il presidio dell'ordine: ogni guard «non si tocca mai» è montato in a03, ogni guard di stato e di strada in a05, e nessun trigger di riga ordina prima di loro senza esserlo.

---

### Note di migrazione

* 2026-12-08 — nasce dalla divisione di `pratiche.trgfn_workflow_definizioni_guard`: l'intestazione ferma passa
  in fase a03, lì restano le transizioni (a10).

---

{% include-markdown "signature-core.md" %}
