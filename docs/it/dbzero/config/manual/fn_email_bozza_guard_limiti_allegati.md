## 📘 Documentazione Concettuale – Funzione `config.fn_email_bozza_guard_limiti_allegati`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameters](/dbzero/config/tabelle/parameters) — i due limiti, anche per azienda
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — gli allegati già sulla bozza
>
> Approfondimento funzioni:
>
> * [config.fn_email_bozza_allega_file](/dbzero/config/funzioni/fn_email_bozza_allega_file) — lo chiama prima di allegare un file caricato
> * [config.fn_email_bozza_allega_documento](/dbzero/config/funzioni/fn_email_bozza_allega_documento) — lo chiama prima di allegare una stampa
> * [script.fn_get_parameter_full](/dbzero/script/funzioni/fn_get_parameter_full) — il valore del parametro per l'azienda
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — i limiti degli allegati
> * [Configurazione e gestione parametri](/guide/configurazione-e-gestione-parametri) — come si legge un parametro con override

---

### 🎯 Scopo Principale

Il guard dei verbi che allegano a una bozza di mail: la bozza può ricevere ancora un allegato, di questo peso?

---

### I limiti sono due parametri

Il numero massimo di allegati per mail e il peso massimo di un allegato sono i parametri `email_allegati_max_numero` ed
`email_allegato_max_mb`, coi valori che valgono per l'azienda della mail. Sono gli stessi per ogni origine
dell'allegato: un file caricato e la stampa di un documento contano allo stesso modo.

⛔ Un parametro che manca è un errore di configurazione, non «nessun limite».

---

### ⚠️ Sta nei verbi, non in un trigger

Un trigger sulla tabella degli allegati fermerebbe anche la copia degli allegati sul registro alla conferma, che non
aggiunge un allegato alla mail ma ne conserva la storia. Per questo il limite lo giudicano i verbi che allegano,
chiamando questo guard. Non scrive.

---

### Codici errore

* `E_EMAIL_ALLEGATI_LIMITE` — la bozza ha già il massimo di allegati.
* `E_EMAIL_ALLEGATO_TROPPO_GRANDE` — il file pesa più del massimo, col nome e il limite.
* `E_CONFIG_MANCANTE` — uno dei due parametri non c'è.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — i due limiti, per un file caricato e per una stampa.

---

{% include-markdown "signature-core.md" %}
