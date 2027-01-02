## 📘 Documentazione Concettuale – Funzione `vendite.fn_contratto_riga_componenti_init`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe_componenti](/dbzero/vendite/tabelle/contratti_righe_componenti) — i componenti che scrive
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — la riga del kit
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta da cui li prende
>
> Approfondimento funzioni:
>
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — la distinta in vigore in un giorno
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il prezzo del componente
> * [vendite.fn_componente_override](/dbzero/vendite/funzioni/fn_componente_override) — il prezzo deciso da chi chiama, con la sua provenienza
> * [vendite.fn_tipo_eccezione_porta_prezzo](/dbzero/vendite/funzioni/fn_tipo_eccezione_porta_prezzo) — quali righe hanno un prezzo proprio
> * [vendite.fn_contratto_riga_componenti_preview](/dbzero/vendite/funzioni/fn_contratto_riga_componenti_preview) — la stessa distinta, mostrata prima di salvare
> * [vendite.fn_offerta_eccezione_componenti_init](/dbzero/vendite/funzioni/fn_offerta_eccezione_componenti_init) — la gemella dell'offerta, permissiva
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — i kit nel contratto
> * [Gestione listini](/guide/gestione-listini) — il prezzo dei componenti di un kit

---

### 🎯 Scopo Principale

Scrive i componenti di una riga di contratto il cui articolo è un kit, leggendoli dalla distinta in vigore alla data di riferimento, ciascuno col suo prezzo.

Restituisce quanti componenti ha scritto.

---

### La distinta è un contratto: l'operatore non sceglie i componenti

Entrano **tutti** i componenti attivi e in vigore quel giorno, obbligatori e opzionali, e nascono tutti accesi. Come la fattura li mostrerà non conta: è una regola di presentazione.

La quantità di ciascuno è quella della riga per il coefficiente, nell'unità di misura del componente. L'aliquota è quella dell'articolo componente.

---

### Quando non fa niente

Risponde zero, senza errore, se:

* l'articolo della riga non è un kit;
* la riga non porta un prezzo suo. Un'`ESCLUSIONE` toglie l'articolo, e non avrebbe senso dare un prezzo ai pezzi di ciò che non si vende; un'`ADESIONE` prende prezzo e componenti dal listino. ⭐ Scriverli farebbe anche ricalcolare il prezzo della
  riga, che deve restare vuoto;
* la riga non ha una quantità, perché arriva a valle: non c'è niente da moltiplicare;
* la riga ha già dei componenti. Chiamarla due volte non li raddoppia e non li riscrive.

Questi controlli stanno qui perché valgano per qualunque chiamante. Chi scrive un componente senza passare da questa funzione, sotto un'esclusione o un'adesione, lo ferma la tabella (`E_DOC_COMPONENTE_RIGA_SENZA_PREZZO`).

---

### Da dove viene il prezzo

* **Dal listino**, di norma: si cerca sapendo di quale kit il componente fa parte, così vale anche il prezzo speciale che il listino gli dà dentro quel kit.
* **Da chi chiama**, quando per quel componente passa un prezzo suo, nominandolo col suo articolo (`componente_id`). Un numero da solo è un prezzo scritto a mano (`MANUALE`). Chi copia i componenti da un documento a monte passa invece il prezzo con
  la sua provenienza, che resta quella.

Un prezzo a zero passato da chi chiama è ammesso sugli opzionali e rifiutato sugli obbligatori.

Il contesto della ricerca (emittente, data, cliente, fornitura, esito) resta scritto sul componente, per chi dovrà capire quel prezzo più avanti.

---

### ⭐ Il contratto è rigoroso

Se il listino non dà un prezzo a un componente, la riga **non si salva**, e l'errore è quello della ricerca del prezzo, col suo codice: chi legge vede il motivo vero, non un generico «listino non configurato». L'offerta invece è permissiva, e lo
scrive a zero perché il venditore lo completi.

---

### La data di riferimento

Di norma è l'inizio del contratto. Decide sia quale distinta vale sia quale listino si legge.

---

### ⚠️ Che cosa oggi non copre

* **Il listino del contratto non entra nella ricerca del prezzo.** La ricerca riceve il cliente, la fornitura e la data, ma non il listino scelto sul documento: finché è in bozza il prezzo scritto viene da un altro
  contratto attivo della stessa fornitura, se c'è, o dal listino di categoria del cliente.
* **La data mancante non si controlla.** Senza una data la distinta risulta vuota, e l'errore dice che il kit non ha componenti validi, non che manca la data (OC-11).
* **Il rifiuto del prezzo a zero mostra l'identificativo** dell'articolo componente invece del suo codice (OC-10).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca la riga o l'emittente.
* `E_CONTRATTO_RIGA_NON_TROVATA` — la riga non c'è, o chi chiama non la vede.
* `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO` — un componente obbligatorio con un prezzo a zero.
* `E_DOC_COMPOSITO_BOM_VUOTA` — il kit non ha componenti in vigore quel giorno.

Gli errori della ricerca del prezzo passano col loro codice.

---

### Test

* `db/pgtap/vendite/test-contratti-righe-componenti-v1.sql` — la scrittura dei componenti e il prezzo del kit.
* `db/pgtap/vendite/test-provenienza-prezzo-copie-v1.sql` — il prezzo passato con la sua provenienza.
* `db/pgtap/vendite/test-righe-e-kit-articolo-e-legame-v1.sql` — kit e distinta.

---

### Note di migrazione

* 2026-05-13 — entrano tutti i componenti della distinta; prima solo quelli esposti in fattura.
* 2026-08-07 — l'errore della ricerca del prezzo passa com'è; prima diventava sempre «listino mancante».

---

{% include-markdown "signature-core.md" %}
