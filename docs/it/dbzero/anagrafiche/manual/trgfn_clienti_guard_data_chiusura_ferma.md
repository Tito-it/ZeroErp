## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_clienti_guard_data_chiusura_ferma`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — dove è montato
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_stati_cliente_chiusi](/dbzero/anagrafiche/funzioni/fn_stati_cliente_chiusi) — gli stati chiusi, che legge
> * [anagrafiche.trgfn_clienti_guard_stato_date](/dbzero/anagrafiche/funzioni/trgfn_clienti_guard_stato_date) — le regole di valore dello stato e delle date, che parlano dopo
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — gli stati del cliente e le loro date

---

### 🎯 Scopo Principale

Da uno **stato chiuso** la data di chiusura di un cliente non cambia più
(`E_CLIENTE_DATA_CHIUSURA_IMMUTABILE`). Gli stati chiusi li legge da
[anagrafiche.fn_stati_cliente_chiusi](/dbzero/anagrafiche/funzioni/fn_stati_cliente_chiusi).

La data di chiusura dice fino a quando il cliente ha occupato la fornitura: è la misura del periodo, del
vincolo sul PDP e della chiave del cliente manuale. Chi torna dopo una chiusura apre una fornitura nuova; il
cliente chiuso resta com'è.

---

### ⭐ Chi parla prima

È montata col trigger `trg_clienti_a03_guard_data_chiusura_ferma_upd`, prima dell'aggiornamento e solo quando la
data di chiusura cambia. La fase a03 è quella delle regole che non si sciolgono: da chiuso si va solo a «chiuso e
fatturato», che è chiuso anch'esso, quindi nessuno stato riapre la data.

Per questo parla prima della chiave inesistente (a09) e dei guard di valore (a10), fra cui
[anagrafiche.trgfn_clienti_guard_stato_date](/dbzero/anagrafiche/funzioni/trgfn_clienti_guard_stato_date): una
scrittura che cambia la data di un chiuso e porta anche uno stato che non esiste riceve questo rifiuto.

Lo stato che conta è quello **di partenza**: la stessa scrittura che porta il cliente a «chiuso e fatturato» non
può cambiare la data.

---

### Codici errore

* `E_CLIENTE_DATA_CHIUSURA_IMMUTABILE` — la data di chiusura di un cliente chiuso cambia. Il cliente, nella
  frase, è il codice del suo billing account, quello che l'operatore conosce.

---

### Test

* `db/pgtap/anagrafiche/test-cliente-manuale-chiave-unica-v1.sql` — (18) la data di chiusura ferma; (18b) con uno
  stato inesistente nella stessa scrittura, risponde la data ferma.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il presidio dell'ordine: ogni guard «non si tocca mai» è montato in a03, ogni guard di stato e di strada in a05, e nessun trigger di riga ordina prima di loro senza esserlo.

---

### Note di migrazione

* 2026-12-08 — nasce dalla divisione di `anagrafiche.trgfn_clienti_guard_stato_date`: la data ferma passa in
  fase a03, prima della chiave inesistente e del percorso degli stati.

---

{% include-markdown "signature-core.md" %}
