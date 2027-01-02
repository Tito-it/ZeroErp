## 📘 Documentazione Concettuale – Vista `vendite.vw_preventivi_righe_dettaglio`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — le righe
> * [vendite.preventivi_riepiloghi_iva](/dbzero/vendite/tabelle/preventivi_riepiloghi_iva) — l'IVA del documento, che qui non c'è
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni di riga
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_righe_dettaglio](/dbzero/vendite/views/vw_ordini_righe_dettaglio) — la gemella dell'ordine
> * [vendite.vw_ddt_righe_dettaglio](/dbzero/vendite/views/vw_ddt_righe_dettaglio) — la gemella della bolla
>
> Approfondimento funzioni:
>
> * [script.fn_imponibile_riga](/dbzero/script/funzioni/fn_imponibile_riga) — l'imponibile di una riga
> * [script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento) — articoli o oneri
> * [script.fn_check_documento_riga_scambiabile](/dbzero/script/funzioni/fn_check_documento_riga_scambiabile) — perché una freccia è spenta
> * [vendite.fn_documento_riga_scambia](/dbzero/vendite/funzioni/fn_documento_riga_scambia) — lo spostamento di una riga
>
> Guide:
>
> * [Le righe del documento](/guide/righe-del-documento) — posizione, sezioni, spostamenti

---

### 🎯 Scopo Principale

Sono le righe del preventivo pronte da mostrare: articolo, unità di misura e IVA coi loro nomi, gli importi, la sezione del documento e lo
stato delle frecce di spostamento.

È la sorgente unica delle righe, sia per la lista configurabile sia per il backend.

---

### ⚠️ Due importi, due usi

| Colonna | A che cosa serve |
| --- | --- |
| `importo_riga` | **mostrare** la riga: è arrotondato a due decimali |
| `imponibile_riga_full` | **sommare**: è a precisione piena, e si arrotonda la somma |

⛔ Non si sommano gli importi arrotondati: su molte righe si perdono centesimi, e il totale non torna con quello del documento.

Per i totali del documento non si somma niente: si legge il riepilogo IVA, che il database tiene già calcolato.

Se manca il prezzo o la quantità l'importo manca, non è zero. Uno sconto assente è nessuno sconto.

---

### ⛔ Nessuna IVA per riga

La vista mostra il codice e l'aliquota, non l'imposta. L'IVA si calcola sull'imponibile sommato per aliquota (DPR 633/72, art. 21, e DM
24/12/93): un'imposta di riga darebbe un numero che non torna col documento. L'aliquota è quella base del codice IVA.

---

### Ci sono anche le righe spente

Chi vuole solo quelle attive lo chiede.

La vista non ordina. L'ordine del documento è: prima la sezione, poi la posizione. Gli **oneri** stanno dopo gli articoli, a video e in
stampa, come su ordine, bolla e fattura. Una riga è un onere quando lo è il suo articolo; un servizio o un canone che onere non è resta con
gli articoli.

---

### Le frecce su e giù

La vista dice perché una freccia è spenta: la riga è già la prima o l'ultima della sua sezione. Vuoto vuol dire accesa.

⭐ Il motivo viene dalla stessa funzione che il verbo dello spostamento interroga prima di agire: la freccia spenta e l'errore non possono
dire cose diverse.

La riga vicina si cerca fra tutte, attive o spente, e i buchi nella numerazione non contano. Che si possa spostare solo in bozza non è scritto
qui: lo dice la capability del documento.

---

### Il kit e l'approvazione del prezzo

Una colonna dice se la riga ha componenti attivi, cioè se il suo prezzo si tratta sui componenti. Altre due portano lo stato di approvazione
del prezzo e la sua pratica.

La vista applica il perimetro di chi la interroga.

---

### ⚠️ Che cosa oggi non copre

* **Una riga con quantità negativa si vede col suo importo negativo, ma i totali non la contano.** La somma delle righe mostrate e il totale
  del documento non tornano (PR-1).

---

### Test

* `db/pgtap/vendite/test-vw-righe-dettaglio-sorgente-lista-v1.sql` — colonne, perimetro, nessun ordinamento nel corpo.
* `db/pgtap/script/test-fn-imponibile-riga-v1.sql` — la formula dell'imponibile.
* `db/pgtap/vendite/test-righe-scambio-vicina-v1.sql`, `db/pgtap/vendite/test-righe-scambio-buchi-v1.sql` — le frecce.

---

### Note di migrazione

* 2026-05-02 — sparisce l'IVA per riga.
* 2026-09-28 — diventa la sorgente delle righe anche per il backend, e perde l'ordinamento.
* 2026-12-09 — la sezione del documento e i motivi delle frecce.

---

{% include-markdown "signature-core.md" %}
