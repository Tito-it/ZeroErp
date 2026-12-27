## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_guard_istanza_fittizia_una_utility`

> **Ultimo aggiornamento**: 27 dicembre 2026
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
> * [anagrafiche.trgfn_billing_account_guard_fittizia_una_utility](/dbzero/anagrafiche/funzioni/trgfn_billing_account_guard_fittizia_una_utility) — il trigger dei billing account
> * [anagrafiche.trgfn_istanze_utilities_guard_fittizia_una_utility](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_guard_fittizia_una_utility) — il trigger delle istanze
> * [anagrafiche.fn_ricalcola_catena_istanze_chiave](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_istanze_chiave) — la catena di una chiave del cliente manuale
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — un'istanza senza punto di fornitura ha un solo servizio

---

### 🎯 Scopo Principale

`anagrafiche.fn_guard_istanza_fittizia_una_utility` controlla che un'istanza fittizia abbia billing account di
un solo servizio (`E_ISTANZA_FITTIZIA_PIU_UTILITY`).

---

### Conta i servizi, non i billing account

Più billing account dello stesso servizio sulla stessa istanza fittizia passano: è il numero di servizi
diversi che non può superare uno. Un'istanza vera, o che non esiste, non si giudica. Il rifiuto porta il
codice dell'istanza.

---

### Su quale oggetto

Il rifiuto porta come bersaglio l'istanza che chi agisce sta modificando, mai un oggetto di un'altra azienda. Da lì parte la
richiesta all'amministratore, quando il motivo è riservato ([Gestione pratiche](/guide/gestione-pratiche)).

---

### Codici errore

* `E_ISTANZA_FITTIZIA_PIU_UTILITY` — un'istanza fittizia con billing account di due servizi.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — la stessa cosa, quando un billing account dell'istanza è di un'azienda che chi agisce non vede
  ([script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro)).

---

### Test

* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` (28, 31) — la seconda utility rifiutata su un'istanza fittizia; l'istanza vera con due utility
  che non diventa fittizia.
* `backend/apps/anagrafiche/tests/db/test_istanza_fittizia_una_utility_db.py` — il rifiuto arriva
  all'operatore col suo codice.
* `db/pgtap/rls/test-rls-rifiuti-altra-azienda-v1.sql` (12) — il conto agganciato da un'altra azienda.

---

### Note di migrazione

* 2026-12-01 — nasce con il ricalcolo intero della catena delle istanze.

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
