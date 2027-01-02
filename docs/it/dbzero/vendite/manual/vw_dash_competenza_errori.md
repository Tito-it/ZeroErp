## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_competenza_errori`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs) — i tentativi di ogni passo della pipeline
> * [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — il diario del lotto, con le commesse respinte
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — il diario della fattura
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — in quale lotto sta una fattura
>
> Approfondimento viste:
>
> * [vendite.vw_dash_competenza_attivita](/dbzero/vendite/views/vw_dash_competenza_attivita) — la stessa lente, attività per attività
> * [vendite.vw_dash_commesse_respinte](/dbzero/vendite/views/vw_dash_commesse_respinte) — le commesse respinte, in forma di lista
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — la lente della competenza

---

### 🎯 Scopo Principale

Gli errori ancora vivi della fatturazione, mese per mese di competenza: se un lotto o una fattura si sono inceppati si vede dal cruscotto, senza
andare a cercare nei diari.

---

### I due tipi di evento

| Tipo | Che cos'è | Il suo mese |
| --- | --- | --- |
| `TASK_ERRORE` | un passo del lotto finito in errore, che nessun tentativo successivo ha completato | quello del lotto |
| `FATTURA_CRITICA` | una fattura con un problema critico aperto; il messaggio è l'ultimo del suo diario | quello del lotto; se non è in un lotto, i mesi delle sue attività; se non ne ha, il mese della sua data |

⭐ **Un errore si spegne da solo**: quando un tentativo riesce, o quando il problema critico della fattura è risolto.

Una fattura critica senza lotto, con attività di mesi diversi, dà **una riga per mese**: ogni mese interessato vede il suo problema.

---

### Le commesse respinte di quel tentativo

Quando a fallire è il passo che prende le attività dalle commesse, l'errore porta l'elenco delle commesse respinte, ognuna col suo motivo, e quante sono.

Una riga resta un **evento**. È una decisione: il contatore del calendario conta le righe di questa vista, e dice «quante volte devo aprire un
lotto». Una riga per commessa direbbe «quanto lavoro è rimasto indietro», che è un'altra domanda.

L'elenco viene dal diario del lotto, non dal riepilogo del passo, che è troncato. Si prendono solo le righe dello **stesso passo** e dello **stesso
tentativo**: un lotto rilanciato si porterebbe dietro le respinte del giro prima. Una riga di diario scritta male si salta, perché da sola non deve
spegnere il cruscotto.

---

### Chi vede che cosa

Il perimetro delle aziende sta dentro la vista, e ciascun tipo di evento filtra sulla propria: quella del lotto per i passi, quella della fattura per
le fatture. ⚠️ Senza un utente nella sessione la vista è vuota.

---

### ⚠️ Che cosa oggi non copre

* **Il conteggio delle commesse respinte può essere più alto delle commesse.** Il diario scrive una riga per ogni documento che la commessa alimenta
  nel lotto, e la vista conta le righe: una commessa che alimenta due fatture vale due, e nell'elenco compare due volte.

---

### Test

* `db/pgtap/vendite/test-vw-dash-competenza-v1.sql` — gli eventi e il loro mese.
* `db/pgtap/vendite/test-vw-dash-commesse-respinte-v1.sql` — l'elenco delle respinte.
* `db/pgtap/vendite/test-viste-dash-emittente-v1.sql` — il nome dell'azienda.

---

{% include-markdown "signature-core.md" %}
