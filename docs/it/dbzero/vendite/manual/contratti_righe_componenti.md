## 📘 Documentazione Concettuale – Tabella `vendite.contratti_righe_componenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — la riga del kit
> * [vendite.offerte_commerciali_eccezioni_componenti](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni_componenti) — i componenti gemelli dell'offerta
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta base
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica che approva un prezzo
>
> Approfondimento funzioni:
>
> * [vendite.fn_contratto_riga_componenti_init](/dbzero/vendite/funzioni/fn_contratto_riga_componenti_init) — scrive i componenti di una riga nuova
> * [vendite.fn_contratto_kit_componenti](/dbzero/vendite/funzioni/fn_contratto_kit_componenti) — i componenti dei kit che il contratto non negozia
> * [vendite.trgfn_componenti_guard_riga_con_prezzo](/dbzero/vendite/funzioni/trgfn_componenti_guard_riga_con_prezzo) — niente componenti sotto un'adesione o un'esclusione
> * [script.trgfn_componenti_guard_coerenza_bom](/dbzero/script/funzioni/trgfn_componenti_guard_coerenza_bom) — il componente è della distinta
> * [script.trgfn_componenti_guard_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_guard_obbligatorio) — il componente obbligatorio non si toglie
> * [script.trgfn_componenti_check_prezzo_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_check_prezzo_obbligatorio) — il componente obbligatorio ha un prezzo
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — il componente in attesa di approvazione è fermo
> * [script.trgfn_componenti_calcola_quantita](/dbzero/script/funzioni/trgfn_componenti_calcola_quantita) — la quantità del componente
> * [script.trgfn_componenti_propaga_qta](/dbzero/script/funzioni/trgfn_componenti_propaga_qta) — i componenti seguono la quantità della riga
> * [script.trgfn_componenti_ricalcola_padre](/dbzero/script/funzioni/trgfn_componenti_ricalcola_padre) — il prezzo del kit
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — i kit nel contratto
> * [Gestione listini](/guide/gestione-listini) — il prezzo dei componenti e la sua approvazione

---

### 🎯 Scopo Principale

I componenti di una riga di contratto il cui articolo è un kit col prezzo negoziato: una riga per componente della distinta, con la sua quantità e il suo prezzo.

È la stessa forma dei componenti di preventivi, ordini, bolle e offerte.

---

### Quali righe hanno componenti

Solo quelle che portano un prezzo proprio, `OVERRIDE` e `AGGIUNTA`, su un kit con una quantità. Un'`ESCLUSIONE` non vende niente, e un'`ADESIONE` prende prezzo e componenti dal listino: un componente sotto di loro è rifiutato
(`E_DOC_COMPONENTE_RIGA_SENZA_PREZZO`).

Ci sono **tutti** i componenti della distinta in vigore, anche quelli che la fattura non mostrerà.

---

### Una copia della distinta, non un rimando

Ogni componente cita la voce della distinta da cui viene e ne copia il coefficiente: se la distinta cambia, il contratto tiene la sua. La voce deve essere dell'articolo della riga. Nella stessa riga compare una volta sola.

La copia dell'articolo componente è ridondante di proposito, e un controllo la tiene uguale alla voce della distinta.

---

### Le quantità

La quantità è quella della riga per il coefficiente, e la scrive il database. Se cambia la riga, i componenti la seguono.

L'unità di misura è quella **del componente**, non del kit: un kit può essere fatto di pezzi, metri e ore.

---

### Il prezzo del kit è la somma dei suoi componenti

Il prezzo della riga si ricalcola a ogni modifica come somma dei componenti accesi, ciascuno per il suo coefficiente. Nessuno lo scrive.

* Un componente **obbligatorio** non si spegne e non ha prezzo zero; uno **opzionale** può fare tutte e due le cose.
* Il prezzo è sempre presente: un contratto è un impegno, e non si salva con un prezzo da definire.
* Ogni prezzo porta la sua provenienza, a mano o dal listino con versione e riga, e il contesto della ricerca che l'ha trovato.

---

### L'approvazione del prezzo

Un prezzo fuori soglia porta il suo stato (in attesa, approvato, rifiutato) e la pratica. Mentre è in attesa il componente è fermo; uno in attesa o rifiutato, se acceso, ferma l'attivazione del contratto.

Nel contratto che nasce da un'offerta stato e pratica arrivano com'erano.

---

### Si scrive solo in bozza

Fuori bozza un componente non si aggiunge, non si modifica e non si toglie (`E_RIGA_DOC_NON_BOZZA`). Cancellando la riga se ne vanno anche i suoi componenti.

---

### Test

* `db/pgtap/vendite/test-contratti-righe-componenti-v1.sql` — la scrittura, le quantità, il prezzo del kit.
* `db/pgtap/vendite/test-componenti-prezzo-in-attesa-e-obbligatorio-v1.sql` — prezzo obbligatorio e prezzo in attesa.
* `db/pgtap/vendite/test-righe-gemelle-secondo-giro-v1.sql` — la struttura uguale a quella dell'offerta.
* `db/pgtap/vendite/test-trgfn-doc-righe-lock-fuori-bozza-v1.sql` — si scrive solo in bozza.
* `db/pgtap/rls/test-rls-contratti-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-05-13 — entrano tutti i componenti della distinta; prima solo quelli esposti in fattura.
* 2026-10-02 — l'unità di misura è sempre quella del componente, e non ripiega più su quella del kit.
* 2026-10-05 — i componenti si scrivono solo in bozza. Prima li fermava solo il ricalcolo della riga, dopo gli altri controlli (brief-db-righe-esclusione-solo-non-si-vende).

---

{% include-markdown "signature-core.md" %}
