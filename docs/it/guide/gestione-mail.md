# Guida – Gestione Mail

> **Ultimo aggiornamento**: 1 gennaio 2027
>
> Destinatari: amministratori di sistema, sviluppatori backend, analisti funzionali
>
> Vedi anche
>
> * [Guida Risorse Umane e Accessi](/guide/risorse-umane-e-accessi)
> * [Guida Gestione Pratiche](/guide/gestione-pratiche)
> * [Guida Documenti e Stampe](/guide/documenti-e-stampe) — il documento stampato che una mail allega
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — da dove viene la controparte di un documento
> * [Negozio dell'area clienti](/guide/negozio-area-clienti) — le mail che il negozio manda al cliente da solo
> * [Configurare il sistema senza perdere le modifiche agli aggiornamenti](/guide/configurazione-iniziale-e-aggiornamenti) — perché account e template modificati restano come li hai lasciati
> * [API Email (doc backend)](/backend/core/manual/api_email)
> * [API Invito Operatore](/backend/core/manual/api_invito_operatore)
> * [API Reset Password](/backend/core/manual/api_password_reset)

---

## Introduzione

Zero ERP integra un sistema di invio email pensato per coprire le esigenze operative
di un ERP in produzione, senza diventare un client di posta. L'email e' un **canale di uscita**:
il sistema compone, invia e traccia le comunicazioni, ma non riceve email ne' gestisce
caselle di posta in ingresso.

Ogni reparto (unita' organizzativa) puo' avere il proprio account SMTP e i propri template
personalizzati. Il sistema risolve automaticamente quale account e quale template usare
in base al contesto, con fallback sull'account di sistema.

**Cosa troverai in questa guida:**

* Come funziona il modello email (account, template, outbox, log)
* Come si spedisce un documento stampato, e a chi
* Chi vede una mail, e chi può spedirne
* Come configurare un account SMTP per reparto o per il sistema
* Come personalizzare i template email (variabili, override per reparto/tipo pratica)
* La modalita' console per sviluppo (senza SMTP reale)
* I confini architetturali: cosa il sistema fa e cosa no
* Come configurare Gmail per test reali

---

## Tabelle coinvolte

* [config.email_account](/dbzero/config/tabelle/email_account) — account SMTP per reparto
* [config.email_template](/dbzero/config/tabelle/email_template) — template parametrizzabili
* [config.email_log](/dbzero/config/tabelle/email_log) — log immutabile di ogni invio
* [config.email_outbox](/dbzero/config/tabelle/email_outbox) — bozze editabili prima dell'invio
* [I lavori automatici: che natura hanno e per conto di chi girano](/guide/processi-automatici-classe-e-identita) — `send_pending_emails` è un lavoro **di dominio**: gira per conto di un'azienda, non in incognito
* [config.email_allegato](/dbzero/config/tabelle/email_allegato) — allegati per outbox e log
* `config.email_formati_ammessi` — i formati di file che una mail può allegare
* [config.vw_email_in_coda](/dbzero/config/views/vw_email_in_coda) — che cosa è in coda, in una sede sola
* [config.unita_organizzative](/dbzero/config/tabelle/unita_organizzative) — reparti

Funzioni:

* `config.fn_resolve_email_account(uo_id)` — risolve account SMTP con fallback
* `config.fn_resolve_email_template(codice, uo_id, tipo_prest_id, lingua, tipo_documento)` — sceglie il testo, vedi [Come si sceglie il testo](#come-si-sceglie-il-testo)
* [script.fn_scope_email_ambito](/dbzero/script/funzioni/fn_scope_email_ambito) — chi vede una mail
* i verbi della bozza e dell'esito, vedi [La bozza passa dai verbi del database](#la-bozza-passa-dai-verbi-del-database)

---

## Come funziona

### Il flusso di invio

```
1. Qualcosa nel sistema chiede di inviare un'email
   (invito operatore, reset password, notifica pratica, comunicazione manuale)
   |
2. EmailDispatchService risolve l'account SMTP:
   → cerca account del reparto dell'operatore
   → se non trovato, usa account SISTEMA (fallback)
   |
3. Risolve il template email:
   → cerca template per reparto + tipo pratica + lingua
   → fallback progressivo fino al template di sistema in italiano
   |
4. Renderizza oggetto e corpo sostituendo le variabili {{...}}
   |
5. Crea record in email_log con stato PENDING
   (invio diretto: solo mail di SISTEMA; una mail d'azienda nasce dalla
   conferma della bozza, config.fn_email_bozza_conferma)
   |
6. Invia via SMTP (o logga in console se in modalita' sviluppo):
   EmailDispatchService.spedisci_riga_registro, la stessa sede per la
   conferma dell'operatore e per il command della coda
   |
7. Aggiorna stato: **SENT** (spedita), **FAILED** (non spedita) o **SIMULATA**
   (mostrata a video invece che spedita — modalita' console, dal 2026-09-11)
```

### Invio diretto vs bozza (outbox)

Il sistema supporta tre modalita':

**Invio diretto** — usato per email automatiche (inviti, reset, notifiche SLA):

* `EmailDispatchService.send_email()` → risolve, renderizza, invia in un passo
* L'operatore non vede la bozza, l'email parte automaticamente
* Sono tutte mail di sistema (`ambito` `SISTEMA`): una mail d'azienda passa sempre da una bozza

**Bozza editabile** — usato per comunicazioni manuali (da pratica, da reparto):

* `EmailOutboxService.prepare_draft()` → crea bozza con corpo pre-compilato; dalla stampa di un
  documento `EmailOutboxService.da_documento()` (vedi [La mail di un documento stampato](#la-mail-di-un-documento-stampato))
* L'operatore puo' modificare oggetto, corpo, destinatari, allegati
* Alla conferma nasce la riga del registro, e la mail parte
* Se l'invio fallisce, il sistema riprova da solo e la bozza resta confermata. Finiti i tentativi,
  la bozza torna a DRAFT: l'operatore corregge e conferma di nuovo

**Bozza di un processo** — usato per le mail che il negozio dell'area clienti manda al cliente da solo: la
conferma di un ordine nato dal carrello, l'avviso che una richiesta di prezzo ha avuto una risposta o un
rifiuto, e la fattura che il cliente ha chiesto di ricevere.

* La mail e' d'azienda, quindi passa da una bozza come ogni altra: ma la bozza la prepara e la conferma un
  lavoro automatico, `invia_conferme_negozio`, con l'utente tecnico dell'azienda. Nessun operatore la rivede
* Il lavoro conferma e non spedisce: la spedizione, i tentativi della posta e l'esito sono quelli di ogni
  bozza confermata
* La bozza e' dell'**azienda** (ambito `AZIENDA`), non dell'utente tecnico che l'ha scritta: la vede chi
  lavora dentro quell'azienda, e chi risponde scrive all'azienda (vedi
  [La mail d'azienda e l'indirizzo a cui si risponde](#la-mail-dazienda-e-lindirizzo-a-cui-si-risponde)). A che
  punto e' lo si legge anche sull'ordine o sulla richiesta di prezzo: da fare, in invio, spedita, fallita
* Se l'azienda non ha un'email fra i contatti predefiniti la bozza non nasce: per il lavoro e' un tentativo
  non riuscito di quella mail, scritto accanto all'ordine, e le altre vanno avanti
* Una mail fallita non si corregge a mano: l'operatore la fa **ripartire** dal negozio, e il lavoro ne
  scrive una nuova. Quella vecchia resta nel registro. La fattura fa eccezione: la richiede di nuovo il
  cliente

Che cosa parte, quando, e dopo quanti tentativi il lavoro si ferma, lo descrive
[Negozio dell'area clienti](/guide/negozio-area-clienti).

### La bozza passa dai verbi del database

Una bozza si crea, si modifica, si conferma e si annulla con funzioni del database, una per
operazione. Ognuna controlla per prima cosa che chi la chiama abbia il permesso di spedire
(`invia_email`), e lavora sulle sole mail che quella persona vede.

Quattro di queste funzioni (creare una bozza, crearla da un documento stampato, allegare un documento
stampato, confermare) accettano anche chi non ha quel permesso ma **e'** il lavoro automatico delle mail del
negozio: un lavoro automatico non ha permessi, ha un'identita', e la porta la riconosce
([config.fn_email_guard_autore](/dbzero/config/funzioni/fn_email_guard_autore)). Le altre funzioni
(modificare, allegare un file caricato, togliere un allegato, annullare) chiedono il solo permesso: il lavoro
non le usa. L'utente tecnico di un altro lavoro automatico e' rifiutato come un operatore senza permesso.
Per questo l'autore di una bozza non e' sempre una persona col permesso di spedire.

| Operazione | Funzione | Che cosa garantisce |
| --- | --- | --- |
| Creare una bozza | `config.fn_email_bozza_crea` | La bozza nasce `DRAFT`, e l'autore è chi la crea |
| Creare la bozza di un documento stampato | `config.fn_email_bozza_da_documento` | Azienda, controparte, destinatario proposto e allegati vengono dal documento |
| Modificare | `config.fn_email_bozza_modifica` | Solo destinatario, copia, oggetto e corpo, e solo in `DRAFT` |
| Allegare un file caricato | `config.fn_email_bozza_allega_file` | Formato ammesso, numero e dimensione entro i limiti |
| Allegare un documento stampato | `config.fn_email_bozza_allega_documento` | Il file della stampa si cita, non si copia |
| Togliere un allegato | `config.fn_email_bozza_togli_allegato` | Rende il percorso del file da cancellare, se nessun'altra mail lo usa |
| Confermare | `config.fn_email_bozza_conferma` | Destinatario obbligatorio; nascono insieme la riga del registro e la copia degli allegati |
| Annullare | `config.fn_email_bozza_annulla` | La bozza resta, in stato `CANCELLED`; rende i file da cancellare |
| Registrare l'esito | `config.fn_email_chiudi_esito` | Scrive l'esito sul registro, chiude la bozza e annota il documento |

Una bozza può nascere **senza destinatario**: lo si scrive prima di confermare. Una mail
confermata, spedita o simulata ha sempre il suo destinatario.

### Il registro non si riscrive

Una riga di `email_log` è la prova di che cosa è stato spedito, a chi e con quale testo. Dopo la
nascita il database lascia cambiare solo le colonne dell'esito (stato, errore, tentativi, prossimo
tentativo, data d'invio, account) e il legame con la bozza quando manca. Tutto il resto è fermo.

* Una riga arrivata a un esito finale non cambia più: `SENT`, `SIMULATA`, e `FAILED` quando i
  tentativi sono finiti.
* Una riga del registro non si cancella.
* Una bozza che ha già un tentativo sul registro non si elimina: si annulla.
* Gli allegati di un tentativo sono storia anche loro. Quando i tentativi finiscono e la bozza
  torna `DRAFT`, l'operatore aggiunge e toglie allegati **della bozza**; quelli già partiti con il
  tentativo restano sul registro. La conferma successiva copia sul nuovo tentativo gli allegati
  che la bozza ha in quel momento.

### La controparte: di chi parla la mail

Bozza e registro hanno una **controparte** (`soggetto_ruolo_id`): il cliente o il fornitore di
cui la mail parla. Serve allo storico: dalla scheda di un cliente si ritrovano le mail che lo
riguardano, a chiunque siano state indirizzate. I destinatari restano liberi: la mail di una
fattura può andare al commercialista del cliente, e resta una mail di quel cliente.

Per la mail di un documento la controparte è quella del documento, e la scrive il database: non
è un campo che l'operatore compila. Una mail ha una sola controparte: a una mail si allegano solo
documenti della sua azienda e della sua controparte.

### La mail di un documento stampato

Da un documento già stampato si apre una bozza pronta:

1. il database controlla che il documento si possa spedire (qui sotto);
2. la bozza nasce con l'azienda e la controparte del documento;
3. il destinatario proposto è il contatto predefinito della controparte (per la mail che parte da sola la
   regola è un'altra, qui sotto);
4. si allegano tutti i file della stampa. L'allegato **cita** il file della stampa: non ne fa
   una copia, e il file di un documento citato da una mail non si cancella;
5. la bozza nasce del reparto di chi la crea, oppure personale se lo si sceglie o se chi la
   crea non ha un reparto. Finché resta una bozza l'autore può cambiarla.

**Di reparto o personale.** Una bozza di reparto la vedono e la correggono i colleghi; una
personale solo chi l'ha scritta (e il super admin, che vede tutte e due). Per questo la scelta è
**dell'autore**, e nemmeno il super admin la cambia al suo posto: un collega che passasse una bozza
a personale la toglierebbe a tutti gli altri. Cambiando la scelta cambia anche
la casella da cui la mail parte: quella del reparto, se il reparto ne ha una, altrimenti quella di
sistema. Chi non ha un reparto ha solo bozze personali. La regola sta nel database
(`config.fn_email_ambito_bozza`), la stessa quando la bozza nasce e quando si cambia.

Il testo della mail lo compone l'applicazione dal template `INVIO_DOCUMENTO`, risolto con la
sorgente del documento (vedi [Creare un override per tipo di documento](#creare-un-override-per-tipo-di-documento)):
tipo, numero e data del documento vengono dal catalogo delle sorgenti (`config.sorgenti.etichetta`,
`script.fn_sorgente_documento`), controparte e azienda dalla loro ragione sociale, l'operatore è
chi apre la bozza. La **data del documento** arriva al modello nel formato delle date di stampa
(giorno-mese-anno). ⚠️ Un tipo di documento che non ha una data la rende vuota: allora
`{{documento_data}}` resta scritto nella bozza, il drawer lo segnala, e l'operatore lo corregge
prima di inviare.

**Quando un documento non si può spedire.** La lista dei documenti stampati mostra l'azione
«Invia per email» con il suo motivo di blocco, letto da `documenti.vw_documenti_generati_azioni`:

| Motivo | Che cosa fare |
| --- | --- |
| Non si sta lavorando dentro una sola azienda | Scegliere l'azienda in alto |
| La stampa è superata: porta un dato che il documento non ha più, come un numero di fattura liberato | Stampare di nuovo il documento e spedire la stampa nuova |
| La stampa è di una fattura non ancora inviata allo SDI | Inviare la fattura allo SDI, poi riprovare |
| Il documento non ha un file | Rigenerare la stampa |

I motivi si leggono in quest'ordine, e se ne mostra uno. Il permesso `invia_email` non è un motivo: chi non lo ha
non vede l'azione.

I due motivi di mezzo riguardano la stampa, non chi guarda, e valgono **da ogni strada**: anche quando la stampa si
aggiunge come allegato a una bozza, e quando si conferma una bozza che la conteneva già. Una bozza aperta quando la
stampa era buona e confermata dopo non parte: si toglie l'allegato e si conferma di nuovo. La regola ha una sede sola
(`script.fn_motivo_stampa_non_spedibile`).

**A chi si propone di scrivere.** `config.fn_email_destinatari_proposti` elenca i contatti con
un indirizzo di posta ordinaria: prima quelli della controparte, col predefinito in testa, poi
quelli delle altre parti del documento (il vettore di una bolla, l'agente di un ordine). La PEC
non si propone.

**Quando la mail parte da sola.** La bozza che il processo delle mail dell'area clienti prepara e
conferma senza che nessuno la guardi non può contare su un operatore che riempie il campo vuoto. Il suo destinatario è
il primo contatto predefinito della controparte **che ha un indirizzo**, cercato sull'istanza del
conto, poi sul ruolo, poi sul soggetto ([Gestione dei contatti](gestione-dei-contatti.md)). È la
stessa regola con cui il processo del negozio legge a chi deve scrivere: la bozza e il lavoro dicono
lo stesso indirizzo.

**Che cosa resta sul documento.** Quando l'invio arriva a un esito finale, sulla storia del
documento stampato nasce un evento `INVIATO_EMAIL`: riuscito se la mail è partita, con un
avviso se è stata solo simulata, fallito se i tentativi sono finiti senza riuscire. Un tentativo
che verrà riprovato non lascia eventi.

### A video

**Il drawer di composizione** si apre da due punti: «Invia per email», nel menu di riga della
lista delle stampe, e la domanda «Vuoi inviarlo per email?» che segue un'emissione riuscita
(preventivo, offerta, contratto, ordine, bolla). La domanda la riceve solo chi può spedire e lavora
dentro un'azienda scelta; «Non ora» non cambia niente, la stampa si spedisce anche dopo. Il drawer
funziona anche sopra un documento in sola lettura: la mail non modifica il documento.

* all'apertura **nasce la bozza**, di reparto (la vedono i colleghi del reparto; chi non ha un
  reparto la riceve personale);
* **chi la vede**: la scelta fra «il reparto» e «solo io», accesa per chi ha scritto la bozza. Ogni
  scelta è scritta subito, e a video va l'ambito della bozza che torna: chi non ha un reparto e
  sceglie il reparto resta personale, e il drawer lo dice;
* **destinatari**: il campo «A» parte dal contatto predefinito; i proposti si usano come «A» o
  «CC» con un clic, e un indirizzo si può scrivere a mano (non entra nei contatti);
* **oggetto e testo** dal modello. Il testo si modifica **semplice**: paragrafi separati da una
  riga vuota, a capo dentro il paragrafo. All'invio partono le due forme, l'HTML riscritto dal
  testo: grassetti e link del modello non sopravvivono a una modifica. Un campo del modello
  rimasto `{{…}}` lo segnala un avviso;
* **allegati**: quelli della stampa ci sono già; se ne aggiungono dal disco o **dalle altre
  stampe dello stesso documento**, e si tolgono. PDF, immagini e testi si **vedono** senza
  scaricarli, qui e nel dettaglio di una mail inviata; gli altri formati si scaricano. Ogni aggiunta e rimozione è già scritta;
  formato, peso e numero li giudica il database, col suo messaggio;
* **Invia** scrive destinatari, oggetto e testo (se cambiati) e spedisce. L'esito si dice
  subito: partita, registrata e non spedita (ambiente che simula), oppure **in invio** se il
  primo tentativo non è riuscito e il sistema riprova da sé. Se invece i tentativi sono già
  finiti la mail **non è partita**: lo dice un errore, e il drawer resta aperto sulla bozza, da
  rimandare o da annullare;
* **uscire senza inviare annulla la bozza**, con conferma: una bozza lasciata non ha una
  schermata da cui riprenderla.

**Lo storico** si apre da tre punti, tutti sulla stessa lista del registro:

| Dove | Che cosa mostra |
| --- | --- |
| Dialog delle stampe di un documento, scheda «Email» | Le mail partite con una qualunque stampa di quel documento |
| Lista clienti, menu di riga «Email inviate» | Le mail mandate a quel cliente (la sua controparte) |
| Strumenti › Email | Le mail del proprio perimetro, con il filtro **«Solo le mie»** |

La colonna **«Allegati»** dice a colpo d'occhio se una mail ha allegati: una graffetta col numero
dei file **partiti con quel tentativo**, non di quelli della bozza, e niente quando sono zero. Si
ordina e si esporta, e come le altre colonne si sposta o si nasconde.

Ogni riga apre il dettaglio della mail: destinatari, data, esito, tentativi, il testo partito e
gli allegati scaricabili. Chi deve scegliere un'azienda e non l'ha scelta legge un avviso al posto
di una lista muta (vedi [La posta si guarda dentro un'azienda scelta](#la-posta-si-guarda-dentro-unazienda-scelta)).

---

## Configurare un account SMTP

### Account di sistema (obbligatorio)

Il seed iniziale crea un account con codice `SISTEMA` e host placeholder.
Per inviare email realmente, l'amministratore deve configurare un account SMTP valido.

⭐ **La configurazione resta quella che hai scritto.** L'account `SISTEMA` il programma
lo crea una volta sola, all'installazione, e poi non lo tocca più: un aggiornamento del
programma non riporta i valori di esempio, nemmeno sulla password.

⭐ **Un account non si elimina: si disattiva.** Vale per `SISTEMA` (il ripiego di tutti
gli invii) e per gli account dei reparti, anche dopo che hanno spedito: le mail inviate
restano nello storico col loro account, e un account spento non viene più scelto per
gli invii nuovi. Gli account per reparto si creano liberamente.

Da **Amm. Software → Account Email** (solo ADMIN):

| Campo | Esempio | Note |
| --- | --- | --- |
| Codice | `SISTEMA` | Non modificare — e' il fallback di tutto il sistema |
| Descrizione | Account di sistema | Libero |
| SMTP Host | `smtp.gmail.com` | ⚠️ Vuoto o `smtp.example.com` = l'account **non spedisce**: e' modalita' console solo in sviluppo, altrove e' configurazione che manca |
| SMTP Port | `587` | 587 per STARTTLS, 465 per SSL |
| SMTP TLS | `true` | Abilitare per Gmail e la maggior parte dei provider |
| SMTP SSL | `false` | Alternativo a TLS (non entrambi) |
| SMTP Username | `utente@gmail.com` | Credenziali del provider |
| SMTP Password | `xxxx-xxxx-xxxx-xxxx` | Accettata in chiaro, salvata crittografata (Fernet) |
| Email From | `ZeroErp <utente@gmail.com>` | Indirizzo mittente visibile al destinatario |
| Reply-To | (opzionale) | Se diverso da Email From |
| Unita' Organizzativa | (vuoto) | NULL = account di sistema |
| Attivo | `true` | |

### Account per reparto (opzionale)

Per far partire le email di un reparto con il proprio indirizzo mittente:

1. Creare un nuovo account in **Amm. Software → Account Email**
2. Associare il campo **Unita' Organizzativa** al reparto desiderato
3. Configurare le credenziali SMTP del reparto

Quando il sistema invia un'email nel contesto di quel reparto, usa l'account
del reparto. Se non ne trova uno, ricade sull'account SISTEMA.

### Esempio con Gmail (per sviluppo e test)

1. Abilitare 2FA sull'account Google
2. Generare una **App Password**: myaccount.google.com → Sicurezza → Password per le app
3. Configurare l'account SISTEMA:

| Campo | Valore |
| --- | --- |
| SMTP Host | `smtp.gmail.com` |
| SMTP Port | `587` |
| SMTP TLS | `true` |
| SMTP SSL | `false` |
| SMTP Username | `tuaemail@gmail.com` |
| SMTP Password | La App Password 16 caratteri |
| Email From | `ZeroErp Dev <tuaemail@gmail.com>` |

Limiti Gmail: 500 email/giorno, sufficiente per sviluppo e test.
Per produzione: valutare servizio dedicato (SendGrid, Mailgun, Amazon SES, SMTP aziendale).

### Modalita' console (sviluppo)

Quando `DEBUG = True` le email **non vengono inviate** ma loggate nel terminale
Django. ⚠️ Basta `DEBUG`: l'host non c'entra — anche con un SMTP reale
configurato, in sviluppo non parte niente.

```
============================================================
EMAIL (console mode)
============================================================
Da:       ZeroErp <test@example.com>
A:        mario@azienda.it
CC:       (nessuno)
Oggetto:  Benvenuto Mario in ZeroErp
------------------------------------------------------------
Benvenuto Mario! Sei stato invitato ad accedere...
============================================================
```

Il record viene comunque creato in `email_log`, cosi' si verifica il flusso
completo senza SMTP reale — ma con stato **`SIMULATA`** e `inviato_at` **vuoto**.

⛔ **Fino al 2026-09-11 quello stato era `SENT`**, ed era un difetto vero: una
mail stampata a video risultava *consegnata*, indistinguibile da una vera.
Nessun errore, nessun allarme — la si scopriva solo non vedendo arrivare niente.

### ⛔ E se `DEBUG = False` con l'host ancora finto?

Non e' console mode: e' **configurazione che manca**, e il programma lo dice.
L'email **non viene ne' spedita ne' stampata**, e il giornale registra
**`FAILED`** col motivo e la strada per rimediare. ⚠️ Anche il pulsante «prova
connessione» risponde di no: prima diceva OK, ed e' cosi' che un'installazione
e' rimasta senza posta senza che nessuno se ne accorgesse.

### Testare la connessione

Da **Amm. Software → Account Email**, bottone **Test** sull'account:

* Tenta login SMTP senza inviare email
* Ritorna successo/errore con dettaglio
* In modalita' console ritorna direttamente "Nessun test necessario"

---

## Personalizzare i template email

### Template di sistema (seed)

Il seed iniziale crea questi template in italiano:

| Codice | Scopo | Variabili |
| --- | --- | --- |
| `INVITO_OPERATORE` | Email di invito al primo accesso | `nome`, `cognome`, `azienda`, `link`, `scadenza_ore`, `invitato_da` |
| `INVITO_OPERATORE_CROSS` | Invito al gestionale di chi ha già un accesso (la credenziale c'è già) | come `INVITO_OPERATORE` |
| `INVITO_PORTALE` | Invito di una veste del portale (cliente o fornitore) | `nome`, `entita`, `azienda`, `link`, `scadenza_ore`, `invitato_da`, `ruolo_applicativo` |
| `INVITO_PORTALE_CROSS` | Lo stesso invito, per una credenziale che c'è già | come `INVITO_PORTALE` |
| `ISCRIZIONE_CONFERMA` | Il link che conferma una domanda d'iscrizione fatta da sé dalla porta di un'azienda ([Architettura Multi-Face Auth §8.2](/guide/architettura-multi-face-auth)) | `azienda`, `link`, `scadenza` (data e ora fino a cui il link vale, resa dal verbo della domanda) |
| `RESET_PASSWORD` | Email per reset password dimenticata | `nome`, `azienda`, `link`, `scadenza_ore` |
| `CAMBIO_PASSWORD_CONFERMA` | Notifica cambio password avvenuto | `nome`, `azienda`, `data_cambio` |
| `NOTIFICA_GENERICA` | Template generico per notifiche | `oggetto_custom`, `corpo_custom` |
| `INVIO_DOCUMENTO` | La mail che accompagna un documento stampato | `documento_tipo`, `documento_numero`, `documento_data`, `controparte`, `azienda`, `operatore` |
| `NEGOZIO_CONFERMA_ORDINE` | La conferma al cliente di un ordine fatto dal negozio dell'area clienti, con la stampa in allegato | `ordine_numero`, `ordine_data`, `azienda` |
| `NEGOZIO_PREZZO_RISPOSTA` | L'avviso al cliente che il prezzo chiesto dal carrello ha una risposta | `quantita`, `unita`, `articolo_codice`, `articolo_descrizione`, `prezzo`, `valido_fino`, `azienda` |
| `NEGOZIO_PREZZO_RIFIUTO` | L'avviso al cliente che la richiesta di prezzo e' stata rifiutata, col motivo | `quantita`, `unita`, `articolo_codice`, `articolo_descrizione`, `motivo`, `azienda` |
| `PORTALE_FATTURA_RICHIESTA` | La fattura che il cliente ha chiesto di ricevere per mail dall'area clienti, con la stampa in allegato | `fattura_numero`, `fattura_data`, `azienda` |

Le variabili le decide il codice che compone la mail: un template ne usa solo quelle che quel codice passa.
Nel corpo HTML il valore di una variabile è sempre **testo**: un tag scritto in un nome o in `corpo_custom` si
legge com'è e non formatta la mail. La formattazione si mette nel template.

`azienda` è il nome dell'azienda da cui l'email nasce: nella conferma dell'iscrizione, nell'invito del
cliente e nel reset chiesto dalla porta di un'azienda è la sua ragione sociale. L'operatore e il fornitore
del portale non hanno un'azienda sull'accesso, e lì c'è il nome del prodotto.

### Variabili template

I template usano la sintassi `{{nome_variabile}}`. Le variabili vengono sostituite
al momento dell'invio con i valori forniti dal codice chiamante.

Esempio template:

```html
<h2>Benvenuto {{nome}} {{cognome}}!</h2>
<p>Sei stato invitato ad accedere al sistema <strong>{{azienda}}</strong>.</p>
<p>Clicca sul link seguente per attivare il tuo account:</p>
<p><a href="{{link}}">Attiva il tuo account</a></p>
<p>Il link scade tra {{scadenza_ore}} ore.</p>
```

Se una variabile non viene fornita, resta invariata nel testo (es. `{{link}}`
rimane se `link` non e' tra le variabili).

### Modificare un template esistente

⭐ **I testi che modifichi restano tuoi.** Finché nessuno tocca un template di sistema,
un aggiornamento del programma può migliorarne il testo. Appena ne modifichi oggetto o
corpo, il template è dell'azienda: gli aggiornamenti successivi non lo riscrivono più.
Sui template di sistema non si cambiano il codice, la lingua, il reparto, il tipo di
pratica, il tipo di documento e le variabili disponibili: sono ciò con cui il programma ritrova il template di
base. Per un testo diverso per un reparto o per una lingua si crea un override (qui
sotto). Un template non si elimina, né di sistema né override: si disattiva, anche dopo
aver spedito, e un template spento non viene più scelto.

Da **Amm. Software → Template Email** (solo ADMIN):

1. Selezionare il template dalla lista
2. Modificare **Oggetto**, **Corpo HTML** e/o **Corpo Testo**
3. Le variabili disponibili sono indicate nel campo `variabili_disponibili`
4. Usare il bottone **Preview** per verificare il risultato con dati di esempio

### Creare un override per reparto

Per far si' che il reparto Acquisti invii un testo diverso dal reparto Commerciale
per la stessa azione:

1. Creare un **nuovo template** con lo stesso codice (es. `INVITO_OPERATORE`)
2. Associare il campo **Unita' Organizzativa** al reparto Acquisti
3. Il sistema usera' automaticamente questo template quando l'email parte
   nel contesto del reparto Acquisti

Il template di sistema (senza reparto) resta il fallback per tutti gli altri reparti.

### Creare un override per tipo pratica

Per testi diversi in base al tipo di pratica (es. Reclamo vs Offerta):

1. Creare un template con lo stesso codice
2. Associare il campo **Tipo Prestazione** al tipo desiderato
3. Opzionalmente associare anche il reparto per un override ancora piu' specifico

### Creare un override per tipo di documento

Per un testo diverso secondo il documento che si spedisce (la fattura, il preventivo):

1. Creare un template con lo stesso codice (di norma `INVIO_DOCUMENTO`)
2. Associare il campo **Tipo di documento** al documento desiderato
3. Opzionalmente associare anche il reparto o il tipo di pratica

### Come si sceglie il testo

Un template ha quattro dimensioni: lingua, tipo di documento, reparto, tipo di pratica. Una
dimensione lasciata vuota vuol dire «vale per tutti». Un template **vale** per una richiesta
quando ogni sua dimensione compilata coincide con quella chiesta.

Fra i template che valgono vince il più specifico, guardando le dimensioni in quest'ordine:

```text
1. la lingua richiesta
2. il tipo di documento
3. il reparto
4. il tipo di pratica
```

Il tipo di documento viene prima del reparto: il testo parla del documento, e il testo generico
di un reparto non sostituisce quello scritto per la fattura.

Se nella lingua richiesta non c'è niente, si ripiega sull'italiano, e solo sui template senza
reparto e senza tipo di pratica: prima quello del tipo di documento, poi quello generico.

I template spenti non contano. Se nessuno vale, l'invio fallisce con errore.

---

## Ambito e visibilita'

Ogni email (bozza e log) ha un **ambito** che determina chi puo' vederla:

| Ambito | Significato | Chi vede |
| --- | --- | --- |
| **SISTEMA** | Email infrastrutturali (inviti, reset, notifiche automatiche) | Solo ADMIN |
| **REPARTO** | Email del reparto (comunicazioni a clienti/fornitori) | Operatori dell'unita' organizzativa + ADMIN, dentro l'azienda scelta |
| **OPERATORE** | Email personale dell'operatore | Solo il creatore + ADMIN, dentro l'azienda scelta |
| **AZIENDA** | Email che l'azienda manda da sola, a suo nome (le mail del negozio dell'area clienti) | Chiunque lavori dentro quell'azienda |

Le email collegate a una **pratica** (`pratica_id`) sono pensate per essere visibili anche dalla
scheda pratica. Questa regola non è ancora applicata dal database: arriverà con la scheda pratica.

### La mail d'azienda e l'indirizzo a cui si risponde

Una persona scrive a nome del suo reparto o suo: sceglie fra `REPARTO` e `OPERATORE`. A nome dell'azienda scrive
soltanto un lavoro automatico, quello delle mail del negozio dell'area clienti: l'ambito `AZIENDA` non si sceglie da
nessuno schermo, e chi lo chiede senza essere quel lavoro riceve `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO`, anche se ha il
permesso di spedire e anche se è l'ADMIN.

La mail d'azienda non ha un reparto né un autore da cui farsi riconoscere: la vede **chiunque lavori dentro
quell'azienda**. Parte dalla casella di sistema, come le altre mail senza reparto, ma porta l'**indirizzo a cui
rispondere** (`rispondi_a`, sulla bozza e sul registro): è l'email del contatto predefinito dell'azienda, cioè del
suo ruolo di emittente e, se quello non ne ha, del suo soggetto
([anagrafiche.fn_email_azienda](/dbzero/anagrafiche/funzioni/fn_email_azienda)). Il cliente che risponde scrive
all'azienda, non alla casella tecnica.

* L'indirizzo lo legge il database quando la bozza nasce: chi chiama non lo passa (`E_CAMPO_NON_AMMESSO`).
* Solo la mail d'azienda lo ha, e lo ha sempre. Le altre rispondono all'indirizzo della casella che le spedisce.
* Alla conferma passa dalla bozza al registro insieme a destinatari, oggetto e corpo: è ciò che è stato spedito.
* Un'azienda senza quell'email non ha mail d'azienda: la bozza non nasce (`E_EMAIL_AZIENDA_SENZA_INDIRIZZO`). Per
  questo il negozio non si apre senza, e l'email non si toglie finché è aperto: vedi
  [Negozio dell'area clienti](/guide/negozio-area-clienti).

### La regola la applica il database

L'ambito non è una convenzione dell'applicazione: lo fa rispettare il database, sulle bozze, sul
registro degli invii e sugli allegati. Chi scrive codice non può dimenticarsi il filtro.

### ⭐ La posta si guarda dentro un'azienda scelta

Le email che non sono di sistema appartengono a un'azienda. Si vedono e si scrivono solo quando
si sta lavorando **dentro quell'azienda**: una sola, quella scelta in alto.

* Chi ha una sola azienda in carico lavora già dentro quella: non deve scegliere niente.
* Chi ne ha più di una, o le ha tutte come l'ADMIN, deve sceglierne una. Finché non la sceglie
  non vede posta d'azienda, nemmeno le bozze che ha scritto lui.
* Nessuno vede insieme la posta di più aziende, nemmeno l'ADMIN.

⛔ Le email di **sistema** (reset password, inviti, alert) restano fuori da questa regola, ed è
voluto: non appartengono a nessuna azienda, e il loro contenuto vale quanto una password. Le
legge solo un amministratore, senza scegliere un'azienda.

### Due permessi: spedire, e leggere la posta dei colleghi

| Permesso | Che cosa dà |
| --- | --- |
| `invia_email` | Creare, modificare, confermare e annullare bozze. Senza, i verbi della bozza rifiutano. Non ha tetto d'area: vale per chi lo ha, anche senza un livello sull'area della configurazione, dove la posta sta |
| `consulta_email_tutte` | **Leggere** le email di reparto e personali dei colleghi, dentro l'azienda scelta |

`consulta_email_tutte` è un permesso di sola lettura: chi lo ha non modifica le bozze degli
altri e non ne tocca gli allegati. Non apre le email di sistema.

Le mail che il negozio dell'area clienti manda da solo non passano da `invia_email`: le prepara un lavoro
automatico, riconosciuto per la sua identita' (vedi [La bozza passa dai verbi del database](#la-bozza-passa-dai-verbi-del-database)).

Vedere un documento non dà la sua mail: la mail segue le regole di questa sezione, qualunque
documento alleghi.

### ⚠️ La porta per i percorsi senza utente

Un reset password parte **prima** che qualcuno abbia fatto l'accesso: in quel
momento non c'è nessun utente in sessione. Con il filtro acceso, la scrittura
dell'email verrebbe rifiutata — cioè il reset non partirebbe, e nessuno se ne
accorgerebbe.

Per questo esistono due funzioni dedicate, ed è l'unico modo previsto di
scrivere una email di sistema da un percorso non autenticato:
[fn_accoda_email_sistema](/dbzero/config/funzioni/fn_accoda_email_sistema) la
mette in coda, [fn_chiudi_email_sistema](/dbzero/config/funzioni/fn_chiudi_email_sistema)
ne registra l'esito.

⛔ Non sono una scorciatoia da usare altrove: fanno una cosa sola, e solo per le
email di sistema.

---

## Allegati

Una mail porta due specie di allegati:

| Origine | Che cos'è | Dove sta il file |
| --- | --- | --- |
| `UPLOAD` | Un file caricato dall'operatore | Nello storage degli allegati email |
| `TEMPLATE` | L'allegato di default di un template | Nello storage degli allegati email |
| `DOCUMENTO` | Un documento stampato | È il file della stampa: l'allegato lo cita, non lo copia |

Le regole le applica il database:

| Regola | Dove si configura |
| --- | --- |
| Formati ammessi: PDF, DOCX, DOC, XLSX, XLS, JPEG, PNG, GIF, TXT, CSV | La lista `config.email_formati_ammessi`. L'applicazione la legge soltanto: un formato nuovo arriva con un aggiornamento |
| Dimensione massima per allegato | Parametro `email_allegato_max_mb` (10 MB alla consegna), anche per azienda |
| Numero massimo per email | Parametro `email_allegati_max_numero` (10 alla consegna), anche per azienda |

I due limiti li controllano i verbi della bozza, per l'azienda della mail: sono l'unica sede.
L'applicazione non ne tiene una copia (i settings `EMAIL_ATTACHMENT_MAX_SIZE_MB` ed
`EMAIL_ATTACHMENT_MAX_COUNT` sono ritirati dal 2026-12-20).

I file caricati sono salvati su filesystem in `{EMAIL_ATTACHMENTS_ROOT}/{anno}/{mese}/{uuid}.{ext}`.
Il file lo scrive e lo cancella l'applicazione; il database dice **quando** si può cancellare: i
verbi che tolgono un allegato o annullano una bozza rendono i percorsi che nessun'altra mail usa
più.

Un allegato si aggiunge e si toglie solo finché la bozza è `DRAFT`. Alla conferma gli allegati
della bozza vengono copiati sulla riga del registro: da lì in poi sono parte di ciò che è stato
spedito, e non cambiano più.

---

## Coda email e retry

Che cosa è «in coda» lo dice una vista sola, [config.vw_email_in_coda](/dbzero/config/views/vw_email_in_coda):
le email che non sono arrivate a un esito finale (`PENDING`, e `RETRY` o `FAILED` con tentativi
residui) e il cui prossimo tentativo è già dovuto. La leggono il command che spedisce e il
controllo che segnala una coda ferma.

Le processa il management command:

```bash
# Processa email in coda
python manage.py send_pending_emails

# Preview senza invio
python manage.py send_pending_emails --dry-run

# Limita a 10 email per esecuzione
python manage.py send_pending_emails --limit 10
```

Lo sveglia un timer systemd (`zeroerp-send-pending-emails.timer`, vedi
`backend/deploy/sveglie.json`).

**Una mail appena confermata ha un tempo riservato.** Quando l'operatore conferma una bozza, la
spedisce subito l'applicazione. Perché il command non la prenda nello stesso momento, e la mail
non parta due volte, la riga nasce con il prossimo tentativo spostato in avanti di
`email_invio_attesa_minuti` (parametro, 10 minuti alla consegna). Se l'invio dell'operatore non
registra un esito entro quel tempo, la mail entra in coda e la prende il command.

**Chi registra l'esito.** `config.fn_email_chiudi_esito` scrive l'esito di una mail d'azienda:
la può chiamare chi ha `invia_email`, sulle mail che vede, e il command. Per le email di sistema
resta `config.fn_chiudi_email_sistema`.

**L'account segue l'invio.** Per ogni email il command riparte dall'account
scritto sul registro, se è ancora acceso. Se è stato spento (un account che ha
spedito si spegne e non si cancella), o se il registro non ne ha uno, sceglie di
nuovo l'account del reparto della mail, con il ripiego sull'account di sistema,
come alla prima spedizione. L'esito del tentativo scrive sul registro l'account
da cui la mail è ripartita: il registro dice da dove la mail è partita, non con
quale account era stata preparata. Se nessun account acceso è disponibile, la
mail resta `FAILED` col motivo.

---

## Sicurezza

* **Filtro nel database** su bozze, registro invii e allegati: l'ambito e l'azienda scelta — vedi [Ambito e visibilità](#ambito-e-visibilita)
* **Permesso di spedire** (`invia_email`) controllato dai verbi della bozza, in prima riga
* **Registro immutabile**: una mail spedita non si riscrive e non si cancella
* **Password SMTP crittografata** con Fernet (chiavi `DJANGO_FIELD_ENCRYPTION_KEYS`, separate dalla `SECRET_KEY`) — mai in chiaro in DB o API
* **Path traversal guard** su download e invio degli allegati (`percorso_allegato`)
* **Nessuna scrittura diretta** su bozze e allegati dall'applicazione: solo i verbi del database
* **Connessione SMTP** chiusa in `finally` (no connection leak)
* **Catch specifico** `(SMTPException, OSError, ValueError)` — errori di programmazione non mascherati

---

## Confini del sistema — cosa costruiamo e cosa no

### Cosa fa il sistema

| # | Funzionalita' | Esempio |
| --- | --- | --- |
| 1 | Email transazionali di sistema | Invito operatore, reset password, conferma |
| 2 | Notifiche operative | Pratica scaduta, SLA in allarme |
| 3 | Log completo di ogni invio | Corpo esatto inviato, allegati, esito |
| 4 | Template per reparto/tipo pratica | Testi diversi per "Reclamo Acquisti" vs "Offerta Commerciale" |
| 5 | Comunicazioni ad-hoc da pratica | Operatore scrive al cliente con anteprima |
| 6 | Storico comunicativo della pratica | Dalla pratica si vedono tutte le email |
| 7 | Allegati | Documenti inviati insieme alla email |
| 8 | Invio di un documento stampato | La fattura in PDF al cliente, con la traccia sul documento |
| 9 | Storico per controparte | Le mail che riguardano un cliente, a chiunque siano state indirizzate |

### Cosa NON fa il sistema (e perche')

| Escluso | Motivazione |
| --- | --- |
| Casella di posta in ingresso | Complessita' enorme (IMAP, spam, dedup) per risultato mediocre vs strumenti dedicati |
| Thread di conversazione | Richiede matching In-Reply-To/References — logica di un mail client |
| Ricezione email e associazione a pratiche | Territorio CRM/ticketing (NLP, regole matching) |
| Gestione completa CRM via email | Zammad, FreeScout, Chatwoot fanno questo con anni di maturita' |

### Strategia futura: integrazione via API

L'architettura lascia la porta aperta: `pratica_id` e `ambito` sulle email permettono
a un sistema esterno (CRM/ticketing) di correlare le proprie conversazioni con le
pratiche ZeroErp via API bidirezionale.

---

## Settings Django

| Setting | Default | Scopo |
| --- | --- | --- |
| `MAILERS['default']['BACKEND']` | `console` | Mailer Django (non usato dal service, che parla SMTP per-account). Sostituisce `EMAIL_BACKEND`, deprecato da Django 6.1 |
| `EMAIL_ATTACHMENTS_ROOT` | `{BASE_DIR}/email_attachments` | Root storage allegati |
| `FRONTEND_URL` | obbligatoria, nessun default (l'ingresso Nginx, es. `https://backend-dev.tailXXXX.ts.net`) | Base URL per link nelle email (reset, invito, attivazione) |

---

## Endpoint API

### Admin (Amm. Software)

| Metodo | Endpoint | Scopo |
| --- | --- | --- |
| GET/POST | `/api/v1/amm-software/email-accounts/` | Lista e crea account SMTP |
| GET/PATCH | `/api/v1/amm-software/email-accounts/{id}/` | Dettaglio e modifica (si spegne con `attivo`: non si elimina) |
| POST | `/api/v1/amm-software/email-accounts/{id}/test/` | Test connessione SMTP |
| GET/POST | `/api/v1/amm-software/email-templates/` | Lista e crea template |
| GET/PATCH | `/api/v1/amm-software/email-templates/{id}/` | Dettaglio e modifica (si spegne con `attivo`: non si elimina) |
| POST | `/api/v1/amm-software/email-templates/{id}/preview/` | Preview template renderizzato |
| GET | `/api/v1/amm-software/email-log/` | Consultazione log (admin vede tutto) |
| GET | `/api/v1/amm-software/email-log/{id}/` | Dettaglio email inviata |

### Operatore

| Metodo | Endpoint | Scopo |
| --- | --- | --- |
| POST | `/api/v1/core/email/prepare/` | Prepara bozza da template |
| POST | `/api/v1/core/email/bozze/da-documento/` | Bozza dalla stampa di un documento (risponde anche i destinatari proposti) |
| GET | `/api/v1/core/email/destinatari-proposti/?documento_generato_id=` | Contatti proposti per la mail di una stampa |
| GET | `/api/v1/core/email/outbox/` | Lista bozze (`solo_mie` per le proprie) |
| GET/PATCH | `/api/v1/core/email/outbox/{id}/` | Dettaglio e modifica bozza |
| POST | `/api/v1/core/email/outbox/{id}/send/` | Conferma e invia |
| POST | `/api/v1/core/email/outbox/{id}/cancel/` | Annulla bozza |
| POST | `/api/v1/core/email/outbox/{id}/allegati/` | Upload allegato |
| POST | `/api/v1/core/email/outbox/{id}/allegati/documento/` | Allega il file di una stampa |
| GET | `/api/v1/core/email/outbox/{id}/allegati/list/` | Lista allegati |
| DELETE | `/api/v1/core/email/allegati/{id}/` | Elimina allegato |
| GET | `/api/v1/core/email/allegati/{id}/download/` | Download allegato |
| GET | `/api/v1/core/email/log/` | Consultazione log operatore; filtri dello storico per controparte, stampa, documento, autore |
| GET | `/api/v1/core/email/log/{id}/` | Dettaglio di una mail del registro, coi suoi allegati |

Le rotte della bozza e degli allegati chiedono l'azione `invia_email`, senza livello d'area; le
letture del registro e il download di un allegato sono aperte a ogni operatore, e le righe le
decide il filtro del database. Il contratto completo sta in
[API Email](/backend/core/manual/api_email).

---

## File Python

| File | Scopo |
| --- | --- |
| `apps/core/services/crypto_service.py` | Fernet encrypt/decrypt per password SMTP |
| `apps/core/db/email_repository.py` | Repository: verbi della bozza, registro, account, template, fn_resolve |
| `apps/core/services/email_service.py` | EmailDispatchService: resolve, render, `send_raw` (sistema), `spedisci_riga_registro` |
| `apps/core/services/email_outbox_service.py` | EmailOutboxService: bozze (anche da una stampa), allegati, conferma |
| `apps/core/services/email_allegati_storage.py` | Dove stanno gli allegati su disco; `contenuto_allegato`, il lettore del file (anche di una stampa) |
| `apps/amm_software/api/email_views.py` | API admin (account, template, log) |
| `apps/core/api/email_views.py` | API operatore (outbox, allegati, log) |
| `apps/core/management/commands/send_pending_emails.py` | Command coda email |

---
{% include-markdown "signature-core.md" %}
