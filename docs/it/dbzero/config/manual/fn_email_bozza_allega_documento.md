## 📘 Documentazione Concettuale – Funzione `config.fn_email_bozza_allega_documento`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — la riga che nasce, con origine `DOCUMENTO`
> * [documenti.documenti_generati_file](/dbzero/documenti/tabelle/documenti_generati_file) — il file della stampa, che si cita
>
> Approfondimento funzioni:
>
> * [config.fn_email_bozza_allega_file](/dbzero/config/funzioni/fn_email_bozza_allega_file) — il gemello per un file caricato
> * [config.fn_email_bozza_guard_limiti_allegati](/dbzero/config/funzioni/fn_email_bozza_guard_limiti_allegati) — il numero e il peso
> * [config.fn_check_email_allegato_documento](/dbzero/config/funzioni/fn_check_email_allegato_documento) — azienda e controparte del documento
> * [config.fn_email_bozza_da_documento](/dbzero/config/funzioni/fn_email_bozza_da_documento) — lo compone per allegare la stampa da cui la mail nasce
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la mail di un documento stampato
> * [Documenti e Stampe](/guide/documenti-e-stampe) — il file della stampa

---

### 🎯 Scopo Principale

Allega a una bozza di mail il file di una stampa emessa, e rende l'id dell'allegato. L'allegato **cita** il file
dove la stampa lo conserva: non ne fa una copia.

---

### Chi la può chiamare

Chi ha l'azione `invia_email`: il permesso si controlla in prima riga, prima di leggere la bozza. Lavora coi diritti
di chi la chiama: la bozza deve essere fra quelle che vede, e una bozza che non esiste e una che non si vede ricevono
la stessa risposta.

---

### ⭐ Si cita, non si copia

Nome, tipo MIME e peso dell'allegato sono quelli del file della stampa. Il file resta uno solo, nell'archivio delle
stampe, e non si cancella: la mail che lo ha spedito lo trova sempre.

Lo stesso file già allegato alla bozza non si allega due volte: il verbo rende la riga che c'è.

---

### Il file si cerca coi diritti di chi chiama

Una stampa che non esiste e una che chi chiama non vede hanno la stessa risposta. L'azienda e la controparte del
documento devono essere quelle della mail, o il documento non avere controparte: lo giudicano i guard della tabella.
Il numero e il peso li giudica `config.fn_email_bozza_guard_limiti_allegati`, come per un file caricato.

---

### Codici errore

* `E_EMAIL_FILE_STAMPA_NON_TROVATO` — il file non esiste o non si vede.
* `E_EMAIL_ALLEGATO_ALTRA_AZIENDA`, `E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE` — dal guard del documento.
* `E_EMAIL_ALLEGATI_LIMITE`, `E_EMAIL_ALLEGATO_TROPPO_GRANDE` — dal guard dei limiti.
* `E_EMAIL_BOZZA_NOT_FOUND`, `E_EMAIL_NON_BOZZA` — la bozza non c'è, non si vede, o non è più una bozza.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — l'allegato della stampa, il file non visto, il doppio allegato.

---

{% include-markdown "signature-core.md" %}
