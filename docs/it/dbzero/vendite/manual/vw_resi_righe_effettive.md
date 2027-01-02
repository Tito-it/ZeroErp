## 📘 Documentazione Concettuale – Vista `vendite.vw_resi_righe_effettive`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la merce resa
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — la testata, col suo stato
> * [config.tipi_reso](/dbzero/config/tabelle/tipi_reso) — se il reso riapre il residuo
>
> Approfondimento viste:
>
> * [script.vw_stati_doc_reso_merce_rientrata](/dbzero/script/views/vw_stati_doc_reso_merce_rientrata) — in quali stati la merce è rientrata
> * [vendite.vw_partite_merce](/dbzero/vendite/views/vw_partite_merce) — il conto della merce, che toglie questi pezzi
>
> Approfondimento funzioni:
>
> * [vendite.fn_ordine_riga_qta_riconsegna](/dbzero/vendite/funzioni/fn_ordine_riga_qta_riconsegna) — il residuo dell'ordine, dai soli resi per riconsegna
> * [vendite.fn_conferma_reso](/dbzero/vendite/funzioni/fn_conferma_reso) — la bolla resa per intero
> * [vendite.trgfn_resi_righe_guard_quantita](/dbzero/vendite/funzioni/trgfn_resi_righe_guard_quantita) — la definizione diversa, voluta

---

### 🎯 Scopo Principale

Dice quale merce è davvero tornata indietro: le righe attive dei resi in uno stato in cui la merce è rientrata.

È la definizione unica. Il conto della merce, il residuo dell'ordine, la coda degli accrediti e lo stato della bolla la leggono, invece di filtrare ciascuno a modo suo: differenze fra quei filtri sono errori con dei soldi in mezzo.

---

### Quando la merce è rientrata

Lo dice il vocabolario degli stati, attraverso `script.vw_stati_doc_reso_merce_rientrata`: dalla conferma in poi, e mai un reso annullato.

⚠️ Non basta «non annullato»: una **bozza** non è merce tornata, è un'intenzione. Contarla toglierebbe pezzi che il cliente ha ancora in mano.

Una riga disattivata non conta.

---

### Tutti i tipi di reso

Se la merce è tornata è tornata, che si debba accreditare o rispedire: il tipo dice che cosa succederà dopo, non che cosa c'è adesso. Chi ha bisogno della distinzione la applica **sopra** la vista, che per questo espone `riapre_residuo`.

Le chiavi per agganciare la merce sono due: la riga di bolla, sempre presente, e la riga d'ordine, quando c'è. Le quantità sono in unità base.

---

### ⭐ Una definizione resta fuori, ed è giusto

Il controllo che impedisce di rendere più di quanto consegnato conta anche le **bozze**: due bozze che insieme superano il consegnato vanno fermate subito, non alla conferma. È l'unico posto dove la domanda è un'altra.

---

### Perimetro

Vale la policy di chi legge. ⚠️ Chi ricrea la vista deve ridichiarare `security_invoker`: non si vede nella definizione, e sparirebbe in silenzio.

---

### Test

* `db/pgtap/vendite/test-vw-resi-righe-effettive-v1.sql` — la riga confermata c'è, la bozza e la riga disattivata no, il tipo si legge giusto.

---

### Note di migrazione

* 2026-07-17 — nasce come definizione unica della merce tornata (brief-db-fatturazione-ddt-resi).
* 2026-11-09 — lo stato si legge dal vocabolario; prima era il codice `CONFERMATO` (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
