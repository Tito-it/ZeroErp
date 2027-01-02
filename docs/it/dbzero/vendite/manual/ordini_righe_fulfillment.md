## 📘 Documentazione Concettuale – Tabella `vendite.ordini_righe_fulfillment`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — la riga d'ordine evasa
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga di bolla che la evade
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_ddt_da_ordine](/dbzero/vendite/funzioni/fn_genera_ddt_da_ordine) — crea i legami con la bolla
> * [vendite.fn_ddt_riga_correggi_qta_evasa](/dbzero/vendite/funzioni/fn_ddt_riga_correggi_qta_evasa) — ne corregge la quantità
> * [vendite.fn_ddt_riga_ritira_legami](/dbzero/vendite/funzioni/fn_ddt_riga_ritira_legami) — li ritira
> * [vendite.trgfn_ordini_ful_guard_consistenza](/dbzero/vendite/funzioni/trgfn_ordini_ful_guard_consistenza) — che cosa può legarsi, e per quanto
> * [vendite.trgfn_ddt_riga_legame_guard](/dbzero/vendite/funzioni/trgfn_ddt_riga_legame_guard) — chi può cambiare o togliere un legame
> * [vendite.fn_ordine_riga_qta_riconsegna](/dbzero/vendite/funzioni/fn_ordine_riga_qta_riconsegna) — quanto un reso riapre
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — lo stato dell'ordine, dai legami
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — l'evasione vista dall'ordine
> * [Gestione DDT](/guide/gestione-ddt) — l'evasione vista dalla bolla

---

### 🎯 Scopo Principale

Il legame fra una riga d'ordine e la riga di bolla che la evade, con la quantità evasa in unità base.

È la sola fonte di «quanto dell'ordine è in bolla»: da qui vengono il residuo di ogni riga e lo stato dell'ordine.

---

### Una riga d'ordine, più bolle

La stessa riga d'ordine può stare in più bolle, una parte per volta, e una riga di bolla può evadere più righe d'ordine. La stessa **coppia** compare una volta sola.

---

### Il residuo conta anche i resi

Ciò che resta da evadere è la quantità ordinata, meno la somma delle quantità evase, **più** ciò che è tornato con un reso per riconsegna.

⭐ Per questo la somma evasa può superare l'ordinato, ed è giusto: dieci spediti, tre resi da rispedire, tre rispediti fanno tredici evasi su dieci ordinati, e un residuo di zero.

Un **onere** non si evade. Ha comunque un legame, che dice «è già passato in una bolla», e porta sempre la quantità intera.

---

### Conta la bolla che c'è, non quella che è arrivata

Il legame nasce con la bolla, in bozza. Da quel momento la quantità è evasa, qualunque sia lo stato della bolla. Se la riga o la bolla si ritira, il legame se ne va e la quantità torna da evadere.

---

### ⛔ Non si scrive a mano

| Che cosa | Chi può |
| --- | --- |
| creare un legame | solo con la bolla in bozza (`E_RIGA_DOC_NON_BOZZA`), e se passa il controllo di consistenza |
| cambiarne la quantità | solo il verbo che corregge la quantità evasa, in bozza |
| spostarlo su un'altra riga | nessuno |
| toglierlo | solo il ritiro: quando in bozza si toglie la riga di bolla, o quando la bolla si annulla |

Fuori da queste strade la scrittura è rifiutata (`E_DDT_LEGAME_EVASIONE_SOLO_DA_VERBO`). La ragione è che la quantità sta in due posti, sulla riga di bolla e qui: cambiarne uno solo farebbe dire due cose all'ordine e alla bolla.

Una riga d'ordine con un legame non si cancella e non si spegne.

La tabella non lascia copie nello storico.

---

### Lo stato dell'ordine non lo aggiorna questa tabella

Nessun trigger dei legami scrive lo stato dell'ordine. Lo ricalcolano i verbi che creano, correggono o ritirano un legame, alla fine del loro lavoro.

---

### ⚠️ Che cosa oggi non copre

* **Lo stato dell'ordine non si controlla qui.** «Si evade solo un ordine confermato o evaso in parte» è una regola del verbo che genera la bolla. Un legame scritto per un'altra strada verso un ordine in bozza o annullato passa i controlli
  della tabella. (OR-6)

---

### Codici errore

* `E_DDT_LEGAME_EVASIONE_SOLO_DA_VERBO` — si cambia o si toglie un legame fuori dai suoi verbi.
* `E_RIGA_DOC_NON_BOZZA` — la bolla non è più in bozza.

Quelli della consistenza (articolo, unità, cliente, onere, residuo) stanno nella pagina di
[vendite.trgfn_ordini_ful_guard_consistenza](/dbzero/vendite/funzioni/trgfn_ordini_ful_guard_consistenza).

---

### Test

* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — la correzione, il ritiro, il legame protetto.
* `db/pgtap/vendite/test-fn-genera-ddt-da-ordine-v1.sql` — i legami creati con la bolla.
* `db/pgtap/vendite/test-ordine-onere-copia-push-v1.sql` — il legame dell'onere.
* `db/pgtap/vendite/test-resi-motore-v1.sql` — il residuo riaperto da un reso.

---

### Note di migrazione

* 2026-10-11 — il legame si corregge e si ritira solo dai verbi; prima era di sola aggiunta (brief-db-ddt-righe-evase-dall-ordine).

---

{% include-markdown "signature-core.md" %}
