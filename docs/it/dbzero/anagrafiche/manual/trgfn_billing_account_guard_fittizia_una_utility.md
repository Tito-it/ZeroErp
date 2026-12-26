## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_billing_account_guard_fittizia_una_utility`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il billing account, con istanza e servizio
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la tabella della colonna `parent_istanza_id`
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_istanza_fittizia_una_utility](/dbzero/anagrafiche/funzioni/fn_guard_istanza_fittizia_una_utility) — un'istanza fittizia ha un solo servizio
> * [anagrafiche.trgfn_istanze_utilities_guard_fittizia_una_utility](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_guard_fittizia_una_utility) — la stessa regola, sull'istanza che diventa fittizia
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — un'istanza senza punto di fornitura ha un solo servizio

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_billing_account_guard_fittizia_una_utility` è il trigger, dopo la nascita di un billing
account, che rifiuta il secondo servizio su un'istanza fittizia.

---

### Solo alla nascita

Chiede ad `anagrafiche.fn_guard_istanza_fittizia_una_utility` per l'istanza del billing account appena nato.
Basta la nascita: istanza e servizio di un billing account non cambiano dopo (`E_BA_ISTANZA_IMMUTABILE`). Il
rifiuto arriva all'istruzione, non alla conferma.

---

### Codici errore

* `E_ISTANZA_FITTIZIA_PIU_UTILITY` — dal guard.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — lo stesso, quando un billing account dell'istanza è di un'azienda che chi agisce
  non vede.

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (28) — l'istanza fittizia non riceve una seconda utility.
* `backend/apps/anagrafiche/tests/db/test_istanza_fittizia_una_utility_db.py` — il rifiuto lungo la creazione del
  cliente.

---

### Note di migrazione

* 2026-12-01 — nasce con il ricalcolo intero della catena delle istanze.

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
