## 📘 Documentazione Concettuale – Funzione `vendite.fn_create_contratto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — la testata
> * [vendite.contratti_utilities](/dbzero/vendite/tabelle/contratti_utilities) — la scheda di fornitura
> * [vendite.contratti_indirizzi](/dbzero/vendite/tabelle/contratti_indirizzi) — gli indirizzi
>
> Approfondimento funzioni:
>
> * [script.fn_generate_codice](/dbzero/script/funzioni/fn_generate_codice) — il numero del contratto
> * [script.fn_scrivi_riga_da_jsonb](/dbzero/script/funzioni/fn_scrivi_riga_da_jsonb) — la scrittura delle sole voci mandate
> * [vendite.trgfn_contratti_snapshot_precontrattuali](/dbzero/vendite/funzioni/trgfn_contratti_snapshot_precontrattuali) — la scheda dall'anagrafica
> * [vendite.fn_get_fornitura_da_anagrafica](/dbzero/vendite/funzioni/fn_get_fornitura_da_anagrafica) — la stessa scheda, da mostrare prima di creare
> * [vendite.fn_doc_indirizzo_default](/dbzero/vendite/funzioni/fn_doc_indirizzo_default) — l'indirizzo predefinito
> * [vendite.fn_push_offerta_a_contratto](/dbzero/vendite/funzioni/fn_push_offerta_a_contratto) — l'altra strada da cui nasce un contratto
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il ciclo del contratto

---

### 🎯 Scopo Principale

Crea un contratto in bozza con tutto ciò che deve avere dal primo momento: numero, testata, scheda di fornitura e indirizzo predefinito. Restituisce l'id e il numero.

---

### ⭐ O tutto o niente

I quattro passi stanno in una transazione sola. Se la scheda di fornitura è rifiutata, il contratto non resta a metà: non nasce.

Il numero però si consuma lo stesso, perché viene da una sequenza: un tentativo fallito lascia un buco nella numerazione. È innocuo.

---

### Ciò che non si manda prende il suo default

Si scrivono solo le voci presenti: per le altre decidono la tabella e i suoi trigger (ambito, inizio, data, azienda, valuta, categoria, regole del canone, corsia di fatturazione). Lo stato non si indica: è sempre la bozza.

Mandare una voce **vuota** non è come non mandarla. Sulle voci facoltative, come CIG, CUP e codice commessa, un vuoto vuol dire «non c'è», ed è legittimo. Su quelle che hanno un default obbligatorio, come la corsia di fatturazione, il mese di
partenza del canone o i prezzi bloccati, è un errore: o si manda un valore, o non si manda la voce.

---

### ⚠️ Una voce sconosciuta si scarta in silenzio

La funzione accetta un elenco chiuso di voci, per la testata e per la scheda. Una voce fuori elenco, o scritta male, **non** dà errore: il contratto nasce senza. Chi aggiunge una colonna alla tabella deve aggiungerla anche qui, o alla creazione si
perde senza che nessuno lo veda, mentre la modifica funziona.

Numero e stato sono fra le voci scartate: li decide la funzione.

---

### La scheda di fornitura: vince l'operatore

Appena la testata nasce, riceve la scheda dai dati del contatore, se ci sono. Poi:

* se l'operatore ha compilato delle voci, quelle **correggono** la scheda; le altre restano quelle dell'anagrafica;
* se il contatore non aveva dati, la scheda nasce dalle sole voci dell'operatore;
* se l'operatore non ha compilato niente, resta quella dell'anagrafica.

È la stessa regola del passaggio dall'offerta. Perché l'operatore sappia che cosa sta correggendo, il drawer gli mostra prima la scheda dell'anagrafica.

⭐ La correzione è una modifica della scheda nata, non un nuovo inserimento: i controlli giudicano così la scheda **finale**. Se giudicassero le sole voci mandate, una correzione parziale, per esempio la sola classe, sarebbe rifiutata anche quando il
risultato è coerente.

---

### L'indirizzo predefinito

In coda il contratto riceve l'indirizzo che l'anagrafica del cliente indica per questo documento, se c'è.

---

### Coi permessi di chi chiama

La funzione gira da invocante: valgono il perimetro e i controlli della tabella come se l'operatore scrivesse da sé.

---

### Codici errore

La funzione non ne ha di suoi: passano quelli dei controlli del contratto, della scheda di fornitura e dell'indirizzo. Se la valuta non si ricava da nessuna parte è `E_CONFIG_MANCANTE`.

---

### Test

* `db/pgtap/vendite/test-fn-create-contratto-v1.sql` — le voci mandate, quelle assenti e quelle vuote; niente contratti a metà.
* `db/pgtap/vendite/test-fornitura-documento-segue-cliente-v1.sql` — la scheda dell'anagrafica corretta dall'operatore.
* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — l'indirizzo predefinito.

---

### Note di migrazione

* 2026-07-07 — prende il posto di tre scritture separate del backend: se la terza falliva, restava un contratto senza scheda (analisi-fix-transazioni).
* 2026-10-11 — l'indirizzo predefinito lo mette la funzione; prima lo faceva il backend, dopo.
* 2026-10-12 — la scheda dell'operatore corregge quella dell'anagrafica. Prima le due si scontravano, e il contratto non si creava (brief-db-indirizzi-documento-seguono-il-cliente).

---

{% include-markdown "signature-core.md" %}
