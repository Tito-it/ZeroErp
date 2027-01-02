## 📘 Documentazione Concettuale – Tabella `vendite.fatturazione_lotti_log`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — il registro gemello, per fattura
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — com'è finito ciascun documento
>
> Approfondimento funzioni:
>
> * [vendite.fn_log_pipeline_fase](/dbzero/vendite/funzioni/fn_log_pipeline_fase) — la scrittura, per tutti
> * [vendite.fn_list_lotto_segnalazioni](/dbzero/vendite/funzioni/fn_list_lotto_segnalazioni) — la lista a video, insieme al registro delle fatture
> * [vendite.trgfn_logs_guard_delete](/dbzero/vendite/funzioni/trgfn_logs_guard_delete) — quando una riga si può cancellare
>
> Guide:
>
> * [Messaggi di errore e generazione log](/guide/Messaggi-di-Errore-e-Generazione-Log) — a quale registro si scrive
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — quanto durano le righe

---

### 🎯 Scopo Principale

È il giornale di un lotto di fatturazione: l'avanzamento delle fasi, gli avvisi e gli errori critici del giro e dei suoi
documenti.

---

### Tre livelli

| Livello | Che cosa dice |
| --- | --- |
| `I` | un fatto: una fase raggiunta, un documento tolto dal giro |
| `W` | un avviso: si legge e non ferma niente |
| `C` | una critica: finché è viva **ferma il lotto** |

---

### ⭐ Di chi parla la riga

* `gruppo_key` nomina il **documento**. Vuota, la segnalazione è **del giro** (un emittente non risolto, una
  configurazione mancante): se è critica blocca, e non c'è nessun documento da togliere.
* `commessa_id` nomina la **commessa**: serve a dare un nome leggibile a un documento che non ha un numero.

Li dichiara chi scrive la segnalazione. Non hanno chiave esterna, di proposito: un log non deve poter fallire per un
riferimento sbagliato in ciò che registra.

La critica di un documento **uscito dal giro** smette di fermare il lotto. Non si ritira: resta leggibile, e cambia
soltanto chi conta.

---

### La riga fotografa il lotto

Tipo di lotto e stato operativo si copiano dal lotto nel momento in cui la riga nasce. `fase` è il testo che il
cruscotto mostra come avanzamento.

---

### Ritirata non vuol dire cancellata

`disabilitato` toglie la riga dai conteggi e dalla lista predefinita, e la lascia nella storia. All'avvio di un rilancio
il runner ritira le critiche che ha alzato lui: chi alza la bandiera la abbassa.

---

### Che cosa non sta qui

Gli errori di una singola fattura stanno in `vendite.fatture_log`. Questo registro non ha la fattura: una bozza può
coprire più documenti, e qui si parla di documenti.

---

### Quando una riga si cancella

Una riga viva non si cancella (`E_DELETE_NOT_ALLOWED`). Passano solo la riga **scaduta**, che la retention ritira, ciò
che si cancella mentre è aperta la porta del reset del lotto, e la manutenzione del migratore, che lascia traccia nel
diario delle porte. La scadenza la riceve alla nascita. Lo svuotamento delle fatture non tocca questo registro: la storia
del lotto resta.

---

### Test

* `db/pgtap/vendite/test-gruppo-key-segnalazioni-v1.sql` — di chi parla la riga, e chi ferma il giro.
* `db/pgtap/vendite/test-registri-log-orario-reale.sql` — l'orario della scrittura.
* `db/pgtap/vendite/test-registri-fatturazione-scadenza-alla-nascita.sql` — la scadenza.
* `db/pgtap/vendite/test-logs-guard-delete.sql` — la riga viva non si cancella.

---

### Note di migrazione

* 2026-09-08 — arriva `gruppo_key` (brief-db-uscita-documento-dal-giro).
* 2026-11-08 — arriva `commessa_id`.

---

{% include-markdown "signature-core.md" %}
