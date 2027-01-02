## 📘 Documentazione Concettuale – Tabella `vendite.tipi_fondi_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — gli atti di fondo, ognuno col suo tipo
> * [vendite.fatture_fondi_fattura](/dbzero/vendite/tabelle/fatture_fondi_fattura) — i fondi applicati, con lo stesso tipo
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_fondi_fattura_lotto](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_lotto) · [vendite.fn_applica_fondi_lotto](/dbzero/vendite/funzioni/fn_applica_fondi_lotto) — cercano il tipo per codice interno
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — la riga contabile, solo per il tipo degli addebiti e accrediti
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la fattura minima e il fondo che la riporta

---

### 🎯 Scopo Principale

`vendite.tipi_fondi_fattura` è il vocabolario dei tipi di fondo fattura: dice la ragione di un importo che entra nel totale a pagare di una
fattura senza essere una riga di vendita.

Un tipo non è un articolo: i fondi sono **separati** dalle righe della fattura.

---

### Il tipo che il sistema usa: `F_F_ADD_ACC`

È il tipo degli **addebiti e accrediti** riportati da una fattura all'altra. Lo portano sia i fondi automatici della fattura minima sia i riporti decisi
nei pagamenti.

Il codice interno di questo tipo è scritto nelle funzioni che tengono la contabilità del fondo, che lo resettano e nell'elenco dei casi da decidere.
⛔ Spegnerlo ferma la generazione e l'applicazione dei fondi (`E_TIPO_FONDO_NOT_FOUND`) e la conferma dei riporti.

---

### Il codice è dell'utente, il codice interno è del programma

* `codice` è unico, si salva in maiuscolo, e si può cambiare.
* `codice_interno` è quello che le funzioni cercano, e **dopo la nascita non si cambia** (`E_CODICE_NON_MODIFICABILE`).

Un tipo usato da un atto o da un fondo applicato ancora attivo non si disattiva. Le modifiche restano nello storico.

La tabella è un vocabolario comune a tutte le aziende: non ha RLS.

---

### ⚠️ Che cosa oggi non copre

* **Un tipo diverso da `F_F_ADD_ACC` funziona a metà.** Si può creare, generare e applicare, ed entra nel totale della fattura. Ma non nasce la sua riga
  contabile, il reset non lo toglie e l'elenco dei fondi da decidere non lo propone. Vale anche per il tipo del canone RAI, che è nel vocabolario (FO-3).
* **Il codice interno può mancare o ripetersi.** Unico è solo `codice`. Chi cerca il tipo prende il primo attivo con quel codice interno; l'elenco dei fondi da
  decidere invece li prende tutti, e con due raddoppierebbe le righe (FO-8).

---

### Codici errore

* `E_CODICE_NON_MODIFICABILE` — si cambia il codice interno di un tipo.
* `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO` — il codice, portato in maiuscolo, non sta nella colonna.

---

{% include-markdown "signature-core.md" %}
