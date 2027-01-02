## 📘 Documentazione Concettuale – Funzione `vendite.fn_log_lotto_esito_fatture`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — le segnalazioni da cui parte
> * [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — il giornale del lotto, dove scrive
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_segnalazioni_summary](/dbzero/vendite/views/vw_lotti_segnalazioni_summary) — il verdetto «fermo», che conta la riga scritta
>
> Approfondimento funzioni:
>
> * [vendite.fn_log_pipeline_fase](/dbzero/vendite/funzioni/fn_log_pipeline_fase) — la scrittura della riga
>
> Guide:
>
> * [Messaggi di errore e generazione log](/guide/Messaggi-di-Errore-e-Generazione-Log) — a quale registro si scrive

---

### 🎯 Scopo Principale

Scrive nel giornale di un lotto una riga che riassume come stanno le sue fatture: la fase «Esito fatture lotto», col
livello della segnalazione più grave.

La chiama il runner della pipeline.

---

### Il livello

| Le segnalazioni vive delle fatture del lotto | Livello della riga |
| --- | --- |
| almeno una critica | `C` |
| nessuna critica, almeno un avviso | `W` |
| nessuna | `I` |

Le segnalazioni ritirate non contano.

---

### ⚠️ È una fotografia, e una critica ferma il giro

La riga non nomina nessun documento: per il verdetto è una critica **del giro**, e una critica del giro ferma il lotto
senza che ci sia niente da togliere.

Fotografa il momento in cui nasce. Quando la critica della fattura si risolve, la riga **resta**: non si aggiorna e non
si ritira da sé.

---

### ⚠️ Che cosa oggi non copre

* **La critica la ritira solo il backend.** Lo fa all'inizio del rilancio, riconoscendola dalla provenienza scritta nel
  `meta`. Chi chiama la funzione fuori dal runner lascia un lotto fermo che a video non si scioglie (LF-6).
* **La stessa critica pesa due volte sui conteggi**: una nel canale delle fatture, da cui viene, e una in quello del
  lotto (LF-6).
* **Un avviso non lo ritira nessuno.** Il ritiro del backend riguarda le sole critiche: le righe di livello `W` dei giri
  passati restano vive nei conteggi, anche ad avvisi risolti.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto non indicato o non positivo.
* `E_VALORE_MANCANTE` — dal giornale, se il lotto non esiste o chi chiama non lo vede.

---

{% include-markdown "signature-core.md" %}
