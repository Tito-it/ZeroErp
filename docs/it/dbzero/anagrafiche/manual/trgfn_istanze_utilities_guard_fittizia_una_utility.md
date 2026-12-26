## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_istanze_utilities_guard_fittizia_una_utility`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il billing account, con istanza e servizio
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_istanza_fittizia_una_utility](/dbzero/anagrafiche/funzioni/fn_guard_istanza_fittizia_una_utility) — un'istanza fittizia ha un solo servizio
> * [anagrafiche.trgfn_billing_account_guard_fittizia_una_utility](/dbzero/anagrafiche/funzioni/trgfn_billing_account_guard_fittizia_una_utility) — la stessa regola, alla nascita del billing account
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — un'istanza senza punto di fornitura ha un solo servizio

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_istanze_utilities_guard_fittizia_una_utility` è il trigger, dopo la modifica di un'istanza
che diventa fittizia, che rifiuta il passaggio se l'istanza ha billing account di più servizi.

---

### Delega

Scatta solo quando un'istanza vera diventa fittizia, e chiede ad
`anagrafiche.fn_guard_istanza_fittizia_una_utility`. Il controllo avviene alla scrittura, prima del ricalcolo
della catena.

---

### Codici errore

* `E_ISTANZA_FITTIZIA_PIU_UTILITY` — dal guard.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — lo stesso, quando un billing account dell'istanza è di un'azienda che chi agisce
  non vede.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (31) — un'istanza vera con due utility non diventa fittizia.

---

### Note di migrazione

* 2026-12-01 — nasce con il ricalcolo intero della catena delle istanze.

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
