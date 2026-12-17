## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_enti_incasso_guard_ritiro`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — la tabella su cui è montata
>
> Approfondimento funzioni:
>
> * [script.fn_check_ente_incasso_ritirabile](/dbzero/script/funzioni/fn_check_ente_incasso_ritirabile) — la regola, coi suoi motivi
> * [dbops.trgfn_child_requires_non_obsolete_parent](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_parent) — il guard che ferma la distinta su un canale ritirato
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il canale, la sua identità e il ritiro

---

### 🎯 Scopo Principale

Quando `obsoleto_dal` si scrive o cambia, chiede a
[script.fn_check_ente_incasso_ritirabile](/dbzero/script/funzioni/fn_check_ente_incasso_ritirabile) se il canale si
ritira, e solleva il primo motivo. Riscrivere la stessa data, o svuotarla, passa.

⚠️ **È `SECURITY DEFINER`**: la check legge le distinte, e deve vederle tutte.

---

### Codici errore

* i tre codici `E_ENTE_INCASSO_RITIRO_…` della check.

---

### Test

* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — i casi 23, 24, 26, 27 e 29.

---

{% include-markdown "signature-core.md" %}
