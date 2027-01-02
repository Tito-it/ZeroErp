## 📘 Documentazione Concettuale – Tabella `vendite.offerte_commerciali_eccezioni`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'offerta
> * [vendite.offerte_commerciali_eccezioni_componenti](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni_componenti) — i componenti di una riga di kit
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — la riga gemella del contratto, con il dettaglio delle regole comuni
> * [vendite.note_offerte_commerciali](/dbzero/vendite/tabelle/note_offerte_commerciali) — le note, anche di riga
> * [config.erogazioni_fonti](/dbzero/config/tabelle/erogazioni_fonti) — le coppie ammesse di erogazione e fonte
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica che approva un prezzo
>
> Approfondimento funzioni:
>
> * [vendite.fn_offerta_righe_preview](/dbzero/vendite/funzioni/fn_offerta_righe_preview) — la lista che vede l'operatore
> * [vendite.fn_offerta_righe_espanse](/dbzero/vendite/funzioni/fn_offerta_righe_espanse) — le righe da portare in un ordine
> * [vendite.fn_push_offerta_a_contratto](/dbzero/vendite/funzioni/fn_push_offerta_a_contratto) — la copia nel contratto
> * [script.fn_check_articolo_riga](/dbzero/script/funzioni/fn_check_articolo_riga) — quali articoli ammette una riga
> * [script.fn_check_offerta_kit_con_componenti](/dbzero/script/funzioni/fn_check_offerta_kit_con_componenti) — il kit negoziato ha i suoi componenti
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — si scrive solo in bozza
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — la riga col prezzo in attesa è ferma
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — la quantità base dalla quantità operativa
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — le eccezioni dell'offerta

---

### 🎯 Scopo Principale

Le eccezioni al listino proposte in un'offerta commerciale: ogni riga è uno scostamento su un articolo. Un articolo senza riga si propone come dice il listino.

---

### ⭐ Le stesse regole del contratto

Quando l'offerta diventa contratto le sue righe si copiano così come sono. Ogni regola che il contratto avesse e l'offerta no sarebbe un'offerta che il cliente accetta e un contratto che non nasce. Per questo le due tabelle hanno gli stessi tipi di dato e gli
stessi controlli, con le stesse funzioni, e un test le confronta colonna per colonna.

Il dettaglio di queste regole (erogazione e fonte, quantità, canone, articoli ammessi) è nella pagina della riga del contratto. Qui c'è ciò che serve per leggere l'offerta.

---

### I quattro tipi di eccezione

| Tipo | Che cosa dice | Prezzo sulla riga |
| --- | --- | --- |
| `OVERRIDE` | un prezzo diverso per un articolo del listino | sì |
| `ESCLUSIONE` | un articolo del listino che non si vende a questo cliente | no |
| `AGGIUNTA` | un articolo fuori listino | sì |
| `ADESIONE` | un articolo del listino che il cliente prende, al prezzo del listino | no |

Su un articolo c'è al più una riga fra le prime due e l'adesione, e al più un'aggiunta. Il tipo di una riga non si cambia: si elimina e se ne fa un'altra.

---

### Quali articoli ammette

Un'aggiunta è un articolo fuori listino; prezzo forzato, esclusione e adesione si fanno solo su un articolo del listino; si esclude il kit, non un suo componente. «Nel listino» vuol dire nella versione dell'offerta: quella congelata, o in bozza quella in vigore oggi.

⚠️ I codici d'errore di queste regole portano «CONTRATTO» nel nome, per storia. Valgono anche qui, e il messaggio parla del documento giusto.

---

### Come si eroga e quanto

Ogni riga che non è un'esclusione dice come si conteggia (una tantum, canone, ore, consumo), da dove viene la quantità e, per il canone, ogni quanto si paga. Il canone anticipato o normale è quello dell'offerta, se la riga non lo forza.

L'operatore scrive la **quantità operativa**; quella di base la calcola il database. Con una fonte che porta la quantità a valle resta vuota.

L'esclusione non porta nessuno di questi dati, e non si modifica: si crea e si cancella.

---

### Il prezzo e la sua approvazione

Un prezzo fuori soglia porta lo stato dell'approvazione e la pratica. In attesa, la riga è ferma; in attesa o rifiutato, l'offerta non si emette e non si accetta. Stato e pratica passano uguali alla revisione e al contratto: ciò che è stato approvato in offerta
non si riapprova.

Il prezzo di un kit è la somma dei suoi componenti. Un kit col prezzo negoziato e senza componenti ferma l'emissione (`E_OFFERTA_EMISSIONE_KIT_SENZA_COMPONENTI`), perché quel prezzo non avrebbe da dove ricomporsi.

---

### Si scrive solo in bozza

Dopo l'emissione una riga non si aggiunge, non si modifica e non si toglie (`E_RIGA_DOC_NON_BOZZA`): si fa una revisione. ⭐ Questo rifiuto parla prima degli altri controlli, perché è il primo motivo che l'operatore deve sapere.

Cancellando l'offerta, o la riga, se ne vanno componenti e note. Una riga si può spegnere invece che cancellare, ma non finché ha note o componenti accesi; spenta, non passa nella revisione.

---

### Dove vanno le righe

* **Nella revisione**: quelle accese.
* **Nel contratto**: tutte, anche le spente, ciascuna dichiarata come riga d'origine.
* **Nell'ordine**: già applicate al listino. Le escluse non ci sono.

---

### Test

* `db/pgtap/vendite/test-righe-gemelle-secondo-giro-v1.sql` — la struttura uguale a quella del contratto.
* `db/pgtap/vendite/test-righe-eccezioni-articolo-ammesso-v1.sql` — gli articoli ammessi.
* `db/pgtap/vendite/test-righe-esclusione-solo-non-si-vende-v1.sql` — l'esclusione.
* `db/pgtap/vendite/test-righe-adesione-v1.sql` — l'adesione.
* `db/pgtap/vendite/test-righe-quantita-per-fonte-v1.sql` — la quantità.
* `db/pgtap/vendite/test-offerta-emissione-kit-con-componenti-v1.sql` — il kit senza componenti.
* `db/pgtap/rls/test-rls-offerte-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-05-31 — l'offerta calcola la quantità base come il contratto; prima la copia nel contratto falliva.
* 2026-06-01 — arrivano stato e pratica dell'approvazione del prezzo: il giro di approvazione vale anche per l'offerta.
* 2026-10-04 e 2026-10-05 — l'offerta prende le regole e i tipi del contratto (brief-db-righe-esclusione-solo-non-si-vende).
* 2026-10-29 — arrivano l'adesione e il canone a durata (brief-db-contratto-righe-periodiche-in-commessa).

---

{% include-markdown "signature-core.md" %}
