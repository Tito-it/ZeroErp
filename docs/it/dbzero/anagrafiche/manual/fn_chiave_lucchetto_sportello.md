## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_chiave_lucchetto_sportello`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.bank_branches](/dbzero/anagrafiche/tabelle/bank_branches) — la filiale, con i suoi due codici
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — lo stato del soggetto della banca, che dà il paese
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_bank_branches_guard_unica_per_paese](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_guard_unica_per_paese) — il lato della filiale, che prende il lucchetto
> * [anagrafiche.trgfn_soggetti_guard_filiali_unica_per_paese](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_filiali_unica_per_paese) — il lato del soggetto, che prende lo stesso lucchetto
> * [anagrafiche.fn_filiale_stessi_codici](/dbzero/anagrafiche/funzioni/fn_filiale_stessi_codici) — la domanda che il lucchetto protegge
> * [anagrafiche.fn_chiave_lucchetto_filiali_banca](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_filiali_banca) — l'altro lucchetto della stessa regola
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — le banche, le filiali e i conti

---

### 🎯 Scopo Principale

`anagrafiche.fn_chiave_lucchetto_sportello` calcola il numero del lucchetto di transazione di uno sportello nel
paese: il paese, il codice della banca e il codice della filiale, nella forma della normalizzazione.

Resta **eseguibile dall'applicazione**: la chiamano guard che girano come chi scrive. Non legge tabelle, e le regole
di visibilità non ne cambiano la risposta.

---

### ⭐ Una sede sola per il numero

La regola «lo sportello esiste una volta nel paese» si rompe da due lati, la filiale e il soggetto della banca, e
ognuno ha il suo guard. Tutti e due, prima di cercare lo stesso sportello, prendono il lucchetto con questo numero:
due scritture dello stesso sportello, anche sotto due banche diverse, si mettono in fila, e la seconda vede la
prima dopo il suo COMMIT. Se i due guard calcolassero il numero ciascuno a modo suo, i due lucchetti potrebbero
divergere senza errore, e le due scritture non si incontrerebbero più.

Il numero si ricava dalle tre parti con un prefisso suo, diverso da quello degli altri lucchetti delle filiali: una
parte vuota conta come testo vuoto. Il calcolo non legge nessuna tabella, e la stessa terna dà sempre lo stesso
numero.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-filiali-conti-lucchetti-v1.sql` — il guard della filiale lo prende prima di cercare lo
  stesso sportello (4); quello del soggetto in ordine di codici (6); nessun guard scrive la
  chiave a mano (7); la filiale che nasce tiene il lucchetto del suo
  sportello (8).

---

### Note di migrazione

* 2026-12-15 — nasce per dare una sede sola alla chiave del lucchetto dello sportello, che i due guard
  dell'unicità per paese scrivevano ciascuno nel proprio corpo.

---

{% include-markdown "it/dbzero/anagrafiche/_filiale-e-iban.md" %}

---

{% include-markdown "signature-core.md" %}
