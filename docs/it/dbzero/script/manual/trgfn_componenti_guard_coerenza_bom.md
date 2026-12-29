## 📘 Documentazione Concettuale – Trigger function `script.trgfn_componenti_guard_coerenza_bom`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta base contro cui si valida
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — `is_composito` dell'articolo della riga padre
> * [vendite.preventivi_righe_componenti](/dbzero/vendite/tabelle/preventivi_righe_componenti) — una delle tabelle su cui è montata
> * [vendite.offerte_commerciali_eccezioni_componenti](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni_componenti) — il montaggio con una data di validità al posto della data documento
>
> Approfondimento funzioni:
>
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — la distinta del padre alla data, che decide il controllo 4
> * [script.trgfn_listini_righe_comp_guard_coerenza_bom](/dbzero/script/funzioni/trgfn_listini_righe_comp_guard_coerenza_bom) — il controllo gemello sui componenti dei listini
> * [vendite.trgfn_componenti_guard_riga_con_prezzo](/dbzero/vendite/funzioni/trgfn_componenti_guard_riga_con_prezzo) — su contratto e offerta parla prima: sotto un'adesione o un'esclusione i componenti non ci stanno
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — registra e solleva gli errori
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit) — che cosa dice un legame, e come la distinta arriva nei documenti
> * [Gestione Listini e Pricing](/guide/gestione-listini) — la distinta base e i componenti di un kit (§5.2)

---

### 🎯 Scopo Principale

Garantisce che ogni componente di kit di un documento di vendita corrisponda a una voce valida della distinta base
dell'articolo della riga del kit, alla data del documento.

Il controllo sta nel database, così vale qualunque sia la strada che scrive la riga: il backend, una
chiamata diretta, un seed.

---

### I quattro controlli

| # | Che cosa verifica | Errore |
| --- | --- | --- |
| 1 | L'articolo della riga padre è composito (`is_composito`); una riga padre che non si trova vale come non composita | `E_DOC_RIGA_NON_COMPOSITO` |
| 2 | `articolo_componente_id` è una voce della BoM dell'articolo padre | `E_DOC_COMPONENTE_NON_BOM` |
| 3 | `componente_id` è l'articolo che quella voce di BoM indica | `E_DOC_COMPONENTE_ID_INCOERENTE` |
| 4 | La voce di BoM sta nella distinta del padre alla data di riferimento della testata: è attiva e in vigore quel giorno | `E_DOC_COMPONENTE_BOM_NON_VALIDA` |

Il controllo 3 è difensivo: `componente_id` ripete un'informazione che la voce di BoM già contiene, e
il trigger impedisce che le due dicano cose diverse.

Il controllo 4 chiede a `catalogo.fn_distinta_alla_data` la distinta del padre alla data della
testata, e guarda se la voce c'è: è la stessa domanda con cui l'init dei componenti sceglie le voci da
scrivere. Una voce spenta non c'è, a nessuna data. La data della testata è obbligatoria su tutti e
cinque i documenti; se mancasse, la distinta sarebbe vuota e il controllo rifiuterebbe.

Tutti i componenti attivi della BoM possono stare in una riga di documento: la funzione non guarda se
il componente è esposto in fattura.

---

### ⭐ Una funzione, cinque montaggi

La funzione non sa su quale documento lavora: i sei argomenti del montaggio le dicono lo schema, la
tabella della riga padre, la colonna che collega il componente alla riga padre, la tabella della
testata, la colonna che collega la riga padre alla testata e la colonna data della testata.

Le colonne `articolo_componente_id` e `componente_id` invece hanno lo stesso nome su ogni tabella
componenti, e la funzione le legge direttamente.

È montata come trigger `BEFORE INSERT OR UPDATE`, riga per riga, nella fase dei guard (`_a10_`), su
cinque tabelle:

