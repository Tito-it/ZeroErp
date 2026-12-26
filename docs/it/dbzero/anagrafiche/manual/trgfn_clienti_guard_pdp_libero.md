## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_clienti_guard_pdp_libero`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — i clienti e il loro periodo
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_pdp_libero_nel_periodo](/dbzero/anagrafiche/funzioni/fn_guard_pdp_libero_nel_periodo) — la regola
> * [anagrafiche.trgfn_clienti_set_periodo](/dbzero/anagrafiche/funzioni/trgfn_clienti_set_periodo) — il periodo, che si calcola prima
> * [anagrafiche.trgfn_clienti_sync_pdp](/dbzero/anagrafiche/funzioni/trgfn_clienti_sync_pdp) — la copia del PDP dall'istanza, che si fa prima

---

### 🎯 Scopo Principale

È il trigger, prima della scrittura di un cliente, che rifiuta il punto di prelievo di un altro cliente.

Chiede quando il cliente nasce, cambia punto o cambia periodo; un salvataggio che non tocca né l'uno né l'altro passa. Il campo
da accendere è `istanza_utility_id`, da cui viene il punto. Se cambia solo il periodo, è la data che lo cambia:
`data_attivazione` o `data_chiusura`.

---

### Codici errore

* `E_PDP_OCCUPATO`, `E_MODIFICA_RISERVATA_AMMINISTRATORE` — dal guard.

---

### Test

* `db/pgtap/anagrafiche/test-cliente-chiusura-inclusiva-e-nascita-v1.sql` (14, 15, 17) — il campo alla nascita e al cambio delle due date.

---

{% include-markdown "it/dbzero/anagrafiche/_pdp-in-servizio.md" %}

---

{% include-markdown "signature-core.md" %}
