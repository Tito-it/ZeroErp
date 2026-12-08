## 📘 Documentazione Concettuale – Funzione `catalogo.trgfn_uom_guard_storia`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_uom_operativa](/dbzero/catalogo/tabelle/articoli_uom_operativa) — la mappatura, una delle due tabelle
> * [catalogo.unita_misura_conversioni](/dbzero/catalogo/tabelle/unita_misura_conversioni) — la conversione generale, l'altra
>
> Approfondimento funzioni:
>
> * [catalogo.fn_uom_conversione_capability](/dbzero/catalogo/funzioni/fn_uom_conversione_capability) — il giudizio che il guard legge, lo stesso delle viste
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — blocca le colonne della conversione
> * [catalogo.trgfn_uom_guard_listini_attivi](/dbzero/catalogo/funzioni/trgfn_uom_guard_listini_attivi) — il guard dei listini, a fine transazione
> * [catalogo.trgfn_uom_guard_chiusura](/dbzero/catalogo/funzioni/trgfn_uom_guard_chiusura) — la fine nuova di una conversione che si chiude ancora: parla dopo, in `a10`
> * [catalogo.trgfn_articoli_uom_operativa_guard_base_ferma](/dbzero/catalogo/funzioni/trgfn_articoli_uom_operativa_guard_base_ferma) — la riga dell'unità base, che qui non passa
> * [catalogo.trgfn_articoli_componenti_guard_legame_chiuso](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_legame_chiuso) — la stessa regola, sulla distinta

---

### 🎯 Scopo Principale

Fa sì che una conversione già scritta, la mappatura di un articolo o una conversione generale, non
riscriva i giorni passati. Il fattore di un giorno passato resta quello che era.

---

### Le regole

1. **Spegnere, riaccendere, cancellare** solo una riga senza giorni passati, cioè che comincia oggi
   o dopo: è la riga inserita per errore (`E_UOM_STORIA_IN_VIGORE`).
2. **La fine già passata** non si cambia più (`E_UOM_STORIA_CHIUSA`).

Sono regole del tempo che non torna indietro: il guard è in fase `a03`, e parla prima della chiave
inesistente e dei guard di valore. Che la fine **nuova** non venga prima di ieri
(`E_UOM_STORIA_CHIUSURA_RETROATTIVA`) è un giudizio sul valore scritto, e lo dà
[catalogo.trgfn_uom_guard_chiusura](/dbzero/catalogo/funzioni/trgfn_uom_guard_chiusura), in `a10`.

Il giudizio lo dà [catalogo.fn_uom_conversione_capability](/dbzero/catalogo/funzioni/fn_uom_conversione_capability),
sulle date di prima. Le viste di dettaglio pubblicano la stessa risposta, quindi l'interfaccia non
offre un'azione che il guard rifiuta.

**Le colonne della conversione** (le unità, l'articolo, il fattore, l'inizio) non si cambiano mai,
ma non le giudica questo guard: le blocca [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns),
dal registro dei lock, col codice `E_UOM_STORIA_IMMUTABILE`. Così il form le trova fra i campi non
modificabili. Le altre colonne della mappatura (passo, decimali, flag d'uso, GTIN) si cambiano.

---

### Come è fatta

Una funzione sola, montata sulle due tabelle (`trg_articoli_uom_operativa_a03_guard_storia_upd_dlt`,
`trg_unita_misura_conversioni_a03_guard_storia_upd_dlt`), prima di un UPDATE di `attivo` o `valido_al` e prima
di un DELETE; non riceve argomenti. La riga dell'unità base della mappatura non passa di qui (il montaggio ha
`WHEN (NOT OLD.is_base)`): la tiene ferma
[catalogo.trgfn_articoli_uom_operativa_guard_base_ferma](/dbzero/catalogo/funzioni/trgfn_articoli_uom_operativa_guard_base_ferma).
La cancellazione di un articolo o di un'unità porta via le sue conversioni senza giudizio.

---

### Test

* `db/pgtap/catalogo/test-uom-storia-v1.sql` — le regole sulle due tabelle, il lock delle colonne col suo campo, «chiudi e inserisci», la cancellazione dell'articolo.
* `db/pgtap/catalogo/test-uom-conversione-capability-v1.sql` — il guard e la capability rispondono allo stesso modo, riga per riga.

---

### Note di migrazione

* 2026-11-10 — nasce (brief-db-revisione-catalogo, giro 2-bis).
* 2026-11-11 — le colonne della conversione passano al lock di colonna; le regole che restano le giudica `fn_uom_conversione_capability` (brief-db-revisione-catalogo, §15.11).
* 2026-12-08 — la funzione si divide per fase (brief-db-immutabilita-parla-per-prima, giro 4b): resta qui, in `a03`, ciò che non si tocca mai; la chiusura retroattiva passa a `catalogo.trgfn_uom_guard_chiusura` (`a10`), e il ramo della riga base a `catalogo.trgfn_articoli_uom_operativa_guard_base_ferma`.

---

{% include-markdown "signature-core.md" %}
