## 📘 Documentazione Concettuale – Trigger function `script.trgfn_guard_date_validita`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [dbops.fn_run_automations_date_validita](/dbzero/dbops/funzioni/fn_run_automations_date_validita) — l'automazione che lo monta
>
> Guide:
>
> * [Framework di Automazione DB](/guide/automazione-db) — la regola `DATE_VALIDITA`

---

### 🎯 Scopo Principale

Rifiuta un periodo che finisce prima di cominciare, su ogni tabella che ha le date `valido_dal` e `valido_al`.

---

### ⭐ Lo monta l'automazione, non chi crea la tabella

Basta che la tabella abbia le due colonne: il guard arriva da solo, alla prima migrazione. Una tabella nuova non può
dimenticarlo. Le tabelle dello storico sono escluse, perché registrano ciò che è già stato.

---

### Perché un trigger, se c'è già un vincolo

Molte tabelle hanno una colonna generata con l'intervallo del periodo. Se le date sono invertite è quel calcolo a fallire per primo, con una
frase tecnica sugli intervalli. Il trigger gira prima e dà un messaggio che nomina le due date.

I vincoli restano: sono la regola dichiarata e l'ultima difesa.

---

### Che cosa non giudica

* Un periodo **aperto**, con una sola delle due date, passa sempre.
* Le due date uguali sono ammesse: è il periodo di un giorno.
* La sovrapposizione con altri periodi è un'altra regola.

---

### Codici errore

* `E_DATA_AL_MINORE_DAL`: la fine precede l'inizio. L'errore è sul campo `valido_al`.

---

### Test

* `db/pgtap/script/test-trgfn-guard-date-validita-v1.sql` — nessuna tabella con le due date è senza guard, nessuna ne ha
  due, e il guard parla prima dell'intervallo.

---

{% include-markdown "signature-core.md" %}
