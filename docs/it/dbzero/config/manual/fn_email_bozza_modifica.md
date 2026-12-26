## 📘 Documentazione Concettuale – Funzione `config.fn_email_bozza_modifica`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la bozza che si corregge
>
> Approfondimento funzioni:
>
> * [config.fn_email_ambito_bozza](/dbzero/config/funzioni/fn_email_ambito_bozza) — la regola del reparto e dell'account quando cambia l'ambito
> * [config.fn_email_bozza_prendi](/dbzero/config/funzioni/fn_email_bozza_prendi) — la bozza bloccata, o il rifiuto
> * [config.fn_email_bozza_crea](/dbzero/config/funzioni/fn_email_bozza_crea) — la nascita
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — chi vede una bozza, e la bozza che cambia ambito

---

### 🎯 Scopo Principale

Corregge una bozza di mail con i soli campi che cambiano, e ne rende l'id. I campi che non arrivano restano come sono.

---

### Chi la può chiamare

Chi ha l'azione `invia_email`: il permesso si controlla in prima riga, prima di leggere la bozza. Lavora coi diritti
di chi la chiama: la bozza deve essere fra quelle che vede, e una bozza che non esiste e una che non si vede ricevono
la stessa risposta.

---

### Che cosa si corregge

Destinatario, copie, oggetto, corpo e ambito. Un campo fuori elenco è un rifiuto. Un **destinatario vuoto** diventa
assente: la bozza può non averlo ancora, e la conferma lo chiederà.

---

### ⭐ L'ambito lo cambia solo chi ha scritto la bozza

L'ambito dice chi vede la bozza: `REPARTO` il reparto, `OPERATORE` il solo autore (e il super admin, nelle due).
Spostare una bozza da personale a di reparto, o il contrario, è una scelta dell'autore: non la fa un collega, e
nemmeno il super admin al suo posto.

Quando l'ambito cambia, reparto e account lo seguono con la stessa regola della nascita
(`config.fn_email_ambito_bozza`): chi non ha un reparto resta `OPERATORE`. Lo stesso ambito di prima non muove
niente, per nessuno. `SISTEMA` non si sceglie, e una bozza di sistema non cambia ambito.

---

### Codici errore

* `E_CAMPO_NON_AMMESSO` — un campo fuori elenco.
* `E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE` — cambia l'ambito chi non ha scritto la bozza.
* `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO` — si chiede `SISTEMA`, o la bozza è di sistema.
* `E_EMAIL_BOZZA_NOT_FOUND`, `E_EMAIL_NON_BOZZA` — la bozza non c'è, non si vede, o non è più una bozza.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — i campi, il destinatario vuoto, lo stato.
* `db/pgtap/config/test-email-bozza-ambito-v1.sql` — l'ambito cambiato dall'autore e rifiutato agli altri, reparto e
  account che lo seguono.

---

{% include-markdown "signature-core.md" %}
