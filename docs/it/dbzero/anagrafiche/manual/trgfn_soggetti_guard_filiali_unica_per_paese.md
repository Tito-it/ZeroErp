## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_guard_filiali_unica_per_paese`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il soggetto di cui giudica il cambio di stato
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — i ruoli del soggetto, da cui trova le filiali
> * [anagrafiche.bank_branches](/dbzero/anagrafiche/tabelle/bank_branches) — le filiali, che devono restare uniche
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_filiale_stessi_codici](/dbzero/anagrafiche/funzioni/fn_filiale_stessi_codici) — la regola a cui chiede
> * [anagrafiche.fn_chiave_lucchetto_filiali_banca](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_filiali_banca) — il lucchetto delle filiali della banca, in comune col lato della filiale
> * [anagrafiche.fn_chiave_lucchetto_sportello](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_sportello) — il lucchetto dello sportello nel paese
> * [anagrafiche.trgfn_bank_branches_guard_unica_per_paese](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_guard_unica_per_paese) — la stessa regola, dal lato della filiale
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — le banche, le filiali e i conti

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_guard_filiali_unica_per_paese` rifiuta il cambio di stato di un soggetto quando una
filiale dei suoi ruoli troverebbe, nel paese nuovo, un'altra filiale con gli stessi codici. È il lato del soggetto
della regola «lo sportello esiste una volta nel paese».

---

### Il paese di una filiale è quello della sua banca

Una filiale non ha un paese suo: lo prende dallo stato del soggetto della banca. Cambiare quello stato sposta tutte
le sue filiali nel paese nuovo, e lì possono incontrare uno sportello già occupato. Il guard scatta prima della
modifica dello stato del soggetto, in fase `a12`, e tace se lo stato non cambia; per un soggetto che non è una banca
non trova filiali e non fa niente.

Prima di cercare le filiali prende il lucchetto di transazione delle filiali della banca
(`anagrafiche.fn_chiave_lucchetto_filiali_banca`), lo stesso che il guard della filiale prende prima di leggere il
paese: una filiale che sta nascendo finisce prima, e si vede. Poi scorre le filiali dei ruoli del soggetto in ordine di codici
(due banche che passano insieme allo stesso paese prendono gli stessi sportelli nello stesso ordine),
e per ciascuna prende il lucchetto dello sportello nel paese nuovo (`anagrafiche.fn_chiave_lucchetto_sportello`, lo
stesso del lato della filiale) e chiede alla regola. La
prima filiale che trova occupato lo sportello ferma il cambio. Il campo dell'errore è `stato_id`.

---

### Codici errore

* `E_FILIALE_DUPLICATA` — nel paese nuovo una filiale del soggetto ha gli stessi codici di un'altra.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` — il guard è montato sul cambio dello stato del
  soggetto (presidio di forma: il caso di una banca che cambia paese non si costruisce coi soli dati italiani).
* `db/pgtap/anagrafiche/test-filiali-conti-lucchetti-v1.sql` — il guard prende il lucchetto della banca prima di cercarne le filiali (5) e gli
  sportelli in ordine di codici (6); nessun corpo scrive la chiave a mano (7).


---

### Note di migrazione

* 2026-12-15 — prende il lucchetto delle filiali della banca prima di cercarle, in comune col guard della filiale, e scorre le filiali in ordine di codici, non di id; la chiave del lucchetto dello sportello passa ad `anagrafiche.fn_chiave_lucchetto_sportello`.

---

{% include-markdown "it/dbzero/anagrafiche/_filiale-e-iban.md" %}

---

{% include-markdown "signature-core.md" %}
