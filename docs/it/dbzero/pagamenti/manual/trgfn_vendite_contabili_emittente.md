## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_emittente`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la testata su cui è montato
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_emittente_distinta](/dbzero/pagamenti/funzioni/fn_get_emittente_distinta) — la sede unica che applica
> * [pagamenti.trgfn_vendite_contabili_gen_codice](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_gen_codice) — il numeratore, che usa l'emittente risolto qui
> * [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) — il guard di perimetro, che giudica l'emittente risolto qui

---

### 🎯 Scopo Principale

Applica a ogni scrittura della distinta contabile la sede unica che dice di chi è la distinta.
Il predicato non sta qui: sta in
[fn_get_emittente_distinta](/dbzero/pagamenti/funzioni/fn_get_emittente_distinta), e il trigger
la chiama.

Scatta prima dell'inserimento e prima delle modifiche del canale o dell'emittente.

---

### All'inserimento: i quattro livelli

Alla nascita il trigger scrive l'emittente con tutti i livelli della sede unica: quello dato,
se è coerente col canale; altrimenti quello del canale; altrimenti quello dell'operatore in
sessione; altrimenti il rifiuto parlante. Chi inserisce una distinta senza dire di chi è la
riceve dell'emittente che il canale o la sessione indicano.

---

### Alla modifica: solo la coerenza col canale

* Un emittente messo a vuoto **non** si ri-risolve dalla sessione: parla il vincolo di colonna
  obbligatoria. Riempirlo di nuovo sarebbe un cambio di emittente che nessuno ha chiesto.
* Con emittente e canale entrambi presenti, il trigger controlla soltanto che il canale sia
  dell'emittente: spostare la distinta sul canale di un altro emittente è rifiutato.

---

### Il canale resta fermo mentre la distinta nasce

Prima di risolvere, il trigger prende il canale nominato con un lucchetto condiviso
(`FOR KEY SHARE`). Chi modifica il canale col suo verbo lo prende intero: così una distinta e un
cambio di conto, o un ritiro, scritti nello stesso momento si mettono in fila, e il secondo giudica
ciò che il primo ha scritto.

---

### ⚠️ L'ordine dei trigger regge sul nome

I trigger della testata che scattano prima della scrittura girano in ordine di nome:
`a10_emittente` risolve, e precede `a10_gen_codice`, che numera sul registro dell'emittente, e
`a10_guard_emittente_scope`, che giudica il perimetro su questa colonna. Rinominarne uno sposta
la risoluzione dopo chi la usa.

---

### ⚠️ Che cosa oggi non copre

* **Il cambio d'emittente di una distinta numerata passa.** Alla modifica il trigger controlla
  solo la coerenza col canale: una distinta senza canale cambia emittente, in qualunque stato,
  e il codice, il registro e l'anno restano quelli dell'emittente di prima. A fermare la
  modifica resta solo il guard di perimetro, se il nuovo emittente è fuori dal perimetro di chi
  scrive.

---

### Codici errore

I codici sono quelli della sede unica:
`E_PAGAMENTI_CHIAMATA_NON_VALIDA`, `E_CONTABILE_CANALE_DI_ALTRO_EMITTENTE`,
`E_CONFIG_MANCANTE` e, all'inserimento, `E_CONTABILE_EMITTENTE_OBBLIGATORIO`. Quando li solleva
lo dice la scheda di [fn_get_emittente_distinta](/dbzero/pagamenti/funzioni/fn_get_emittente_distinta).

---

### Test

* `db/pgtap/pagamenti/test-distinta-numerazione-registro-v1.sql` — l'emittente risolto agli
  inserimenti diretti e dalla madre, lo spostamento sul canale di un altro emittente rifiutato,
  l'emittente messo a vuoto che il trigger non riempie e su cui parla il vincolo.

---

### Note di migrazione

* 2026-09-15 — nasce insieme alla colonna dell'emittente sulla distinta.

---

{% include-markdown "signature-core.md" %}
