## 📘 Documentazione Concettuale – Funzione `config.fn_email_bozza_allega_file`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — la riga che nasce
> * [config.email_formati_ammessi](/dbzero/config/tabelle/email_formati_ammessi) — i formati che la posta ammette
>
> Approfondimento funzioni:
>
> * [config.fn_email_bozza_allega_documento](/dbzero/config/funzioni/fn_email_bozza_allega_documento) — il gemello per il file di una stampa
> * [config.fn_email_bozza_guard_limiti_allegati](/dbzero/config/funzioni/fn_email_bozza_guard_limiti_allegati) — il numero e il peso
> * [config.fn_email_bozza_togli_allegato](/dbzero/config/funzioni/fn_email_bozza_togli_allegato) — il gesto inverso
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — gli allegati

---

### 🎯 Scopo Principale

Aggiunge a una bozza di mail la riga di un file caricato, e ne rende l'id.

---

### Chi la può chiamare

Chi ha l'azione `invia_email`: il permesso si controlla in prima riga, prima di leggere la bozza. Lavora coi diritti
di chi la chiama: la bozza deve essere fra quelle che vede, e una bozza che non esiste e una che non si vede ricevono
la stessa risposta.

---

### Il file lo scrive chi chiama

Il file sullo storage lo scrive il backend, che riceve l'upload: al verbo arrivano nome, tipo MIME, peso e percorso.
L'origine è `UPLOAD`, oppure `TEMPLATE` per l'allegato predefinito di un template.

⛔ Il file di una stampa non passa da qui: ha il suo verbo, `config.fn_email_bozza_allega_documento`, che lo cita
invece di copiarlo. L'origine `DOCUMENTO`, o un percorso vuoto, qui sono un rifiuto.

---

### Chi giudica che cosa

Il numero e il peso li giudica `config.fn_email_bozza_guard_limiti_allegati`; il formato il guard della tabella,
contro l'elenco dei formati ammessi. Si allega solo a una bozza.

---

### Codici errore

* `E_VALIDAZIONE` — origine `DOCUMENTO`, o percorso vuoto.
* `E_EMAIL_FORMATO_NON_AMMESSO` — dal guard del formato.
* `E_EMAIL_ALLEGATI_LIMITE`, `E_EMAIL_ALLEGATO_TROPPO_GRANDE` — dal guard dei limiti.
* `E_EMAIL_BOZZA_NOT_FOUND`, `E_EMAIL_NON_BOZZA` — la bozza non c'è, non si vede, o non è più una bozza.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — l'allegato caricato, le origini rifiutate, i limiti.

---

{% include-markdown "signature-core.md" %}
