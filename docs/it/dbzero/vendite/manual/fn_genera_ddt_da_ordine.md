## 📘 Documentazione Concettuale – Funzione `vendite.fn_genera_ddt_da_ordine`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla generata
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — le sue righe
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — il legame riga↔riga
>
> Approfondimento funzioni:
>
> * [script.fn_check_ordine_evadibile](/dbzero/script/funzioni/fn_check_ordine_evadibile) — se dall'ordine si evade
> * [vendite.trgfn_ordini_ful_guard_consistenza](/dbzero/vendite/funzioni/trgfn_ordini_ful_guard_consistenza) — quanto si può evadere, e l'onere intero
> * [vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione) — lo stato dell'ordine dopo l'evasione
> * [vendite.trgfn_ddt_normalize](/dbzero/vendite/funzioni/trgfn_ddt_normalize) — ciò che la bolla eredita dall'ordine
> * [script.fn_sorgente_provenienza](/dbzero/script/funzioni/fn_sorgente_provenienza) — la provenienza da scrivere
> * [script.fn_note_righe_copia](/dbzero/script/funzioni/fn_note_righe_copia) — le note di riga
> * [vendite.fn_genera_ddt_riconsegna](/dbzero/vendite/funzioni/fn_genera_ddt_riconsegna) — la gemella, da un reso
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — l'evasione vista dall'operatore
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza

---

### 🎯 Scopo Principale

Evade un ordine: crea una bolla in bozza con le sue righe, i componenti dei kit e i legami che dicono quanto dell'ordine parte con lei. Poi aggiorna lo stato dell'ordine.

Restituisce l'id della bolla. Si può chiedere, riga per riga, quanto evadere in unità **operativa**; senza richiesta si evade tutto il residuo. Senza una data vale quella operativa.

È una transazione sola: o nasce tutto, o niente.

---

### Da quale ordine si evade

Dallo stato di emissione, che il vocabolario marca (l'ordine confermato), e da `PARZIALMENTE_EVASO`. La regola è della stessa funzione da cui viene il pulsante, quindi i due non possono dire cose diverse.

Un ordine può dare **più bolle**, una per consegna. L'unicità è sulla coppia di righe, non sulle testate.

---

### Che cosa nasce

1. **La testata**, in bozza e senza numero. Dichiara l'**ordine** come documento d'origine, non la bolla: è la condizione per cui cliente, utility, valuta e azienda si ereditano. Il destinatario è il cliente dell'ordine.
2. **Gli indirizzi** dell'ordine, solo dei tipi che la bolla ammette.
3. **Le righe**: prezzo, sconto, aliquota, natura di vendita e provenienza del prezzo sono quelli dell'ordine, copiati. La riga dice da quale riga d'ordine viene. La quantità base la calcola il database dalla quantità operativa.
4. **I componenti** dei kit, copiati dall'ordine coi loro prezzi, senza richiederli al listino. Quantità e prezzo del kit si ricalcolano da loro, quindi valgono anche per una parte.
5. **I legami** con le righe d'ordine, con la quantità evasa.
6. **Le note di riga**, con la loro scelta di stampa.

Infine lo stato dell'ordine: evaso se non resta niente, evaso in parte altrimenti.

---

### Quanto si può evadere

Lo giudica il controllo del legame, non questa funzione: una richiesta oltre il residuo è un errore (`E_QTA_SUPERA_RESIDUO`), non una quantità ridotta.

Chiamarla due volte non evade due volte: la seconda trova il residuo della prima. Se non resta niente è un errore (`E_DDT_NIENTE_DA_EVADERE`), e la testata già creata sparisce.

---

### La riga-onere passa intera, una volta sola

L'ordine può portare oneri (trasporto, spese) come righe.

* L'onere entra nella **prima** bolla anche se la richiesta non lo nomina, e sempre **intero**.
* Il suo legame dice che è già passato: la bolla successiva lo salta. Se quella bolla si annulla il legame si ritira, e l'onere torna copiabile.
* Una bolla di soli oneri non si genera: per «niente da evadere» conta solo la merce. Un addebito senza merce si fa in commessa.

La regola «intero» la tiene il controllo del legame.

---

### La bolla senza ordine

Non passa da qui: la crea il backend, con il suo cliente e senza documento d'origine.

---

### ⚠️ Che cosa oggi non copre

* **Il permesso.** La funzione gira con i permessi di chi chiama e non ne controlla altri: resta il perimetro. Che l'operatore possa evadere lo controlla il backend. La gemella della riconsegna lo controlla anche nel database. (DD-4)
* **Una riga chiesta e già evasa salta in silenzio.** Chiedere più del residuo è un errore, ma se il residuo è zero la riga non entra nella bolla e nessuno lo dice, purché ce ne sia un'altra buona. Succede se un'altra bolla la esaurisce fra l'apertura
  della finestra e il clic. Lo stesso vale per una riga di un altro ordine e per una quantità mancante o zero; di una riga chiesta due volte vale una richiesta sola. (DD-5)

---

### Codici errore

* `E_VALIDAZIONE` — ordine mancante.
* `E_DDT_ORDINE_NOT_FOUND` — l'ordine non c'è, o non è visibile. Senza un rimando: non c'è un posto dove mandare chi legge.
* `E_DDT_ORDINE_STATO_NON_EVADIBILE` — da quello stato non si evade.
* `E_DDT_NIENTE_DA_EVADERE` — non resta merce da evadere.
* `E_QTA_SUPERA_RESIDUO` — dal controllo del legame.

I rifiuti sullo stato e sul residuo portano il rimando all'ordine: l'evasione si lancia anche su più ordini insieme, e chi legge deve poterci arrivare.

---

### Test

* `db/pgtap/vendite/test-fn-genera-ddt-da-ordine-v1.sql` — la bolla, le righe, i legami, lo stato dell'ordine, il numero all'emissione.
* `db/pgtap/vendite/test-ordine-onere-copia-push-v1.sql` — la riga-onere.
* `db/pgtap/vendite/test-provenienza-prezzo-copie-v1.sql` — la provenienza del prezzo.

---

### Note di migrazione

* 2026-07-09 — nasce la funzione madre dell'evasione.
* 2026-08-05 — si ritira la vista materializzata `mv_ddt_ordini`, che nessuno leggeva né aggiornava.
* 2026-11-03 — le righe-onere dell'ordine passano intere, una volta sola (brief-db-addebito-trasporto-ordine).
* 2026-11-06 — la bolla e le sue righe nascono con la provenienza del modello: la testata con la chiave dell'ordine, le righe con la riga d'ordine (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
