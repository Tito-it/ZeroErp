## 📘 Documentazione Concettuale – Funzione `config.fn_email_log_scrivi_esito`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_log](/dbzero/config/tabelle/email_log) — la riga su cui scrive l'esito
>
> Approfondimento funzioni:
>
> * [config.fn_email_chiudi_esito](/dbzero/config/funzioni/fn_email_chiudi_esito) — la porta per le mail delle aziende
> * [config.fn_chiudi_email_sistema](/dbzero/config/funzioni/fn_chiudi_email_sistema) — la porta per le mail di sistema
> * [config.trgfn_email_log_guard_registro](/dbzero/config/funzioni/trgfn_email_log_guard_registro) — giudica che l'esito sia ancora aperto
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la coda, l'esito

---

### 🎯 Scopo Principale

Scrive l'esito di un tentativo d'invio sulla riga del registro delle mail: lo stato, l'errore, la data d'invio e
l'account quando arrivano, un tentativo in più. È il pezzo comune delle due porte dell'esito.

---

### ⭐ Qui non si decide chi né quale

Le due porte, quella delle mail di sistema e quella delle mail delle aziende, decidono **chi** può chiudere **quale**
riga; poi chiamano questo pezzo, che scrive soltanto. Un valore che non arriva lascia la colonna com'è.

Che l'esito sia ancora aperto non lo giudica lei: lo giudica il guard del registro, che vale per ogni strada.

---

### Gli stati ammessi

`SENT`, `FAILED`, `RETRY`, `SIMULATA`: il vocabolario dello stato del registro meno `PENDING`, perché qui si chiude un
tentativo e non si rimette in coda una mail. È la seconda sede di quel vocabolario, accanto al vincolo della tabella.

---

### Codici errore

* `E_VALIDAZIONE` — lo stato non è fra quelli ammessi.
* `E_EMAIL_LOG_ESITO_CHIUSO` — la riga ha già un esito finale: dal guard del registro.

---

### Test

* `db/pgtap/config/test-email-esito-v1.sql`, `db/pgtap/config/test-fn-email-sistema.sql` — attraverso le due porte.

---

{% include-markdown "signature-core.md" %}
