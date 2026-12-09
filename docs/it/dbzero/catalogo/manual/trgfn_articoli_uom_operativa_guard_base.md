## 📘 Documentazione Concettuale – Trigger function `catalogo.trgfn_articoli_uom_operativa_guard_base`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_uom_operativa](/dbzero/catalogo/tabelle/articoli_uom_operativa) — la tabella su cui è montata, e la riga base
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'unità base dell'articolo, in `uom_id`
>
> Approfondimento funzioni:
>
> * [catalogo.trgfn_articoli_seed_uom_base](/dbzero/catalogo/funzioni/trgfn_articoli_seed_uom_base) — crea la riga base alla nascita dell'articolo
> * [catalogo.trgfn_articoli_uom_operativa_guard_base_ferma](/dbzero/catalogo/funzioni/trgfn_articoli_uom_operativa_guard_base_ferma) — dopo la nascita: la riga base non si spegne e non si toglie
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — dopo la nascita: unità, articolo e `is_base` non si cambiano
> * [catalogo.fn_get_uom_factor](/dbzero/catalogo/funzioni/fn_get_uom_factor) — il fattore, che sulla base vale 1
>
> Approfondimento viste:
>
> * [catalogo.vw_articoli_uom_operativa_dettaglio](/dbzero/catalogo/views/vw_articoli_uom_operativa_dettaglio) — la capability che dice in anticipo che la riga base non si cancella e non si spegne

---

### 🎯 Scopo Principale

Giudica la **nascita** della riga dell'unità base di un articolo in `catalogo.articoli_uom_operativa`: la riga base
nasce sull'unità dell'articolo (`articoli.uom_id`), e accesa. Di solito la crea il sistema
(`catalogo.trgfn_articoli_seed_uom_base`), e questo guard ferma chi la scrive a mano in un altro modo.

---

### Che cosa rifiuta

Con `E_UOM_RIGA_BASE_NASCITA_ERRATA` (la frase dice l'articolo e la sua unità; il bersaglio porta all'articolo):

* **una riga base nuova su un'unità diversa** da `articoli.uom_id` (campo `uom_id`);
* **una riga base nuova spenta** (campo `attivo`): la base non ha stati, e da lei l'unità base prende le regole
  della quantità.

Un articolo che non esiste lo dice prima la chiave inesistente (`a09`), e qui la riga passa. Fattore 1 e nessuna
data non li controlla questa funzione: li impone un CHECK della tabella, per ogni riga base.

---

### Dopo la nascita la riga base è ferma, altrove

* **unità, articolo e `is_base`** non si cambiano: il lucchetto delle colonne, dal registro
  `dbops.automation_lock_columns` (`E_UOM_STORIA_IMMUTABILE` per unità e articolo, `E_UOM_IS_BASE_IMMUTABILE` per
  `is_base`, in un verso o nell'altro: la base non smette di esserlo, e una riga normale non lo diventa). Il form
  trova queste colonne fra i campi non modificabili;
* **lo spegnimento e la cancellazione**: `catalogo.trgfn_articoli_uom_operativa_guard_base_ferma`, in `a03`
  (`E_UOM_RIGA_BASE_IMMUTABILE`).

L'unità dell'articolo a sua volta non si cambia (lock di colonna su `articoli.uom_id`): articolo e riga base restano
allineati.

---

### Quando scatta

`trg_articoli_uom_operativa_a10_guard_base_ins`: prima di ogni inserimento di una riga base (`WHEN (NEW.is_base)`),
nella fase dei guard di valore.

---

### Codici errore

* `E_UOM_RIGA_BASE_NASCITA_ERRATA` — la riga base creata su un'unità diversa da quella dell'articolo (campo
  `uom_id`), o spenta (campo `attivo`).

---

### Test

* `db/pgtap/catalogo/test-uom-fattore-e-regole-v1.sql` — una riga base su un'altra unità, e una che nasce spenta,
  sono rifiutate; il fattore diverso da 1 lo rifiuta il CHECK; `is_base` non si cambia nei due versi.
* `db/pgtap/catalogo/test-articoli-vincoli-note-uom-overlap.sql` — una seconda riga base su un'altra unità.

---

### Note di migrazione

* 2026-11-09 — nasce: prima la riga base la proteggeva solo l'interfaccia, attraverso la
  capability della vista (brief-db-revisione-catalogo, giro 2).
* 2026-11-11 — la riga base non si spegne e non nasce spenta (brief-db-revisione-catalogo, Q34).
* 2026-12-08 — la funzione mista si divide per fase (brief-db-immutabilita-parla-per-prima, giro 4b): resta qui, in
  `a10` e solo all'INSERT, la nascita, col codice suo `E_UOM_RIGA_BASE_NASCITA_ERRATA` (prima
  `E_UOM_RIGA_BASE_IMMUTABILE`, la cui frase parlava di una riga che non c'era ancora). Lo spostamento e `is_base`
  passano al lucchetto delle colonne, lo spegnimento e la cancellazione a
  `catalogo.trgfn_articoli_uom_operativa_guard_base_ferma` (`a03`).

---

{% include-markdown "signature-core.md" %}
