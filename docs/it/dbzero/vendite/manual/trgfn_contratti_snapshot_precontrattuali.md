## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_contratti_snapshot_precontrattuali`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — la tabella su cui è montato
> * [vendite.contratti_utilities](/dbzero/vendite/tabelle/contratti_utilities) — la scheda che nasce
> * [anagrafiche.istanze_dati_precontrattuali](/dbzero/anagrafiche/tabelle/istanze_dati_precontrattuali) — i dati del contatore
>
> Approfondimento funzioni:
>
> * [vendite.fn_doc_fornitura_da_anagrafica](/dbzero/vendite/funzioni/fn_doc_fornitura_da_anagrafica) — la regola
> * [vendite.fn_get_fornitura_da_anagrafica](/dbzero/vendite/funzioni/fn_get_fornitura_da_anagrafica) — i dati che l'anagrafica dà a una fornitura
> * [vendite.trgfn_doc_fornitura_segue_cliente](/dbzero/vendite/funzioni/trgfn_doc_fornitura_segue_cliente) — la scheda quando cambia il contatore
> * [vendite.fn_create_contratto](/dbzero/vendite/funzioni/fn_create_contratto) — le correzioni dell'operatore
> * [vendite.fn_push_offerta_a_contratto](/dbzero/vendite/funzioni/fn_push_offerta_a_contratto) — la scheda dell'offerta, che vince

---

### 🎯 Scopo Principale

Quando nasce un contratto gli dà la sua scheda di fornitura: classe d'utenza, tipo d'uso e parametri tecnici, presi dai dati del suo contatore.

Se il contatore non ne ha, il contratto nasce senza scheda.

---

### ⭐ La regola sta altrove

Il trigger prende solo la causa, la nascita, e chiama `vendite.fn_doc_fornitura_da_anagrafica`. È la stessa funzione che rifà la scheda quando il contatore cambia in bozza: due momenti, una regola sola.

---

### È la base, non l'ultima parola

Subito dopo la nascita, nella stessa operazione, la scheda può cambiare:

* chi crea il contratto a mano **corregge** le voci che ha compilato; le altre restano quelle dell'anagrafica;
* chi lo genera da un'offerta la **sovrascrive** con quella negoziata.

La vita della scheda da lì in poi è raccontata nella pagina della tabella.

---

### Perché conta

Prezzo e aliquota leggono da qui: la classe d'utenza per il listino, il tipo d'uso (domestico, altri usi) per l'IVA. La scheda deve quindi descrivere il contatore **del contratto**.

---

### Test

* `db/pgtap/vendite/test-fornitura-documento-segue-cliente-v1.sql` — la nascita e il cambio di contatore.
* `db/pgtap/vendite/test-fn-create-contratto-v1.sql` — la scheda alla creazione.

---

### Note di migrazione

* 2026-10-12 — la regola passa alla funzione comune, che serve anche al cambio di contatore (brief-db-indirizzi-documento-seguono-il-cliente).

---

{% include-markdown "signature-core.md" %}