| Tabella componenti | Riga padre | Data di riferimento |
| --- | --- | --- |
| `vendite.preventivi_righe_componenti` | `preventivi_righe` | `preventivi.data` |
| `vendite.contratti_righe_componenti` | `contratti_righe` | `contratti.data` |
| `vendite.ordini_righe_componenti` | `ordini_righe` | `ordini.data` |
| `vendite.ddt_righe_componenti` | `ddt_righe` | `ddt.data` |
| `vendite.offerte_commerciali_eccezioni_componenti` | `offerte_commerciali_eccezioni` | `offerte_commerciali.validita_dal` |

Il montaggio non ha `UPDATE OF`: ogni modifica della riga ripassa dai controlli 1, 2 e 3. Così, quando la riga
del kit passa a un altro kit e la quantità si propaga, i componenti del kit di prima la fermano.

---

### ⭐ Il documento tiene la sua copia della distinta

Il controllo 4 si fa solo quando **il legame nasce o cambia**: in inserimento, o quando una modifica cambia la voce
di BoM, il componente o la riga padre. Una modifica che non tocca il legame (il prezzo del componente, la quantità
riscritta quando cambia quella del kit) non chiede niente alla distinta: una voce spenta o chiusa nel catalogo dopo
che il componente è entrato nel documento non lo rende intoccabile.

⚠️ `vendite.listini_righe_componenti` ha le stesse colonne ma **non** usa questa funzione: i
componenti di un listino si legano a una versione di listino, non a una testata con una data, e li
controlla `script.trgfn_listini_righe_comp_guard_coerenza_bom`.

---

### ⚠️ Che cosa oggi non copre

* **La riga che cambia kit a parità di quantità.** I componenti si rileggono solo quando qualcuno li scrive: se la
  riga padre cambia articolo e la quantità base resta la stessa, niente si propaga e i componenti del kit di prima
  restano dove sono. Li ferma la prima scrittura successiva.

---

### Codici errore

* `E_DOC_RIGA_NON_COMPOSITO` — controllo 1.
* `E_DOC_COMPONENTE_NON_BOM` — controllo 2.
* `E_DOC_COMPONENTE_ID_INCOERENTE` — controllo 3.
* `E_DOC_COMPONENTE_BOM_NON_VALIDA` — controllo 4.

---

### Test

* `db/pgtap/script/test-componenti-helpers-v1.sql` — i quattro controlli, ciascuno col suo codice, su un kit
  costruito in `vendite.preventivi_righe_componenti`; il componente valido e quello nascosto in fattura, ammessi.
* `db/pgtap/catalogo/test-distinta-alla-data-v1.sql` — il controllo 4 su una voce spenta e su una voce finita, e
  un aggiornamento del prezzo di un componente valido che passa.
* `db/pgtap/vendite/test-righe-e-kit-articolo-e-legame-v1.sql` — su tutte e cinque le tabelle, un legame chiuso dopo la scrittura:
  prezzo e quantità si cambiano, un componente nuovo o un legame cambiato sono rifiutati (anche cambiando solo la riga padre, dove due righe dello
  stesso kit sono ammesse), il cambio di kit è fermato.
* `db/pgtap/vendite/test-preventivi-righe-componenti-v1.sql` — la funzione è fra i presidi montati su
  `vendite.preventivi_righe_componenti`.

---

### Note di migrazione

* 2026-05-13 — ritirato il controllo che esigeva il componente esposto in fattura
  (`E_DOC_COMPONENTE_NON_ESPOSTO`): col modello unificato della BoM tutti i componenti attivi generano
  righe, qualunque sia il flag di presentazione in fattura.
* 2026-11-09 — il controllo 4 chiede la distinta alla data a `catalogo.fn_distinta_alla_data`: una
  voce spenta è rifiutata qui, col codice del controllo, invece che dal vincolo generato sul legame
  attivo a fine istruzione. Tolto il salto con la data mancante.
* 2026-12-25 — il controllo 4 si fa solo quando il legame nasce o cambia; prima valeva a ogni modifica.

---

{% include-markdown "signature-core.md" %}
