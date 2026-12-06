## 📘 Documentazione Concettuale – Funzione `pratiche.fn_definizione_pubblicata`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.workflow_definizioni](/dbzero/pratiche/tabelle/workflow_definizioni) — le edizioni del workflow, per tipo di prestazione e scope
>
> Approfondimento funzioni:
>
> * [pratiche.fn_risolvi_definizione](/dbzero/pratiche/funzioni/fn_risolvi_definizione) — la stessa ricerca, che solleva se non trova
> * [pratiche.trgfn_template_flussi_default_definizione](/dbzero/pratiche/funzioni/trgfn_template_flussi_default_definizione) — il default dei template, che la usa nel passaggio di forma

---

### 🎯 Scopo Principale

`pratiche.fn_definizione_pubblicata` trova l'edizione di workflow pubblicata per un tipo di
prestazione e un emittente, e ne ritorna l'id. Se non c'è, ritorna `NULL`: non solleva.

---

### La ricerca

1. L'edizione `PUBBLICATA` dell'emittente, se l'emittente è indicato e ne ha una (un fork).
2. Altrimenti il preset `PUBBLICATA`, quello senza emittente.
3. Altrimenti `NULL`.

Senza emittente cerca solo il preset. Per ogni tipo e scope c'è al più un'edizione pubblicata
(l'indice unico `uq_workflow_definizioni_pubblicata`), quindi il risultato è uno solo.

---

### Una ricerca, due esiti

È la ricerca di `pratiche.fn_risolvi_definizione`, che la chiama e sul `NULL` solleva
`E_DEFINIZIONE_NON_TROVATA`. Chi deve proporre un valore senza decidere, come il passaggio di forma
(`a01`) del default dei template, usa questa; chi deve pretendere l'edizione usa il resolver. La
regola della ricerca resta in un posto solo.

---

### ⚠️ `STABLE` e `BEGIN ATOMIC`

Non scrive niente, quindi è `STABLE`. Il corpo è SQL standard (`BEGIN ATOMIC`): la dipendenza dalla
tabella delle edizioni sta nel catalogo, e una rinomina della tabella non la lascia indietro.

---

### Codici errore

Nessuno: l'assenza è un `NULL`.

---

### Test

* `pratiche/test-workflow-definizioni-fase1` — la risoluzione delle edizioni, attraverso il resolver
  che la chiama.
* `dbops/test-immutabilita-parla-per-prima-v1` — il default dei template montato in due passaggi.

---

### Note di migrazione

* 2026-12-06 — nasce estraendo la ricerca da `pratiche.fn_risolvi_definizione`, per il default dei
  template in due passaggi.

---

{% include-markdown "signature-core.md" %}
