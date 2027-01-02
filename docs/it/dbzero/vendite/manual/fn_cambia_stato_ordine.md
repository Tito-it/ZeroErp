## 📘 Documentazione Concettuale – Funzione `vendite.fn_cambia_stato_ordine`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine e il suo ciclo
> * [config.transizioni_stati_ordini](/dbzero/config/tabelle/transizioni_stati_ordini) — i passaggi e il permesso che chiedono
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_ordini_guard_transizione](/dbzero/vendite/funzioni/trgfn_ordini_guard_transizione) — le condizioni del passaggio
> * [vendite.fn_annulla_ordine](/dbzero/vendite/funzioni/fn_annulla_ordine) — l'annullo di un ordine con legami
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — i passaggi dell'evasione
> * [script.fn_guard_passaggio](/dbzero/script/funzioni/fn_guard_passaggio) — il permesso del passaggio
> * [script.fn_doc_scrivi_stato](/dbzero/script/funzioni/fn_doc_scrivi_stato) — la scrittura dello stato, comune a tutti i documenti
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — i passaggi visti dall'operatore
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — il verbo di stato, uguale per tutti i documenti

---

### 🎯 Scopo Principale

Il verbo con cui un operatore cambia lo stato di un ordine: la conferma, che è l'emissione dell'ordine, e l'annullo.

Restituisce l'ordine, lo stato di prima e quello nuovo.

---

### Il permesso sta sul passaggio

Si controlla prima di scrivere qualunque cosa, e lo dice la riga del passaggio nella matrice:

* **confermare**, e **annullare un ordine confermato**, chiedono l'azione `emetti_ordine`;
* annullare una bozza non chiede un'azione sua: il permesso sul documento lo controlla il backend;
* **l'evasione** (fra confermato, evaso in parte ed evaso) è **di processo**: la scrive la proiezione quando una bolla nasce o si ritira, e chiesta qui è rifiutata.

---

### Le condizioni le giudica il guard

La matrice, almeno una riga attiva alla conferma, le aliquote, i prezzi autorizzati, ciò che vieta l'annullo: le controlla il guard di transizione, quando lo stato si scrive. Così valgono su qualunque strada cambi lo stato, non solo su questa.

---

### Nessuno scrive lo stato direttamente

Una modifica diretta della colonna è rifiutata (`E_DOC_STATO_SOLO_DAL_VERBO`). Lo stato di un ordine lo scrivono questo verbo, la proiezione dell'evasione, e il verbo del carrello quando a confermare è il cliente del negozio.

⚠️ Un ordine con legami non si annulla da qui (`E_DOC_ANNULLO_CON_LEGAMI`): si passa dal verbo d'annullo, che li fa confermare, li ritira e poi chiama questo.

---

### L'ordine si prende in esclusiva, e nel perimetro

Un ordine di un'altra azienda risponde come uno che non c'è.

⭐ Prima si blocca la riga, poi si legge lo stato. In un passo solo, chi ha aspettato un altro operatore cercherebbe ancora lo stato di prima e non troverebbe la riga: direbbe «non esiste» al posto del motivo vero.

Lo stato si chiede col suo codice interno, che non cambia.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — ordine mancante.
* `E_ORD_NOT_FOUND` — l'ordine non c'è, o è fuori dal perimetro.
* `E_STATO_WORKFLOW_NON_TROVATO` — il vocabolario non ha quello stato, o lo ha spento.
* `E_DOC_GIA_NELLO_STATO` — l'ordine è già in quello stato.
* `E_DOC_PASSAGGIO_DI_PROCESSO` — il passaggio è dell'evasione.
* `E_PERMESSO_NEGATO` — manca l'azione che il passaggio chiede.

Alla scrittura dello stato parlano i guard della tabella.

---

### Test

* `db/pgtap/vendite/test-ordine-al-modello-v1.sql` — il permesso, la porta, la seconda conferma, l'annullo.
* `db/pgtap/vendite/test-ordini-guard-transizione-v1.sql` — i passaggi ammessi e negati.

---

### Note di migrazione

* 2026-10-25 — nasce: prima lo stato lo scriveva il backend con una modifica diretta (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
