## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_lotto_segnalazioni_summary`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) · [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — i due registri delle segnalazioni
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — lo stato d'esecuzione delle fatture
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — gli esiti dei documenti
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_segnalazioni_summary](/dbzero/vendite/views/vw_lotti_segnalazioni_summary) — la sede dei conteggi e del verdetto
>
> Approfondimento funzioni:
>
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — la via d'uscita di un documento in errore
> * [vendite.fn_list_lotto_segnalazioni](/dbzero/vendite/funzioni/fn_list_lotto_segnalazioni) — le segnalazioni una per una

---

### 🎯 Scopo Principale

Restituisce il riepilogo delle segnalazioni vive di un lotto: dieci conteggi e il verdetto `fermo`. Lo leggono il banner
del lotto e il runner della pipeline.

---

### ⭐ È un lettore

I conteggi e il verdetto si calcolano in `vendite.vw_lotti_segnalazioni_summary`, e questa funzione ne legge **una riga**.
⛔ Un conteggio o un motivo nuovo si aggiunge nella vista, non qui: la vista la leggono anche i presidi e i guard del
lotto.

`fermo` è il **verdetto**: il backend lo legge e non lo ricalcola. I conteggi servono alla **frase** che l'operatore
legge. Quando un lotto è fermo lo spiega la pagina della vista.

---

### I conteggi delle segnalazioni

Critiche e avvisi delle **fatture** del lotto; critiche, avvisi e informazioni del **giornale** del lotto; quante fatture
hanno lo stato d'esecuzione in `ERRORE`.

Le segnalazioni ritirate non contano.

---

### ⭐ I conteggi del banner contano gesti, non allarmi

I gesti che l'operatore ha davanti sono uno per **documento**, «togli questo dal giro», e un documento con tre critiche
resta un documento solo. «Tre segnalazioni bloccanti» sarebbe un numero vero che descrive la cosa sbagliata.

| Colonna | Che cosa conta |
| --- | --- |
| `documenti_bloccanti_count` | quanti **documenti** hanno almeno una critica viva |
| `documenti_presi_in_carico_count` | il **denominatore**: quanti documenti il lotto ha preso in carico |
| `critiche_giro_count` | le critiche che un documento **non ce l'hanno** |

⛔ **Il terzo numero non è un di più.** Su un lotto fermo per un emittente non risolto, «N documenti su M» direbbe «0
documenti su 4»: un banner che dichiara che non c'è niente da fare mentre il giro è bloccato.

⛔ **Il denominatore non viene dal perimetro**, che è vuoto sui giri di massa, ma dagli esiti.

⚠️ **Descrivono il solo giornale del lotto.** Le segnalazioni di fattura e lo stato d'esecuzione parlano per **fattura**,
e una bozza può coprire più documenti: i loro conteggi **non sono sommabili** a questi.

---

### ⭐ Gli esiti in errore entrano nel verdetto

`esiti_stato_esecuzione_errore_count` dice quanti documenti presi in carico hanno come **ultimo esito** un `ERRORE`.

Serve perché le segnalazioni si ritirano a ogni rilancio. Un documento fallito, che il rilancio non rivede, resterebbe
senza critiche vive: il lotto si dichiarerebbe a posto **per sottrazione**. L'esito è un fatto, e resta finché il
documento non riesce o non esce dal giro.

La via d'uscita è «Togli dal giro»: porta l'esito a `ESCLUSO`, cioè l'operatore **dichiara** che quel documento non fa più
parte del lavoro. `ESCLUSO` non conta.

---

### ⭐ Le critiche di un documento uscito dal giro non contano più

Quando l'operatore toglie un documento rotto dal giro, le sue segnalazioni nel giornale smettono di fermare il lotto: il
giro riparte coi documenti che restano.

**Non si ritira niente.** La segnalazione resta scritta e leggibile nella storia del lotto: cambia soltanto **chi conta**
per bloccare.

Gli altri due canali si sistemano da soli: togliere un documento cancella la sua bozza, o la fa uscire dal lotto vuota,
quindi il legame col lotto sparisce e i conteggi sulle fatture scendono.

⚠️ **Una segnalazione senza documento continua a contare**: è del giro, e deve fermarlo.

---

### ⚠️ L'ordine delle colonne è portante

Il backend legge la riga per **posizione**. Infilare un numero in mezzo farebbe scivolare gli altri, e una lettura
posizionale sbagliata **non protesta**: mostrerebbe numeri plausibili e falsi. Una colonna nuova va in coda.

---

### ⚠️ Una riga sempre, anche per il lotto che non si vede

Su un lotto inesistente, o fuori dal perimetro di chi legge, la risposta è tutti zeri e «non fermo». Non vuol dire che il
lotto sia a posto: chi la chiama deve aver già letto il lotto, come fa il backend, che prima risponde «non trovato».

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto non indicato o non positivo.

---

### Test

* `db/pgtap/vendite/test-lotti-fermi-verdetto-a-db-v1.sql` — il verdetto, la parità con la vista, il lotto inesistente.
* `db/pgtap/vendite/test-riferimento-gruppo-fatturabile-v1.sql` — i tre conteggi del banner.
* `db/pgtap/vendite/test-uscita-documento-dal-giro-v1.sql` — la critica del documento uscito e quella del giro.

---

### Note di migrazione

* 2026-09-08 — arrivano i tre conteggi del banner (brief-db-uscita-documento-dal-giro §7).
* 2026-09-12 — gli esiti in errore entrano nel verdetto
  (brief-db-rilancio-step-non-rivede-le-proprie-commesse, D2).
* 2026-09-19 — i conteggi passano alla vista e arriva `fermo`, che prima calcolava il backend
  (brief-db-osservabilita-lotto-fermo-r6-indici).

---

{% include-markdown "signature-core.md" %}
