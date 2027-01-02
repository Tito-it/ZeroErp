## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_log_sync_au_stmt`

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
> * [vendite.trgfn_fatture_log_sync_ai_stmt](/dbzero/vendite/funzioni/trgfn_fatture_log_sync_ai_stmt) · [vendite.trgfn_fatture_log_sync_ad_stmt](/dbzero/vendite/funzioni/trgfn_fatture_log_sync_ad_stmt) — le gemelle, su inserimento e cancellazione

---

### 🎯 Scopo Principale

Dopo una modifica su `vendite.fatture_log` riallinea le fatture toccate: il segno `critical` e lo stato d'esecuzione nel
lotto. È il caso della segnalazione che si ritira.

---

### Una volta per istruzione, su prima e dopo

Scatta a fine istruzione, non riga per riga: raccoglie le fatture distinte delle righe modificate e le passa tutte
insieme a `vendite.fn_sync_fatture_log_critical_lotto`, che contiene la regola.

⭐ Guarda le righe **com'erano e come sono**: se una segnalazione passa da una fattura a un'altra, si riallineano tutte e
due. È il motivo per cui le funzioni sono tre, una per evento: solo qui esistono tutte e due le versioni della riga.

---

{% include-markdown "signature-core.md" %}
