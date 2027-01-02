## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_log_sync_ad_stmt`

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
> * [vendite.trgfn_fatture_log_sync_ai_stmt](/dbzero/vendite/funzioni/trgfn_fatture_log_sync_ai_stmt) · [vendite.trgfn_fatture_log_sync_au_stmt](/dbzero/vendite/funzioni/trgfn_fatture_log_sync_au_stmt) — le gemelle, su inserimento e modifica

---

### 🎯 Scopo Principale

Dopo una cancellazione su `vendite.fatture_log` riallinea le fatture toccate: il segno `critical` e lo stato
d'esecuzione nel lotto.

---

### Una volta per istruzione

Scatta a fine istruzione, non riga per riga: raccoglie le fatture distinte delle righe cancellate e le passa tutte
insieme a `vendite.fn_sync_fatture_log_critical_lotto`, che contiene la regola.

⭐ Le funzioni sono tre, una per evento, perché cambia da dove si leggono le righe toccate: qui esistono solo quelle di
prima.

---

### Anche la retention passa da qui

Quando il purge ritira una critica scaduta, la fattura smette di essere critica: il segno deriva dal registro e ne
eredita la scadenza.

---

{% include-markdown "signature-core.md" %}
