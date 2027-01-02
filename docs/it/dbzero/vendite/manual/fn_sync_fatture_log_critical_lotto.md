## 📘 Documentazione Concettuale – Funzione `vendite.fn_sync_fatture_log_critical_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — il registro da cui parte
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il segno `critical`
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — lo stato d'esecuzione della fattura nel lotto
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto, che dice se propagare
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_stato_esecuzione](/dbzero/vendite/funzioni/fn_resolve_stato_esecuzione) — la regola che traduce lo stato
> * [vendite.trgfn_fatture_log_sync_ai_stmt](/dbzero/vendite/funzioni/trgfn_fatture_log_sync_ai_stmt) · [vendite.trgfn_fatture_log_sync_au_stmt](/dbzero/vendite/funzioni/trgfn_fatture_log_sync_au_stmt) · [vendite.trgfn_fatture_log_sync_ad_stmt](/dbzero/vendite/funzioni/trgfn_fatture_log_sync_ad_stmt) — i tre trigger che la chiamano

---

### 🎯 Scopo Principale

Riallinea un gruppo di fatture al loro registro delle segnalazioni: il segno `critical` della fattura e lo stato
d'esecuzione della sua riga nel lotto.

La chiamano i trigger di `vendite.fatture_log`, una volta per istruzione, con le fatture che l'istruzione ha toccato.
⭐ Così `critical` **deriva** dal registro, e nessuno lo deve accendere o spegnere a mano.

---

### Quando una fattura è critica

Quando ha almeno una segnalazione di livello `C` non ritirata. Gli avvisi non contano, e nemmeno le critiche ritirate.
Il segno si riscrive solo se cambia.

---

### Che cosa arriva al lotto

Lo stato d'esecuzione della riga si aggiorna solo se il lotto è in esecuzione o ancora aperto:

| La fattura e il suo lotto | Stato della riga |
| --- | --- |
| la fattura è critica | `ERRORE` |
| non è critica, il lotto è in esecuzione | `RUNNING` |
| non è critica, il lotto non è né in esecuzione né in errore | `COMPLETED` |

Su un lotto chiuso e fermo la riga resta com'è.

---

### ⚠️ Che cosa oggi non copre

* **Un lotto col job in errore segna `ERRORE` anche la fattura sana.** La traduzione parte dallo stato del job: se vale
  `ERRORE` e il lotto è ancora aperto, qualunque scrittura sul registro di una sua fattura, anche un avviso o il
  ritiro di una critica, porta la riga a `ERRORE` pur senza critiche vive. Il verdetto conta quella riga, e il lotto
  risulta fermo per fatture in errore finché non lo si rilancia (LF-3).

---

### Test

* `db/pgtap/vendite/test-genera-scadenze-lotto-v1.sql` — la fattura marcata da un task, e la bandiera che si abbassa al
  rilancio.

---

{% include-markdown "signature-core.md" %}
