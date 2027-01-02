## 📘 Documentazione Concettuale – Funzione `vendite.fn_resolve_stato_esecuzione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — il legame lotto-fattura, che porta lo stato risolto qui
>
> Approfondimento funzioni:
>
> * [vendite.fn_sync_lotto_fatture_stato](/dbzero/vendite/funzioni/fn_sync_lotto_fatture_stato) — lo scrive quando le fatture seguono lo step
> * [vendite.fn_sync_fatture_log_critical_lotto](/dbzero/vendite/funzioni/fn_sync_fatture_log_critical_lotto) — lo scrive quando cambiano le segnalazioni

---

### 🎯 Scopo Principale

Decide com'è andata una fattura dentro il suo lotto: in attesa, in corso, completata o in errore. È la sede unica della
traduzione fra lo stato della corsa del lotto e lo stato di esecuzione della fattura.

---

### L'ordine delle risposte

| Che cosa si sa | Risposta |
| --- | --- |
| c'è una segnalazione critica | `ERRORE`, qualunque sia il resto |
| è già fatturato | `COMPLETED` |
| la corsa è `IN_ESECUZIONE` | `RUNNING` |
| la corsa è `COMPLETATO` | `COMPLETED` |
| lo stato è già uno dei quattro dello stato di esecuzione | quello |
| vuoto, o un valore che non si riconosce | il valore di ripiego indicato da chi chiama |

Il ripiego è `PENDING`, se chi chiama non ne indica uno o ne indica uno fuori dai quattro. La funzione non solleva mai:
maiuscole e spazi non contano.

---

### ⚠️ «Errore» qui vuol dire «c'è una critica aperta»

Lo stato di esecuzione non dice chi ha alzato la segnalazione. Chi vuole sapere se una fattura si può rilavorare deve guardare di
quale task è la critica, non questa colonna: altrimenti il task che segna una fattura la escluderebbe da sé per sempre (vedi
[vendite.fn_genera_scadenze_lotto](/dbzero/vendite/funzioni/fn_genera_scadenze_lotto)).

---

### Test

* `db/pgtap/vendite/test-lotti-attivita-stato-esecuzione-v2.sql` — la traduzione, e la precedenza della critica.

---

### Note di migrazione

* 2026-08-04 — tolti il ramo della fattura «esclusa» e lo stato corrente, che serviva solo a quel ramo: nessuno lo
  accendeva.

---

{% include-markdown "signature-core.md" %}
