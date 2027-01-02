## 📘 Documentazione Concettuale – Vista `vendite.vw_segnalazioni_con_documento_ignoto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — le segnalazioni
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — i documenti che il lotto conosce
>
> Approfondimento funzioni:
>
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — l'uscita, che qui non è possibile
> * [vendite.fn_segna_esito_gruppo_lotto](/dbzero/vendite/funzioni/fn_segna_esito_gruppo_lotto) — chi scrive l'esito, e scarta il documento fuori perimetro
> * [vendite.fn_log_pipeline_fase](/dbzero/vendite/funzioni/fn_log_pipeline_fase) — chi scrive la segnalazione, e non controlla il documento

---

### 🎯 Scopo Principale

Elenca le segnalazioni vive di un lotto che nominano un documento che quel lotto non ha fra i suoi esiti.

⛔ **Deve restare vuota.**

---

### Perché una riga qui è un difetto vero

Una segnalazione che dichiara un proprietario sconosciuto ha **due conseguenze**, e nessuna delle due si nota da sola:

1. **Se è critica, non si potrà mai zittire.** Il modo per togliere di mezzo la critica di un documento è **togliere il
   documento dal giro**, ma senza un esito il verbo rifiuta (`E_LOTTO_DOC_SENZA_ESITO`): non c'è niente da togliere. La
   critica ferma il lotto, e nessuna azione sul documento la risolve.
2. **L'operatore legge un nome che non esiste.** Nella scheda delle segnalazioni compare un documento che nell'elenco
   dei documenti del lotto non c'è.

E dice una terza cosa a chi ci mette le mani: **chi ha scritto la segnalazione ha dichiarato il proprietario sbagliato**,
o l'esito di quel documento non è stato scritto.

---

### Il caso è raggiungibile

Chi scrive le segnalazioni dichiara il documento, e la scrittura non verifica che esista: un log non deve poter fallire.
La scrittura dell'esito invece scarta un documento fuori dal perimetro del lotto. Le due insieme producono proprio questo:
la segnalazione c'è, l'esito no.

---

### Che cosa non entra, e perché

* **Le segnalazioni senza documento.** Sono *del giro* (un emittente non risolto, una configurazione mancante), ed è
  legittimo che sia così. Metterle qui farebbe accusare come difetto la metà sana del vocabolario.
* **Le segnalazioni ritirate.** Non bloccano niente e non si leggono più.

Entrano invece **tutti i livelli**, non solo le critiche, che sono le sole a fermare il lotto. La colonna `livello` le
distingue.

---

### ⚠️ Vuota può voler dire «nessuna che io veda»

La vista segue i permessi di chi legge: passa dal lotto, e il lotto è il perimetro. Letta da un canale senza contesto
operatore risponde zero righe, che **non** è la stessa cosa di «tutto a posto».

---

### ⚠️ Che cosa oggi non copre

* **Nessuno la guarda.** Non è nel registro dei presidi, e nessuna funzione, vista o schermata la legge: se si accende,
  non lo viene a sapere nessuno (LF-29).

---

### Test

* `db/pgtap/vendite/test-gruppo-key-segnalazioni-v1.sql` — si accende su una segnalazione che nomina un documento che il
  lotto non ha.

---

### Note di migrazione

* 2026-09-08 — prende il posto di un presidio pensato e mai scritto, «lotti fermi con tutte le critiche di documenti
  usciti», che non poteva accendersi: le critiche dei documenti usciti non contano, quindi il lotto non è fermo
  (brief-db-uscita-documento-dal-giro §5.6).

---

{% include-markdown "signature-core.md" %}
