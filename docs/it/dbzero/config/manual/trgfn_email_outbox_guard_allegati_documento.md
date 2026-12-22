## 📘 Documentazione Concettuale – Trigger function `config.trgfn_email_outbox_guard_allegati_documento`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — dove è montato
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — le stampe già allegate
>
> Approfondimento funzioni:
>
> * [config.fn_check_email_allegato_documento](/dbzero/config/funzioni/fn_check_email_allegato_documento) — la regola
> * [config.trgfn_email_allegato_guard_documento](/dbzero/config/funzioni/trgfn_email_allegato_guard_documento) — l'altro verso
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la controparte: di chi parla la mail

---

### 🎯 Scopo Principale

Il guard della bozza di una mail che cambia azienda o controparte: non lascia indietro allegati di stampe che non le
appartengono più.

---

### Che cosa giudica

Per ogni allegato della bozza che cita una stampa chiede alla regola se resta ammesso coi valori nuovi della bozza, e
ne solleva il primo motivo. Scatta solo quando cambia l'azienda o la controparte, non a ogni salvataggio.

È l'altro verso del guard sull'allegato: insieme tengono la regola qualunque delle due righe venga scritta.

---

### Codici errore

* `E_EMAIL_ALLEGATO_ALTRA_AZIENDA`, `E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE`.

---

### Test

* `db/pgtap/config/test-email-allegato-formato-documento-v1.sql` — la bozza che cambia controparte con una stampa
  allegata.

---

{% include-markdown "signature-core.md" %}
