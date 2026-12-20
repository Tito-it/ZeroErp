## 📘 Documentazione Concettuale – Trigger function `script.trgfn_guard_utility_tipo_ruolo_by_cols`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.automazione_guard_utility_tipo_ruolo](/dbzero/dbops/tabelle/automazione_guard_utility_tipo_ruolo) — il registro delle tabelle su cui si monta
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — da dove si legge il tipo di ruolo
>
> Approfondimento funzioni:
>
> * [script.fn_guard_utility_tipo_ruolo](/dbzero/script/funzioni/fn_guard_utility_tipo_ruolo) — la regola, che questa funzione applica a una riga
> * [dbops.fn_run_automations_guard_utility](/dbzero/dbops/funzioni/fn_run_automations_guard_utility) — il runner che crea, rigenera e toglie i trigger
> * [dbops.fn_guard_utility_divergenze](/dbzero/dbops/funzioni/fn_guard_utility_divergenze) — i trigger vivi confrontati col registro
>
> Guide:
>
> * [Automazione DB](/guide/automazione-db) — il guard utility e tipo di ruolo fra le automazioni

---

### 🎯 Scopo Principale

Trigger generico che applica a una riga la regola «questo tipo di ruolo tratta questa utility». Le due colonne da
leggere, l'utility e il soggetto-ruolo, gliele dice il montaggio.

---

### Come lavora su una riga

1. Legge dalla riga nuova le due colonne indicate negli argomenti del trigger.
2. Se una delle due è vuota non giudica niente: la riga passa.
3. Dal soggetto-ruolo ricava il tipo di ruolo.
4. Passa utility e tipo di ruolo a `script.fn_guard_utility_tipo_ruolo`, che rifiuta la coppia non ammessa.

---

### ⭐ Non si monta a mano

Le tabelle su cui gira stanno nel registro `dbops.automazione_guard_utility_tipo_ruolo`, con le due colonne da leggere.
Il runner crea, rigenera e toglie i trigger perché coincidano col registro: una tabella entra o esce dal registro, non
da un `CREATE TRIGGER` scritto a mano.

---

### Codici errore

* `E_UTILITY_RUOLO_NON_AMMESSO` — dalla regola: la coppia non è ammessa.
* `E_CODICE` — il soggetto-ruolo indicato sulla riga non esiste.
* `E_TRIGGER_ARGOMENTI_INVALIDI` — il trigger è montato senza le due colonne, oppure i valori letti non sono id
  (tecnico).

---

### Test

* `db/pgtap/dbops/test-automazione-guard-utility-tipo-ruolo.sql` — il trigger montato dal registro rifiuta la coppia
  non ammessa.
* `db/pgtap/dbops/test-guard-utility-convergenza-v1.sql` — i trigger vivi coincidono col registro.

---

{% include-markdown "signature-core.md" %}
