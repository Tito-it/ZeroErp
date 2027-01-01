## 📘 Documentazione Concettuale – Tabella `shop.fatture_mail_richieste`

> **Ultimo aggiornamento**: 1 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura chiesta
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste che l'ha chiesta
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — il registro delle mail, dove sta l'esito della posta
> * [shop.carrelli](/dbzero/shop/tabelle/carrelli) — la conferma d'ordine, che ha le stesse colonne d'invio
>
> Approfondimento funzioni:
>
> * [shop.fn_fattura_chiedi_mail](/dbzero/shop/funzioni/fn_fattura_chiedi_mail) — il verbo del cliente, l'unico che fa nascere una riga
> * [shop.fn_check_fattura_mail_richiedibile](/dbzero/shop/funzioni/fn_check_fattura_mail_richiedibile) — i motivi che fermano la richiesta
> * [shop.fn_fattura_mail_stato](/dbzero/shop/funzioni/fn_fattura_mail_stato) — ciò che il cliente legge dell'ultima richiesta
> * [shop.fn_invio_lavoro](/dbzero/shop/funzioni/fn_invio_lavoro) — il processo che prepara la mail
> * [shop.fn_stampa_scaricabile](/dbzero/shop/funzioni/fn_stampa_scaricabile) — la stampa che la mail allega
>
> Guide:
>
> * [Il negozio dell'area clienti](/guide/negozio-area-clienti) — «Le mie fatture» e la fattura per mail
> * [Gestione mail](/guide/gestione-mail) — la bozza e il registro delle mail

---

### 🎯 Scopo Principale

`shop.fatture_mail_richieste` tiene **le richieste del cliente di ricevere una fattura per mail**: una riga per
richiesta, con la fattura, chi l'ha chiesta e quando, e a che punto è la preparazione della mail.

La mail non parte nella transazione del cliente: la prepara dopo il processo `invia_conferme_negozio`, che trova
nella tabella il suo lavoro.

---

### ⭐ Una riga per richiesta, non una per fattura

Il cliente può chiedere la stessa fattura più volte, una dopo l'altra. Ogni richiesta resta scritta: la tabella è
anche la traccia di che cosa è stato chiesto, da chi e quando.

Una sola richiesta per fattura può essere **da fare**: lo garantisce un indice unico, e due clic insieme fanno
nascere una riga sola. Il verbo rifiuta anche finché l'ultima richiesta è in invio e la posta non ha detto l'esito.

---

### Lo stato

| Stato | Che cosa vuol dire |
| --- | --- |
| `DA_FARE` | il processo non ha ancora preparato la mail |
| `IN_INVIO` | la bozza è confermata; l'esito lo dice la posta |
| `FALLITA` | il processo si è fermato dopo i suoi tentativi |

La tabella sa ciò che sa il processo. Che la mail sia arrivata lo sa il registro delle mail: il cliente legge i due
messi insieme, in quattro valori — nessuna richiesta, in corso, inviata, fallita.

Una richiesta fallita **non riparte**: il cliente ne fa una nuova, e quella fallita resta com'è.

---

### Che cosa allega la mail

La stampa che il cliente scaricherebbe in quel momento. La richiesta non produce una stampa: se la fattura non ne ha
una che può uscire, il verbo rifiuta. Se la stampa smette di poter uscire fra la richiesta e il giro del processo,
il lavoro arriva senza stampa e il tentativo non riesce.

---

### Chi la scrive e chi la legge

La riga nasce solo da `shop.fn_fattura_chiedi_mail`; lo stato lo cambiano i verbi del processo. L'applicazione ha la
tabella in sola lettura.

| Veste | Che cosa vede |
| --- | --- |
| `OPERATORE` | le richieste sulle fatture che vede, cioè quelle delle sue aziende |
| `CLIENTE` | niente dalla tabella: lo stato della sua richiesta gli arriva dalle letture delle fatture |

La fattura di una richiesta non cambia. Se la veste che ha chiesto viene cancellata la riga resta, senza il suo
nome. Non ha storico: ogni riga è già un fatto con la sua data.

Per la fattura la richiesta è un **legame** (tipo `RICHIESTA_MAIL` di
[vendite.tipi_legami_fattura](/dbzero/vendite/tabelle/tipi_legami_fattura)): un pezzo che la segue, cancellato con lei
in cascata, e che non ferma nessuna uscita. L'operatore la legge nella scheda «Legami» della fattura: vedi
[I legami della fattura](/guide/legami-della-fattura).

---

### Codici errore

Li solleva il verbo, non la tabella:

* `E_FATTURA_NON_TROVATA` — la fattura non è fra quelle che il cliente legge.
* `E_PORTALE_MAIL_SENZA_PDF` — la fattura non ha una stampa che può uscire.
* `E_PORTALE_MAIL_SENZA_CONTATTO` — l'anagrafica non ha un indirizzo email per il cliente.
* `E_PORTALE_MAIL_GIA_RICHIESTA` — una richiesta è ancora aperta.

---

### Test

* `db/pgtap/shop/test-area-clienti-fattura-mail-v1.sql` — i rifiuti, la richiesta, il lavoro del processo, la bozza,
  il tentativo fallito, la partenza, l'esito della posta, la nuova richiesta dopo un esito, chi legge la tabella (10),
  la richiesta fra i legami della fattura (7-bis).
* `db/pgtap/shop/test-negozio-postura-v1.sql` — la tabella è in sola lettura per l'applicazione.

---

### Note di migrazione

* 2027-01-01 — nasce con le fatture dell'area clienti.

---

{% include-markdown "signature-core.md" %}
