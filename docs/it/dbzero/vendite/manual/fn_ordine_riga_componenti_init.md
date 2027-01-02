## 📘 Documentazione Concettuale – Funzione `vendite.fn_ordine_riga_componenti_init`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe_componenti](/dbzero/vendite/tabelle/ordini_righe_componenti) — i componenti che scrive
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — la riga del kit
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta da cui li prende
>
> Approfondimento funzioni:
>
> * [catalogo.fn_distinta_alla_data](/dbzero/catalogo/funzioni/fn_distinta_alla_data) — la distinta in vigore in un giorno
> * [vendite.fn_resolve_prezzo_listino_v2](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2) — il prezzo del componente
> * [vendite.fn_componente_override](/dbzero/vendite/funzioni/fn_componente_override) — il prezzo deciso da chi chiama, con la sua provenienza
> * [vendite.fn_ordine_riga_componenti_preview](/dbzero/vendite/funzioni/fn_ordine_riga_componenti_preview) — la stessa distinta, mostrata prima di salvare
> * [vendite.fn_ddt_riga_componenti_init](/dbzero/vendite/funzioni/fn_ddt_riga_componenti_init) — la gemella della bolla, dove il prezzo può mancare
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — l'ordine e le sue righe
> * [Gestione listini](/guide/gestione-listini) — il prezzo dei componenti di un kit

---

### 🎯 Scopo Principale

Scrive i componenti di una riga d'ordine il cui articolo è un kit, leggendoli dalla distinta base in vigore alla data di riferimento, ciascuno col suo prezzo.

Restituisce quanti componenti ha scritto.

---

### La distinta è un contratto: l'operatore non sceglie i componenti

Entrano **tutti** i componenti della distinta attivi e in vigore quel giorno, obbligatori e facoltativi, e nascono tutti accesi. L'esposizione in fattura del
componente non conta: è una regola di come la fattura lo mostra, non di che cosa contiene il kit.

La quantità di ciascuno è quella della riga per il coefficiente della distinta, nell'unità di misura del componente. L'aliquota è quella dell'articolo componente.

La data di riferimento è di norma quella dell'ordine: decide sia la distinta sia il prezzo.

---

### Quando non fa niente

Risponde zero, senza errore, in due casi:

* l'articolo della riga non è un kit: la riga ha un prezzo solo e non ha componenti;
* la riga ha già dei componenti. Chiamarla due volte non li raddoppia e non li riscrive.

Un kit la cui distinta, a quella data, è vuota è invece un errore (`E_DOC_COMPOSITO_BOM_VUOTA`).

---

### Da dove viene il prezzo

* **Dal listino**, di norma: il prezzo del componente si cerca sapendo di quale kit fa parte, così vale anche il prezzo speciale che il listino dà a quel componente
  dentro quel kit. Cliente e utility sono quelli dell'ordine, che li ha sempre tutti e due.
* **Da chi chiama**, quando per quel componente passa un prezzo suo. Un numero da solo è un prezzo scritto a mano (origine `MANUALE`). Chi copia i componenti da un
  documento a monte passa invece il prezzo con la sua provenienza: origine, versione e riga di listino restano quelle.

Il contesto della ricerca (emittente, data, cliente, utility, e ciò che la ricerca ha risposto) resta scritto sul componente, per chi dovrà capire quel prezzo più
avanti. Su un prezzo passato da chi chiama il contesto lo dice.

---

### ⭐ Un prezzo che non si trova ferma la riga

Sull'ordine il prezzo del componente è obbligatorio. Se il listino non lo dà, e chi chiama non ne passa uno, la riga del kit non si salva, e l'errore è quello della
ricerca del prezzo, col **suo** codice.

Non si traduce in un generico «listino non configurato»: la ricerca può fallire per ragioni diverse, anche senza rapporto col listino, e chi legge deve sapere quale.

Sulla bolla è diverso: un kit può viaggiare senza vendersi, e lì il componente si scrive anche senza prezzo.

---

### Dopo la scrittura

I controlli della tabella parlano a ogni componente: l'ordine in bozza, la coerenza con la distinta, la provenienza del listino. Poi il prezzo della riga del kit si
ricalcola come somma dei componenti, e con lui i totali dell'ordine.

---

### ⚠️ Che cosa oggi non copre

* **La frase del prezzo zero non aiuta chi la legge.** Un prezzo zero passato da chi chiama per un componente obbligatorio è rifiutato con il codice generico
  `E_PARAMETRO_INVALIDO` e l'id della riga. Il controllo della tabella, per lo stesso caso, direbbe che è un componente obbligatorio a prezzo zero
  (`E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO`), ma non arriva a parlare. Su un componente facoltativo lo zero è ammesso. (OR-4)
* **Un componente passato da chi chiama senza il prezzo** non ha un controllo qui: il valore vuoto arriva alla tabella, dove la colonna è obbligatoria. (OR-4)

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — riga o emittente mancanti o non positivi; prezzo zero passato per un componente obbligatorio.
* `E_ORDINE_RIGA_NON_TROVATA` — la riga non c'è, o chi chiama non la vede.
* `E_DOC_COMPOSITO_BOM_VUOTA` — il kit non ha componenti in vigore alla data di riferimento.

Gli errori della ricerca del prezzo e quelli dei controlli della tabella passano col loro codice.

---

### Test

* `db/pgtap/vendite/test-ordini-righe-componenti-v1.sql` — i componenti scritti sulla riga.
* `db/pgtap/vendite/test-provenienza-prezzo-copie-v1.sql` — la provenienza del prezzo quando i componenti si copiano.
* `db/pgtap/shop/test-negozio-carrello-e-conferma-v1.sql` — il kit comprato dal negozio.

---

### Note di migrazione

* 2026-05-13 — il modello unificato: entrano tutti i componenti della distinta, non più i soli esposti in fattura.
* 2026-08-07 — la riga che non c'è ha il suo codice; l'errore della ricerca del prezzo passa com'è, invece di diventare `E_DOC_COMPONENTE_LISTINO_MANCANTE`.

---

{% include-markdown "signature-core.md" %}
