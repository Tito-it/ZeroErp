## 📘 Documentazione Concettuale – Funzione `script.fn_check_riga_erogazione`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le righe di contratto che giudica
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le righe di offerta che giudica
> * [config.listini_tipologie_utilities](/dbzero/config/tabelle/listini_tipologie_utilities) — le tipologie di listino che ogni utility prevede
> * [config.erogazioni_fonti](/dbzero/config/tabelle/erogazioni_fonti) — il vocabolario delle combinazioni erogazione × fonte
>
> Approfondimento funzioni:
>
> * [vendite.fn_articolo_erogazioni](/dbzero/vendite/funzioni/fn_articolo_erogazioni) — le combinazioni che l'articolo ammette: il perimetro
> * [script.trgfn_righe_guard_erogazione_perimetro](/dbzero/script/funzioni/trgfn_righe_guard_erogazione_perimetro) — il guard che ne solleva il primo motivo
> * [vendite.fn_documento_riga_erogazioni](/dbzero/vendite/funzioni/fn_documento_riga_erogazioni) — la lista del form: chiama la stessa check, senza sollevare
> * [script.fn_check_articolo_riga_su_contesto](/dbzero/script/funzioni/fn_check_articolo_riga_su_contesto) — ne aggiunge il primo motivo ai motivi dell'articolo
> * [script.fn_check_riga_documento_su_contesto](/dbzero/script/funzioni/fn_check_riga_documento_su_contesto) — la riga intera: prima l'articolo, poi erogazione e fonte
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — i parametri di fornitura dell'eccezione
> * [Gestione contratti](/guide/gestione-contratti) — le righe del contratto

---

### 🎯 Scopo Principale

Dice perché una riga di contratto o di offerta non può avere questo articolo con questa erogazione e questa fonte della quantità: elenco vuoto se la riga è ammessa, altrimenti i motivi.

Non solleva e non scrive: giudica i **valori** della riga, e la chiama un guard prima della
scrittura. La stessa regola la usano la lista delle erogazioni del form e le check che
rileggono le righe già scritte, così il form, il salvataggio e i passi successivi del documento
rispondono allo stesso modo.

---

### Il perimetro è dell'articolo

Come si eroga una riga lo decide l'articolo, dentro ciò che l'utility del documento prevede.
I motivi, nell'ordine in cui la funzione li cerca (si ferma al primo):

| `reason` | Codice | Campo | Quando |
| --- | --- | --- | --- |
| `TIPOLOGIA_FUORI_UTILITY` | `E_RIGA_TIPOLOGIA_FUORI_UTILITY` | `articolo_id` | l'articolo ha una tipologia di listino che l'utility del documento non prevede |
| `EROGAZIONE_FUORI_PERIMETRO` | `E_RIGA_EROGAZIONE_FUORI_PERIMETRO` | `fonte_quantita_attesa` o `tipo_erogazione` | la coppia erogazione-fonte non è fra quelle che l'articolo ammette |

Il campo del secondo motivo dice che cosa correggere: la **fonte** se l'articolo ammette
quell'erogazione con un'altra fonte, l'**erogazione** altrimenti. Il campo viaggia nel
`dettaglio`, insieme all'articolo e ai valori giudicati.

---

### Che cosa non giudica

* **L'esclusione**: nasce senza dati di vendita, e la funzione risponde elenco vuoto.
* **Erogazione o fonte mancanti**: nessun motivo. La riga senza erogazione la rifiuta il guard
  dell'obbligo; la fonte mancante la tengono i vincoli di tabella. Il primo motivo, che riguarda
  solo l'articolo, si cerca anche in quel caso.
* **Un articolo senza tipologia, o un documento che chi chiama non vede**: il primo motivo
  tace. La funzione legge la testata coi diritti di chi la chiama: un documento invisibile non
  dà utility, e lo rifiuta chi legge il documento.

Il documento si nomina col codice della sorgente: `CONTRATTO` o `OFFERTA_COMMERCIALE`. Un
altro documento è un errore di chi chiama, `E_DOC_TIPO_NON_GESTITO`.

---

### ⚠️ Che cosa oggi non copre

* **I motivi non hanno la chiave di traduzione.** I due motivi portano codice, `reason`,
  `dettaglio` e `valori`, ma non la `reason_key`. Le check che li raccolgono insieme ai motivi
  dell'articolo promettono per ogni motivo la sua chiave: per questi due non c'è, e chi mostra
  il motivo all'operatore non sa tradurlo. Il guard non ne risente, perché solleva per codice.
* **Il commento dell'oggetto** nomina l'offerta col codice vecchio (`OFFERTA`): la funzione
  accetta solo `OFFERTA_COMMERCIALE`, e con l'altro solleva `E_DOC_TIPO_NON_GESTITO`.

---

### Codici errore

* `E_RIGA_TIPOLOGIA_FUORI_UTILITY`, `E_RIGA_EROGAZIONE_FUORI_PERIMETRO` — non li solleva: sono
  i codici dei motivi, sollevati dal guard.
* `E_DOC_TIPO_NON_GESTITO` — documento diverso da contratto e offerta, o mancante.

---

### Test

* `db/pgtap/vendite/test-righe-erogazione-da-articolo-v1.sql` — il perimetro dell'articolo
  (tipologia, altrimenti natura) e la tipologia che l'utility non prevede, coi loro campi.
* `db/pgtap/vendite/test-grammatica-eccezioni-codice-sorgente-v1.sql` — il documento nominato
  col codice della sorgente.
* `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql` — il guard solleva il primo motivo di
  questa check.

---

### Note di migrazione

* 2026-10-07 — nasce: il perimetro di erogazione e fonte è la tipologia dell'articolo.
* 2026-10-19 — l'offerta si nomina `OFFERTA_COMMERCIALE`, il codice della sorgente (prima
  `OFFERTA`).

---

{% include-markdown "signature-core.md" %}
