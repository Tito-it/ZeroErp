## 📘 Documentazione Concettuale – Trigger function `pratiche.trgfn_flussi_giornale_ins`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.giornale](/dbzero/pratiche/tabelle/giornale) — dove scrive
> * [pratiche.flussi](/dbzero/pratiche/tabelle/flussi) — la tabella su cui è montata

---

### 🎯 Scopo Principale

La trigger function `pratiche.trgfn_flussi_giornale_ins` registra nel giornale della pratica la
nascita di un flusso, con l'azione `FLUSSO_CREATO`.

---

### Che cosa scrive

Scatta `AFTER INSERT` su `pratiche.flussi` e scrive una riga di `pratiche.giornale` per la pratica
del flusso e per il flusso stesso, con origine `SISTEMA`. Il dettaglio porta il template da cui il
flusso nasce, lo stato iniziale e la sequenza.

La transazione della riga la assegna [il trigger di `tx_id` del
giornale](/dbzero/dbops/funzioni/trgfn_tx_id_managed), come a ogni riga: è quella in cui il flusso nasce,
e la funzione non ne passa una sua.

---

### Test

* `pratiche/test-trigger-giornale-flussi` — l'inserimento di un flusso scrive `FLUSSO_CREATO`, col
  dettaglio atteso.

---

{% include-markdown "signature-core.md" %}
