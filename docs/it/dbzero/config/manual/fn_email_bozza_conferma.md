## 📘 Documentazione Concettuale – Funzione `config.fn_email_bozza_conferma`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la bozza che si conferma
> * [config.email_log](/dbzero/config/tabelle/email_log) — il tentativo che nasce
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — gli allegati copiati sul tentativo
>
> Approfondimento viste:
>
> * [config.vw_email_in_coda](/dbzero/config/views/vw_email_in_coda) — la coda, in cui il tentativo entra dopo il tempo riservato
>
> Approfondimento funzioni:
>
> * [config.fn_resolve_email_account](/dbzero/config/funzioni/fn_resolve_email_account) — l'account da cui la mail parte
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la bozza e i suoi verbi

---

### 🎯 Scopo Principale

Conferma una bozza: da quel momento la mail è un tentativo d'invio sul registro, col testo e gli allegati che la
bozza ha in quell'istante. Risponde la riga del registro appena nata, che l'applicazione spedisce.

---

### Tutto in un passo solo

La conferma fa nascere insieme, o niente:

* la riga del registro, in attesa, col testo, i destinatari, l'ambito, l'azienda e la controparte della bozza, e
  con l'indirizzo a cui rispondere (`rispondi_a`) se è una mail d'azienda;
* la copia degli allegati della bozza sulla riga del registro;
* la bozza confermata, che punta a quel tentativo.

Non esiste un momento in cui il registro ha una mail senza i suoi allegati, o una bozza confermata senza tentativo.

---

### Che cosa pretende

* il permesso `invia_email`, e una bozza in `DRAFT` che chi chiama vede;
* un destinatario: la bozza può nascere senza, ma non si conferma senza;
* un account acceso da cui spedire, scelto **ora** per il reparto della mail, col ripiego su quello di sistema. Un
  account scelto quando la bozza è nata potrebbe essere stato spento nel frattempo.

---

### ⭐ Il tempo riservato

Il tentativo nasce col prossimo tentativo spostato in avanti di `email_invio_attesa_minuti`. In quel tempo il
processo d'invio non lo prende: lo sta spedendo l'applicazione, per conto dell'operatore che ha confermato. Senza,
i due potrebbero spedire la stessa mail. Se l'applicazione non registra un esito, alla scadenza il tentativo entra in
coda e lo prende il processo: una mail confermata non resta ferma.

Il parametro si legge per l'azienda della mail.

---

### Riconfermare dopo un fallimento

Una bozza tornata `DRAFT` dopo un tentativo fallito si conferma di nuovo: nasce un **altro** tentativo, con gli
allegati che la bozza ha adesso. Il tentativo precedente resta sul registro coi suoi.

---

### Codici errore

* `E_EMAIL_BOZZA_NOT_FOUND`, `E_EMAIL_NON_BOZZA` — la bozza non c'è, non si vede o non è più in `DRAFT`.
* `E_EMAIL_BOZZA_SENZA_DESTINATARIO` — manca il destinatario.
* `E_EMAIL_ACCOUNT_NON_CONFIGURATO` — nessun account acceso.
* `E_CONFIG_MANCANTE` — il parametro del tempo riservato non è configurato.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — la conferma: il destinatario, la riga del registro, la copia
  degli allegati, il tempo riservato e la coda.

---

{% include-markdown "signature-core.md" %}
