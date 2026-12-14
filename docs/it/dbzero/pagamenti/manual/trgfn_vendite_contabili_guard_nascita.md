## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_guard_nascita`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — dove è montato
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — le bandiere `nascita_ammessa` e `is_registrabile` che legge
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_apri_distinta](/dbzero/pagamenti/funzioni/fn_apri_distinta) — il verbo dell'operatore, che apre la distinta manuale in bozza
> * [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile) — il building block della nascita
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — la distinta del fondo, che nasce generata e validata
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il ripensamento, la cui distinta nasce `VALIDATA` e si registra subito
> * [dbops.fn_pgtap_apri_distinta](/dbzero/dbops/funzioni/fn_pgtap_apri_distinta) — la fixture dei test, che passa anche lei da qui
>
> Guide:
>
> * [Linee guida trigger](/linee-guida-trigger) — dove si mette un guard, e l'ordine dei `BEFORE ROW`

---

### 🎯 Scopo Principale

Una distinta contabile nasce solo dove il modello la ammette. Il guard scatta all'inserimento
della testata e rifiuta una distinta che nasce in uno stato, o da una strada, che nessun
processo prevede.

---

### ⭐ Lo stato lo dice il catalogo

Una distinta nasce solo in uno stato con `nascita_ammessa` vera nel catalogo degli stati: oggi
`BOZZA` (la distinta che l'operatore digita) e `VALIDATA` (la distinta prodotta dal sistema,
che nasce già completa). Gli altri stati si raggiungono solo con un passaggio. Uno stato nuovo
del catalogo non accoglie nascite finché il catalogo non lo dice.

---

### Due rifiuti in più, che dipendono dalla specie

* **Una distinta `MANUALE` non nasce in uno stato registrabile** (`is_registrabile`): «ho
  finito» è il gesto dell'operatore, non un dato della nascita.
* **Una distinta `AUTOMATICA` non nasce**, finché non esiste l'import del flusso che la
  riempie.

Le regole stanno nel catalogo e nella specie, non nel nome dello stato.

---

### Un guard, non un controllo nel verbo

La testata la scrivono più strade: il verbo dell'operatore, il building block per il fondo
fattura, il ripensamento, la conferma di una sistemazione e le fixture dei test. La regola vale
per tutte, quindi sta sulla tabella.

ℹ️ Uno `stato_id` vuoto non lo giudica: lo rifiuta il vincolo `NOT NULL` della colonna, che
parla dopo i trigger. Uno `stato_id` che non esiste lo rifiuta prima il trigger dei padri.

---

### ⭐ L'ordine dei trigger

Il trigger si chiama `trg_vendite_contabili_a10_guard_nascita_ins` e scatta sul solo
`INSERT`. Viene dopo il numeratore (`a10_gen_codice`, in ordine alfabetico): il numero preso
dal registro torna indietro con la transazione che il rifiuto annulla.

---

### Codici errore

* `E_CONTABILE_NASCITA_NON_AMMESSA` — lo stato non ammette la nascita, o la distinta è
  manuale in uno stato registrabile, o è automatica. Classe tecnica: nessun gesto
  dell'operatore ci arriva, lo produce solo un chiamante interno rotto. La frase nomina la
  provenienza e lo stato chiesti.

---

### Test

* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — una manuale non nasce `VALIDATA`, una
  automatica non nasce, nessuna nasce `CHIUSA`; una generata nasce `VALIDATA`, come la distinta
  del fondo.

---

### Note di migrazione

* 2026-12-14 — nasce, con la bandiera `nascita_ammessa` del catalogo. Fino ad allora una
  distinta poteva nascere in qualunque stato attivo.
* 2026-12-14 — revisione pagamenti, giro 2b: fra le strade che scrivono la testata la distinta
  di correzione, che nasceva in bozza, lascia il posto al ripensamento.

---

{% include-markdown "signature-core.md" %}
