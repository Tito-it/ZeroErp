## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_preventivi_gen_codice`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la tabella su cui è montato
> * [config.sistema_codici](/dbzero/config/tabelle/sistema_codici) — la riga che decide forma e progressivo del numero
>
> Approfondimento funzioni:
>
> * [script.fn_generate_codice](/dbzero/script/funzioni/fn_generate_codice) — il generatore
> * [script.trgfn_config_sistema_codici_sync_gen_codice](/dbzero/script/funzioni/trgfn_config_sistema_codici_sync_gen_codice) — chi scrive questa funzione

---

### 🎯 Scopo Principale

Dà il numero a un preventivo che nasce senza.

Un numero indicato da chi scrive resta il suo: la revisione conta su questo, perché nasce col numero del preventivo di partenza.

---

### ⛔ Non si modifica a mano

La funzione è **generata**: la crea, la riscrive e la toglie la riga `preventivo` di `config.sistema_codici`. Per cambiare la forma del numero
si cambia quella riga; una correzione fatta qui sparirebbe alla prima riscrittura.

---

### Quando scatta

Alla nascita, e quando qualcuno scrive il numero. Su un preventivo che esiste il numero è però fermo: lo difende il lucchetto di colonna, che
parla prima.

---

### Test

* `db/pgtap/dbops/test-fn-pgtap-crea-preventivo-v1.sql` — il preventivo nato senza numero ne riceve uno.

---

{% include-markdown "signature-core.md" %}
