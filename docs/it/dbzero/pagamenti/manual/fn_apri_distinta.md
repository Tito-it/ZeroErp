## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_apri_distinta`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta che apre o ritrova
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — la bandiera `nascita_ammessa` dello stato in cui nasce
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile) — il building block che fa nascere o ritrova la distinta
> * [pagamenti.fn_modifica_distinta](/dbzero/pagamenti/funzioni/fn_modifica_distinta) — il verbo che modifica la testata della bozza
> * [pagamenti.fn_cambia_stato_distinta](/dbzero/pagamenti/funzioni/fn_cambia_stato_distinta) — il verbo che la valida, la riapre o la annulla
> * [pagamenti.trgfn_vendite_contabili_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_nascita) — il guard che giudica lo stato e la specie di nascita
> * [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) — il guard del perimetro della tabella
> * [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) — il permesso in prima riga
>
> Approfondimento guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il giro della distinta

---

### 🎯 Scopo Principale

È il gesto «apri distinta» dell'operatore. Riceve il centro di riscossione, la data
contabile, il canale, il totale dichiarato, la data di lavoro e, se serve, l'azienda, e rende
l'id della distinta.

In parole semplici: l'operatore sta per digitare degli incassi e chiede la distinta in cui
metterli. Se ne ha già una con gli stessi dati gli torna quella; altrimenti ne nasce una nuova.

---

### ⭐ Specie e stato non si scelgono

La distinta che l'operatore apre è sempre `MANUALE` e nasce sempre in `BOZZA`: non sono
parametri. Le distinte prodotte dal sistema (il fondo fattura, il ripensamento, la distinta di
un atto di sistemazione) nascono dai loro processi, non da qui.

La data di lavoro (`data_registrazione`), se non è data, è il giorno operativo.

---

### ♻️ Ritrova la distinta di prima

La nascita e il riuso stanno nel building block
[fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile):
la distinta manuale è il lotto di lavoro di una persona, quindi chi riapre con gli stessi dati
(centro, canale, azienda, le due date) ritrova la sua. Il building block non riusa mai una
distinta di correzione di prima né la distinta di un atto di sistemazione.

Il totale dichiarato passato diventa quello della distinta, anche di quella ritrovata. Se è
uguale a quello che c'è, la riga non si tocca.

---

### Ciò che giudica la tabella, non la funzione

* **La nascita** la giudica il guard
  [trgfn_vendite_contabili_guard_nascita](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_nascita).
* **L'azienda** la risolve il building block (quella data, altrimenti la sede unica
  dell'emittente) e la giudica il guard di perimetro della tabella sull'utente di sessione,
  anche dentro il verbo.
* **Canale e centro** devono coincidere: lo dice
  [trgfn_vendite_contabili_guard_ente_centro](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_ente_centro).
* **Il centro non è interno**: fondi fattura e compensazioni sono delle distinte del sistema. Lo dice
  [trgfn_vendite_contabili_guard_centro_interno](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_centro_interno).
* **Un canale ritirato** non si sceglie per una distinta nuova: lo ferma
  [dbops.trgfn_child_requires_non_obsolete_parent](/dbzero/dbops/funzioni/trgfn_child_requires_non_obsolete_parent).

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non
da `PUBLIC`. L'applicazione legge la testata della distinta ma non la scrive.

* **Il permesso** è la prima riga: il livello `TUTTO` sull'area `pagamenti`, lo stesso degli
  altri verbi della distinta e delle sistemazioni. Chi ha la sola lettura, o chi non ha un
  utente in sessione, riceve `E_PERMESSO_NEGATO`.
* **Il perimetro** lo tiene il guard di scope della tabella, che giudica la distinta che nasce
  sull'utente di sessione.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha il livello `TUTTO` sull'area `pagamenti`.
* `E_CONTABILE_DATI_OBBLIGATORI` — manca il centro di riscossione o la data contabile.
* `E_CONTABILE_CENTRO_ENTE_INCOERENTE` — il canale non è del centro scelto.
* `E_CONTABILE_CENTRO_INTERNO` — il centro scelto è uno dei due interni.
* `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` — il canale è ritirato.
* i codici del building block, della sede dell'emittente e dei trigger della testata
  (nascita, perimetro, numeratore).

---

### Test

* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — la forma del verbo; con la sola lettura
  `E_PERMESSO_NEGATO`; con `TUTTO` la distinta nasce `MANUALE`, in `BOZZA`, col totale
  dichiarato.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — il verbo è `SECURITY DEFINER`,
  e l'applicazione lo esegue mentre legge soltanto la tabella.

---

### Note di migrazione

* 2026-12-14 — nasce. Fino ad allora l'applicazione apriva la distinta chiamando
  direttamente il building block e poi scriveva il totale dichiarato con un aggiornamento
  della tabella; lo stesso giorno l'applicazione perde la scrittura della testata e
  l'esecuzione del building block.

---

{% include-markdown "signature-core.md" %}
