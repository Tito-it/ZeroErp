## 📘 Documentazione Concettuale – Funzione `config.fn_email_ambito_bozza`

> **Ultimo aggiornamento**: 31 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — ambito, reparto e account della bozza
>
> Approfondimento funzioni:
>
> * [config.fn_email_bozza_da_documento](/dbzero/config/funzioni/fn_email_bozza_da_documento) — la usa alla nascita della bozza da un documento
> * [config.fn_email_bozza_modifica](/dbzero/config/funzioni/fn_email_bozza_modifica) — la usa quando l'autore cambia l'ambito
> * [script.fn_get_uo_id_for_user](/dbzero/script/funzioni/fn_get_uo_id_for_user) — il reparto dell'autore
> * [config.fn_resolve_email_account](/dbzero/config/funzioni/fn_resolve_email_account) — l'account da cui la mail parte
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — ambito e visibilità

---

### 🎯 Scopo Principale

Dall'ambito chiesto per la bozza di una mail a quello che la bozza avrà, col reparto e con l'account da cui parte.
È la regola sola di chi prepara la bozza da un documento e di chi ne cambia l'ambito.

---

### La regola

* `REPARTO` porta il reparto dell'autore. Chi non ha un reparto riceve `OPERATORE`, cioè una bozza personale: una
  mail di reparto senza reparto non vedrebbe nessuno.
* L'account è quello del reparto, altrimenti quello di sistema; nessuno se non ce n'è uno acceso.
* ⛔ `SISTEMA` non si chiede: la mail di sistema non è la bozza di una persona.
* `AZIENDA` la chiede il solo processo delle mail del negozio (`config.fn_email_guard_ambito_azienda`): rende
  `AZIENDA`, senza reparto, con l'account di sistema. Una persona non scrive a nome dell'azienda.

Rende una riga sola e non scrive.

---

### Codici errore

* `E_VALIDAZIONE` — l'ambito manca.
* `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO` — l'ambito non è né `REPARTO` né `OPERATORE`, oppure è `AZIENDA` e chi lo
  chiede non è il processo delle mail del negozio.

---

### Test

* `db/pgtap/config/test-email-bozza-ambito-v1.sql` — il reparto, chi non ce l'ha, l'account, gli ambiti rifiutati.
* `db/pgtap/shop/test-negozio-email-azienda-v1.sql` (30) — `AZIENDA`: al processo sì, alla persona il rifiuto.

---

{% include-markdown "signature-core.md" %}
