## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_dlt_block_ordrig_ddtrig`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga di bolla
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — la riga d'ordine
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — il legame di evasione
> * [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — la riga di reso, che cita la riga d'origine
>
> Approfondimento funzioni:
>
> * [vendite.fn_ddt_riga_ritira_legami](/dbzero/vendite/funzioni/fn_ddt_riga_ritira_legami) — il ritiro dei legami della riga di bolla
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — le righe si toccano solo in bozza: parla prima
> * [vendite.trgfn_doc_guard_delete_solo_bozza](/dbzero/vendite/funzioni/trgfn_doc_guard_delete_solo_bozza) — la stessa regola, sulla testata
> * [script.fn_get_stato_testata_documento](/dbzero/script/funzioni/fn_get_stato_testata_documento) — il nome del documento per le frasi
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — togliere una riga evasa
> * [Gestione ordini](/guide/gestione-ordini) — togliere una riga d'ordine

---

### 🎯 Scopo Principale

Governa che cosa succede ai legami quando si toglie una riga di bolla o d'ordine: dice perché la riga non si può togliere, oppure, sulla bolla, ritira il
legame insieme a lei.

---

### Le due tabelle non si comportano allo stesso modo

| La riga che si toglie | Che cosa ha | Che cosa succede |
| --- | --- | --- |
| d'ordine | è già in una bolla | rifiuto: `E_DELETE_BLOCKED_FUL` |
| d'ordine | un reso la cita | rifiuto: `E_DELETE_RIGA_DOC_REFERENZIATA` |
| di bolla | è l'origine di un reso | rifiuto: `E_DELETE_RIGA_DOC_REFERENZIATA` |
| di bolla | evade una riga d'ordine, o riconsegna una riga di reso | **si toglie**, e il legame si ritira con lei |
| tutte e due | niente di tutto questo | si toglie |

Su una riga di bolla il rifiuto per il reso viene **prima** del ritiro: se la riga non si può togliere, il legame non si tocca.

---

### ⭐ Perché sulla bolla il legame si ritira

Il legame dice quanta merce dell'ordine, o del reso, parte con quella riga. Finché la bolla è in bozza non è partito niente: togliere la riga vuol dire che
quella merce torna da spedire. Il legame sparisce, l'ordine torna ad avere il suo residuo e il suo stato si ricalcola; sul reso la quantità torna da
riconsegnare.

Lo fa `vendite.fn_ddt_riga_ritira_legami`, la stessa funzione che usa l'annullo della bolla.

Sull'ordine no: la riga è l'impegno, e una bolla la sta già consegnando. Prima si toglie la riga dalla bolla.

---

### La riga arriva qui solo in bozza

Il divieto di toccare le righe di un documento fuori bozza non sta qui. Lo dice il controllo delle righe, che parla prima (`E_RIGA_DOC_NON_BOZZA`).

L'ordine fra i due conta. «Il documento è chiuso» va detto per primo: parlare del legame su una bolla già consegnata manderebbe a togliere quel
legame, che non è il rimedio.

L'altra strada per arrivarci è la cancellazione della testata, che porta via le sue righe e si fa solo su una bozza senza righe attive. In quel momento la
testata non c'è già più, e i controlli valgono lo stesso: la frase nomina allora il tipo di documento.

---

### ⚠️ Il rifiuto lo garantiscono le chiavi esterne

Per i rifiuti questa funzione è un **traduttore**. Le chiavi esterne dei legami e dei resi fermerebbero comunque la cancellazione, con un errore tecnico; qui
si dice perché, prima.

* Chi allentasse una di quelle chiavi toglierebbe la protezione a ogni altra strada, in silenzio: questa funzione continuerebbe a parlare solo nei casi
  che vede.
* ⛔ La chiave fra il legame di evasione e la riga di bolla resta severa di proposito. Il ritiro è di questa funzione, che riapre anche l'ordine; una
  cancellazione a cascata lo lascerebbe evaso per merce che non parte.

Componenti, prelievi e note se ne vanno invece con la riga, ed è giusto: esistono solo per lei.

---

### ⚠️ Chi vede che cosa

Testate, righe e legami sono tutti sotto la policy di riga. Il nome del documento per la frase viene da un lettore che gira con i permessi del
proprietario, perché «testata che non vedo» non passi per «testata già cancellata». I conteggi dei legami si fanno invece con la vista di chi cancella: un
legame che non si vede non si conta, e a fermare la cancellazione resta la chiave esterna.

---

### Codici errore

* `E_DELETE_BLOCKED_FUL` — la riga d'ordine è già in una bolla.
* `E_DELETE_RIGA_DOC_REFERENZIATA` — un reso cita la riga.
* `E_DELETE_NOT_ALLOWED` — la funzione è montata su una tabella che non conosce: è un errore di montaggio, non dell'operatore.

---

### Test

* `db/pgtap/vendite/test-delete-righe-documento-bozza-v1.sql` — la riga e il documento in bozza si cancellano davvero, e i rifiuti. ⚠️ I due rami leggono
  testate diverse: provarne uno non prova l'altro.
* `db/pgtap/vendite/test-ddt-righe-evase-dall-ordine-v1.sql` — la riga evasa si toglie, il legame si ritira, l'ordine torna indietro.

---

### Note di migrazione

* 2026-08-26 — prima ogni ramo rifiutava, e nessuna riga si poteva togliere, nemmeno in una bozza senza legami; con le righe non si cancellavano nemmeno i
  documenti.
* 2026-09-22 — il divieto fuori bozza passa al controllo comune delle righe.
* 2026-10-11 — la riga di bolla evasa si toglie, e il legame si ritira con lei (brief-db-ddt-righe-evase-dall-ordine).

---

{% include-markdown "signature-core.md" %}
