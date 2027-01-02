## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_log_sync_ai_stmt`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — la tabella su cui è montata
>
> Approfondimento funzioni:
>
> * [vendite.fn_sync_fatture_log_critical_lotto](/dbzero/vendite/funzioni/fn_sync_fatture_log_critical_lotto) — la regola del riallineamento
> * [vendite.trgfn_fatture_log_sync_au_stmt](/dbzero/vendite/funzioni/trgfn_fatture_log_sync_au_stmt) · [vendite.trgfn_fatture_log_sync_ad_stmt](/dbzero/vendite/funzioni/trgfn_fatture_log_sync_ad_stmt) — le gemelle, su modifica e cancellazione

---

### 🎯 Scopo Principale

Dopo un inserimento su `vendite.fatture_log` riallinea le fatture toccate: il segno `critical` e lo stato d'esecuzione
nel lotto.

---

### Una volta per istruzione

Scatta a fine istruzione, non riga per riga: raccoglie le fatture distinte delle righe inserite e le passa tutte insieme
a `vendite.fn_sync_fatture_log_critical_lotto`, che contiene la regola. Un inserimento di molte segnalazioni fa un
riallineamento solo.

⭐ Le funzioni sono tre, una per evento, perché cambia da dove si leggono le righe toccate: qui esistono solo quelle
nuove.

---

{% include-markdown "signature-core.md" %}
