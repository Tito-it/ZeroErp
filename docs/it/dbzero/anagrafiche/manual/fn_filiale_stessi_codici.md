## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_filiale_stessi_codici`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.bank_branches](/dbzero/anagrafiche/tabelle/bank_branches) — le filiali in cui cerca
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — lo stato del soggetto della banca, che dà il paese
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_bank_branches_guard_unica_per_paese](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_guard_unica_per_paese) — chi la chiama dal lato della filiale
> * [anagrafiche.trgfn_soggetti_guard_filiali_unica_per_paese](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_filiali_unica_per_paese) — chi la chiama dal lato del soggetto
> * [script.fn_normalizza_codice_bancario](/dbzero/script/funzioni/fn_normalizza_codice_bancario) — la forma in cui riceve i codici
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — le banche, le filiali e i conti

---

### 🎯 Scopo Principale

`anagrafiche.fn_filiale_stessi_codici` dice quale filiale ha già un dato codice della banca e un dato codice della
filiale in un dato paese, esclusa quella che si sta scrivendo. È la regola «lo sportello esiste una volta nel paese»,
che i due guard dell'unicità chiamano.

---

### Una risposta sola, la filiale che occupa

Risponde con l'id della filiale che ha già quei codici nel paese, la minore se fossero più d'una, oppure niente se lo
sportello è libero. Il paese è lo stato del soggetto della banca a cui la filiale appartiene. La filiale da escludere
è quella che si sta scrivendo, così la modifica di una filiale non trova sé stessa; vuota, non esclude nessuno.

Confronta i codici come li riceve: chi la chiama li passa già nella forma di confronto. La funzione non solleva e
non prende lucchetti: mettere in fila le scritture concorrenti è compito dei guard.

---

### Codici errore

Nessuno: risponde con una filiale o con niente. Il rifiuto (`E_FILIALE_DUPLICATA`) lo danno i guard.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` — lo sportello di una filiale non risulta occupato
  in un altro paese: l'unicità è per paese.
* `db/pgtap/anagrafiche/create-soggetto-bank-branches.sql` — la usa per scegliere il primo codice di filiale libero
  per la banca di prova.

---

{% include-markdown "it/dbzero/anagrafiche/_filiale-e-iban.md" %}

---

{% include-markdown "signature-core.md" %}
