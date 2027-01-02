## 📘 Documentazione Concettuale – Vista `vendite.vw_fatture_lista`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la testata, con la sua row security
> * [vendite.recuperi_numeri_fatture](/dbzero/vendite/tabelle/recuperi_numeri_fatture) — la traccia dei recuperi, da cui «uscita dal lotto»
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro
>
> Approfondimento viste:
>
> * [vendite.vw_fatture_scadenze_lista](/dbzero/vendite/views/vw_fatture_scadenze_lista) — la sorella delle rate
> * [vendite.vw_fattura_righe_lista](/dbzero/vendite/views/vw_fattura_righe_lista) — le righe di una fattura
>
> Approfondimento funzioni:
>
> * [vendite.fn_numero_documento_fattura](/dbzero/vendite/funzioni/fn_numero_documento_fattura) — il numero come si legge
> * [vendite.fn_documento_lineage_sintesi](/dbzero/vendite/funzioni/fn_documento_lineage_sintesi) — i legami con gli altri documenti, che qui non ci sono

---

### 🎯 Scopo Principale

La **lista delle fatture di vendita**: una riga per fattura, bozze comprese, con cliente, azienda, stato, natura, registro, totali,
pratica e numero come si legge.

È la sorella delle liste degli altri documenti di vendita e usa gli stessi nomi di colonna, così chi le mostra le tratta allo stesso
modo. Gli importi tengono invece i nomi della tabella.

---

### Una riga per ogni fattura che chi legge può vedere

La vista non filtra: gira coi diritti di chi legge, e a decidere è la row security di `vendite.fatture`.

⭐ **I collegamenti sono tutti facoltativi tranne uno**, la natura del documento, che c'è sempre. Una fattura visibile non deve sparire
perché un'altra tabella ha una visibilità diversa, o perché una colonna è vuota: compare senza quel campo.

Nessun collegamento moltiplica le righe.

---

### Il cliente si legge dal billing account

La fattura non porta un cliente suo: il soggetto si raggiunge dal billing account. L'azienda si raggiunge dal ruolo di chi emette.

---

### La bozza non ha un numero

Numero, serie e anno di una fattura non numerata possono mancare, e `numero_documento` è **vuoto**, non una stringa vuota. Su una fattura
numerata è il numero parlante, dalla sede unica.

---

### «Uscita dal lotto»

`uscita_dal_lotto` riconosce la **bozza vuota che un recupero dei numeri ha lasciato in archivio**. È vera quando la fattura è insieme:

* senza numero e senza righe;
* fuori da ogni lotto;
* presente nella traccia dei recuperi.

Questa vista è la sede della regola. Una fattura recuperata ma ancora nel suo lotto non è uscita, perché si rigenera; una bozza vuota mai
recuperata nemmeno.

⚠️ La traccia dei recuperi la vede solo l'operatore: per un cliente la risposta è sempre no.

---

### Che cosa non c'è, e dove sta

* **Il lotto**: la lista serve proprio a raggiungere una fattura senza passare dal lotto.
* **I legami con gli altri documenti**: si chiedono a `vendite.fn_documento_lineage_sintesi`.
* **Incassi e residuo**: sono dei pagamenti.

⚠️ Le colonne della provenienza di testata ci sono ma di norma sono vuote: una fattura aggrega più documenti, e l'origine si legge dalla
catena delle righe (`vendite.fn_fattura_origini`).

---

### Test

* `db/pgtap/vendite/test-vw-fatture-lista.sql` — una riga per fattura, i nomi comuni, un solo collegamento obbligatorio, il numero sulla
  bozza e sulla numerata.
* `db/pgtap/vendite/test-annulla-lotto-dopo-recupero-v1.sql` — la bozza uscita dal lotto.

---

{% include-markdown "signature-core.md" %}
