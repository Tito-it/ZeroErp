## 📘 Documentazione Concettuale – Funzione `vendite.fn_ddt_riga_componenti_init`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe_componenti](/dbzero/vendite/tabelle/ddt_righe_componenti) — i componenti che scrive
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga del kit
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta da cui li prende
>
> Approfondimento funzioni:
>
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — la distinta in vigore in un giorno
> * [vendite.fn_resolve_prezzo_listino_v2_esito](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2_esito) — il prezzo del componente, o il motivo per cui manca
> * [vendite.fn_componente_override](/dbzero/vendite/funzioni/fn_componente_override) — il prezzo deciso da chi chiama, con la sua provenienza
> * [vendite.fn_check_ddt_riga_richiede_prezzo](/dbzero/vendite/funzioni/fn_check_ddt_riga_richiede_prezzo) — se la bolla della riga vende
> * [vendite.fn_ddt_riga_componenti_preview](/dbzero/vendite/funzioni/fn_ddt_riga_componenti_preview) — la stessa distinta, mostrata prima di salvare
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — la bolla e le sue righe
> * [Gestione listini](/guide/gestione-listini) — il prezzo dei componenti di un kit

---

### 🎯 Scopo Principale

Scrive i componenti di una riga di bolla il cui articolo è un kit, leggendoli dalla distinta base in vigore alla data di
riferimento, ciascuno col suo prezzo.

Restituisce quanti componenti ha scritto.

---

### La distinta è un contratto: l'operatore non sceglie i componenti

Entrano **tutti** i componenti della distinta attivi e in vigore quel giorno, obbligatori e facoltativi, e nascono tutti
accesi. L'esposizione in fattura del componente non conta: è una regola di come la fattura lo mostra, non di che cosa
contiene il kit.

La quantità di ciascuno è quella della riga per il coefficiente della distinta, nell'unità di misura del componente. L'aliquota
è quella dell'articolo componente.

---

### Quando non fa niente

Risponde zero, senza errore, in due casi:

* l'articolo della riga non è un kit: la riga ha un prezzo solo e non ha componenti;
* la riga ha già dei componenti. Chiamarla due volte non li raddoppia e non li riscrive.

Un kit la cui distinta, a quella data, è vuota è invece un errore (`E_DOC_COMPOSITO_BOM_VUOTA`).

---

### Da dove viene il prezzo

* **Dal listino**, di norma: il prezzo del componente si cerca sapendo di quale kit fa parte, così vale anche il prezzo speciale
  che il listino dà a quel componente dentro quel kit.
* **Da chi chiama**, quando per quel componente passa un prezzo suo. Un numero da solo è un prezzo scritto a mano (origine
  `MANUALE`). Chi copia i componenti da un documento a monte passa invece il prezzo con la sua provenienza: origine, versione e
  riga di listino restano quelle.

Il contesto della ricerca (emittente, data, cliente, utility, e l'esito) resta scritto sul componente, per chi dovrà capire quel
prezzo più avanti.

---

### ⭐ Un prezzo che non si trova non ferma la riga

Se il listino non dà un prezzo, il componente si scrive lo stesso, **senza prezzo e senza origine**, e il motivo resta nel suo
contesto (`esito_codice`): chi guarderà la riga fra mesi saprà che il prezzo manca perché l'articolo non era a listino, non per
una dimenticanza. Nel registro degli errori non si scrive niente, perché non è un errore.

Serve perché un kit è merce come il resto, e può viaggiare senza vendersi: conto visione, campionatura, trasferimento. Il kit di
una bolla che vende e che non ha tutti i prezzi lo ferma l'emissione.

---

### Il prezzo zero su un componente obbligatorio

Un prezzo zero passato da chi chiama, su un componente obbligatorio, è rifiutato **solo se la bolla vende**, cioè se la sua
causale di trasporto è fatturabile. Su un componente facoltativo, o su una bolla che non vende, lo zero è ammesso. È la stessa
condizione del controllo montato sulla tabella dei componenti: due posti che chiedono la stessa cosa alla stessa funzione.

---

### ⚠️ Che cosa oggi non copre

* **La frase del prezzo zero non aiuta chi la legge.** Il rifiuto di uno zero passato da chi chiama usa il codice generico
  `E_PARAMETRO_INVALIDO` con l'id della riga. Il controllo della tabella, per lo stesso caso, direbbe che è un componente
  obbligatorio a prezzo zero (`E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO`), ma non arriva a parlare. (DD-7)

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — riga o emittente mancanti o non positivi; prezzo zero passato per un componente obbligatorio su una bolla che vende.
* `E_DDT_RIGA_NON_TROVATA` — la riga non c'è, o chi chiama non la vede.
* `E_DOC_COMPOSITO_BOM_VUOTA` — il kit non ha componenti in vigore alla data di riferimento.

Gli errori della ricerca del prezzo (un parametro sbagliato, una configurazione che manca) passano col loro codice. Alla scrittura
parlano anche i controlli della tabella: la bolla in bozza, la coerenza con la distinta, la provenienza del listino.

---

### Test

* `db/pgtap/vendite/test-ddt-componenti-senza-prezzo-v1.sql` — il kit senza prezzo su una bolla che non vende, e su una che vende.
* `db/pgtap/vendite/test-ddt-righe-componenti-v1.sql` — i componenti scritti sulla riga.

---

### Note di migrazione

* 2026-05-13 — il modello unificato: entrano tutti i componenti della distinta, non più i soli esposti in fattura.
* 2026-08-07 — la riga che non c'è ha il suo codice; l'errore della ricerca del prezzo passa com'è, invece di diventare «listino
  non configurato».
* 2026-08-19 — il componente senza prezzo si scrive lo stesso; prima falliva l'intera riga del kit (brief-ddt-righe-senza-prezzo).

---

{% include-markdown "signature-core.md" %}
