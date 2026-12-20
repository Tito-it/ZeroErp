## 📘 Documentazione Concettuale – Funzione `script.fn_check_riga_documento_su_contesto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_check_articolo_riga_su_contesto](/dbzero/script/funzioni/fn_check_articolo_riga_su_contesto) — la prima metà: l'articolo
> * [script.fn_check_riga_erogazione](/dbzero/script/funzioni/fn_check_riga_erogazione) — la seconda metà: erogazione e fonte
> * [script.fn_articolo_riga_contesto](/dbzero/script/funzioni/fn_articolo_riga_contesto) — il contesto del documento che riceve
> * [script.fn_check_righe_documento](/dbzero/script/funzioni/fn_check_righe_documento) — le righe di offerta e contratto ai passi del documento
> * [script.fn_check_righe_offerta_in_ordine](/dbzero/script/funzioni/fn_check_righe_offerta_in_ordine) — le righe dell'offerta che diventano ordine
> * [script.fn_check_versione_listino_chiudibile](/dbzero/script/funzioni/fn_check_versione_listino_chiudibile) — le righe di una versione di listino
> * [catalogo.fn_articolo_righe_vive_non_ammesse](/dbzero/catalogo/funzioni/fn_articolo_righe_vive_non_ammesse) — le righe vive toccate dalla correzione di un articolo
> * [script.trgfn_righe_guard_articolo_ammesso](/dbzero/script/funzioni/trgfn_righe_guard_articolo_ammesso) — il guard dell'articolo, sulla riga
> * [script.trgfn_righe_guard_erogazione_perimetro](/dbzero/script/funzioni/trgfn_righe_guard_erogazione_perimetro) — il guard dell'erogazione, sulla riga

---

### 🎯 Scopo Principale

Dice se una riga **intera** può stare nel documento del contesto: prima l'articolo, poi, su offerta
e contratto, erogazione e fonte. `[]` vuol dire ammessa, altrimenti l'elenco dei motivi, e il
primo è quello che conta.

---

### ⭐ Perché la riga intera ha una sua check

Sulla riga le due metà le giudicano due guard distinti, che scattano su colonne diverse: uno quando
cambia l'articolo, l'altro quando cambiano erogazione e fonte. Le regole però dipendono da dati che
stanno **fuori** dalla riga: il listino operativo, la tipologia, il perimetro delle erogazioni
dell'articolo. Chi rilegge le righe già scritte (l'emissione dell'offerta, il passaggio al
contratto, l'attivazione, il «Genera ordine», la chiusura di una versione di listino, la
correzione di un articolo) deve chiedere la riga intera, e la chiede qui: due guard sulla
scrittura, una composizione per la rilettura.

---

### Prima l'articolo, poi l'erogazione

* L'articolo si giudica con
  [script.fn_check_articolo_riga_su_contesto](/dbzero/script/funzioni/fn_check_articolo_riga_su_contesto),
  con la natura congelata della riga se il chiamante la passa.
* Erogazione e fonte si giudicano solo se l'articolo è ammesso e il documento è un'offerta
  commerciale o un contratto: negli altri documenti non sono regole della riga.
* Il motivo della tipologia fuori dalla utility sta già nella prima metà: chiederlo anche alla
  seconda darebbe un motivo doppio, e per questo la seconda si chiede solo quando la prima è vuota.
* Erogazione o fonte mancanti non danno motivi qui: parlano il guard d'obbligo e i vincoli della
  tabella.
* L'articolo ritirato qui non è un motivo: chi rilegge una riga già scritta non fa una scelta
  nuova.

Il contesto si costruisce **solo** con
[script.fn_articolo_riga_contesto](/dbzero/script/funzioni/fn_articolo_riga_contesto). Chi giudica
molte righe dello stesso documento lo legge una volta e cambia, riga per riga, soltanto il tipo
d'eccezione.

`STABLE`, `SECURITY INVOKER`: legge sotto le policy di chi chiama.

---

### ⚠️ Che cosa oggi non copre

* I due motivi che costruisce `script.fn_check_riga_erogazione` escono **senza `reason_key`**:
  `E_RIGA_TIPOLOGIA_FUORI_UTILITY`, che arriva attraverso la prima metà, e
  `E_RIGA_EROGAZIONE_FUORI_PERIMETRO`, dalla seconda. Per quei motivi l'elenco non ha la forma
  delle altre check, e l'interfaccia riceve un motivo che non sa tradurre.

---

### Test

* `db/pgtap/vendite/offerte_commerciali/test-righe-ammesse-ai-passi-e-annullo-v1.sql` — la riga
  intera ai passi di offerta e contratto.
* `db/pgtap/vendite/test-righe-erogazione-da-articolo-v1.sql` — erogazione e fonte ereditate
  dall'articolo, rigiudicate.

---

### Note di migrazione

* 2026-10-21 — nasce, per far rileggere le righe già scritte ai passi del documento.

---

{% include-markdown "signature-core.md" %}
