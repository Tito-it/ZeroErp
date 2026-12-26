## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_guard_esclusione_immutabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le righe di contratto
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le righe dell'offerta
> * [dbops.automation_lock_columns](/dbzero/dbops/tabelle/automation_lock_columns) — il lock sul tipo d'eccezione
>
> Approfondimento funzioni:
>
> * [script.fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto) — le colonne che non contano come modifica
> * [script.trgfn_righe_guard_esclusione_senza_dati](/dbzero/script/funzioni/trgfn_righe_guard_esclusione_senza_dati) — l'esclusione nasce vuota
> * [vendite.fn_documento_righe_preview](/dbzero/vendite/funzioni/fn_documento_righe_preview) — a video la riga esclusa ha il solo verbo «Ripristina articolo»
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — le eccezioni al listino

---

### 🎯 Scopo Principale

Rifiuta la modifica di una riga di esclusione, sul contratto e sull'offerta commerciale.
Un'esclusione si crea («Escludi») e si cancella («Ripristina articolo»), e basta.

Un articolo escluso è un articolo che il documento non vende: non ha prezzo, quantità né
erogazione. Per venderlo a un prezzo diverso lo si ripristina e poi se ne forza il prezzo. La
regola vale ai due capi perché l'offerta passa le sue righe al contratto così come sono.

---

### Si confrontano le colonne ammesse, non quelle vietate

Ogni UPDATE di una riga `ESCLUSIONE` che cambia una colonna di contenuto solleva
`E_CONTRATTO_ESCLUSIONE_NON_MODIFICABILE`. Non contano come modifica soltanto le colonne fuori dal
confronto ([script.fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto)):
le tecniche, che i trigger della stessa riga riscrivono da soli, e le generate.

* L'elenco è delle colonne **ammesse**: una colonna aggiunta domani alla tabella nasce bloccata,
  non aperta.
* **`attivo` è vietata.** Un'esclusione spenta non toglie l'esclusione: tiene occupato il posto
  dell'articolo (una sola eccezione per articolo), e sull'articolo non si potrebbe più creare né
  un'altra esclusione né un prezzo forzato.
* **Anche le FK sono vietate**: spostare un'esclusione su un altro articolo vuol dire crearne
  un'altra.
* Un UPDATE che non cambia niente passa.

Il codice porta «CONTRATTO» nel nome per storia; il messaggio non nomina il documento.

---

### ⭐ Parla per primo: nessuno stato la riapre

Il guard sta nella fase `_a03_`, quella di ciò che non si tocca mai: parla prima del rifiuto
«fuori bozza» del documento (`_a05_`), dei guard `_a10_` e dei vincoli. Un prezzo scritto su
un'esclusione deve sentirsi dire «l'esclusione non si modifica», non «un'esclusione non ha
prezzo», che inviterebbe a togliere il prezzo e riprovare.

Guarda il tipo **vecchio** della riga: il passaggio di una riga verso `ESCLUSIONE` lo rifiuta il
lock di colonna sul tipo d'eccezione (`E_CONTRATTO_RIGA_TIPO_ECCEZIONE_IMMUTABILE`).

Non ha una `fn_check_*`: non c'è un pulsante da spegnere, perché l'esclusione non ha proprio il
verbo «Modifica». Il contesto dell'errore porta la riga, il documento, l'articolo e le colonne
cambiate.

---

### Codici errore

* `E_CONTRATTO_ESCLUSIONE_NON_MODIFICABILE` — l'UPDATE cambia una colonna di contenuto di
  un'esclusione.

---

### Test

* `db/pgtap/vendite/test-contratto-esclusione-non-modificabile-v1.sql` — il contratto.
* `db/pgtap/vendite/test-righe-esclusione-solo-non-si-vende-v1.sql` — l'offerta.
* `db/pgtap/script/test-colonne-fuori-confronto-v1.sql` — le colonne che non contano.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — la fase `_a03_` parla prima.

---

### Note di migrazione

* 2026-10-04 — prende il posto di `vendite.trgfn_contratti_righe_guard_esclusione_immutabile`, che
  valeva per il solo contratto, ritirata nello stesso giro.

---

{% include-markdown "signature-core.md" %}
