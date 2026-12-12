## 📘 Documentazione Concettuale – Funzione `vendite.fn_note_da_stampare()`

> 👀 **Vedi anche**
>
> [vendite.note](/dbzero/vendite/tabelle/note) (le note, e dove sta ognuna nel documento)
> [vendite.fn_annotazioni_fattura](/dbzero/vendite/funzioni/fn_annotazioni_fattura) (le diciture di legge della fattura: la stessa forma)
> [Documenti e stampe](/guide/documenti-e-stampe) (come una stampa riceve i dati)

### 🎯 Scopo

> Ultima revisione: 2026-12-10

**Le note che un documento di vendita stampa**, come lista: una riga per nota,
di testata, di riga e di kit; dentro ogni posizione, nell'ordine della carta. Nessuna nota da
stampare = nessuna riga.

La legge il builder della stampa, che mette il risultato nel contesto: le note di
testata in `note_documento` (`intestazione`, `sezione`, `piede`), le note di riga
su ogni riga (`note_prima`, `note_dopo`), quelle di un kit sulla sua testa. Il modello le stampa senza decidere
nulla.

⭐ **Perché nel database.** «Che cosa si stampa» è una regola sola: le note con
`in_stampa = true`. È la stessa colonna che il lucchetto delle note fuori bozza
guarda, e la stessa che la policy del cliente usa. Una funzione sola la tiene in
una sede, invece di sei builder che la ripetono.

### Che cosa esce, e in che ordine

| Dove | Note | Ordine |
| --- | --- | --- |
| Testata | `anchor_tipo = 'DOCUMENTO'` | `HEADER`, `SEZIONE`, `FOOTER` |
| Righe | `anchor_tipo = 'RIGA'`, per `target_riga_id` | `BEFORE`, `AFTER` |
| Teste dei kit (fattura) | `anchor_tipo = 'KIT'`, per `target_kit_key` | `BEFORE`, `AFTER` |

Dentro la stessa posizione l'ordine è `seq`, poi `id`: il builder tiene, dentro
ogni gruppo, l'ordine in cui le note arrivano.

⚠️ **È l'ordine dentro una posizione, non quello dell'intera carta**, e per
questo il risultato non porta un numero d'ordine. Dove sta
ogni gruppo lo decide il modello: la sezione e il piede vanno dopo le righe, e le
righe si stampano nell'ordine del documento (`riga_nr`). La funzione ordina le
note di riga per `target_riga_id`, che dopo uno spostamento
([vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia))
non segue più `riga_nr`: il builder aggancia le note alla riga, non le mette in
fila.

* **Le note di un kit.** La testa di un kit non è una riga della fattura: la nota
  dice `target_kit_key`, la `kit_key` della riga `KIT_PADRE` di
  [vendite.vw_fattura_righe_esposte](/dbzero/vendite/views/vw_fattura_righe_esposte).
  Se la testa si ripete (due periodi, due aliquote) la nota va su ognuna; qui
  esce una volta sola.
* **Il testo.** Una nota ha `testo`, `testo_md` o tutti e due. Esce `testo` se
  c'è: è il testo semplice scritto per la carta. Altrimenti esce `testo_md`, e
  `in_markdown` lo dice: il builder lo trasforma in HTML ripulito prima di
  passarlo al modello.
* **Lo stile** è il `codice_interno` di `config.note_stili` (NORMALE,
  GRASSETTO, AVVISO, PICCOLO…): il modello lo usa come classe CSS.
* **La lingua non filtra**: il documento non ha una lingua con cui
  confrontarla, ed escono tutte le note da stampare.

### Firma

| Parametro | Tipo | Significato |
|---|---|---|
| `p_target_tipo` | `vendite.note.target_tipo%TYPE` | il tipo del documento (`PREVENTIVO`, `FATTURA`, `DDT_VENDITA`…) |
| `p_target_id` | `vendite.note.target_id%TYPE` | il documento |
| **Ritorno** | `TABLE(nota_id, target_riga_id, anchor_tipo, posizione, seq, testo, in_markdown boolean, stile, target_kit_key)` | una riga per nota, in ordine stabile |

I tipi del risultato sono ancorati alle colonne di `vendite.note` e
`config.note_stili`. `in_markdown` non ha una colonna.

* `p_target_id` nullo o non positivo: `E_VENDITE_CHIAMATA_NON_VALIDA` (TECNICO,
  è rotto il chiamante).
* `p_target_tipo` che non è una partizione di `vendite.note`:
  `E_VENDITE_CHIAMATA_NON_VALIDA`. L'elenco dei tipi si legge dal catalogo,
  quindi una partizione nuova vale subito. Una lista vuota nasconderebbe il
  chiamante rotto: il documento uscirebbe senza le sue note.
* Per questo la funzione è `VOLATILE` e non `STABLE`: solleva e scrive il log
  degli errori.

`SECURITY INVOKER`: legge con la policy di chi stampa. Un documento fuori
perimetro è un documento senza note.

### Test

`db/pgtap/vendite/test-note-da-stampare-v1.sql`; le note di un kit,
`db/pgtap/vendite/test-righe-catena-kit-v1.sql`.

---

{% include-markdown "signature-core.md" %}
