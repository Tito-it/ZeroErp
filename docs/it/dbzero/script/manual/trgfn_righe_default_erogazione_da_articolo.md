## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_default_erogazione_da_articolo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — una delle due tabelle su cui è montata
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — l'altra
>
> Approfondimento funzioni:
>
> * [vendite.fn_articolo_erogazioni](/dbzero/vendite/funzioni/fn_articolo_erogazioni) — le combinazioni che l'articolo ammette, nel loro ordine
> * [vendite.fn_documento_riga_erogazioni](/dbzero/vendite/funzioni/fn_documento_riga_erogazioni) — la lista del form, nello stesso ordine
> * [script.trgfn_righe_default_fonte_qta](/dbzero/script/funzioni/trgfn_righe_default_fonte_qta) — gira dopo: riempie la fonte che l'articolo non ha dato
> * [script.trgfn_righe_guard_erogazione_perimetro](/dbzero/script/funzioni/trgfn_righe_guard_erogazione_perimetro) — gira dopo: giudica la riga completata
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — i parametri di fornitura dell'eccezione
> * [Gestione contratti](/guide/gestione-contratti) — le righe del contratto

---

### 🎯 Scopo Principale

Fa ereditare a una riga di contratto o di offerta come si eroga dall'articolo: riempie l'erogazione e la fonte della quantità quando sono vuote. La scelta dell'operatore vince, e il perimetro lo giudica il guard che viene dopo.

Le combinazioni che un articolo ammette le dice
[`fn_articolo_erogazioni`](/dbzero/vendite/funzioni/fn_articolo_erogazioni) (dalla tipologia
dell'articolo, altrimenti dalla sua natura), con un ordine: prima il default, poi l'erogazione,
poi la fonte. Ogni scelta di questo trigger prende la prima combinazione utile in quell'ordine,
lo stesso della lista che il form propone.

---

### In inserimento: riempie solo i vuoti

* **Erogazione vuota.** La riga prende la combinazione di default dell'articolo, e la sua fonte
  se anche la fonte è vuota. Se la fonte è già indicata, prende un'erogazione che l'articolo
  ammette **con quella fonte**, il default per primo; se non ce n'è, il default, e il guard del
  perimetro rifiuta la fonte col suo campo.
* **Erogazione indicata, fonte vuota.** La riga prende la fonte che l'articolo ammette per
  quell'erogazione. Se l'articolo non ammette quell'erogazione, la fonte resta vuota: la
  riempie il vocabolario
  ([`trgfn_righe_default_fonte_qta`](/dbzero/script/funzioni/trgfn_righe_default_fonte_qta)) e
  il guard del perimetro rifiuta la riga.
* **Erogazione e fonte indicate.** Non tocca niente.

---

### In aggiornamento: riallinea la fonte al cambio d'erogazione

Su un aggiornamento non si eredita niente di vuoto: svuotare l'erogazione è una scelta, e la
rifiuta il guard dell'obbligo. Si interviene solo quando cambia l'erogazione e la fonte resta
quella di prima: se la coppia nuova esce dal perimetro dell'articolo, la fonte diventa quella
che l'articolo ammette per la nuova erogazione. Se l'operatore ha cambiato anche la fonte, la
scelta è sua e la giudica il guard.

⭐ Il riallineamento usa il perimetro dell'articolo, non il default generico del vocabolario:
un servizio che passa da canone a consumo prende la fonte che quel servizio ammette, non quella
che il vocabolario propone per il consumo.

---

### ⛔ La generazione del canone non viene dall'articolo

La generazione del canone (anticipata o normale) non viene dall'articolo: la dice la testata
del documento, e la riga vuota la segue. Riempirla qui staccherebbe la riga dalla testata.

---

### Montaggio

Una funzione sola per le due tabelle gemelle, `BEFORE INSERT OR UPDATE OF tipo_erogazione`, per
riga, solo quando la riga non è un'esclusione. Il nome la mette in testa alla fascia `_a10_`:
prima si eredita dall'articolo, poi il vocabolario riempie ciò che resta, poi si giudica.

---

### Test

* `db/pgtap/vendite/test-righe-erogazione-da-articolo-v1.sql` — l'eredità in inserimento, la
  scelta dell'operatore che vince, l'ordine delle combinazioni, la generazione del canone che
  segue la testata.
* `db/pgtap/vendite/test-righe-quantita-per-fonte-v1.sql` — il cambio d'erogazione che riallinea
  la fonte.
* `db/pgtap/vendite/test-righe-erogazione-obbligatoria-v1.sql` — la riga senza erogazione che la
  eredita.

---

### Note di migrazione

* 2026-10-07 — nasce: come si eroga una riga lo dice l'articolo.
* 2026-10-21 — ritirata la fonte derivata dai componenti.
* 2026-10-29 — la generazione del canone non si eredita più dall'articolo: la dice la testata.

---

{% include-markdown "signature-core.md" %}
