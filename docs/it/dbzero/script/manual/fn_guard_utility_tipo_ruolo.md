## 📘 Documentazione Concettuale – Funzione `script.fn_guard_utility_tipo_ruolo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.utilities_tipi_ruolo](/dbzero/config/tabelle/utilities_tipi_ruolo) — la matrice che dice quale tipo di ruolo tratta quale utility
> * [config.utilities](/dbzero/config/tabelle/utilities) — le utility
> * [config.tipi_ruoli](/dbzero/config/tabelle/tipi_ruoli) — i tipi di ruolo
>
> Approfondimento funzioni:
>
> * [script.trgfn_guard_utility_tipo_ruolo_by_cols](/dbzero/script/funzioni/trgfn_guard_utility_tipo_ruolo_by_cols) — il trigger che la chiama sulle tabelle del registro
> * [anagrafiche.fn_lookup_utilities_per_ba](/dbzero/anagrafiche/funzioni/fn_lookup_utilities_per_ba) — la tendina, che legge la matrice con la stessa regola
>
> Guide:
>
> * [Automazione DB](/guide/automazione-db) — il registro che monta il guard utility e tipo di ruolo

---

### 🎯 Scopo Principale

Rifiuta una coppia utility e tipo di ruolo che la matrice `config.utilities_tipi_ruolo` non ammette. Passa solo se la
coppia ha una riga accesa e valida alla data operativa.

---

### La matrice è chiusa

* La coppia passa se la matrice ha una riga per quell'utility e quel tipo di ruolo, accesa e valida alla data
  operativa.
* Un'utility **senza righe** non è ammessa per **nessun** tipo di ruolo: l'assenza non vuol dire «libero».
* Una riga spenta o fuori validità non ammette niente.

La tendina delle utility di un billing account legge la matrice con la stessa regola, così l'operatore non vede una
scelta che il guard poi rifiuterebbe.

Il contesto passato dal chiamante (di solito tabella e operazione) entra solo nel log dell'errore.

---

### Codici errore

* `E_UTILITY_RUOLO_NON_AMMESSO` — la matrice non ammette quel tipo di ruolo per l'utility, anche quando l'utility non
  ha nessuna riga.
* `E_ERRORE_PARAMETRI` — utility o tipo di ruolo mancanti o non positivi (tecnico).

---

### Test

* `db/pgtap/script/test-guard-utility-tipo-ruolo.sql` — l'utility senza matrice rifiutata, il ruolo ammesso, quello
  non ammesso, la riga spenta e quella fuori validità.
* `db/pgtap/dbops/test-automazione-guard-utility-tipo-ruolo.sql` — il guard montato dal registro.

---

### Note di migrazione

* 2026-11-27 — la matrice diventa chiusa: un'utility senza righe, che prima passava per ogni tipo di ruolo, non passa
  per nessuno.

---

{% include-markdown "signature-core.md" %}
