## 📘 Documentazione Concettuale – Funzione `vendite.fn_offerta_eccezione_componenti_init`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali_eccezioni_componenti](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni_componenti) — i componenti che scrive
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — la riga del kit
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta da cui li prende
>
> Approfondimento funzioni:
>
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — la distinta in vigore in un giorno
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il prezzo del componente
> * [vendite.fn_componente_override](/dbzero/vendite/funzioni/fn_componente_override) — il prezzo deciso da chi chiama, con la sua provenienza
> * [vendite.fn_tipo_eccezione_porta_prezzo](/dbzero/vendite/funzioni/fn_tipo_eccezione_porta_prezzo) — quali righe hanno un prezzo proprio
> * [script.trgfn_componenti_check_prezzo_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_check_prezzo_obbligatorio) — il componente obbligatorio vuole un prezzo
> * [vendite.fn_offerta_eccezione_componenti_preview](/dbzero/vendite/funzioni/fn_offerta_eccezione_componenti_preview) — la stessa distinta, mostrata prima di salvare
> * [vendite.fn_contratto_riga_componenti_init](/dbzero/vendite/funzioni/fn_contratto_riga_componenti_init) — la gemella del contratto, rigorosa
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — i kit nell'offerta
> * [Gestione listini](/guide/gestione-listini) — il prezzo dei componenti di un kit

---

### 🎯 Scopo Principale

Scrive i componenti di un'eccezione d'offerta il cui articolo è un kit, leggendoli dalla distinta in vigore alla data di riferimento, ciascuno col suo prezzo.

Restituisce quanti componenti ha scritto.

---

### La distinta è un contratto: entrano tutti

Si scrivono **tutti** i componenti attivi e in vigore quel giorno, obbligatori e opzionali, tutti accesi. Come la fattura li mostrerà non conta. La quantità è quella della riga per il coefficiente, nell'unità di misura del componente; l'aliquota è quella
dell'articolo componente.

---

### Quando non fa niente

Risponde zero, senza errore, se:

* l'articolo non è un kit;
* la riga non porta un prezzo suo: un'`ESCLUSIONE` non vende niente, un'`ADESIONE` prende prezzo e componenti dal listino. ⭐ Scriverli farebbe anche ricalcolare il prezzo della riga, che deve restare vuoto;
* la riga non ha una quantità, perché arriva a valle;
* la riga ha già dei componenti. Chiamarla due volte non li raddoppia e non li riscrive.

Questi controlli stanno qui perché valgano per qualunque chiamante. Chi scrive un componente senza passare da questa funzione, sotto un'esclusione o un'adesione, lo ferma la tabella (`E_DOC_COMPONENTE_RIGA_SENZA_PREZZO`).

---

### Da dove viene il prezzo

* **Dal listino**, di norma: si cerca sapendo di quale kit il componente fa parte, così vale anche il prezzo che il listino gli dà dentro quel kit.
* **Da chi chiama**, quando per quel componente passa un prezzo suo, nominandolo col suo articolo (`componente_id`). Un numero da solo è un prezzo scritto a mano (`MANUALE`); chi copia da un documento a monte passa il prezzo con la sua provenienza, che
  resta quella. A zero è ammesso sugli opzionali e rifiutato sugli obbligatori.

Il contesto della ricerca resta scritto sul componente, per chi dovrà capire quel prezzo più avanti.

---

### ⭐ L'offerta è permissiva

Se il listino non dà un prezzo a un componente, l'offerta **non si ferma** su quello: lo scrive a zero, come prezzo a mano, e annota che la ricerca non ha trovato niente. Gli altri componenti non ne risentono, e il venditore lo completa nel drawer.

Il limite è il componente **obbligatorio**: a zero non può stare, e la tabella lo rifiuta. Quindi un kit con un obbligatorio senza prezzo a listino si salva solo passando quel prezzo.

Il contratto, che è un impegno, è invece rigoroso con tutti.

---

### La data di riferimento

Di norma è l'inizio della validità dell'offerta, la stessa data dell'anteprima. Decide sia quale distinta vale sia quale listino si legge.

---

### ⚠️ Che cosa oggi non copre

* **Il listino dell'offerta non entra nella ricerca del prezzo.** La ricerca riceve il cliente, la fornitura e la data, ma non il listino scelto sul documento: finché è in bozza il prezzo scritto viene da un
  contratto attivo della stessa fornitura, se c'è, o dal listino di categoria del cliente.
* **La data mancante non si controlla.** Senza una data la distinta risulta vuota, e l'errore dice che il kit non ha componenti validi, non che manca la data (OC-11).
* **Il rifiuto del prezzo a zero mostra l'identificativo** dell'articolo componente invece del suo codice (OC-10).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca l'eccezione o l'emittente.
* `E_OFFERTA_ECCEZIONE_NON_TROVATA` — l'eccezione non c'è, o chi chiama non la vede.
* `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO` — un componente obbligatorio a prezzo zero, passato da chi chiama o rimasto senza un prezzo di listino.
* `E_DOC_COMPOSITO_BOM_VUOTA` — il kit non ha componenti in vigore quel giorno.

---

### Test

* `db/pgtap/vendite/offerte_commerciali/test_offerte_eccezioni_componenti.sql` — la scrittura, i prezzi, il ripiego a zero.
* `db/pgtap/vendite/test-offerta-emissione-kit-con-componenti-v1.sql` — il kit senza componenti all'emissione.
* `db/pgtap/vendite/test-provenienza-prezzo-copie-v1.sql` — il prezzo passato con la sua provenienza.

---

### Note di migrazione

* 2026-05-27 — entrano tutti i componenti della distinta; prima solo quelli esposti in fattura.

---

{% include-markdown "signature-core.md" %}
