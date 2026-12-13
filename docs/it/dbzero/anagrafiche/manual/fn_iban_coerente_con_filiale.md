## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_iban_coerente_con_filiale`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati](/dbzero/config/tabelle/stati) — dove l'IBAN di uno stato porta banca e filiale
> * [anagrafiche.conti_bancari](/dbzero/anagrafiche/tabelle/conti_bancari) — i conti, di cui giudica l'IBAN
> * [anagrafiche.bank_branches](/dbzero/anagrafiche/tabelle/bank_branches) — le filiali, di cui riceve i codici
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_conti_bancari_guard_iban_filiale](/dbzero/anagrafiche/funzioni/trgfn_conti_bancari_guard_iban_filiale) — chi la chiama dal lato del conto
> * [anagrafiche.trgfn_bank_branches_guard_iban_conti](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_guard_iban_conti) — chi la chiama dal lato della filiale
> * [script.fn_normalizza_codice_bancario](/dbzero/script/funzioni/fn_normalizza_codice_bancario) — la forma in cui riceve i valori
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — il registro degli IBAN e le filiali

---

### 🎯 Scopo Principale

`anagrafiche.fn_iban_coerente_con_filiale` dice se un IBAN porta un dato codice della banca e un dato codice della
filiale, nelle posizioni che lo stato dell'IBAN dichiara. È la regola «l'IBAN porta i codici della sua filiale», che
i due guard della coerenza chiamano.

---

### Lo stato dell'IBAN decide se e dove guardare

Lo stato si trova dalle prime due lettere dell'IBAN, in `config.stati`. Se lo stato dichiara le posizioni, la
funzione legge nell'IBAN i caratteri del codice della banca e quelli del codice della filiale e li confronta coi due
codici ricevuti: vero se coincidono entrambi. Se lo stato non le dichiara, o non è censito, risponde vero: il
confronto non si fa, e il conto passa.

Riceve IBAN e codici già nella forma di confronto, senza separatori e in maiuscolo, e non li ricalcola. Non solleva:
il rifiuto lo dà il guard che l'ha chiamata, col codice del suo lato.

---

### Codici errore

Nessuno: risponde vero o falso.

---

### Test

* Nessun test la chiama direttamente. `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` la esercita
  attraverso i due guard: un IBAN italiano che non porta ABI e CAB della filiale, un conto spostato su una filiale
  con altri codici, una filiale con conti che cambia codice, e un IBAN di un paese senza posizioni dichiarate, che
  passa.

---

{% include-markdown "it/dbzero/anagrafiche/_filiale-e-iban.md" %}

---

{% include-markdown "signature-core.md" %}
