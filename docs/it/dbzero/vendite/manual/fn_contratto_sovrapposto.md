## 📘 Documentazione Concettuale – Funzione `vendite.fn_contratto_sovrapposto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — i contratti e il vincolo di sovrapposizione
>
> Approfondimento funzioni:
>
> * [script.fn_check_contratto_sovrapposto](/dbzero/script/funzioni/fn_check_contratto_sovrapposto) — lo stesso giudizio come motivo, per il pulsante «Attiva» e per il guard
> * [vendite.fn_push_offerta_a_contratto](/dbzero/vendite/funzioni/fn_push_offerta_a_contratto) — la usa prima di creare il contratto
> * [vendite.fn_chiudi_contratto_per_successione](/dbzero/vendite/funzioni/fn_chiudi_contratto_per_successione) — accorcia il contratto trovato
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — la successione fra contratti

---

### 🎯 Scopo Principale

Risponde a una domanda: per questa fornitura, in questo periodo, c'è già un contratto vincolante? Restituisce il suo id, oppure niente se il periodo è libero.

Legge soltanto e non solleva mai: che cosa fare del conflitto lo decide chi chiama. Serve al passaggio dall'offerta, all'attivazione e all'anteprima che mostra il conflitto
all'operatore prima di provarci. Non sa niente di offerte: è una regola del contratto.

---

### Vincolante: né bozza né annullato

Il contratto trovato ha lo stesso billing account, la stessa istanza, la stessa utility e lo stesso ambito, e un periodo che si sovrappone. Conta solo se è **vincolante**: una bozza e un
annullato non contano, uno **cessato sì**, per il periodo in cui è valso.

È lo stesso criterio del vincolo di esclusione della tabella, letto dalla stessa colonna. Se divergessero, la funzione direbbe libero un periodo che il vincolo rifiuta.

---

### Un contratto senza fine

Il periodo cercato si costruisce come quello scritto sui contratti: ultimo giorno compreso, e senza una fine vale per sempre. Le due forme devono restare uguali, o un contratto aperto
sfuggirebbe al confronto.

---

### Quale, se sono più d'uno

Due contratti vincolanti non si sovrappongono fra loro, ma un periodo ampio può coprirne più d'uno. La funzione ne dice **uno solo**: prima quello in corso il giorno in cui comincerebbe il
nuovo, poi quello cominciato per ultimo.

⚠️ Chi risolve il conflitto trovato non ha quindi la garanzia che non ce ne sia un altro: il secondo emerge alla domanda successiva, di norma all'attivazione (OC-9).

---

### Test

* `db/pgtap/vendite/contratti/test_fn_successione_contratti.sql` — periodo libero, sovrapposto, contratti che non contano.
* `db/pgtap/vendite/test-contratto-attiva-spento-se-sovrapposto-v1.sql` — lo stesso giudizio nel guard e nel pulsante.

---

### Note di migrazione

* 2026-05-31 — nasce con la successione dei contratti (brief-db-offerta-push-successione-contratto-overlap).
* 2026-06-02 — le bozze smettono di contare, come nel vincolo (brief-db-contratti-overlap-draft-scope).

---

{% include-markdown "signature-core.md" %}
