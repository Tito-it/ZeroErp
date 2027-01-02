## 📘 Documentazione Concettuale – Funzione `vendite.fn_fattura_proietta_stato`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura che cambia stato
> * [config.stati_doc_fiscale_transizioni](/dbzero/config/tabelle/stati_doc_fiscale_transizioni) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [script.fn_doc_scrivi_stato](/dbzero/script/funzioni/fn_doc_scrivi_stato) — la scrittura comune dello stato di un documento
> * [vendite.trgfn_fatture_guard_stato](/dbzero/vendite/funzioni/trgfn_fatture_guard_stato) — giudica il passaggio
> * [vendite.fn_sync_lotto_fatture_stato](/dbzero/vendite/funzioni/fn_sync_lotto_fatture_stato) — la fattura segue il lotto
> * [vendite.fn_apri_correzione_fattura](/dbzero/vendite/funzioni/fn_apri_correzione_fattura) · [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — gli altri verbi che cambiano lo stato
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — lo stato di un documento si scrive da un verbo

---

### 🎯 Scopo Principale

Porta una fattura nello stato che la pipeline le assegna: la fattura cambia stato col suo lotto, alla numerazione e alla chiusura
del lotto giornaliero.

È un verbo **di processo**: la causa del passaggio è la pipeline, quindi non chiede un permesso.

---

### Non è l'unico verbo che cambia lo stato di una fattura

Lo stato di una fattura si scrive solo attraverso la scrittura comune dei documenti (`script.fn_doc_scrivi_stato`): un `UPDATE`
diretto non passa. Da lì passano:

* questa funzione, per gli avanzamenti della pipeline;
* l'**apertura** e la **chiusura di una correzione**, che riportano la fattura in bozza e poi avanti;
* il **ritorno in bozza** dentro il recupero dei numeri e dentro la pulizia di un lotto, che svuota la fattura e ne tiene la
  testata.

---

### Che cosa scrive, e che cosa no

* **Lo stato che la fattura ha già**: niente da fare.
* **Un passaggio manuale**: rifiutato (`E_LOTTO_PARAMETRO_NON_COERENTE`). Nella matrice della fattura gli avanzamenti sono di
  processo; i **ritorni in bozza** sono manuali e sono del recupero dei numeri, che ha un permesso suo.
* **Un passaggio che la matrice non conosce**: lo rifiuta il guard di transizione della fattura, che giudica anche la completezza
  e l'emettibilità.

---

### Il perimetro prima di tutto

La funzione scrive per conto del proprietario, quindi controlla da sé il perimetro dell'operatore: una fattura di un'altra azienda
risponde come una che non esiste (`E_FATTURA_NON_TROVATA`). Blocca la fattura prima di leggerne lo stato.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — fattura o stato mancanti.
* `E_FATTURA_NON_TROVATA` — la fattura non c'è, o è fuori dal perimetro.
* `E_LOTTO_PARAMETRO_NON_COERENTE` — il passaggio è manuale.
* Quelli dei guard della fattura, che giudicano il passaggio.

---

### Test

* `db/pgtap/vendite/test-fattura-lotto-al-modello-v1.sql` — il verbo, la porta e la matrice di lotto e fattura.

---

### Note di migrazione

* 2026-10-27 — nasce al posto degli aggiornamenti diretti della pipeline (brief-modello-documento-vendita).
* 2026-12-23 — la matrice della fattura riceve i ritorni in bozza, manuali, del recupero dei numeri; prima aveva solo passaggi di
  processo.

---

{% include-markdown "signature-core.md" %}
