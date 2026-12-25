## 📘 Documentazione Concettuale – Funzione `script.fn_check_invia_email_documento`

> **Ultimo aggiornamento**: 24 dicembre 2026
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
> * [script.fn_motivo_stampa_non_spedibile](/dbzero/script/funzioni/fn_motivo_stampa_non_spedibile) — i motivi che riguardano la stampa
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la mail di un documento stampato

---

### 🎯 Scopo Principale

La check del gesto «Invia per email» su un documento stampato: nessun motivo se chi guarda lo può spedire, altrimenti
il primo.

---

### I motivi, nell'ordine

1. **Azienda non scelta**: chi guarda non lavora dentro l'azienda del documento. È il super admin senza un'azienda
   scelta, che vede il documento ma non la sua posta.
2. **Superata**: la stampa porta un dato che il documento non ha più, come il numero di una fattura liberato dal
   recupero. Non si spedirà mai: il documento si stampa di nuovo.
3. **Fattura non ancora inviata allo SDI**: la stampa è di una fattura che lo SDI non ha ancora ricevuto.
4. **Senza file**: la stampa non ha il file principale, e non c'è niente da spedire.

Il secondo e il terzo riguardano la stampa, non chi guarda: li compone `script.fn_motivo_stampa_non_spedibile`, che
li dà anche a chi giudica un allegato. Vengono prima del file mancante: su una stampa superata «stampa di nuovo e
riprova» porterebbe a rispedire quella.

⭐ Il permesso `invia_email` non è un motivo: chi non ce l'ha non vede il gesto.

---

### Chi la legge

La superficie delle azioni dei documenti stampati, per riga, e il verbo che prepara la bozza da un documento, che la
solleva. È la capability dell'azione di riga `INVIA_EMAIL_DOCUMENTO`.

Il documento che non esiste o che chi chiama non vede non ha motivi: decide il chiamante.

---

### Codici errore

Come motivi: `E_EMAIL_AZIENDA_NON_SCELTA`, `E_EMAIL_DOCUMENTO_SUPERATO`, `E_EMAIL_FATTURA_NON_INVIATA_SDI`,
`E_EMAIL_DOCUMENTO_SENZA_FILE`. Sollevato: `E_SCRIPT_CHIAMATA_NON_VALIDA` se manca il documento.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — il super admin senza azienda, la stampa senza file.
* `db/pgtap/documenti/test-stampa-non-spedibile-v1.sql` — la stampa superata, la fattura non inviata, l'ordine dei
  motivi.

---

{% include-markdown "signature-core.md" %}
