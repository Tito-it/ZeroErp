## 📘 Documentazione Concettuale – Funzione `config.fn_email_bozza_crea`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la bozza che nasce
>
> Approfondimento funzioni:
>
> * [config.fn_email_bozza_da_documento](/dbzero/config/funzioni/fn_email_bozza_da_documento) — la prepara da un documento stampato, e la fa nascere da qui
> * [config.fn_email_bozza_modifica](/dbzero/config/funzioni/fn_email_bozza_modifica) — la corregge dopo
> * [config.fn_email_bozza_conferma](/dbzero/config/funzioni/fn_email_bozza_conferma) — la manda in invio
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la bozza passa dai verbi del database

---

### 🎯 Scopo Principale

Fa nascere la bozza di una mail, nello stato `DRAFT`, e ne rende l'id. È la sola nascita di una bozza: la compongono
anche i verbi che la preparano da un documento.

---

### Chi la può chiamare

Chi ha l'azione `invia_email`: il permesso si controlla in prima riga. Lavora coi diritti di chi la chiama, e la
bozza nasce solo se chi la crea la può scrivere.

---

### ⭐ Lo stato e l'autore non sono campi

La bozza nasce sempre `DRAFT` e sempre di chi la crea: l'autore lo scrive il verbo dall'utente della sessione. Chi
prova a passare lo stato o l'autore riceve un rifiuto, come per ogni campo fuori elenco: altrimenti la bozza personale
(`OPERATORE`) di un altro si potrebbe aggirare.

---

### Che cosa si passa

L'**ambito** è obbligatorio (`REPARTO`, `OPERATORE` o `SISTEMA`). Gli altri campi sono quelli che una bozza porta:
azienda, reparto, pratica, controparte, l'utente a cui la mail è diretta, destinatari, oggetto, corpo, account,
template e contesto. Il **destinatario può mancare**: la bozza nasce lo stesso, l'operatore lo scrive dopo, e lo
chiede la conferma.

Chi può scrivere quella bozza (azienda scelta, ambito) lo giudica la row level security della tabella; la forma la
giudicano i vincoli e i trigger della tabella. Il verbo non li ripete.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi chiama non ha `invia_email`.
* `E_VALIDAZIONE` — manca l'ambito.
* `E_CAMPO_NON_AMMESSO` — un campo fuori elenco, compresi stato e autore.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — la nascita, il permesso in prima riga, i campi rifiutati.
* `db/pgtap/config/test-email-bozza-ambito-v1.sql`, `db/pgtap/config/test-email-esito-v1.sql` — la usano per costruire
  le bozze da provare.

---

{% include-markdown "signature-core.md" %}
