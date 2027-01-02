## 📘 Documentazione Concettuale – Funzione `vendite.fn_reset_fondi_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura figlia di cui si disfano i fondi
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — l'atto
> * [vendite.fatture_fondi_fattura](/dbzero/vendite/tabelle/fatture_fondi_fattura) — il fondo applicato
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — il diario della fattura, dove scrive gli avvisi
>
> Approfondimento funzioni:
>
> * [vendite.fn_check_fondo_cancellabile](/dbzero/vendite/funzioni/fn_check_fondo_cancellabile) — il criterio
> * [vendite.fn_applica_cancellazione_fondo_fattura](/dbzero/vendite/funzioni/fn_applica_cancellazione_fondo_fattura) — la primitiva che cancella
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — il chiamante: lo svuotamento di una fattura
> * [vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura) — chi applica i fondi che qui si disfano
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il reset del lotto e i fondi che non tocca
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — i fondi fattura

---

### 🎯 Scopo Principale

Disfa i fondi applicati a una **fattura figlia** mentre la fattura si svuota: cancella gli atti che non
sono ancora diventati un fatto, con le loro righe, e lascia stare quelli bloccati, segnalandoli.

---

### ⭐ Si cancella solo ciò che non è stato eseguito

Un atto mai eseguito è una **proposta**, non un fatto, e una proposta si cancella. Il giro successivo ne
fa una nuova, letta sul residuo **di adesso** invece che sull'importo vecchio. Un atto `ESEGUITO` non si
tocca mai.

⚠️ **Due conseguenze.** La tabella degli atti non è storicizzata, quindi la cancellazione è definitiva. E
cancellare **riapre la rigenerazione**: a impedire al giro di rifare un fondo è la regola dell'«atto
unico», che guarda se un atto esiste in qualunque stato.

---

### ⛔ Non è una reazione ai pagamenti

È un'operazione **tecnica** sul ciclo di vita della figlia: nessun incasso la chiama, e nessun incasso deve
chiamarla.

Chi cerca «che cosa succede a un fondo se la sorgente viene pagata dopo» non lo trova qui. Se ne occupa il
ricalcolo della figlia, in
[vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura): il
fondo automatico di una figlia ancora lavorabile cade, gli altri restano. Un credito che ne nasca si
governa con le sistemazioni, in `pagamenti`.

---

### Chi la chiama, e in quali operazioni

È riservata al proprietario: l'applicazione non la può eseguire. La chiama
[`vendite.fn_svuota_fatture_by_ids`](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids), il nucleo comune a
tre operazioni:

* la **pulizia**: dopo, la fattura si cancella;
* il **recupero** del numero e la **correzione**: la testata resta, e i suoi importi tornano vuoti.

Il permesso e il perimetro li hanno già controllati i verbi. Per questo cancella con la primitiva e non col
verbo pubblico, che chiede `governa_fondo_fattura`.

Non ricalcola la figlia: lo fa il giro successivo, se la fattura resta.

---

### Il criterio e la cancellazione stanno altrove

```text
il CRITERIO  →  vendite.fn_check_fondo_cancellabile
l'AZIONE     →  vendite.fn_applica_cancellazione_fondo_fattura (la primitiva)
la REAZIONE  →  resta qui, ed è l'opposto di quella del gesto manuale
```

| Chi | Quando l'atto è bloccato |
| --- | --- |
| **questa funzione** | **segnala e prosegue**: è un giro tecnico su più atti |
| il gesto «cancella il fondo» (`fn_cancella_fondo_fattura`, con la primitiva) | **rifiuta e lo dice**: è il gesto di una persona su un atto |

Il criterio si legge una volta sola per atto. Ogni suo motivo ha una reazione scritta, anche quelli che in
questo percorso non si accendono: un motivo senza reazione sarebbe un atto saltato in silenzio.

---

### Che cosa fa, caso per caso

Guarda gli atti `ASSEGNATO` della figlia, del solo tipo `F_F_ADD_ACC`. Gli atti già eseguiti li segnala e basta.

