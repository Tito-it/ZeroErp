## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_resellers_guard_ruolo_reseller`

> **Ultimo aggiornamento**: 18 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers) — la specializzazione che presidia
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il billing account, che nomina la riga dei reseller
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — il ruolo `RE`
>
> Approfondimento funzioni:
>
> * [script.fn_guard_soggetto_ruolo](/dbzero/script/funzioni/fn_guard_soggetto_ruolo) — il controllo, a cui delega per intero

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_resellers_guard_ruolo_reseller` è il guard di ruolo del reseller: la riga di
`anagrafiche.resellers` punta solo a un ruolo `RE`.

---

### Che cosa ha di proprio il reseller

Il codice del ruolo è `RE`, lo stesso che il COMMENT della tabella nomina.

Il guard presidia solo la tabella dei reseller. Il billing account non ha bisogno di un guard suo: la sua
chiave esterna punta alla riga di `anagrafiche.resellers`, che è sempre di un ruolo `RE`.

---

{% include-markdown "it/dbzero/anagrafiche/_guard-di-ruolo.md" %}

---

{% include-markdown "signature-core.md" %}
