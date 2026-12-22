## 📘 Documentazione Concettuale – Trigger function `config.trgfn_email_allegato_guard_documento`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — dove è montato
> * [documenti.documenti_generati_file](/dbzero/documenti/tabelle/documenti_generati_file) — il file citato
>
> Approfondimento funzioni:
>
> * [config.fn_check_email_allegato_documento](/dbzero/config/funzioni/fn_check_email_allegato_documento) — la regola, di cui solleva il primo motivo
> * [config.trgfn_email_outbox_guard_allegati_documento](/dbzero/config/funzioni/trgfn_email_outbox_guard_allegati_documento) — l'altro verso
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la mail di un documento stampato

---

### 🎯 Scopo Principale

Il guard dell'allegato di una mail che cita il file di una stampa: la stampa è della stessa azienda della mail, e il
documento stampato ha la controparte della mail, o non ne ha.

---

### Di quale mail

La mail è la bozza, se l'allegato ne ha una; altrimenti la riga del registro a cui l'allegato appartiene. Una mail di
sistema, che non ha azienda, non porta allegati di stampe.

In modifica giudica solo quando cambia il file citato o la mail a cui l'allegato appartiene.

---

### ⭐ Due guard, una regola

La regola sta in `config.fn_check_email_allegato_documento`, e questo guard ne solleva il primo motivo. L'altro verso,
la bozza che cambia azienda o controparte con le stampe già allegate, lo tiene il guard della bozza: insieme tengono
la regola qualunque delle due righe venga scritta.

---

### Codici errore

* `E_EMAIL_ALLEGATO_ALTRA_AZIENDA` — la stampa è di un'altra azienda, o la mail non ne ha.
* `E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE` — il documento ha un'altra controparte.

---

### Test

* `db/pgtap/config/test-email-allegato-formato-documento-v1.sql`.

---

{% include-markdown "signature-core.md" %}
