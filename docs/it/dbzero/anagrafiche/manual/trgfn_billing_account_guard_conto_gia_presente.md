## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_billing_account_guard_conto_gia_presente`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il billing account, con istanza e servizio
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_istanza_conto_gia_presente](/dbzero/anagrafiche/funzioni/fn_guard_istanza_conto_gia_presente) — la regola
> * [anagrafiche.trgfn_billing_account_guard_soggetto_coerenza_istanza](/dbzero/anagrafiche/funzioni/trgfn_billing_account_guard_soggetto_coerenza_istanza) — il soggetto, che si giudica prima

---

### 🎯 Scopo Principale

È il trigger, prima della nascita di un billing account, che rifiuta il secondo sullo stesso servizio della stessa istanza.

Gira **dopo** il controllo del soggetto: su un'istanza di un altro soggetto, il billing account che c'è non è quello da
indicare. Basta la nascita: istanza e servizio non cambiano dopo (`E_BA_ISTANZA_IMMUTABILE`).

---

### Codici errore

* `E_ISTANZA_CONTO_GIA_PRESENTE`, `E_MODIFICA_RISERVATA_AMMINISTRATORE` — dal guard.

---

### Test

* `db/pgtap/rls/test-rls-rifiuti-altra-azienda-v1.sql` (16-21) — il rifiuto, e l'ordine col controllo del soggetto (20).

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
