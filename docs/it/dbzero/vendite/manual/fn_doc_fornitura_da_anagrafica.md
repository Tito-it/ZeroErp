## 📘 Documentazione Concettuale – Funzione `vendite.fn_doc_fornitura_da_anagrafica`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_utilities](/dbzero/vendite/tabelle/contratti_utilities) — la scheda di fornitura del contratto
> * [vendite.offerte_commerciali_utilities](/dbzero/vendite/tabelle/offerte_commerciali_utilities) — quella dell'offerta
> * [anagrafiche.istanze_dati_precontrattuali](/dbzero/anagrafiche/tabelle/istanze_dati_precontrattuali) — i dati da cui la scheda si prende
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_fornitura_da_anagrafica](/dbzero/vendite/funzioni/fn_get_fornitura_da_anagrafica) — la scheda che l'anagrafica dà a una fornitura
> * [vendite.fn_doc_fornitura_sede](/dbzero/vendite/funzioni/fn_doc_fornitura_sede) — quali documenti hanno una scheda, e in quale tabella
> * [vendite.trgfn_doc_fornitura_segue_cliente](/dbzero/vendite/funzioni/trgfn_doc_fornitura_segue_cliente) — la rifà quando cambia la fornitura
> * [vendite.trgfn_contratti_snapshot_precontrattuali](/dbzero/vendite/funzioni/trgfn_contratti_snapshot_precontrattuali) — la scrive alla nascita del contratto
> * [vendite.trgfn_doc_fornitura_guard_coppia](/dbzero/vendite/funzioni/trgfn_doc_fornitura_guard_coppia) — la scheda è della fornitura del suo documento
> * [vendite.fn_create_contratto](/dbzero/vendite/funzioni/fn_create_contratto) — le correzioni dell'operatore alla nascita
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — la scheda di fornitura del contratto

---

### 🎯 Scopo Principale

Rifà la scheda di fornitura di un contratto o di un'offerta dai dati precontrattuali dell'anagrafica: toglie quella che c'è e scrive
quella della fornitura indicata sulla testata.

La **fornitura** è la coppia fra l'istanza del cliente e la utility. La scheda ne porta la classe e il tipo d'uso, coi parametri tecnici.
Ne hanno una il contratto e l'offerta; gli altri documenti no.

---

### ⭐ La scheda descrive la fornitura, non una scelta commerciale

Per questo, se in bozza cambia la fornitura, la scheda si rifà **da capo**: le correzioni fatte a mano descrivevano la fornitura di
prima, e non si portano. La regola è una sola per contratto e offerta, e vale anche se prima la scheda non c'era.

Se la fornitura nuova non ha dati precontrattuali, il documento resta **senza scheda**. Un cambio di altre colonne della testata non la
tocca.

Sullo stesso cambio un trigger gemello porta gli indirizzi del nuovo cliente.

---

### Quando si rifà

* **Alla nascita del contratto.** La scheda viene dall'anagrafica, poi le chiavi che l'operatore ha scritto nella maschera la correggono;
  quelle che non ha mandato restano dell'anagrafica.
* **Al cambio di fornitura in bozza**, su contratto e offerta. Fuori bozza la fornitura non si cambia.

⚠️ Alla nascita dell'**offerta** non c'è un passaggio automatico: la scheda la scrive chi crea l'offerta.

---

### Che cosa dà l'anagrafica

I dati precontrattuali della fornitura, al più una riga, col tipo d'uso derivato dalla classe. Una utility senza classi lascia il tipo
d'uso vuoto. La stessa lettura
([vendite.fn_get_fornitura_da_anagrafica](/dbzero/vendite/funzioni/fn_get_fornitura_da_anagrafica)) alimenta la maschera prima della
creazione: l'operatore vede la scheda che il documento prenderebbe, e la può correggere.

---

### ⛔ La scheda è sempre della fornitura della testata

Un guard rifiuta una scheda con la fornitura di un altro cliente, e non lascia spostarla dopo.

⭐ È un guard e non una chiave esterna con aggiornamento a cascata. La cascata cambierebbe la fornitura della scheda prima che la scheda si
rifaccia, e la classe di prima verrebbe giudicata contro la utility nuova.

---

### Coi permessi di chi chiama

La funzione scrive con la visibilità del chiamante. Se la testata non si vede, o la fornitura non ha dati, risponde che non ha scritto
niente, senza errore.

---

### Codici errore

* `E_DOC_FORNITURA_PARAMETRO_MANCANTE` — manca l'id del documento o, nella lettura, la fornitura.
* `E_DOC_TIPO_NON_GESTITO` — il documento non è un contratto né un'offerta.
* Dal guard della scheda: `E_DOC_FORNITURA_FUORI_TESTATA`.

---

### Test

* `db/pgtap/vendite/test-fornitura-documento-segue-cliente-v1.sql` — la lettura dell'anagrafica, la nascita con le correzioni
  dell'operatore, il cambio di fornitura nei due versi, il guard.

---

### Note di migrazione

* 2026-10-12 — nasce come regola unica di contratto e offerta. Prima la scheda si scriveva solo alla nascita del contratto.

---

{% include-markdown "signature-core.md" %}
