## 📘 Documentazione Concettuale – Funzione `shop.fn_invio_lavoro`

> **Ultimo aggiornamento**: 1 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [shop.carrelli](/dbzero/shop/tabelle/carrelli) — porta lo stato della conferma per mail
> * [shop.carrelli_righe](/dbzero/shop/tabelle/carrelli_righe) — porta lo stato dell'avviso di una risposta al prezzo
> * [shop.fatture_mail_richieste](/dbzero/shop/tabelle/fatture_mail_richieste) — porta lo stato della fattura chiesta per mail
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — il registro delle mail, dove sta l'esito della posta
> * [dbops.processi](/dbzero/dbops/tabelle/processi) — la voce `invia_conferme_negozio`
> * [dbops.processi_identita](/dbzero/dbops/tabelle/processi_identita) — l'utente tecnico del processo, uno per azienda
> * [config.parameters](/dbzero/config/tabelle/parameters) — il parametro `SHOP_INVIO_MAX_TENTATIVI`
>
> Approfondimento viste:
>
> * [shop.vw_ordini_conferma_mail_azioni](/dbzero/shop/views/vw_ordini_conferma_mail_azioni) — la conferma per mail, per l'operatore
> * [shop.vw_richieste_prezzo_azioni](/dbzero/shop/views/vw_richieste_prezzo_azioni) — l'avviso, per l'operatore
>
> Approfondimento funzioni:
>
> * [shop.fn_invio_bozza](/dbzero/shop/funzioni/fn_invio_bozza) — lega la bozza alla riga di lavoro, prima di confermarla
> * [shop.fn_invio_partito](/dbzero/shop/funzioni/fn_invio_partito) — la mail è partita
> * [shop.fn_invio_fallito](/dbzero/shop/funzioni/fn_invio_fallito) — un tentativo non è riuscito
> * [shop.fn_stato_invio](/dbzero/shop/funzioni/fn_stato_invio) — lo stato che si mostra
> * [shop.fn_guard_processo_invio](/dbzero/shop/funzioni/fn_guard_processo_invio) — la porta: solo il processo
> * [shop.fn_conferma_mail_riparti](/dbzero/shop/funzioni/fn_conferma_mail_riparti) — l'operatore fa ripartire la conferma
> * [shop.fn_avviso_prezzo_riparti](/dbzero/shop/funzioni/fn_avviso_prezzo_riparti) — l'operatore fa ripartire l'avviso
> * [shop.fn_fattura_chiedi_mail](/dbzero/shop/funzioni/fn_fattura_chiedi_mail) — il cliente chiede una fattura per mail
> * [script.fn_scope_identita_processo](/dbzero/script/funzioni/fn_scope_identita_processo) — riconosce l'identità viva del processo
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — la conferma per mail e l'avviso del prezzo
> * [Gestione mail](/guide/gestione-mail) — la bozza e il registro delle mail
> * [Processi automatici: classe e identità](/guide/processi-automatici-classe-e-identita) — che cos'è l'identità di un processo

---

### 🎯 Scopo Principale

`shop.fn_invio_lavoro` rende al processo `invia_conferme_negozio` il suo **lavoro**: le mail del negozio ancora da
mandare, le più vecchie prima.

Le mail sono di tre tipi: la **conferma** di un ordine nato da un carrello, l'**avviso** al cliente che la sua
richiesta di prezzo ha avuto una risposta o un rifiuto, e la **fattura** che il cliente ha chiesto di ricevere.

---

### ⭐ Non c'è una coda: il lavoro è lo stato

Nessuno accoda niente. La conferma del carrello e la risposta dell'operatore lasciano scritto «da fare» sul carrello o
sulla riga, la richiesta del cliente sulla sua riga di richiesta, e questa lettura trova ciò che è rimasto in quello
stato. Un giro che si ferma a metà non perde lavoro: al
giro dopo le stesse righe sono ancora lì.

L'ordine è confermato comunque. La mail viene dopo, e il suo fallimento non tocca l'ordine.

---

### Il ciclo di una mail

```text
da fare ──► bozza creata e legata alla riga ──► bozza confermata ──► in invio
   ▲                                                                    │
   │ un operatore fa ripartire                                          ▼
fallita ◄── troppi tentativi non riusciti          la posta: spedita, oppure fallita
```

1. Il processo legge il lavoro, prepara la stampa e crea la bozza della mail.
2. **Prima** di confermarla la lega alla riga di lavoro. Se il giro si ferma qui, il giro dopo ritrova la bozza e
   riparte da quella: il cliente riceve una mail sola.
