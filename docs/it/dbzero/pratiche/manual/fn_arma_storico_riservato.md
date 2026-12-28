## 📘 Documentazione Concettuale – Funzione `pratiche.fn_arma_storico_riservato`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica della richiesta
>
> Approfondimento funzioni:
>
> * [script.fn_scope_pratica_riservata_via](/dbzero/script/funzioni/fn_scope_pratica_riservata_via) — la stessa regola per le righe collegate
> * [dbops.fn_storico_arma_scope](/dbzero/dbops/funzioni/fn_storico_arma_scope) — la policy dell'azienda sulle stesse shadow
>
> Guide:
>
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — di chi è una versione

---

### 🎯 Scopo Principale

Mette sulle copie di storico delle pratiche la stessa riservatezza delle tabelle vive: la storia di una pratica riservata la
legge solo chi l'ha aperta o un `SUPER_ADMIN`. Copre pratiche, flussi, sospensioni, note e sorgenti collegate.

---

### Perché è una funzione

Le copie di storico le crea l'automazione, in momenti diversi su database diversi. La funzione è idempotente: salta quelle che non
ci sono e quelle già a posto, e rende quante policy ha creato. La chiama il migrate, l'ultima volta dopo l'automazione.

⭐ **La storia di una pratica normale cancellata resta leggibile**: la regola nasconde solo ciò che è riservato. Una pratica
riservata e i suoi flussi non si cancellano, quindi la pratica da cui dipende la risposta c'è sempre.

---

### Test

* `pratiche/test-richiesta-amministratore-riservatezza-v1`

---

### Note di migrazione

* 2026-12-27 — nasce con la richiesta all'amministratore (brief-db-richiesta-all-amministratore).

---

{% include-markdown "signature-core.md" %}