| Che cosa trova | Che cosa fa | Avviso |
| --- | --- | --- |
| niente che blocchi | **cancella** l'atto e le sue righe | — |
| un atto **eseguito**, o con una riga già registrata | non lo tocca | `W_FONDO_ESEGUITO_NON_RESETTABILE` |
| una riga sotto una distinta **chiusa** | porta l'atto ad `ANNULLATO`, con la ragione in `motivo` | `W_FONDO_MINIMO_NON_RIPRISTINABILE` |
| una sistemazione che trattiene l'atto | lo salta: si disfa annullando quella | `W_FONDO_TRATTENUTO_DA_SISTEMAZIONE` |
| la figlia oltre la soglia fiscale | non lo tocca | `W_FONDO_FIGLIA_CONGELATA` |

⚠️ **I primi due avvisi non dicono la stessa cosa.** Il primo significa «il denaro è già stato registrato»;
il secondo «la distinta è stata chiusa **senza** che quel denaro fosse registrato».

⚠️ Il blocco della distinta chiusa guarda **anche le righe non attive**: una riga archiviata in una distinta
chiusa resta un fatto, e comunque impedirebbe di cancellare l'atto.

Il risultato conta gli atti **cancellati** e le righe applicate tolte. Gli atti bloccati non ci entrano: zero
è la risposta normale su una fattura i cui fondi sono già registrati.

---

### Che cosa si ferma prima di arrivare qui

* **Il recupero e la correzione** chiedono lo stesso criterio all'ingresso, e un fondo già contabilizzato li
  ferma con un codice loro (`E_RECUPERO_FONDO_CONTABILIZZATO`, `E_CORREZIONE_FONDO_CONTABILIZZATO`).
* **Un riporto** ferma tutte e tre le operazioni, come legame della fattura: nella pulizia esce
  `E_FATTURE_LEGAMI_FERMANO`.
* **La figlia congelata** non si presenta: i controlli d'ingresso vogliono la fattura sotto la soglia.

---

### ⚠️ Che cosa oggi non copre

* **Nella pulizia un fondo bloccato non ferma con una frase.** Nessun controllo d'ingresso guarda i fondi già
  registrati o in una distinta chiusa. Il reset li salta, le righe del fondo continuano a puntare la fattura, e
  le chiavi esterne senza cascata rifiutano la sua cancellazione con un errore di vincolo (FO-4).
* **Un fondo già caduto ferma lo stesso la pulizia.** L'atto che il ricalcolo ha portato ad `ANNULLATO` tiene il riferimento alla figlia. Il reset
  guarda solo gli `ASSEGNATO` e non lo tocca, quindi la cancellazione della fattura si ferma sulla chiave esterna.
* **Gli avvisi non restano.** Si scrivono nel diario della fattura, che lo stesso svuotamento cancella poco
  dopo; se invece la cancellazione della fattura fallisce, tornano indietro con tutto il resto (FO-5).
* **Il caso della distinta chiusa annulla l'atto ma lascia la riga applicata** e la riga contabile: la figlia
  terrebbe un importo di un atto annullato. Il sync, nello stesso caso, toglie tutto insieme (FO-5).
* **Un fondo di un altro tipo non si vede.** Il filtro è sul tipo `F_F_ADD_ACC`, mentre generazione e
  applicazione accettano qualunque tipo: un atto assegnato di un altro tipo non si cancella e non si segnala
  (FO-3).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — la fattura manca o non è positiva.
* I codici della primitiva, se un atto cambia fra la lettura del criterio e la cancellazione.

---

### Test

* `db/pgtap/vendite/test-fondi-fattura.sql` — l'atto non eseguito si cancella con le sue righe; con la distinta
  chiusa l'atto va ad `ANNULLATO`, con la ragione sul dato e l'avviso nel diario.
* `db/pgtap/vendite/test-fondo-fattura-eseguito.sql` — un atto eseguito non si cancella, e l'avviso lo dice.
* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — l'applicazione non la esegue.

---

### Note di migrazione

* 2026-08-21 — l'atto non eseguito si cancella invece di tornare `DISPONIBILE`, e un atto
  eseguito non si tocca mai; la prima colonna del risultato si chiamava `updated_source`.
* 2026-08-31 — il criterio passa a `fn_check_fondo_cancellabile` e le tre cancellazioni a una sede
  unica (brief-db-fondo-fattura-ricalcolo-e-governo).
* 2026-11-25 — cancella con la primitiva `fn_applica_cancellazione_fondo_fattura` invece che col
  verbo pubblico, e diventa riservata al proprietario (brief-db-porte-aperte-dalla-sola-guc).

---

{% include-markdown "signature-core.md" %}
