## 📘 Documentazione Concettuale – Tabella `vendite.ddt_righe`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la testata
> * [vendite.ddt_righe_componenti](/dbzero/vendite/tabelle/ddt_righe_componenti) — i componenti, quando l'articolo è un kit
> * [vendite.ddt_righe_prelievi](/dbzero/vendite/tabelle/ddt_righe_prelievi) — da quale lotto, seriale e ubicazione esce la merce
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — il legame con la riga d'ordine evasa
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — il legame con la riga di reso riconsegnata
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo
>
> Approfondimento viste:
>
> * [vendite.vw_ddt_righe_dettaglio](/dbzero/vendite/views/vw_ddt_righe_dettaglio) — le righe come le leggono lista e dettaglio
>
> Approfondimento funzioni:
>
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — la quantità in unità base
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — le righe si toccano solo in bozza
> * [vendite.trgfn_ddt_righe_guard_riga_evasa](/dbzero/vendite/funzioni/trgfn_ddt_righe_guard_riga_evasa) — la riga evasa è ferma
> * [vendite.fn_ddt_riga_correggi_qta_evasa](/dbzero/vendite/funzioni/fn_ddt_riga_correggi_qta_evasa) — l'unico verbo che ne cambia la quantità
> * [vendite.trgfn_dlt_block_ordrig_ddtrig](/dbzero/vendite/funzioni/trgfn_dlt_block_ordrig_ddtrig) — che cosa succede quando una riga si toglie
> * [script.trgfn_righe_natura_vendita](/dbzero/script/funzioni/trgfn_righe_natura_vendita) — la natura con cui la riga è venduta
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — la bolla e le sue righe
> * [Le righe del documento](/guide/righe-del-documento) — posizione, descrizione e note della riga

---

### 🎯 Scopo Principale

Le righe della bolla: ognuna dice quale articolo viaggia, in che quantità e, quando la bolla vende, a che prezzo.

È l'unità **commerciale**: porta il prezzo, l'aliquota e il legame con l'ordine o col reso. Lotto, seriale e ubicazione non stanno
qui: stanno sui prelievi, perché la stessa riga può uscire da più lotti senza spezzarsi.

---

### Quali articoli entrano

La merce e gli articoli-onere (trasporto, urgenza, spese). Un articolo «solo componente» non si mette in riga da solo, e un altro
servizio non entra. La riconsegna di un reso è esente per gli articoli di quel reso: restituisce ciò che è uscito.

Le righe-onere non sono merce consegnata: non si prelevano, non si rendono e non hanno una partita.

---

### Due quantità, e chi scrive quale

L'operatore scrive la quantità **operativa**, nell'unità che usa (scatole, pezzi, metri). La quantità in unità **base** la calcola il
database, con il fattore di conversione della riga: quello copiato dall'ordine, oppure quello dell'articolo alla data della bolla.

Tutte e due sono maggiori di zero. Senza un fattore di conversione la riga non si salva, e la quantità operativa rispetta le regole
dell'unità: intera, con quanti decimali, a quali passi.

Quando la quantità della riga di un kit cambia, quella dei componenti la segue.

---

### Il prezzo è facoltativo, e dice da dove viene

Una bolla può essere di solo trasporto: le sue righe non hanno prezzo, e non entrano nel riepilogo IVA. Zero e assente sono due cose
diverse.

Quando un prezzo c'è, la riga porta anche la sua **provenienza**: a mano, dal listino (con versione e riga), o dai componenti del kit.
La provenienza segue il prezzo: se il prezzo si toglie se ne va anche lei, e un prezzo da listino cambiato a mano diventa a mano.

Una riga generata da un ordine copia prezzo, sconto, aliquota e provenienza della riga d'ordine. Una riga di riconsegna con un ordine
dietro non ha un prezzo suo: lo legge dall'ordine.

---

### La natura di vendita è quella del momento

`natura_vendita_id` è la natura con cui la riga è stata venduta, e c'è sempre. La porta chi copia la riga (dall'ordine, dalla bolla
resa); altrimenti è quella dell'articolo. Si riscrive solo se cambia l'articolo, e a mano non si cambia
(`E_RIGA_NATURA_VENDITA_IMMUTABILE`). Così un articolo che in anagrafica cambia natura non cambia le bolle già fatte.

---

### ⭐ La riga evasa: ferma, perché fotografa ciò che si consegna

