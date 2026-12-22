## 📘 Documentazione Concettuale – Funzione `script.fn_check_invia_email_documento`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [documenti.documenti_generati](/dbzero/documenti/tabelle/documenti_generati) — il documento stampato
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — l'azione `INVIA_EMAIL_DOCUMENTO`
>
> Approfondimento viste:
>
> * [documenti.vw_documenti_generati_azioni](/dbzero/documenti/views/vw_documenti_generati_azioni) — la superficie che la legge per riga
>
> Approfondimento funzioni:
>
> * [config.fn_email_bozza_da_documento](/dbzero/config/funzioni/fn_email_bozza_da_documento) — la solleva prima di preparare la bozza
> * [script.fn_scope_email_azienda_scelta](/dbzero/script/funzioni/fn_scope_email_azienda_scelta) — l'azienda scelta
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la mail di un documento stampato

---

### 🎯 Scopo Principale

La check del gesto «Invia per email» su un documento stampato: nessun motivo se chi guarda lo può spedire, altrimenti
il primo.

---

### I motivi

* **Azienda non scelta**: chi guarda non lavora dentro l'azienda del documento. È il super admin senza un'azienda
  scelta, che vede il documento ma non la sua posta.
* **Senza file**: la stampa non ha il file principale, e non c'è niente da spedire.

⭐ Il permesso `invia_email` non è un motivo: chi non ce l'ha non vede il gesto.

---

### Chi la legge

La superficie delle azioni dei documenti stampati, per riga, e il verbo che prepara la bozza da un documento, che la
solleva. È la capability dell'azione di riga `INVIA_EMAIL_DOCUMENTO`.

Il documento che non esiste o che chi chiama non vede non ha motivi: decide il chiamante.

---

### Codici errore

Come motivi: `E_EMAIL_AZIENDA_NON_SCELTA`, `E_EMAIL_DOCUMENTO_SENZA_FILE`. Sollevato: `E_SCRIPT_CHIAMATA_NON_VALIDA`
se manca il documento.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — il super admin senza azienda, la stampa senza file.

---

{% include-markdown "signature-core.md" %}
