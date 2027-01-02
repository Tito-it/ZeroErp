## 📘 Documentazione Concettuale – Tabella `vendite.fatture_log`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura, che porta il segno `critical`
> * [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — il registro gemello, per lotto
>
> Approfondimento funzioni:
>
> * [vendite.fn_sync_fatture_log_critical_lotto](/dbzero/vendite/funzioni/fn_sync_fatture_log_critical_lotto) — dal registro al segno `critical` e al lotto
> * [vendite.trgfn_logs_guard_delete](/dbzero/vendite/funzioni/trgfn_logs_guard_delete) — quando una riga si può cancellare
> * [vendite.trgfn_fatture_log_a10_orario_reale](/dbzero/vendite/funzioni/trgfn_fatture_log_a10_orario_reale) — l'orario della riga
> * [vendite.fn_list_lotto_segnalazioni](/dbzero/vendite/funzioni/fn_list_lotto_segnalazioni) — la lista a video, insieme al registro del lotto
>
> Guide:
>
> * [Messaggi di errore e generazione log](/guide/Messaggi-di-Errore-e-Generazione-Log) — a quale registro si scrive
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — quanto durano le righe

---

### 🎯 Scopo Principale

Registra gli avvisi e gli errori critici di una fattura: una riga per segnalazione, di livello `W` (avviso) o `C`
(critica). Le righe informative non esistono qui: stanno nel registro del lotto.

---

### ⛔ Una critica viva ferma il lotto

Finché una fattura ha almeno una critica non ritirata:

* la fattura porta il segno `critical`, e resta indietro quando il lotto avanza;
* il lotto che la contiene risulta **fermo**, quindi non si completa e non diventa definitivo.

Un avviso si legge e non ferma niente.

Il segno `critical` e lo stato d'esecuzione nel lotto **derivano** da questo registro: dopo ogni inserimento, modifica
o cancellazione un trigger li ricalcola. Nessuno li scrive a mano. I valori dello stato d'esecuzione sono spiegati in
`vendite.fn_sync_fatture_log_critical_lotto`.

---

### ⭐ Chi alza la bandiera la abbassa

`disabilitato` vuol dire **ritirata**: la riga resta nella storia ma non conta più. La ritira chi l'ha scritta, quando
il giro successivo ha risolto il problema; mai le segnalazioni altrui. Per riconoscere le proprie, chi scrive lascia
nel `meta` il task da cui viene.

Nel `meta` sta anche il codice dell'errore (`error_code`) e, quando c'è, l'oggetto su cui agire (`bersagli`).

---

### L'orario è quello della scrittura

Due righe scritte nella stessa transazione hanno orari diversi e nell'ordine giusto: senza, la storia di un lotto, che
legge più registri, non sarebbe ordinabile. Chi passa l'istante d'inizio della transazione non ha scelto un orario, e
il database lo sostituisce con quello vero. Un orario scelto apposta si rispetta.

---

### Quando una riga si cancella

Una riga viva non si cancella (`E_DELETE_NOT_ALLOWED`). Passano solo:

* lo svuotamento della fattura: la pulizia del lotto, il recupero dei numeri, l'apertura di una correzione;
* la riga **scaduta**, che la retention ritira. La scadenza la riceve alla nascita;
* la manutenzione del migratore, che lascia traccia nel diario delle porte.

---

### ⚠️ Che cosa oggi non copre

* **Una scrittura qui può segnare in errore una fattura sana.** Succede quando il job del lotto è in errore e il lotto è
  ancora aperto: anche un avviso, o il ritiro di una critica, porta la riga del lotto a `ERRORE` (LF-3).

---

### Test

* `db/pgtap/vendite/test-registri-log-orario-reale.sql` — l'orario della scrittura, e quello scelto che si rispetta.
* `db/pgtap/vendite/test-registri-fatturazione-scadenza-alla-nascita.sql` — la scadenza, e la conseguenza sul segno
  `critical`.
* `db/pgtap/vendite/test-logs-guard-delete.sql` — la riga viva non si cancella.
* `db/pgtap/vendite/test-fatture-log-error-code.sql` — il codice dell'errore nel `meta`.

---

{% include-markdown "signature-core.md" %}
