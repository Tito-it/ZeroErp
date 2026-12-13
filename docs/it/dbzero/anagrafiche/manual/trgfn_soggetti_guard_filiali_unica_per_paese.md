## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_guard_filiali_unica_per_paese`

> **Ultimo aggiornamento**: 12 dicembre 2026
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

Scorre le filiali dei ruoli del soggetto in ordine, e per ciascuna prende il lucchetto di transazione sulla terna
paese nuovo, codice della banca, codice della filiale (lo stesso del lato della filiale) e chiede alla regola. La
prima filiale che trova occupato lo sportello ferma il cambio. Il campo dell'errore è `stato_id`.

---

### Codici errore

* `E_FILIALE_DUPLICATA` — nel paese nuovo una filiale del soggetto ha gli stessi codici di un'altra.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` — il guard è montato sul cambio dello stato del
  soggetto (presidio di forma: il caso di una banca che cambia paese non si costruisce coi soli dati italiani).

---

{% include-markdown "it/dbzero/anagrafiche/_filiale-e-iban.md" %}

---

{% include-markdown "signature-core.md" %}