Una riga è **evasa** quando ha un legame con la riga d'ordine o con la riga di reso che consegna. Articolo, unità di misura, fattore e
quantità non si cambiano dalla riga (`E_DDT_RIGA_EVASA_FERMA`): il legame porta la stessa quantità, e cambiarne una sola farebbe
dire due cose all'ordine e alla bolla.

La quantità si corregge solo col suo verbo, che cambia riga e legame insieme. Il resto della riga resta libero in bozza.

Una riga aggiunta a mano, anche su una bolla nata da un ordine, non è evasa ed è libera.

---

### Si toccano solo in bozza, e si tolgono col loro legame

Fuori bozza una riga non si aggiunge, non si cambia e non si toglie (`E_RIGA_DOC_NON_BOZZA`).

In bozza una riga si toglie. Se è evasa, il suo legame si ritira con lei: la quantità torna da evadere sull'ordine, o da riconsegnare
sul reso. Non si toglie la riga che è l'origine di un reso (`E_DELETE_RIGA_DOC_REFERENZIATA`). Con la riga se ne vanno componenti,
prelievi e note.

La posizione (`riga_nr`) è unica nella bolla e la assegna il database, in coda; dopo una cancellazione le righe si rinumerano. Le
righe si spostano solo col verbo che le scambia.

---

### Dove va la riga dopo

Da spedita in poi, o quando vuole l'ordine, la riga può andare in commessa e da lì in fattura. Se ci va, e quanto ne va, lo decide
[vendite.fn_ddt_push_diagnosi](/dbzero/vendite/funzioni/fn_ddt_push_diagnosi); quanta merce è consegnata, resa e fatturata lo dice la
partita ([vendite.fn_partite_merce](/dbzero/vendite/funzioni/fn_partite_merce)).

---

### ⚠️ Che cosa oggi non copre

* **Il prezzo negativo.** La tabella vuole un prezzo finito, non un prezzo positivo: nessun vincolo ferma un prezzo sotto lo zero. È lo
  stesso caso della riga d'ordine. (DD-7)
* **La quantità base scritta da sola.** Il calcolo riparte quando cambiano articolo, quantità operativa, unità o fattore. Una modifica
  diretta della sola quantità base, su una riga aggiunta a mano e in bozza, resta com'è scritta e si stacca dalla quantità operativa.

---

### Codici errore

* `E_RIGA_DOC_NON_BOZZA` — la bolla non è più in bozza.
* `E_DDT_RIGA_EVASA_FERMA` — si cambia articolo, unità o quantità di una riga evasa.
* `E_DELETE_RIGA_DOC_REFERENZIATA` — si toglie la riga che è l'origine di un reso.
* `E_RIGA_NATURA_VENDITA_IMMUTABILE` — si cambia a mano la natura.
* `E_RIGA_POSIZIONE_SOLO_DAL_DATABASE` — si cambia a mano la posizione.
* `E_QTA_MISSING`, `E_UOM_MISSING`, `E_QTA_OPERATIVA_NON_INTERA`, `E_QTA_OPERATIVA_DECIMALI`, `E_QTA_OPER_STEP_INVALIDO` — la quantità
  manca, non ha un fattore, o non rispetta le regole dell'unità.

Un articolo non ammesso ha il codice della regola che lo ferma.

---

### Test

* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — la riga evasa, la correzione, il ritiro del legame.
* `db/pgtap/vendite/test-delete-righe-documento-bozza-v1.sql` — le righe si tolgono finché la bolla è in bozza.
* `db/pgtap/rls/test-rls-ddt-satelliti.sql` — il perimetro delle righe e dei loro figli.

---

### Note di migrazione

* 2026-09-22 — le righe si toccano solo in bozza: prima una riga di bolla emessa si poteva spegnere o cambiare.
* 2026-09-28 — lotto e seriale escono dalla riga e vanno sui prelievi (brief-db-magazzino-lotto-3-scarico-da-ddt).
* 2026-10-11 — la riga evasa è ferma, e si corregge dal verbo (brief-db-ddt-righe-evase-dall-ordine).
* 2026-10-13 — la natura di vendita congelata sulla riga (brief-db-articoli-ammessi-per-documento).
* 2026-11-03 — gli articoli-onere diventano righe della bolla (brief-db-addebito-trasporto-ordine).

---

{% include-markdown "signature-core.md" %}
