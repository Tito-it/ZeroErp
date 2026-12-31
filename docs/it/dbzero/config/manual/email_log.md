## 📘 Documentazione Concettuale – Tabella `config.email_log`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la bozza da cui un tentativo nasce
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — gli allegati partiti con il tentativo
> * [config.email_account](/dbzero/config/tabelle/email_account) — l'account da cui la mail è partita
> * [config.email_template](/dbzero/config/tabelle/email_template) — il testo di partenza
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — la controparte di cui la mail parla
>
> Approfondimento viste:
>
> * [config.vw_email_in_coda](/dbzero/config/views/vw_email_in_coda) — che cosa il processo d'invio deve ancora prendere
>
> Approfondimento funzioni:
>
> * [config.fn_accoda_email_sistema](/dbzero/config/funzioni/fn_accoda_email_sistema) — la nascita di una mail di sistema, anche senza utente
> * [config.fn_chiudi_email_sistema](/dbzero/config/funzioni/fn_chiudi_email_sistema) — l'esito di una mail di sistema
> * [script.fn_scope_email_ambito](/dbzero/script/funzioni/fn_scope_email_ambito) — chi vede una mail
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — il modello della posta, la coda, i permessi

---

### 🎯 Scopo Principale

La tabella `config.email_log` è il **registro** di ogni mail che il sistema ha provato a mandare: una riga per
tentativo d'invio, col testo esattamente come è partito, il destinatario, l'esito e chi può vederla.

«Provato a mandare», non «inviata»: la differenza è il senso della colonna `stato`.

---

### Il ciclo dell'esito

```text
PENDING → SENT      invio riuscito
PENDING → FAILED    invio fallito
PENDING → SIMULATA  invio non tentato, di proposito
FAILED  → RETRY     nuovo tentativo fissato
RETRY   → SENT | FAILED
```

Una riga ha un **esito finale** quando non cambierà più: `SENT`, `SIMULATA`, e `FAILED` a tentativi esauriti
(`tentativi` arrivato a `max_tentativi`). La regola ha una sede, `script.fn_email_esito_finale`, e la leggono il guard
del registro, la vista della coda e i verbi dell'esito.

Un `FAILED` con tentativi residui **non** è finale: il processo d'invio lo riprende. È il recupero: se l'account viene
configurato entro quei tentativi, la mail parte da sola.

---

### ⭐ `SIMULATA`: «non ho nemmeno provato», e non è un guasto

In sviluppo la mail viene mostrata a chi sviluppa invece che spedita. Non è `SENT`, che affermerebbe una consegna mai
avvenuta; non è `FAILED`, che riempirebbe l'ambiente di rossi finti; non è `PENDING` o `RETRY`, che la rimetterebbero
in coda senza fine. È terminale, e la riga non porta `inviato_at`: quella colonna data una consegna.

---

### ⛔ Il registro non si riscrive

Dopo la nascita cambiano solo le colonne dell'esito: `stato`, `errore`, `tentativi`, `prossimo_tentativo`,
`inviato_at`, `email_account_id`. Il legame con la bozza si scrive una volta, quando manca. Tutto il resto (testo,
destinatari, ambito, azienda, controparte) è fermo.

* Una riga a esito finale non cambia più nemmeno nell'esito.
* Una riga non si cancella.
* La bozza che ha un tentativo sul registro non si elimina: il legame la trattiene.
* I due riferimenti all'utente cambiano solo quando l'utente stesso cambia identificativo: è l'unica modifica che non
  viene da chi scrive.

---

### L'esito lo scrivono i verbi

| Mail | Verbo |
| --- | --- |
| di sistema (`SISTEMA`) | `config.fn_chiudi_email_sistema`: la porta per i percorsi senza utente, come il reset della password |
| di un'azienda (`REPARTO`, `OPERATORE`) | `config.fn_email_chiudi_esito`: chi ha `invia_email`, sulle mail che vede, oppure il processo d'invio |

Le due chiamano lo stesso pezzo, `config.fn_email_log_scrivi_esito`: gli stati ammessi come esito (tutti meno
`PENDING`, perché chiudere non è rimettere in coda), il contatore dei tentativi che sale di uno, la data d'invio e
l'account che si scrivono solo se arrivano. Un valore nuovo di `stato` va aggiunto al vincolo della colonna e a quel
pezzo.

`config.fn_email_chiudi_esito` fa anche il resto: porta la bozza al suo stato e annota i documenti stampati che la
mail allegava.

