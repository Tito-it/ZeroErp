## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_istanze_utilities_guard_pdp_in_servizio`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il punto di prelievo e il suo stato
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_pdp_in_servizio](/dbzero/anagrafiche/funzioni/fn_guard_pdp_in_servizio) — il PDP è in esercizio
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — lo stato tecnico del PDP

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_istanze_utilities_guard_pdp_in_servizio` è il trigger, prima della scrittura di
un'istanza, che rifiuta un'istanza che nasce o passa su un PDP staccato o dismesso.

---

### Solo ciò che comincia

Scatta alla nascita e quando il PDP cambia, e chiede ad `anagrafiche.fn_guard_pdp_in_servizio` col campo
`pdp_id`. Una modifica che lascia il PDP com'è non si giudica: l'istanza che c'è già su un PDP diventato
staccato resta.

---

### Codici errore

* `E_PDP_FUORI_SERVIZIO` — dal guard.

---

### Test

* `db/pgtap/anagrafiche/test-pdp-in-servizio-e-occupazione-v1.sql` (13) — un'istanza non nasce su un PDP dismesso.

---

### Note di migrazione

* 2026-11-30 — nasce quando lo stato del PDP smette di seguire i clienti e si riduce a in esercizio, staccato, dismesso.

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