3. Conferma la bozza e segna la mail come partita. Da qui in poi la riga non è più lavoro.
4. Se un passo non riesce, segna il tentativo con l'errore. La riga resta da fare finché i tentativi sono meno del
   numero che l'azienda ha configurato; raggiunto quel numero diventa fallita ed esce dal lavoro.

Una mail fallita la fa ripartire un operatore: torna da fare, coi tentativi a zero e senza bozza.

⭐ **La fattura fa eccezione in due punti.** Al passo 1 il processo **non prepara la stampa**: il lavoro gli dà già
quella da allegare, la stessa che il cliente scaricherebbe. E una richiesta fallita non riparte: il cliente ne fa
una nuova.

---

### Il processo non spedisce, e i verbi non gli credono

Il processo conferma la bozza; a spedirla è la posta dell'applicazione, come per ogni altra mail. Per segnare una mail
come partita la bozza deve essere confermata davvero, deve averla creata lo stesso utente tecnico e deve essere della
stessa azienda: il verbo lo verifica invece di fidarsi di chi chiama.

---

### Due stati, messi insieme per chi guarda

Carrello e riga sanno ciò che sa il processo: da fare, in invio, fallita. Che la mail sia poi arrivata lo sa la posta.
`shop.fn_stato_invio` unisce i due e rende lo stato da mostrare: da fare, in invio, spedita, fallita. «Fallita» copre le
due cause, il processo che si è arreso e la posta che non ha consegnato, e la ripartenza vale per entrambe.

---

### Che cosa trova il processo in ogni riga

Il tipo, l'azienda, il cliente e il suo indirizzo di posta, la bozza di un giro precedente se c'è, e i
tentativi fatti. Per la conferma anche l'ordine e il suo numero; per l'avviso l'esito con articolo, quantità, prezzo e
scadenza, oppure il motivo del rifiuto; per la fattura la fattura, il suo numero e la stampa da allegare.

⚠️ Una fattura la cui stampa non può più uscire arriva **senza stampa**: è un tentativo non riuscito come gli altri.

L'indirizzo è quello del primo contatto **predefinito che ha una mail**, cercato sulla fornitura, poi sul ruolo di cliente, poi
sul soggetto: la regola è di `script.fn_contatto_predefinito_con_email`, la stessa che dà l'indirizzo dell'azienda. Un predefinito senza mail non ferma la ricerca, perché qui nessuno vedrebbe il campo vuoto. Un contatto non
predefinito non si sceglie mai.

⚠️ Un cliente senza un indirizzo di posta esce col destinatario vuoto: è un tentativo non riuscito come gli altri, e
dopo il numero previsto la mail risulta fallita.

L'avviso riguarda le sole righe di carrelli ancora aperti: su un carrello già confermato non c'è più niente da
ordinare.

---

### Solo il processo, e solo per la sua azienda

La lettura e i tre verbi dell'esito rispondono solo all'utente tecnico del processo, e solo per le aziende del suo
perimetro. Un operatore, o l'utente tecnico di un altro processo, non passa.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi chiama non è il processo.
* `E_VALIDAZIONE` — un tipo che non è conferma, avviso né fattura; l'errore di un tentativo lasciato vuoto.
* `E_SHOP_INVIO_NON_TROVATO` — la riga di lavoro non c'è, o è di un'altra azienda.
* `E_SHOP_INVIO_NON_DA_FARE` — la riga non è più da fare: è già partita, o è fallita.
* `E_SHOP_INVIO_BOZZA_NON_VALIDA` — la bozza non c'è, non è di chi chiama, o non è nello stato che il passo richiede.
* `E_CONFIG_MANCANTE` — manca il parametro dei tentativi.
* `E_SHOP_CONFERMA_NON_FALLITA`, `E_SHOP_AVVISO_NON_FALLITO` — la ripartenza di una mail che non è fallita.

---

### Test

* `db/pgtap/shop/test-negozio-invio-mail-v1.sql` — chi legge il lavoro, gli argomenti, la bozza creata dal processo senza il permesso dell'operatore, il
  legame con la riga, la partenza una volta sola, l'esito della posta, i tentativi fino al numero configurato, la
  ripartenza di avviso e conferma.
* `db/pgtap/shop/test-area-clienti-fattura-mail-v1.sql` — il lavoro di tipo fattura: la stampa da allegare, la bozza,
  il tentativo fallito, la partenza, la stampa che non esce più.
* `db/pgtap/shop/test-negozio-postura-v1.sql` — le funzioni interne non sono eseguibili dall'applicazione.

---

### Note di migrazione

* 2026-12-29 — nasce col negozio dell'area clienti.
* 2027-01-01 — il terzo tipo di lavoro, la fattura chiesta dal cliente: tre colonne in coda.

---

{% include-markdown "signature-core.md" %}
