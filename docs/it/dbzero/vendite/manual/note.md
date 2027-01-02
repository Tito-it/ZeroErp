## 📘 Documentazione Concettuale – Tabella `vendite.note`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_entita](/dbzero/config/tabelle/tipi_entita) — il tipo della cosa annotata
> * [config.note_stili](/dbzero/config/tabelle/note_stili) · [config.lingue](/dbzero/config/tabelle/lingue) — lo stile e la lingua della nota
> * [vendite.note_preventivo](/dbzero/vendite/tabelle/note_preventivo) · [vendite.note_offerte_commerciali](/dbzero/vendite/tabelle/note_offerte_commerciali) · [vendite.note_contratto](/dbzero/vendite/tabelle/note_contratto) · [vendite.note_ordini](/dbzero/vendite/tabelle/note_ordini) · [vendite.note_ddt](/dbzero/vendite/tabelle/note_ddt) · [vendite.note_resi](/dbzero/vendite/tabelle/note_resi) · [vendite.note_attivita_fatturabili](/dbzero/vendite/tabelle/note_attivita_fatturabili) · [vendite.note_fatture](/dbzero/vendite/tabelle/note_fatture) — le partizioni
>
> Approfondimento viste:
>
> * [vendite.vw_note](/dbzero/vendite/views/vw_note) — la nota con stile e lingua decodificati
>
> Approfondimento funzioni:
>
> * [vendite.fn_note_da_stampare](/dbzero/vendite/funzioni/fn_note_da_stampare) — le note di un documento, pronte per la stampa
> * [script.trgfn_note_validate_generic](/dbzero/script/funzioni/trgfn_note_validate_generic) — la riga annotata è del documento annotato
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — le note ferme fuori bozza
> * [vendite.trgfn_fattura_satellite_guard_congelamento](/dbzero/vendite/funzioni/trgfn_fattura_satellite_guard_congelamento) — quelle ferme sulla fattura congelata
> * [vendite.trgfn_note_fatture_guard_riga_dalla_generazione](/dbzero/vendite/funzioni/trgfn_note_fatture_guard_riga_dalla_generazione) — le note di riga e di kit della fattura
>
> Guide:
>
> * [Le righe del documento](/guide/righe-del-documento) — descrizione e note, dal documento alla fattura
> * [Documenti e stampe](/guide/documenti-e-stampe) — come una stampa riceve i dati

---

### 🎯 Scopo Principale

Le note testuali dei documenti di vendita: una nota si aggancia alla testata, a una riga o alla testa di un kit, e dice in che punto del
documento va.

È una tabella divisa in partizioni, una per tipo di cosa annotata. Si scrive e si legge dalla madre, che manda ogni nota nella sua.

---

### Il tipo della nota dice la partizione

`target_tipo` è il codice di `config.tipi_entita`, che per un documento è il codice della sua sorgente.

| Tipo | Partizione |
| --- | --- |
| `PREVENTIVO` | `note_preventivo` |
| `OFFERTA_COMMERCIALE` | `note_offerte_commerciali` |
| `CONTRATTO` | `note_contratto` |
| `ORDINE_VENDITA` | `note_ordini` |
| `DDT_VENDITA` | `note_ddt` |
| `RESO_VENDITA` | `note_resi` |
| `ATTIVITA` | `note_attivita_fatturabili` |
| `FATTURA` | `note_fatture` |

⚠️ Un tipo che esiste nel catalogo ma non ha una partizione è rifiutato. Per annotare una cosa nuova servono il tipo nel catalogo **e** la sua
partizione.

---

### ⭐ Perché una partizione per tipo

Ogni partizione ha la propria **chiave esterna** verso il documento e verso la sua riga. Sulla madre non potrebbe esistere, perché la
tabella di destinazione cambia da un tipo all'altro. Le ricerche e le pulizie per tipo leggono una partizione sola.

L'id di una nota è unico solo insieme al suo tipo.

---

### Dove si aggancia, e dove va sulla carta

