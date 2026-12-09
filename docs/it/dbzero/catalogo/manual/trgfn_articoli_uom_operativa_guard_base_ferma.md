## 📘 Documentazione Concettuale – Trigger function `catalogo.trgfn_articoli_uom_operativa_guard_base_ferma`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_uom_operativa](/dbzero/catalogo/tabelle/articoli_uom_operativa) — la tabella su cui è montata, e la riga base
>
> Approfondimento funzioni:
>
> * [catalogo.trgfn_articoli_uom_operativa_guard_base](/dbzero/catalogo/funzioni/trgfn_articoli_uom_operativa_guard_base) — la nascita della riga base
> * [catalogo.trgfn_uom_guard_storia](/dbzero/catalogo/funzioni/trgfn_uom_guard_storia) — le altre righe della mappatura, che la riga base non attraversa
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — unità, articolo e `is_base` della riga base
>
> Approfondimento viste:
>
> * [catalogo.vw_articoli_uom_operativa_dettaglio](/dbzero/catalogo/views/vw_articoli_uom_operativa_dettaglio) — la capability che dice in anticipo che la riga base non si cancella e non si spegne

---

### 🎯 Scopo Principale

La riga dell'unità base di un articolo **non si spegne e non si toglie**: è l'unità in cui l'articolo si conta, e le
quantità di tutti i documenti ci si convertono.

---

### Quando parla

* **Montaggio**: `trg_articoli_uom_operativa_a03_guard_base_ferma_upd_dlt`, BEFORE DELETE OR UPDATE OF `attivo`,
  `WHEN (OLD.is_base)`: sulle altre righe della mappatura non scatta nemmeno.
* **Fase `a03`**: nessuno stato riapre la riga base, quindi parla prima della chiave inesistente (`a09`) e dei guard
  di valore (`a10`).
* **Passano** la riaccensione di una riga base spenta (la strada con cui si sono riaccese le basi nate spente prima
  della regola), e la cancellazione della riga base quando l'articolo non c'è più: è la cancellazione a cascata
  dell'articolo.

---

### Codici errore

* `E_UOM_RIGA_BASE_IMMUTABILE` — la riga base spenta (campo `attivo`) o tolta (campo `uom_id`). La frase dice
  l'unità base e l'articolo; il bersaglio porta all'articolo.

---

### Test

* `db/pgtap/catalogo/test-uom-fattore-e-regole-v1.sql` — la riga base non si cancella e non si spegne, col campo
  `attivo`; cancellare l'articolo porta via la riga base.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il montaggio è in `a03`, col nome intero della
  tabella.

---

### Note di migrazione

* 2026-12-08 — nasce dalla divisione per fase di `catalogo.trgfn_articoli_uom_operativa_guard_base`
  (brief-db-immutabilita-parla-per-prima, giro 4b): lo spegnimento e la cancellazione della riga base, che stavano in
  `a10` insieme alla nascita, passano in `a03`.

---

{% include-markdown "signature-core.md" %}
