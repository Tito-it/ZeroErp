## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_logs_guard_delete`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — le segnalazioni della fattura
> * [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — il giornale del lotto
>
> Approfondimento funzioni:
>
> * [vendite.fn_porta_reset_lotto_aperta](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta) — la porta del reset del lotto: la GUC e il proprietario
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — lo svuotamento, che accende quella porta
> * [vendite.trgfn_event_log_append_only](/dbzero/vendite/funzioni/trgfn_event_log_append_only) — il gemello su `event_log`
> * [dbops.trgfn_cleanup_at_alla_nascita](/dbzero/dbops/funzioni/trgfn_cleanup_at_alla_nascita) — chi scrive la scadenza
> * [dbops.fn_purge_cleanup_expired](/dbzero/dbops/funzioni/fn_purge_cleanup_expired) — chi ritira le righe scadute
> * [script.fn_porta_manutenzione_aperta](/dbzero/script/funzioni/fn_porta_manutenzione_aperta) — la porta di manutenzione, solo per il migratore
>
> Guide:
>
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — la retention dei registri

---

### 🎯 Scopo Principale

Protegge i due registri della fatturazione, `vendite.fatture_log` e `vendite.fatturazione_lotti_log`, dalla
cancellazione accidentale: una riga viva non si cancella, una riga scaduta sì.

Distingue fra **cancellare la storia** e **ritirare ciò che è scaduto**.

---

### Quando la cancellazione passa

In quest'ordine:

1. **la porta del reset del lotto è aperta**: la GUC `zeroerp.maintenance_reset_lotto_draft` è accesa **e** chi cancella
   è il proprietario della tabella. L'accendono due primitive riservate al proprietario, e la spengono prima di uscire:
   `vendite.fn_svuota_fatture_by_ids`, il nucleo che svuota le fatture nella pulizia, nel recupero dei numeri e
   nell'apertura di una correzione, e `vendite.fn_cleanup_fatture_by_ids`, per le sue due cancellazioni. Per
   l'applicazione la GUC accesa non apre niente;
2. **la riga è scaduta**: ha una scadenza, ed è passata. È la retention;
3. **la porta di manutenzione** `zeroerp.maintenance_allow_delete_logs` è aperta, cioè accesa da una sessione del
   migratore. La riga cancellata resta nel diario delle porte. Per l'applicazione la GUC accesa non apre niente.

Altrimenti la cancellazione si rifiuta. Una riga **senza scadenza** non scade mai: in dubbio si conserva.

---

### ⭐ La retention non guarda chi cancella ma che cosa

Il purge periodico cancella **senza** accendere GUC né farsi riconoscere, e il guard lo lascia passare perché la riga ha
passato la sua scadenza, non perché a cancellare sia il job. È la stessa scelta fatta su `event_log`.

La porta di manutenzione si chiede **dopo** la scadenza, così il diario registra solo le righe vive cancellate.

---

### ⚠️ Qui `cleanup_at` non è immutabile, e va saputo

Su `event_log` il veto sull'aggiornamento rende la scadenza immutabile. Queste due tabelle l'aggiornamento lo ammettono
(si ritira una segnalazione, si completa il `meta`): chi può scrivere può anche portare la scadenza nel passato e poi
cancellare. Il guard protegge dalla cancellazione **accidentale**, non dal dolo. Un veto sulla sola scadenza sarebbe un
cancello nuovo su tabelle che non sono append-only per progetto.

---

### ⚠️ Su `fatture_log` il purge ha una conseguenza

Dopo ogni cancellazione il segno `critical` della fattura si ricalcola. Il purge di una critica mai ritirata **spegne**
il critico della fattura senza che nessuno l'abbia ammesso. Con un termine di retention lungo è una fattura ferma da
anni: la scelta è che `critical` **deriva** dal registro e ne eredita la scadenza.

⛔ Non c'è un'eccezione «se è viva non scade»: un rifiuto di riga dentro il purge fermerebbe l'intera tabella per sempre,
che è peggio.

---

### ⛔ Si monta solo su tabelle con una scadenza

Su una tabella **senza** la colonna `cleanup_at` il guard fallisce al primo uso, di proposito: un guard con un ramo di
retention sta su una tabella che ha una scadenza.

---

### Codici errore

* `E_DELETE_NOT_ALLOWED` — la riga è viva e nessuna porta è aperta. Il contesto porta tabella, riga e scadenza.

---

### Test

* `db/pgtap/vendite/test-logs-guard-delete.sql` — la porta di manutenzione accesa
  dall'applicazione non apre, e la riga viva si rifiuta.
* `db/pgtap/vendite/test-registri-fatturazione-scadenza-alla-nascita.sql` — la riga scaduta passa, e la conseguenza su
  `critical`.
* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — la porta del reset accesa
  dall'applicazione non apre: una riga viva del log del lotto non si cancella.

---

### Note di migrazione

* 2026-09-18 — la riga scaduta passa. Prima il purge sarebbe stato respinto a ogni giro.
* 2026-11-17 — la porta di manutenzione passa da `script.fn_porta_manutenzione_aperta`: si
  apre solo alla sessione del migratore (brief-db-seed-primo-impianto-non-si-riscrive).
* 2026-11-25 — la porta del reset si legge da `vendite.fn_porta_reset_lotto_aperta` e chiede anche
  il proprietario; prima bastava la GUC, che l'applicazione poteva accendere da sé
  (brief-db-porte-aperte-dalla-sola-guc).

---

{% include-markdown "signature-core.md" %}