| Aggancio (`anchor_tipo`) | Posizione | Sulla carta |
| --- | --- | --- |
| `DOCUMENTO` | `HEADER` | in testa: dopo le parti, prima delle righe |
| `DOCUMENTO` | `SEZIONE` | nel corpo: dopo le righe, prima dei totali |
| `DOCUMENTO` | `FOOTER` | in fondo al documento |
| `RIGA` | `BEFORE`, `AFTER` | sopra o sotto la riga |
| `KIT` | `BEFORE`, `AFTER` | sopra o sotto la testa del kit; su ognuna, se la testa si ripete |

* Una nota di documento non ha una riga; una nota di riga ce l'ha sempre, ed è una riga **dello stesso documento**.
* Sull'offerta la riga è un'eccezione, perché l'offerta non ha righe proprie.
* `KIT` è la testa di un kit in fattura, che non ha una riga sua. Lo ammettono solo la fattura, con la chiave del kit, e l'attività
  fatturabile, senza chiave.

Dentro la stessa posizione l'ordine è `seq`.

---

### Il testo

Una nota ha almeno un testo: quello semplice, quello in Markdown, o tutti e due. In stampa esce quello semplice se c'è, altrimenti l'altro
trasformato. Lo stile (`id_stile`) e la lingua (`id_lingua`) vengono dai loro cataloghi; la lingua si registra ma non filtra la stampa.

---

### ⭐ Da stampare, oppure interna

`in_stampa` decide due cose insieme:

* se la nota esce sulla carta. A video l'operatore la vede sempre;
* se il **cliente** la può leggere. Una nota interna resta all'operatore.

Una nota nasce da stampare, se non si dice altro.

---

### Quando una nota si ferma

* **Sui documenti**, fuori bozza le note da stampare sono ferme: non si aggiungono, non si modificano e non si tolgono, e una nota interna non
  diventa da stampare. Una nota interna resta libera.
* **Sulla fattura** vale la stessa regola quando la fattura è congelata.
* **Le note di riga e di kit della fattura** le scrive solo la generazione, che le copia dall'attività fatturabile. A mano si scrivono solo
  quelle di testata.

---

### Dal documento alla fattura

Le note dell'attività fatturabile sono la tappa di mezzo: le scrive l'emissione dalla commessa, e la riga di fattura le riceve quando
l'attività ci si lega. Un'attività è una riga o il pezzo di un kit, quindi porta solo note di riga o di kit, mai di documento.

---

### Chi vede che cosa

Un operatore legge e scrive le note dei documenti delle sue aziende. Un cliente legge solo le note da stampare dei propri documenti; quelle del
reso non le legge.

---

### Codici errore

* `E_NOTE_TARGET_ID`, `E_NOTE_RIGA_MISMATCH` — una nota di riga senza riga, o con la riga di un altro documento.
* `E_NOTA_DOC_NON_BOZZA` — una nota da stampare su un documento uscito dalla bozza.
* `E_FATTURA_NOTA_CONGELATA` — una nota da stampare su una fattura congelata.
* `E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE` — una nota di riga o di kit scritta a mano sulla fattura.
* `E_NOTE_CONFIG` — il controllo è montato male su una partizione.

---

### Test

* `db/pgtap/vendite/test-note-partitioning.sql` — ogni tipo nella sua partizione.
* `db/pgtap/config/test-grammatica-note-target-tipo-v1.sql` — il tipo della nota e il catalogo.
* `db/pgtap/vendite/test-note-riga-testata-v1.sql` — la riga annotata è del documento.
* `db/pgtap/vendite/test-note-lock-in-stampa-v1.sql` — le note ferme fuori bozza e quelle interne.
* `db/pgtap/vendite/test-note-riga-fattura-dalla-generazione-v1.sql` — le note di riga della fattura.
* `db/pgtap/rls/test-rls-note-padre.sql` — chi vede che cosa.

---

### Note di migrazione

* 2026-10-25 — il tipo della nota passa al codice di `config.tipi_entita`: `ORDINE`, `DDT`, `OFFERTA` e `ATTIVITAFT` diventano
  `ORDINE_VENDITA`, `DDT_VENDITA`, `OFFERTA_COMMERCIALE` e `ATTIVITA`.
* 2026-12-08 — entra il reso. `in_stampa` prende il posto dei due flag `visibile` e `solo_stampa`.
* 2026-12-10 — entrano le note sulla testa di un kit.

---

{% include-markdown "signature-core.md" %}
