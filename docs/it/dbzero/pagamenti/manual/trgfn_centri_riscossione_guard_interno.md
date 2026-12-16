## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_centri_riscossione_guard_interno`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione) — la tabella su cui è montata
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — i canali
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_enti_incasso_guard_centro_interno](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_centro_interno) — il verso opposto
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il canale, la sua identità e il ritiro

---

### 🎯 Scopo Principale

Un centro che ha dei canali d'incasso, anche ritirati, non diventa interno. Le bandiere
`is_fondo_fattura` e `is_compensazione` toglierebbero dall'incassato il denaro arrivato da quei canali.

⚠️ **È `SECURITY DEFINER`**: il centro è di tutti, e i canali si contano in ogni azienda.

---

### Codici errore

* `E_CENTRO_RISCOSSIONE_CON_CANALI` (`CONFLITTO_STATO`) — il centro ha dei canali.

---

### Test

* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — i casi 20 e 22.

---

{% include-markdown "signature-core.md" %}
