## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_chiave_lucchetto_filiali_banca`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il soggetto della banca, che ne dice il paese
> * [anagrafiche.bank_branches](/dbzero/anagrafiche/tabelle/bank_branches) — le filiali della banca
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_bank_branches_guard_unica_per_paese](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_guard_unica_per_paese) — il lato della filiale, che prende il lucchetto
> * [anagrafiche.trgfn_soggetti_guard_filiali_unica_per_paese](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_filiali_unica_per_paese) — il lato del soggetto, che prende lo stesso lucchetto
> * [anagrafiche.fn_chiave_lucchetto_sportello](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_sportello) — l'altro lucchetto della stessa regola
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — le banche, le filiali e i conti

---

### 🎯 Scopo Principale

`anagrafiche.fn_chiave_lucchetto_filiali_banca` calcola il numero del lucchetto di transazione delle filiali di una
banca: il soggetto della banca, che ne dice il paese.

Resta **eseguibile dall'applicazione**: la chiamano guard che girano come chi scrive. Non legge tabelle, e le regole
di visibilità non ne cambiano la risposta.

---

### ⭐ La filiale nuova e il paese della sua banca si mettono in fila

Una filiale prende il paese dallo stato del soggetto della banca. Se una filiale nasce mentre la sua banca cambia
stato, il lucchetto dello sportello da solo non basta: la filiale lo prenderebbe nel paese che legge, quello vecchio,
e il soggetto in quello nuovo. Per questo i due guard dell'unicità per paese prendono prima il lucchetto con questo
numero: quello della filiale **prima** di leggere il paese del soggetto, quello del soggetto prima di cercarne le
filiali. Chi arriva secondo aspetta il COMMIT del primo: la filiale si giudica nel paese nuovo, oppure il soggetto
la vede.

Il numero si ricava dall'id del soggetto con un prefisso suo, diverso da quello degli altri lucchetti delle
filiali. Senza soggetto la risposta è vuota. Il calcolo non legge nessuna tabella.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-filiali-conti-lucchetti-v1.sql` — il guard della filiale lo prende prima di leggere il
  paese (3), quello del soggetto prima di cercare le filiali (5); nessun guard scrive la chiave a mano (7); la
  filiale che nasce tiene il lucchetto della sua banca (8).

---

### Note di migrazione

* 2026-12-15 — nasce col lucchetto in comune fra il guard della filiale e quello del cambio di stato del soggetto:
  una filiale nuova e il cambio di paese della sua banca in contemporanea non cadono più su paesi diversi.

---

{% include-markdown "it/dbzero/anagrafiche/_filiale-e-iban.md" %}

---

{% include-markdown "signature-core.md" %}
