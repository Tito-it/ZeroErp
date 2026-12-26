## 📘 Documentazione Concettuale – Funzione `script.fn_pgtap_set_contesto_operatore`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [dbops.fn_pgtap_crea_emittente_operatore](/dbzero/dbops/funzioni/fn_pgtap_crea_emittente_operatore) — costruisce azienda e operatore quando non ce n'è nessuno
> * [script.fn_pgtap_emittente_operatore](/dbzero/script/funzioni/fn_pgtap_emittente_operatore) — l'azienda dell'operatore, dopo aver aperto il contesto
> * [script.fn_pgtap_emittente_sr_operatore](/dbzero/script/funzioni/fn_pgtap_emittente_sr_operatore) — la stessa azienda per soggetto ruolo
>
> Guide:
>
> * [Come si scrive un test pgTAP](/guide/pgtap-come-si-scrive-un-test) — il preambolo e «il mondo si costruisce»

---

### 🎯 Scopo Principale

Dà alla sessione di test lo stesso contesto che il backend imposta per un operatore: la veste `OPERATORE` e l'utente
corrente, le due impostazioni di sessione che le policy leggono. Restituisce l'utente scelto, così il test può stamparlo
quando qualcosa non torna.

---

### 🔴 È la riga più importante del preambolo pgTAP

La sua assenza non produce un errore: produce un test **verde per sottrazione**. Senza veste dichiarata le policy sono
chiuse, le letture della fixture trovano zero righe, e le asserzioni finiscono nei rami saltati, che non verificano
niente.

Le due impostazioni valgono per **la sessione**, non per la transazione: i file pgTAP aprono e annullano transazioni, e
un contesto transazionale sparirebbe al primo annullamento.

⚠️ Un test che ha bisogno di una veste **diversa** (per esempio `CLIENTE_PORTALE`) chiama comunque prima questa, perché
la fixture deve *vedere* per costruire, e cambia veste solo dopo.

⚠️ Svuotare l'utente corrente **non** è un modo per provare la chiusura delle policy: il cancello vero è la veste.

---

### Quale operatore sceglie

* **Con l'argomento**, l'utente passato. Un test che verifica il perimetro di un utente preciso lo passa.
* **Senza argomento**, il primo operatore (per id) che ha un'azienda assegnata e un'identità `OPERATORE` attiva, esclusi
  i super admin: per loro il controllo del perimetro esce subito con un sì, e il test non attraverserebbe le policy
  dell'operatore. Un operatore senza azienda non si sceglie: non è un operatore senza restrizioni, è una configurazione
  incompleta.
* **Su un database senza operatori** (ricostruito dai changelog: la CI, un'installazione nuova) costruisce azienda e
  operatore con `dbops.fn_pgtap_crea_emittente_operatore` e apre il contesto su quello. Il mondo si costruisce, non si
  cerca: un contesto vuoto farebbe morire il file più avanti, su un errore che non c'entra.

⚠️ L'operatore costruito è un utente **tecnico**: per le policy e i guard è un operatore a tutti gli effetti, ma un test
il cui soggetto è l'operatore *umano* (la qualifica tecnica, i profili) costruisce il suo caso e lo passa come argomento.
E un test che ha bisogno degli **id** del mondo (l'emittente, il soggetto ruolo, due aziende) chiama il costruttore da
sé, prima di questa riga, come dice la guida.

---

### ⛔ Quando costruisce, i vincoli differiti tornano immediati

Il costruttore chiude la finestra dei vincoli differiti della propria sequenza di scritture, e la chiusura vale per tutta
la transazione: PostgreSQL non permette di leggere il modo corrente né di ripristinarlo. Con l'argomento, o dove un
operatore esiste, la funzione **non tocca i vincoli**.

Il contratto è quindi asimmetrico per costruzione, e la conseguenza per i file è una: **dopo questa riga non si conta
sulla finestra differita di default**. Un file che ne ha bisogno la riapre subito dopo il contesto. Senza, è verde sul
database di sviluppo, dove un operatore c'è, e rosso sul database da zero.

Chiudere i vincoli in ogni ramo «per omogeneità» sarebbe peggio: un setter di contesto chiuderebbe i vincoli pendenti
nei panni del nuovo attore, cioè sotto altre policy.

---

### Note di migrazione

* 2026-09-20 — senza argomento, su un database senza operatori costruisce azienda e operatore invece di lasciare il
  contesto vuoto.
* 2026-09-21 — dichiarato il comportamento sui vincoli differiti, dopo un rosso della CI su un file che contava sulla
  finestra differita dopo il contesto.

---

{% include-markdown "it/dbzero/dbops/_fixture-pgtap.md" %}

---

{% include-markdown "signature-core.md" %}
