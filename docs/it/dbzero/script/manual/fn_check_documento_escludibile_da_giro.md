## 📘 Documentazione Concettuale – Funzione `script.fn_check_documento_escludibile_da_giro`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — l'esito di ogni documento nel giro, su cui si fanno i motivi 2-4
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_fase](/dbzero/vendite/views/vw_lotti_fase) — la fase del lotto, già letta come pre-fiscale o no (motivo 1)
> * [vendite.vw_lotti_gruppi_azioni](/dbzero/vendite/views/vw_lotti_gruppi_azioni) — le azioni di riga dei documenti del lotto: ne espone il primo motivo
> * [vendite.vw_documenti_trattenuti_da_lotto](/dbzero/vendite/views/vw_documenti_trattenuti_da_lotto) — «trattenuto» si legge con lo stesso flag
>
> Approfondimento funzioni:
>
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — il verbo che la chiama e rifiuta col primo motivo
> * [script.fn_gruppi_trascinati_da_uscita](/dbzero/script/funzioni/fn_gruppi_trascinati_da_uscita) — chi viene via insieme al documento
> * [script.fn_check_fattura_eliminabile_da_lotto](/dbzero/script/funzioni/fn_check_fattura_eliminabile_da_lotto) — la sorella sulla singola fattura, con lo stesso motivo 1
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — chi può uscire da un lotto, e la porta del reset

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di togliere un documento dal giro di fatturazione; se il documento si può togliere,
risponde con un elenco vuoto.

Il documento è il gruppo fatturabile, identificato dalla sua chiave nel lotto. La stessa risposta serve a due lettori:
la vista delle azioni di riga dei documenti del lotto, che ne espone il primo motivo e spegne il pulsante con la sua
frase, e il verbo dell'uscita, che rifiuta col primo motivo. Così il pulsante spento e il rifiuto non possono
divergere. La funzione non scrive e non solleva errori di dominio.

---

### I motivi, in ordine

| Ordine | `reason` | Codice | Quando |
| --- | --- | --- | --- |
| 1 | `STATO_LOTTO_NON_PRE_FISCALE` | `E_LOTTO_NON_PRE_FISCALE` | il giro è oltre il pre-fiscale: lì non si toglie più niente |
| 2 | `SENZA_ESITO` | `E_LOTTO_DOC_SENZA_ESITO` | il documento non risulta lavorato da questo lotto, di solito un elenco a video invecchiato |
| 3 | `GIA_USCITO` | `E_LOTTO_DOC_GIA_USCITO` | il documento è già stato tolto: un doppio clic, o due operatori sulla stessa lista |
| 4 | `DOCUMENTO_NON_IN_ERRORE` | `E_LOTTO_DOC_NON_IN_ERRORE` | il documento non ha fallito: dal giro escono solo i documenti in errore |

Ogni motivo porta i `valori` della frase: lo stato del lotto per il primo, la chiave del documento (e il suo esito, nel
quarto) per gli altri. Il verbo solleva il primo motivo con l'helper comune.

⚠️ **L'ordine è il contratto**, perché chi rifiuta solleva il primo. Il motivo 2 precede gli altri due per costruzione:
senza la riga di esito non si può parlare del suo stato. Il motivo 3 precede il 4, e la precedenza è portante: un
documento già uscito è anche «non in errore», e senza quest'ordine si solleverebbe la frase sbagliata.

---

### Il confine «pre-fiscale» è lo stesso flag di «trattenuto»

Il motivo 1 legge il derivato `pre_fiscale` di `vendite.vw_lotti_fase`, che viene dal flag `congela_fiscale` del
vocabolario degli stati, mai da un elenco scritto a mano. È fail-closed: se lo stato del lotto non è risolvibile, il
documento non si tocca.

È lo stesso flag con cui `vendite.vw_documenti_trattenuti_da_lotto` dice che un documento è trattenuto da un lotto:
trattenuto vuol dire «si può ancora uscire». Se fossero due flag diversi, un documento potrebbe risultare trattenuto
senza più una via d'uscita.

Il motivo 1 riusa codice e `reason_key` della sorella sulla singola fattura: stessa condizione, un codice solo.

---

### ⛔ La bozza condivisa non è un motivo

Togliere un documento può trascinarne altri, quelli che condividono la sua bozza di fattura. È una conseguenza, non un
divieto: quanti sono lo dice `script.fn_gruppi_trascinati_da_uscita`, e la conferma a video lo dichiara prima che
l'operatore prema.

---

### ⚠️ Che cosa oggi non copre

* La frase a catalogo di `E_LOTTO_NON_PRE_FISCALE` è scritta per la sorella che toglie una fattura («non si possono più
  togliere fatture», e la causa spiega che togliere una fattura vuol dire cancellarla): quando il codice lo solleva
  l'uscita di un documento dal giro, l'operatore legge un messaggio che parla di fatture invece del documento che sta
  togliendo.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto assente o non positivo, oppure chiave del documento vuota.
* `E_LOTTO_NON_TROVATO` — il lotto non esiste o non è visibile.
* `E_LOTTO_NON_PRE_FISCALE`, `E_LOTTO_DOC_SENZA_ESITO`, `E_LOTTO_DOC_GIA_USCITO`, `E_LOTTO_DOC_NON_IN_ERRORE` — non li
  solleva: sono i codici che porta nei motivi.

---

### Test

* `test-uscita-documento-dal-giro-v1.sql` — i quattro motivi, il loro ordine e l'uscita.
* `test-vw-lotti-fase-v1.sql` — il confine letto dalla fase del lotto.
* `test-azioni-riga-registro-v1.sql` — l'azione di riga che espone il primo motivo.

---

### Note di migrazione

* 2026-09-08 — nasce con l'uscita di un documento dal giro di fatturazione.
* 2026-09-09 — i motivi portano i `valori`: prima il verbo passava la chiave del documento anche al motivo 1, e a video
  usciva il documento al posto dello stato del lotto. Lo stesso giorno la fase del lotto passa a `vendite.vw_lotti_fase`.

---

{% include-markdown "signature-core.md" %}
