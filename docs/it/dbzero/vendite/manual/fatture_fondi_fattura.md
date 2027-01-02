## 📘 Documentazione Concettuale – Tabella `vendite.fatture_fondi_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura che riceve il fondo, e quella da cui viene
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — l'atto da cui nasce la riga
> * [vendite.tipi_fondi_fattura](/dbzero/vendite/tabelle/tipi_fondi_fattura) — il tipo del fondo
>
> Approfondimento funzioni:
>
> * [vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura) — la scrive nel giro di fatturazione
> * [pagamenti.fn_conferma_sistemazione](/dbzero/pagamenti/funzioni/fn_conferma_sistemazione) — la scrive alla conferma di un riporto
> * [vendite.fn_applica_cancellazione_fondo_fattura](/dbzero/vendite/funzioni/fn_applica_cancellazione_fondo_fattura) — la toglie con il suo atto
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — la toglie quando il fondo cade
> * [vendite.fn_get_totale_fondi_fattura](/dbzero/vendite/funzioni/fn_get_totale_fondi_fattura) — la somma che entra nel totale a pagare
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la fattura minima e il fondo che la riporta
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il riporto, e il fondo visto dagli incassi

---

### 🎯 Scopo Principale

`vendite.fatture_fondi_fattura` contiene i fondi **applicati** a una fattura: gli importi che arrivano da un'altra fattura ed entrano nel suo
totale a pagare.

---

### Il segno dice la direzione

Positivo è un **addebito** portato da un'altra fattura, negativo un **credito** del cliente riportato qui. La somma delle righe attive si aggiunge
al totale del documento e dà, con gli arrotondamenti, il totale a pagare.

I fondi sono **separati dalle righe** della fattura: non sono vendite, non hanno un articolo e non partecipano al calcolo dell'IVA.

---

### ⭐ L'atto e la sua applicazione sono due cose

L'atto (`vendite.fatture_fondi_fattura_source`) dice che un importo va riportato; questa tabella dice **su quale fattura** è finito. La riga nomina il
suo atto in `fondo_source_id` e la fattura da cui l'importo viene in `riferimento_fattura_id`.

**Un atto si applica una volta sola**: il legame è unico. Fra gli stessi due documenti ci possono essere invece più fondi, ognuno col suo atto.

La colonna dell'atto può essere vuota, per un fondo inserito senza un atto. Oggi chi scrive la riempie sempre.

---

### Chi la scrive e chi la toglie

* La scrivono il giro di fatturazione, quando applica i fondi disponibili, e la conferma di un riporto.
* La toglie chi cancella l'atto (il gesto «cancella il fondo», l'annullo del riporto, lo svuotamento della fattura) e il ricalcolo, quando la
  sorgente si è coperta da sola e il fondo cade.

⚠️ **Nessuna chiave cancella in cascata.** Chi cancella un atto toglie prima questa riga, e una fattura con un fondo applicato non si cancella finché il
fondo c'è. Lo stesso vale per la fattura da cui il fondo viene.

Scriverla o toglierla non ricalcola la fattura: totale e rate li rifà chi ha compiuto il gesto, o il lotto.

---

### Chi la vede

È sotto RLS, con lo stesso perimetro della fattura che riceve il fondo: l'operatore vede e scrive i fondi delle sue aziende, il cliente legge quelli delle
sue fatture.

---

### ⚠️ Che cosa oggi non copre

* **Non ha il congelamento degli altri satelliti.** Righe, scadenze, indirizzi e atti di una fattura oltre la soglia fiscale non si scrivono più; un fondo
  sì, perché la tabella non monta quel controllo e chi applica i fondi non guarda lo stato. La soglia vale solo per toglierlo (FO-1).

---

### Test

* `db/pgtap/vendite/test-fondi-fattura.sql` — la riga nasce con l'applicazione e sparisce col reset.
* `db/pgtap/vendite/test-fattura-utils-critical-termini.sql` — nella somma entrano solo le righe attive.
* `db/pgtap/pagamenti/test-sistemazioni-giro-4b-v1.sql` — un atto si applica una volta sola, e fra due documenti convivono più fondi.
* `db/pgtap/rls/test-rls-fatture-residuo.sql` — il perimetro.

---

{% include-markdown "signature-core.md" %}
