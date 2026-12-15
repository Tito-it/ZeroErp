## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_conti_bancari_guard_iban_filiale`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.conti_bancari](/dbzero/anagrafiche/tabelle/conti_bancari) — il conto che giudica
> * [anagrafiche.bank_branches](/dbzero/anagrafiche/tabelle/bank_branches) — la filiale del conto, di cui legge i codici
> * [config.stati](/dbzero/config/tabelle/stati) — dove l'IBAN di uno stato porta banca e filiale
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_iban_coerente_con_filiale](/dbzero/anagrafiche/funzioni/fn_iban_coerente_con_filiale) — la regola a cui chiede
> * [anagrafiche.trgfn_bank_branches_guard_iban_conti](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_guard_iban_conti) — la stessa regola, dal lato della filiale
> * [anagrafiche.trgfn_conti_bancari_normalize](/dbzero/anagrafiche/funzioni/trgfn_conti_bancari_normalize) — la forma dell'IBAN, prima del giudizio
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — il registro degli IBAN e le filiali

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_conti_bancari_guard_iban_filiale` rifiuta un conto il cui IBAN non porta il codice della banca e
quello della filiale della filiale che il conto nomina, dove lo stato dell'IBAN dichiara dove stanno. È il lato del
conto della regola «l'IBAN porta i codici della sua filiale».

---

### Quando giudica

Scatta prima di ogni nascita e di ogni modifica del conto, in fase `a12`, quando l'IBAN è già normalizzato. In
modifica giudica solo se cambia l'IBAN o la filiale; in pratica la filiale, perché l'IBAN ha il suo lucchetto. Un
conto che si spegne, si ritira o cambia intestatario non la riguarda.

Legge i codici della filiale nominata bloccandone la riga (`FOR KEY SHARE`, lo stesso lucchetto che la chiave esterna
prende alla fine dell'istruzione), e chiede alla regola. Un cambio di codici in corso finisce prima, e il conto si
giudica sui codici nuovi; un cambio che arriva dopo aspetta il conto, e lo vede. Il blocco chiede il privilegio di
modifica sulla filiale, che chi scrive i conti ha. Se la filiale non esiste tace: la rifiuta la chiave
esterna. Il campo dell'errore è `bank_branch_id`: con un IBAN che non si cambia, a sbagliare è la filiale scelta.

---

### Codici errore

* `E_CONTO_IBAN_FILIALE_INCOERENTE` — l'IBAN non porta i codici della filiale del conto.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` — un IBAN italiano che non porta ABI e CAB della
  filiale; un conto spostato su una filiale con altri codici; un IBAN di un paese senza posizioni dichiarate, che
  passa.
* `db/pgtap/anagrafiche/create-gestore-conto-bancario.sql`, `create-gestore-conto-soggetto.sql`,
  `test-conti-bancari-istanza-cascata.sql`, `test_vw_conti_bancari_per_ruolo_gestore.sql` e
  `test_fn_get_conto_bancario_predefinito.sql` costruiscono i loro conti coerenti con la filiale, e citano il codice
  per questo.
* `db/pgtap/anagrafiche/test-filiali-conti-lucchetti-v1.sql` (1) — il guard legge i codici bloccando la riga della
  filiale.

---

### Note di migrazione

* 2026-12-15 — legge i codici bloccando la riga della filiale: un conto e un cambio dei codici della sua filiale in
  contemporanea non passano più tutti e due sui codici vecchi.

---

{% include-markdown "it/dbzero/anagrafiche/_filiale-e-iban.md" %}

---

{% include-markdown "signature-core.md" %}
