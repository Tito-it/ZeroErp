## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_contratto_attivo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — i contratti
> * [config.stati_doc_contratti](/dbzero/config/tabelle/stati_doc_contratti) — la marca `emissione`, lo stato in cui un contratto è attivo
>
> Approfondimento funzioni:
>
> * [vendite.fn_resolve_prezzo_listino_v2_esito](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2_esito) — la ricerca del prezzo, che la usa
> * [vendite.fn_get_tipo_utenza_fornitura](/dbzero/vendite/funzioni/fn_get_tipo_utenza_fornitura) — il tipo d'uso della fornitura, da cui viene l'aliquota
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il contratto come primo passo della ricerca del prezzo

---

### 🎯 Scopo Principale

Dice quale contratto attivo vale per una fornitura (billing account e utility) in un giorno: restituisce il suo id, oppure niente.

Serve perché nessun documento di vendita porta scritto il suo contratto: bolle, ordini, preventivi e fatture portano il billing account, l'utility e una data, e da
lì ci si deve arrivare.

---

### La regola

Un contratto risponde se:

* è del billing account e dell'utility indicati;
* il suo periodo **contiene il giorno** indicato;
* è attivo **adesso**: il suo stato è quello che il vocabolario marca come emissione.

Se ne resta più d'uno vince quello con l'id più alto. ⚠️ Può succedere, per esempio con due ambiti diversi sulla stessa fornitura. La scelta è arbitraria ma
**scritta**: senza, il prezzo potrebbe cambiare da una volta all'altra.

Il giorno lo passa chi chiama, ed è quello del documento. Se manca uno dei tre parametri la risposta è niente, senza indovinare.

---

### Nessun contratto non è un errore

Un cliente nuovo, o servito a listino, non ne ha: la funzione non solleva, e la ricerca del prezzo passa al listino successivo.

---

### ⭐ Una sede sola, per prezzo e aliquota

La leggono la ricerca del prezzo e quella dell'aliquota, che dal contratto arriva al tipo d'uso della fornitura. Se ciascuna scegliesse a modo suo, prezzo e aliquota
della stessa riga potrebbero venire da due forniture diverse.

---

### ⚠️ Che cosa oggi non copre

* **Un contratto cessato non risponde più, neanche per i giorni in cui valeva.** La data è quella del documento, ma lo stato è quello di adesso. Una riga datata
  dentro il periodo di un contratto che nel frattempo è finito prende il prezzo dal listino di categoria e resta senza tipo d'uso, senza un errore (OC-4). I canoni non
  ne risentono, perché nominano il loro contratto.

---

### Test

* `db/pgtap/vendite/test-contratto-stati-dal-vocabolario-v1.sql` — lo stato attivo segue la marca del vocabolario.
* `db/pgtap/vendite/test-guard-contratto-provenienza-v1.sql` — il contratto citato da un prezzo.

---

### Note di migrazione

* 2026-08-30 — nasce estraendo la regola dalla ricerca del prezzo, perché la ricerca dell'aliquota non ne scrivesse una copia
  (brief-db-be-iva-risolutore-e-regime-cliente).
* 2026-11-14 — lo stato si legge dalla marca del vocabolario e non dal codice (brief-db-stati-documento-dal-vocabolario).

---

{% include-markdown "signature-core.md" %}
