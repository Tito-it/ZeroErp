## 📘 Documentazione Concettuale – Funzione `vendite.fn_note_da_stampare`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — le note, e dove sta ognuna nel documento
> * [config.note_stili](/dbzero/config/tabelle/note_stili) — lo stile della nota
>
> Approfondimento viste:
>
> * [vendite.vw_fattura_righe_esposte](/dbzero/vendite/views/vw_fattura_righe_esposte) — le teste dei kit in fattura
>
> Approfondimento funzioni:
>
> * [vendite.fn_annotazioni_fattura](/dbzero/vendite/funzioni/fn_annotazioni_fattura) — le diciture di legge della fattura, nella stessa forma
>
> Guide:
>
> * [Documenti e stampe](/guide/documenti-e-stampe) — come una stampa riceve i dati

---

### 🎯 Scopo Principale

Dà le note che un documento di vendita stampa: una riga per nota, di testata, di riga e di kit, nell'ordine in cui vanno dentro ogni
posizione. Nessuna nota da stampare, nessuna riga.

La legge chi costruisce la stampa, che mette ogni nota al suo posto; il modello le stampa senza decidere nulla.

---

### ⭐ Perché nel database

«Che cosa si stampa» è una regola sola: le note con `in_stampa` vero. È la stessa colonna che guardano il blocco delle note fuori bozza e
la regola di visibilità del cliente. Una funzione la tiene in una sede, invece di farla ripetere alla stampa di ogni documento.

---

### Che cosa esce, e in che ordine

| Dove | Note | Ordine |
| --- | --- | --- |
| Testata | `anchor_tipo` `DOCUMENTO` | `HEADER`, `SEZIONE`, `FOOTER` |
| Righe | `anchor_tipo` `RIGA`, per riga del documento | `BEFORE`, `AFTER` |
| Teste dei kit, in fattura | `anchor_tipo` `KIT`, per chiave del kit | `BEFORE`, `AFTER` |

Dentro la stessa posizione l'ordine è `seq`, poi l'id della nota.

⚠️ **È l'ordine dentro una posizione, non quello dell'intera carta**, e per questo il risultato non porta un numero d'ordine. Dove sta
ogni gruppo lo decide il modello. Le note di riga escono per id della riga, che dopo uno spostamento non segue più la posizione: chi costruisce
la stampa le **aggancia** alla riga, non le mette in fila.

---

### Le note di un kit

La testa di un kit non è una riga della fattura: la nota porta la chiave del kit, la stessa della riga `KIT_PADRE` esposta in fattura. Se
la testa si ripete, per due periodi o due aliquote, la nota va su ognuna; qui esce una volta sola.

---

### Il testo, lo stile, la lingua

* **Il testo.** Una nota ha il testo semplice, quello in Markdown, o tutti e due. Esce quello semplice se c'è, perché è scritto per la
  carta; altrimenti quello in Markdown, e la riga lo dice, perché va trasformato prima di stamparlo.
* **Lo stile** è il codice interno del catalogo degli stili.
* **La lingua non filtra**: il documento non ha una lingua con cui confrontarla, ed escono tutte le note da stampare.

---

### ⛔ Una lista vuota non nasconde una chiamata sbagliata

Un tipo di documento che non ha note, o un id mancante, è un errore. Una risposta vuota lo nasconderebbe, e il documento uscirebbe senza le
sue note. I tipi si leggono dal catalogo del database: una partizione nuova di `vendite.note` vale subito.

Chi stampa legge con la sua visibilità: un documento fuori perimetro è un documento senza note.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — id mancante o non positivo, o un tipo di documento che non ha note di vendita.

---

### Test

* `db/pgtap/vendite/test-note-da-stampare-v1.sql` — che cosa esce, in che ordine, e le chiamate sbagliate.
* `db/pgtap/vendite/test-righe-catena-kit-v1.sql` — le note di un kit.

---

{% include-markdown "signature-core.md" %}
