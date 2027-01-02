## 📘 Documentazione Concettuale – Funzione `vendite.fn_riferimento_gruppo_fatturabile`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_dash_competenza_gruppi](/dbzero/vendite/views/vw_dash_competenza_gruppi) — la stessa scala, scritta nella vista
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_gruppo_fatturabile_riferimento](/dbzero/vendite/funzioni/fn_get_gruppo_fatturabile_riferimento) — la sede della scala, con ciò che serve a ordinare
> * [vendite.fn_split_gruppo_fatturabile_key](/dbzero/vendite/funzioni/fn_split_gruppo_fatturabile_key) — dalla chiave alla sorgente o alla commessa
> * [vendite.fn_build_gruppo_fatturabile_key](/dbzero/vendite/funzioni/fn_build_gruppo_fatturabile_key) — come nasce la chiave
> * [vendite.fn_commessa_viva_di_sorgente](/dbzero/vendite/funzioni/fn_commessa_viva_di_sorgente) — la commessa aperta di un documento senza numero

---

### 🎯 Scopo Principale

Dice come si chiama, per una persona, il documento che una chiave di gruppo fatturabile identifica: da una chiave con un uid al numero
dell'ordine che l'operatore riconosce.

---

### Chiave ed etichetta non sono la stessa cosa

Sono lo stesso documento scritto in due modi, per due destinatari diversi:

| | A chi serve | Perché |
| --- | --- | --- |
| la **chiave** | al **programma** | è ciò che un comando come «Togli dal giro» manda al database |
| il **riferimento** | alla **persona** | è ciò che l'operatore riconosce, cerca e sa dire al telefono |

Una lista porta tutte e due: la chiave per il pulsante, il riferimento a video.

---

### Il ripiego a tre livelli, e perché l'ultimo non è una resa

La scala sta in `vendite.fn_get_gruppo_fatturabile_riferimento`, che dà anche tipo, anno, serie e progressivo a chi deve **ordinare**.
Questa funzione ne restituisce il solo testo.

1. Il **numero del documento**.
2. Il **codice della commessa**: per gli oneri, che un documento non ce l'hanno per progetto, e per un documento senza numero, come un
   consumo.
3. La **chiave com'è**. ⭐ Mostrare la chiave è meglio di una cella vuota, e per questo una chiave che non si risolve non è un errore.

---

### ⭐ La commessa del contesto vince su quella aperta

Per un documento senza numero, «in quale commessa aperta sta» e «di quale commessa era in quel lotto» sono due domande diverse. La prima
dice dove il documento si riusa **oggi**: a commessa chiusa non risponde, e se il documento è rientrato altrove dà la commessa nuova. Chi
legge le segnalazioni di un lotto fa la seconda, e la risposta la conosce la segnalazione: il chiamante passa quella commessa, e vince.

---

### ⚠️ Chiave assente, riferimento assente

Una segnalazione senza chiave riguarda il **giro**, non un documento: una configurazione mancante, un emittente non risolto. Inventare
un'etichetta direbbe una cosa falsa. La cella vuota è l'informazione.

---

### Non risale alle righe di commessa

La chiave su una segnalazione è un **fatto storico**. Quel lavoro può essere già fatturato, annullato o uscito dal giro: cercandolo fra
le righe, il riferimento si svuoterebbe proprio dopo, quando la segnalazione si legge.

---

### ⚠️ La seconda scrittura, dichiarata

`vendite.vw_dash_competenza_gruppi` fa la stessa scala e **non** chiama questa funzione: la vista risolve già il documento per il suo id,
e passare dalla chiave vorrebbe dire risolverlo due volte per riga. Che le due dicano la stessa cosa lo prova un test. Prova che oggi
coincidono, non che non possano divergere.

---

### ⚠️ Che cosa oggi non copre

* **Una chiave di oneri con un numero fuori misura solleva un errore.** La funzione è pensata per una lista, e una chiave storta
  dovrebbe dare il ripiego. Per quasi tutte è così, ma una chiave `MAN:` con più cifre di quante ne tiene un identificativo rompe la
  lettura (CO-12).

---

### Test

* `db/pgtap/vendite/test-riferimento-gruppo-fatturabile-v1.sql` — la scala, e l'accordo con la vista dei gruppi.

---

### Note di migrazione

* 2026-09-08 — nasce la funzione: la scheda delle critiche del lotto mostrava la chiave al posto del documento
  (brief-db-uscita-documento-dal-giro).
* 2026-11-08 — arriva la commessa del contesto (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
