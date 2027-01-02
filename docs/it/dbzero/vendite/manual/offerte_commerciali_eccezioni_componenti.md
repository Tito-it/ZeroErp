## 📘 Documentazione Concettuale – Tabella `vendite.offerte_commerciali_eccezioni_componenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — la riga del kit
> * [vendite.contratti_righe_componenti](/dbzero/vendite/tabelle/contratti_righe_componenti) — i componenti gemelli del contratto, dove questi si copiano
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta base
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica che approva un prezzo
>
> Approfondimento funzioni:
>
> * [vendite.fn_offerta_eccezione_componenti_init](/dbzero/vendite/funzioni/fn_offerta_eccezione_componenti_init) — scrive i componenti di una riga nuova
> * [vendite.fn_offerta_eccezione_componenti_preview](/dbzero/vendite/funzioni/fn_offerta_eccezione_componenti_preview) — li mostra prima di salvare
> * [vendite.trgfn_componenti_guard_riga_con_prezzo](/dbzero/vendite/funzioni/trgfn_componenti_guard_riga_con_prezzo) — niente componenti sotto un'adesione o un'esclusione
> * [script.trgfn_componenti_guard_coerenza_bom](/dbzero/script/funzioni/trgfn_componenti_guard_coerenza_bom) — il componente è della distinta
> * [script.trgfn_componenti_guard_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_guard_obbligatorio) — il componente obbligatorio non si toglie
> * [script.trgfn_componenti_check_prezzo_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_check_prezzo_obbligatorio) — il componente obbligatorio ha un prezzo
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — il componente in attesa di approvazione è fermo
> * [script.trgfn_componenti_calcola_quantita](/dbzero/script/funzioni/trgfn_componenti_calcola_quantita) — la quantità del componente
> * [script.trgfn_componenti_ricalcola_padre](/dbzero/script/funzioni/trgfn_componenti_ricalcola_padre) — il prezzo del kit
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — i kit nell'offerta
> * [Gestione listini](/guide/gestione-listini) — il prezzo dei componenti e la sua approvazione

---

### 🎯 Scopo Principale

I componenti di un'eccezione d'offerta il cui articolo è un kit col prezzo negoziato: una riga per componente della distinta, con la sua quantità e il suo prezzo.

È la gemella dei componenti del contratto: stessa struttura, così il passaggio a contratto li copia senza conversioni.

---

### Quali righe hanno componenti

Solo quelle che portano un prezzo proprio, `OVERRIDE` e `AGGIUNTA`, su un kit con una quantità. Un'`ADESIONE` prende prezzo e componenti dal listino, e un'`ESCLUSIONE`
non vende niente: un componente sotto di loro è rifiutato (`E_DOC_COMPONENTE_RIGA_SENZA_PREZZO`).

Ci sono **tutti** i componenti della distinta in vigore, anche quelli che la fattura non mostrerà: come la fattura li mostra è una regola di presentazione, non
un filtro.

---

### Una copia della distinta, non un rimando

Ogni componente cita la voce della distinta da cui viene e ne copia il coefficiente: se la distinta cambia, l'offerta tiene la sua. Nella stessa riga una voce
compare una volta sola.

La quantità è quella della riga per il coefficiente, la scrive il database, e segue la riga quando cambia. L'unità di misura è quella **del componente**, non del
kit: un kit può essere fatto di pezzi, metri e ore.

---

### Il prezzo del kit è la somma dei suoi componenti

Il prezzo della riga si ricalcola a ogni modifica come somma dei componenti accesi, ciascuno per il suo coefficiente. Nessuno lo scrive.

* Un componente **obbligatorio** non si spegne e non ha prezzo zero.
* Uno **opzionale** si può spegnere, ed è una scelta dell'offerta; può anche stare a zero, e nasce così quando il listino non ha un suo prezzo.
* Ogni prezzo porta la sua provenienza: a mano, o dal listino con versione e riga.

⚠️ Chi passa i prezzi alla funzione che scrive i componenti li nomina per **articolo componente** (`componente_id`), non per voce della distinta
(`articolo_componente_id`).

---

### L'approvazione del prezzo viaggia col componente

Un prezzo fuori soglia porta il suo stato (in attesa, approvato, rifiutato) e la pratica. Mentre è in attesa il componente è fermo, e un prezzo in attesa o
rifiutato su un componente acceso ferma l'emissione e l'accettazione dell'offerta.

Stato e pratica passano uguali al contratto: ciò che è stato approvato in offerta non si riapprova. Nella revisione passano uguali, tranne che per un componente
**spento** in attesa, che arriva senza marca: la pratica è della revisione vecchia, e sulla nuova non avrebbe mai un esito.

---

### Si scrive solo in bozza

Fuori bozza un componente non si aggiunge, non si modifica e non si toglie (`E_RIGA_DOC_NON_BOZZA`). ⭐ Questo controllo parla prima degli altri: a chi spegne un
obbligatorio su un'offerta emessa si risponde che l'offerta non è più in bozza, non che il componente è obbligatorio.

Cancellando la riga se ne vanno anche i suoi componenti.

---

### ⚠️ Che cosa oggi non copre

* **L'ordine non rispetta le scelte sugli opzionali.** Nell'ordine generato dall'offerta un componente spento torna acceso e uno a prezzo zero si riprezza dal
  listino: il kit può costare più di quanto il cliente ha accettato (OC-2). Nel contratto invece passano com'erano.
* **Riaccendere un componente copiato senza marca non richiede una nuova approvazione**: per i componenti il giro di approvazione non c'è ancora.

---

### Test

* `db/pgtap/vendite/offerte_commerciali/test_offerte_eccezioni_componenti.sql` — la tabella, i componenti e il passaggio a contratto.
* `db/pgtap/vendite/test-righe-gemelle-secondo-giro-v1.sql` — la struttura uguale a quella del contratto, e la copia nella revisione.
* `db/pgtap/vendite/test-righe-e-componenti-debiti-residui-v1.sql` — il componente spento in attesa.
* `db/pgtap/vendite/test-componenti-prezzo-in-attesa-e-obbligatorio-v1.sql` — prezzo obbligatorio e prezzo in attesa.
* `db/pgtap/rls/test-rls-offerte-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-05-27 — entrano tutti i componenti della distinta; prima solo quelli esposti in fattura.
* 2026-10-02 — l'unità di misura è sempre quella del componente, e non ripiega più su quella del kit.
* 2026-10-05 — la tabella si allinea a quella del contratto colonna per colonna, si scrive solo in bozza, e la revisione copia i componenti
  (brief-db-righe-esclusione-solo-non-si-vende).

---

{% include-markdown "signature-core.md" %}
