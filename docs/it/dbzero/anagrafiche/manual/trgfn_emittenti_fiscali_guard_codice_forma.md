## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_emittenti_fiscali_guard_codice_forma`

> **Ultimo aggiornamento**: 5 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — la sigla dell'emittente, unica e immutabile
>
> Approfondimento funzioni:
>
> * [script.fn_codice_normalizzato](/dbzero/script/funzioni/fn_codice_normalizzato) — la forma canonica di ogni codice
> * [script.trgfn_codice_maiuscolo](/dbzero/script/funzioni/trgfn_codice_maiuscolo) — il maiuscolo dei codici, montato dall'automazione
> * [vendite.fn_get_or_create_commessa](/dbzero/vendite/funzioni/fn_get_or_create_commessa) — compone il codice commessa con la sigla
> * [pagamenti.trgfn_vendite_contabili_gen_codice](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_gen_codice) — compone il codice della distinta d'incasso con la sigla

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_emittenti_fiscali_guard_codice_forma` giudica la forma della sigla dell'emittente: rifiuta
una sigla che, in maiuscolo, non sia fatta di sole maiuscole e cifre, da 2 a 10 caratteri. Giudica e non scrive:
il maiuscolo lo applica la forma dell'automazione CODICE_MAIUSCOLO, prima di lui.

---

### ⛔ Perché la sigla ha una forma

La sigla sta dentro i codici che il motore dei registri compone: la commessa è
`CMM-<sigla>-<anno>-<progressivo>`, la distinta d'incasso `DIS-<sigla>-<anno>-<progressivo>`. Quei codici si
leggono separando sul trattino, e una sigla col trattino dentro li renderebbe illeggibili. Il difetto sarebbe
muto: l'unicità dei codici reggerebbe, nessun errore, solo codici che non si leggono più, e per sempre, perché la
sigla non cambia.

---

### Il maiuscolo si applica, il resto si rifiuta

* **Il maiuscolo è la forma canonica**, non una scelta di chi scrive: `acme` diventa `ACME`, con la stessa
  normalizzazione di ogni codice (`script.fn_codice_normalizzato`). Lo applica
  `script.trgfn_codice_maiuscolo` nel passaggio `forma` (fase `a01`), non questo guard.
* **Il resto non si aggiusta in silenzio.** Togliere il trattino da `AC-ME` darebbe `ACME`, una sigla che la
  persona non ha scritto: un identificatore è una scelta, e il guard la rifiuta con
  `E_EMITTENTE_CODICE_FORMA_NON_VALIDA`, col campo `codice` nel contesto per il form.
* **Si giudica la forma canonica, non il valore com'è.** In maiuscolo una sigla può allungarsi (`ß` diventa
  `SS`): dieci caratteri scritti possono diventarne undici, e il rifiuto è la frase del guard, non il CHECK. Una
  sigla che in maiuscolo supera la colonna (`varchar(32)`) la forma `a01` la lascia com'è, e il guard la giudica
  già normalizzata: anche lei riceve questa frase. Una sigla vuota o assente è rifiutata dallo stesso codice.

Scatta alla creazione e a ogni modifica che nomina la sigla, nella fascia `a10`, **dopo** il lock di colonna
(`a03`): riscrivere `acme` su un emittente `ACME` arriva al lock già normalizzato, come lo stesso valore, e passa;
una sigla cambiata e scritta male riceve `E_CODICE_NON_MODIFICABILE`, perché l'immutabilità parla prima della
validità del valore nuovo. Il CHECK
`chk_emittenti_fiscali_codice_forma` dice la stessa forma, ed è la rete per le strade che il trigger non percorre.

---

### Il maiuscolo ha una sede sola

`script.trgfn_codice_maiuscolo` è montato due volte dall'automazione su ogni tabella con un codice: la forma in
`a01`, prima del lock e di questo guard, e il giudizio in `a15`, dopo. Questo guard non ne fa una copia: legge
`script.fn_codice_normalizzato` solo per giudicare la forma canonica di una sigla che la forma `a01` ha lasciato
com'era perché non ci stava nella colonna.

---

### Codici errore

* `E_EMITTENTE_CODICE_FORMA_NON_VALIDA` — la sigla, in maiuscolo, non è di 2-10 maiuscole e cifre; il segnaposto
  è la sigla normalizzata.

---

### Test

* `db/pgtap/anagrafiche/test-emittenti-fiscali-codice-forma.sql` — il CHECK e il trigger montati; i rifiuti
  della sigla col trattino, di un carattere, di undici, e di quella che si allunga in maiuscolo; la sigla
  conforme e quella in minuscolo, che passa alzata; le sigle esistenti, tutte conformi.

---

### Note di migrazione

* 2026-08-31 — nasce, quando la sigla entra nel codice commessa.
* 2026-11-04 — il maiuscolo passa per la forma canonica comune dei codici, e la sigla si giudica dopo averla
  normalizzata.

---

{% include-markdown "signature-core.md" %}