---

### L'account segue l'invio

`email_account_id` dice da quale account la mail è partita, non con quale era stata preparata. Un account che ha
spedito si spegne e non si cancella: una mail ripresa dalla coda può avere sul registro un account spento, e il nuovo
tentativo ne sceglie un altro e lo scrive con l'esito. Il registro non pretende un account acceso: la mail spedita è
storia.

---

### Il tempo riservato alla conferma

Una mail confermata da un operatore la spedisce subito l'applicazione. La riga nasce `PENDING` con
`prossimo_tentativo` spostato in avanti (parametro `email_invio_attesa_minuti`): in quel tempo il processo d'invio non
la prende, e la mail non parte due volte. Se nessun esito arriva, alla scadenza entra in coda.

---

### La controparte

`soggetto_ruolo_id` è il cliente o il fornitore di cui la mail parla, copiato dalla bozza alla conferma. Lo storico di
una controparte si legge da qui, a chiunque le mail siano state indirizzate.

---

### Chi vede una riga del registro

| Ambito | Chi la vede |
| --- | --- |
| `SISTEMA` | il super admin. Inviti, reset, avvisi: non hanno un'azienda |
| `REPARTO` | chi sta nel reparto, e il super admin, dentro l'azienda scelta |
| `OPERATORE` | chi l'ha creata (`creato_da_user_id`), e il super admin, dentro l'azienda scelta |
| `AZIENDA` | chiunque lavori dentro l'azienda scelta. È la mail che l'azienda manda da sola (il negozio dell'area clienti) |

* «Dentro l'azienda scelta»: il perimetro di chi guarda è di una sola azienda, ed è quella della mail. Chi ne ha più
  di una, o tutte, deve sceglierne una.
* Una riga `AZIENDA` porta `rispondi_a`, l'indirizzo dell'azienda a cui chi riceve risponde: chi spedisce lo mette
  nell'intestazione. Lo copia la conferma dalla bozza; c'è su ogni riga `AZIENDA` e solo su quelle
  (`chk_email_log_azienda_rispondi_a`).
* `auth_user_id` non è l'autore: è l'utente di cui la mail parla (l'operatore invitato, l'utente del reset).
* Chi ha `consulta_email_tutte` legge anche le mail di reparto e personali dei colleghi, dentro l'azienda scelta.
* Il processo d'invio (`send_pending_emails`) vede le mail di ogni ambito, perché deve riprovarle; quelle di reparto e
  personali solo per le aziende che segue.
* La visibilità dalla scheda di una pratica (`pratica_id`) non è applicata dal database.

---

### Codici errore

* `E_EMAIL_LOG_IMMUTABILE` — si modifica una colonna che non è dell'esito.
* `E_EMAIL_LOG_ESITO_CHIUSO` — si cambia l'esito di una riga che ha già un esito finale.
* `E_EMAIL_LOG_DELETE_VIETATA` — si cancella una riga del registro.
* `E_EMAIL_LOG_NOT_FOUND` — il verbo dell'esito non trova la riga, o chi chiama non la vede.
* `E_EMAIL_LOG_DI_SISTEMA` — il verbo delle mail d'azienda riceve una mail di sistema.

---

### Test

* `db/pgtap/config/test-email-log-registro-immutabile-v1.sql` — che cosa cambia e che cosa no, l'esito finale.
* `db/pgtap/config/test-email-esito-v1.sql` — il verbo dell'esito: chi può, la bozza, gli eventi sui documenti.
* `db/pgtap/config/test-fn-email-sistema.sql` — la porta delle mail di sistema, e gli stati ammessi come esito.
* `db/pgtap/dbops/test-vw-email-da-guardare.sql` — la coda.
* `db/pgtap/rls/test-rls-email-ambito-reparto-operatore.sql` — chi vede che cosa.

---

### Note di migrazione

* 2026-09-06 — l'ambito diventa una regola del database; nascono le due funzioni delle mail di sistema.
* 2026-09-11 — nasce `SIMULATA`. Prima il ramo di sviluppo scriveva `SENT`, cioè una consegna mai avvenuta.
* 2026-12-20 — con la mail del documento stampato: la controparte, il registro immutabile, l'esito finale in una sede,
  il verbo dell'esito per le mail d'azienda, la posta dentro un'azienda scelta, la lettura allargata.

---

{% include-markdown "signature-core.md" %}
