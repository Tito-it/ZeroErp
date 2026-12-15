## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_bank_branches_guard_unica_per_paese`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.bank_branches](/dbzero/anagrafiche/tabelle/bank_branches) — la filiale che giudica
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — lo stato del soggetto della banca, che dà il paese
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_filiale_stessi_codici](/dbzero/anagrafiche/funzioni/fn_filiale_stessi_codici) — la regola a cui chiede
> * [anagrafiche.fn_chiave_lucchetto_filiali_banca](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_filiali_banca) — il lucchetto delle filiali della banca, in comune col lato del soggetto
> * [anagrafiche.fn_chiave_lucchetto_sportello](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_sportello) — il lucchetto dello sportello nel paese
> * [anagrafiche.trgfn_soggetti_guard_filiali_unica_per_paese](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_filiali_unica_per_paese) — la stessa regola, dal lato del soggetto
> * [anagrafiche.trgfn_bank_branches_normalize](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_normalize) — la forma dei codici, prima del giudizio
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — le banche, le filiali e i conti

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_bank_branches_guard_unica_per_paese` rifiuta una filiale che ha gli stessi codici di banca e di
filiale di un'altra, nel paese del soggetto della banca. È il lato della filiale della regola «lo sportello esiste
una volta nel paese».

---

### Quando giudica

Scatta prima di ogni nascita e di ogni modifica della filiale, in fase `a12`, sui codici già normalizzati. In
modifica giudica solo se cambiano il codice della banca, quello della filiale o il ruolo della banca a cui la
filiale appartiene: spostare la filiale sotto un'altra banca può portarla in un altro paese.

Il paese è lo stato del soggetto del ruolo della banca. Il guard legge prima il soggetto dal ruolo; se il ruolo non
esiste tace: lo rifiutano la chiave esterna e il guard di ruolo. Poi prende due lucchetti di transazione, ciascuno
prima della lettura che decide:

* quello delle **filiali della banca** (`anagrafiche.fn_chiave_lucchetto_filiali_banca`), prima di leggere il paese
  del soggetto. Lo prende anche il guard del soggetto quando lo stato cambia: un cambio di stato in corso finisce
  prima, e la filiale si giudica nel paese nuovo;
* quello dello **sportello** (`anagrafiche.fn_chiave_lucchetto_sportello`, sulla terna paese, codice della banca,
  codice della filiale), prima di cercare lo stesso sportello: mette in fila lo stesso sportello scritto insieme
  sotto due banche.

Il campo dell'errore è `branch_code`, e il contesto porta anche la filiale che occupa lo sportello e il paese.

---

### Codici errore

* `E_FILIALE_DUPLICATA` — un'altra filiale ha già gli stessi codici nello stesso paese.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` — due filiali con gli stessi codici nello stesso
  paese sono rifiutate; lo stesso sportello in un altro paese è libero (provato sulla funzione condivisa, perché
  il caso non si costruisce coi soli dati italiani).
* `db/pgtap/anagrafiche/test-filiali-conti-lucchetti-v1.sql` — il lucchetto della banca prima di leggere il paese (3), quello dello sportello
  prima di cercare (4); nessun corpo scrive la chiave a mano (7); la filiale che nasce tiene i lucchetti della sua
  banca e del suo sportello (8).


---

### Note di migrazione

* 2026-12-15 — prende il lucchetto delle filiali della banca prima di leggere il paese, e legge il soggetto prima del paese; la chiave del lucchetto dello sportello passa ad `anagrafiche.fn_chiave_lucchetto_sportello`. Una filiale nuova e il cambio di stato della sua banca in contemporanea non cadono più su paesi diversi.

---

{% include-markdown "it/dbzero/anagrafiche/_filiale-e-iban.md" %}

---

{% include-markdown "signature-core.md" %}
