## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_bank_branches_guard_iban_conti`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.bank_branches](/dbzero/anagrafiche/tabelle/bank_branches) — la filiale di cui giudica il cambio dei codici
> * [anagrafiche.conti_bancari](/dbzero/anagrafiche/tabelle/conti_bancari) — i conti della filiale, che devono restare coerenti
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_iban_coerente_con_filiale](/dbzero/anagrafiche/funzioni/fn_iban_coerente_con_filiale) — la regola a cui chiede
> * [anagrafiche.trgfn_conti_bancari_guard_iban_filiale](/dbzero/anagrafiche/funzioni/trgfn_conti_bancari_guard_iban_filiale) — la stessa regola, dal lato del conto
> * [anagrafiche.trgfn_bank_branches_normalize](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_normalize) — la forma dei codici, prima del giudizio
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — le banche, le filiali e i conti

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_bank_branches_guard_iban_conti` rifiuta il cambio del codice della banca o di quello della
filiale quando un conto della filiale ha un IBAN che non porterebbe più i codici nuovi. È il lato della filiale della
regola «l'IBAN porta i codici della sua filiale».

---

### Giudica solo il cambio dei codici

Scatta prima di ogni modifica della filiale, in fase `a12`, quando i codici sono già nella forma di confronto. Se né
il codice della banca né quello della filiale cambiano, tace: il nome, il BIC, lo spegnimento non la riguardano. Una
filiale che nasce non ha conti, e il guard non è montato sull'inserimento.

Quando i codici cambiano guarda tutti i conti della filiale, anche spenti o ritirati, e basta un conto incoerente per
rifiutare. Il campo dell'errore è `bank_code`.

Non prende lucchetti suoi. La modifica dei codici, che stanno in un indice unico, ha già bloccato la riga della filiale
quando il guard parte, e il guard del conto blocca la stessa riga leggendola: un conto che si sta scrivendo su questa
filiale finisce prima, e si vede.

---

### Codici errore

* `E_FILIALE_CODICI_CONTI_INCOERENTI` — i codici nuovi della filiale non sono quelli che gli IBAN dei suoi conti
  portano.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` — una filiale con un conto italiano non cambia
  codice della filiale.
* `db/pgtap/anagrafiche/test-filiali-conti-lucchetti-v1.sql` (2) — i codici stanno in un indice unico intero, quindi
  cambiarli blocca la riga della filiale contro un conto in corso di scrittura.

---

### Note di migrazione

* 2026-12-15 — il corpo non cambia; il guard del conto ora blocca la riga della filiale, e un conto in corso di
  scrittura si vede.

---

{% include-markdown "it/dbzero/anagrafiche/_filiale-e-iban.md" %}

---

{% include-markdown "signature-core.md" %}
