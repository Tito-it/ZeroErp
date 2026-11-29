## 📘 Documentazione Concettuale – Trigger function `pratiche.trgfn_pratiche_giornale_stato`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.giornale](/dbzero/pratiche/tabelle/giornale) — il diario della pratica, dove finisce la riga
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la tabella su cui scatta il trigger
>
> Approfondimento funzioni:
>
> * [pratiche.trgfn_flussi_giornale_stato](/dbzero/pratiche/funzioni/trgfn_flussi_giornale_stato) — lo stesso giornale per il cambio di stato di un flusso

---

### 🎯 Scopo Principale

La trigger function `pratiche.trgfn_pratiche_giornale_stato` scrive nel giornale l'azione
`STATO_CAMBIATO` quando lo stato di una pratica cambia davvero.

---

### La riga di giornale

* È una riga della pratica, non di un flusso: `flusso_id` resta vuoto.
* L'origine è `SISTEMA`: la scrive il database, qualunque sia la strada che ha cambiato lo stato.
* Il dettaglio porta lo stato precedente e il nuovo, per id.
* La transazione della riga la assegna [il trigger di `tx_id` del
  giornale](/dbzero/dbops/funzioni/trgfn_tx_id_managed): è quella in cui l'evento accade. La funzione non
  la copia dalla pratica, che su un aggiornamento tiene la transazione di chi l'ha scritta prima.

Il trigger scatta dopo l'aggiornamento di `stato_id`, e solo quando il valore cambia: riscrivere lo
stesso stato non lascia traccia.

---

### Test

* `pratiche/test-trigger-giornale-pratiche` — il cambio di stato scrive `STATO_CAMBIATO`.
* `pratiche/test-giornale-tx-id-via-unica` — il cambio di stato in una transazione diversa da quella
  della pratica porta la transazione del cambio.

---

{% include-markdown "signature-core.md" %}
