## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_guard_istanza_conto_gia_presente`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il billing account, con istanza e servizio
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_billing_account_guard_conto_gia_presente](/dbzero/anagrafiche/funzioni/trgfn_billing_account_guard_conto_gia_presente) — il trigger che la chiama
> * [anagrafiche.fn_crea_billing_account](/dbzero/anagrafiche/funzioni/fn_crea_billing_account) — la nascita di un billing account
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — l'istanza e i suoi billing account

---

### 🎯 Scopo Principale

Un'istanza ha **un solo billing account per servizio**. Se ce n'è già uno, dice quale: chi sta creando un cliente su
quell'istanza deve indicare quello, invece di farne nascere un altro.

La regola la garantisce il vincolo `uq_billing_instance_utility`, che resta per due scritture contemporanee. Il guard serve
alla frase: il vincolo non sa dire quale billing account c'è, né se chi legge lo può vedere.

---

### Su quale oggetto

Il rifiuto porta come bersaglio l'istanza che chi agisce sta modificando, mai un oggetto di un'altra azienda. Da lì parte la
richiesta all'amministratore, quando il motivo è riservato ([Gestione pratiche](/guide/gestione-pratiche)).

---

### Codici errore

* `E_ISTANZA_CONTO_GIA_PRESENTE` — campo `istanza_utility_id`; valori il codice dell'istanza e quello del billing account.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — la stessa cosa, quando il billing account è di un'azienda che chi agisce non vede
  ([script.fn_motivo_fuori_perimetro](/dbzero/script/funzioni/fn_motivo_fuori_perimetro)).

---

### Test

* `db/pgtap/rls/test-rls-rifiuti-altra-azienda-v1.sql` (16-21) — il conto proprio, quello di un'altra azienda, il `SUPER_ADMIN`, l'istanza di un
  altro soggetto.

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
