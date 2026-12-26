## 📘 Documentazione Concettuale – Trigger function `script.trgfn_padri_esistenti`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.automazione_padri_eccezioni](/dbzero/dbops/tabelle/automazione_padri_eccezioni) — le tabelle su cui il trigger non si monta, col motivo
>
> Approfondimento funzioni:
>
> * [dbops.fn_trigger_padri_mancanti](/dbzero/dbops/funzioni/fn_trigger_padri_mancanti) — la lettura: la prima chiave scritta che il padre non ha
> * [dbops.fn_padri_esistenti_fk](/dbzero/dbops/funzioni/fn_padri_esistenti_fk) — FK per FK: il trigger la giudica, o perché tace
> * [dbops.fn_run_automations_padri_esistenti](/dbzero/dbops/funzioni/fn_run_automations_padri_esistenti) — l'automazione che monta e toglie il trigger
>
> Guide:
>
> * [Automazione DB](/guide/automazione-db) — §4.10, PADRI_ESISTENTI: la regola intera, quando tace, che cosa cambia per il backend
> * [Linee guida trigger](/linee-guida-trigger) — la fase `a09`

---

### 🎯 Scopo Principale

`script.trgfn_padri_esistenti` rifiuta una chiave scritta in una colonna FK che il padre non ha, con
`E_PADRE_INESISTENTE` e il campo della colonna, prima che parli la FK, che risponderebbe con un errore tecnico senza
campo.

È il trigger dell'automazione PADRI_ESISTENTI: uno per tabella, su ogni tabella dell'ambito con una FK che si può
giudicare riga per riga, tranne le eccezioni dichiarate. Non si monta a mano.

---

### Il trigger chiede, la lettura decide

Il corpo non sceglie le FK: ad ogni scrittura chiede a `dbops.fn_trigger_padri_mancanti` la prima chiave scritta che il
padre non ha. Quali FK guardare, e quando tacere, ha una sede sola, `dbops.fn_padri_esistenti_fk`; la lettura del padre
si fa fuori dalla row security, come fa la FK. Una FK aggiunta domani è coperta senza rigenerare niente.

Si giudica solo ciò che chi scrive ha scritto: all'inserimento ogni chiave, alla modifica solo quella che cambia; una
chiave vuota non chiede niente.

---

### Fase `a09`: dopo forma e immutabilità, prima dei guard di valore

Il trigger è `BEFORE INSERT OR UPDATE`, per riga, col nome `trg_<tabella>_a09_padri_esistenti_ins_upd`. Parla dopo la
forma del valore (`a01`) e l'immutabilità (`a03`, `a05`), e prima di ogni guard che, leggendo un padre che non c'è,
risponderebbe con un codice suo. Quando tace e perché (FK differibile, FK verso la propria tabella, FK di più colonne,
padre che il proprietario non legge per intero) lo spiega la guida dell'automazione.

---

### Codici errore

* `E_PADRE_INESISTENTE` — la chiave scritta non riferisce nessuna riga del padre. La frase non nomina tabelle; padre,
  figlia, colonna e valore stanno nel contesto del registro errori, e il campo è la colonna FK.
* `E_TRIGGER_ARGOMENTI_INVALIDI` — il trigger è montato in un modo diverso da `BEFORE INSERT OR UPDATE` per riga, o la
  lettura dei padri non è configurata per quella tabella: è un errore di chi lo ha montato.

---

### Test

* `db/pgtap/dbops/test-padri-esistenti-v1.sql` — su uno schema di prova: dove il trigger si monta e dove no (tabelle
  senza FK, FK di due colonne, autoriferimenti, partizionate sulla radice), la regola per FK, il rifiuto con il campo e
  i casi in cui tace; sul database, che il perimetro non abbia azioni e che nessun guard di valore parli prima della fase
  `a09`.

---

### Note di migrazione

* 2026-12-03 — nasce con l'automazione PADRI_ESISTENTI, al posto dei guard dei cataloghi e delle traduzioni dell'errore
  della FK che il backend faceva per nome di vincolo.

---

{% include-markdown "signature-core.md" %}
