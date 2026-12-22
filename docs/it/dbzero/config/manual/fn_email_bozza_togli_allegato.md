## 📘 Documentazione Concettuale – Funzione `config.fn_email_bozza_togli_allegato`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — la riga che si toglie
>
> Approfondimento funzioni:
>
> * [config.fn_email_bozza_annulla](/dbzero/config/funzioni/fn_email_bozza_annulla) — lo stesso gesto per tutti gli allegati, annullando la bozza
> * [config.fn_email_bozza_allega_file](/dbzero/config/funzioni/fn_email_bozza_allega_file) — il gesto inverso
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — gli allegati di un tentativo sono storia

---

### 🎯 Scopo Principale

Toglie un allegato da una bozza di mail. Rende il percorso del file caricato quando nessuna riga lo cita più.

---

### Chi la può chiamare

Chi ha l'azione `invia_email`: il permesso si controlla in prima riga, prima di leggere la bozza. Lavora coi diritti
di chi la chiama: la bozza deve essere fra quelle che vede, e una bozza che non esiste e una che non si vede ricevono
la stessa risposta.

---

### Il file sullo storage

Il file sul disco lo toglie chi chiama, **dopo il commit**, e solo se il verbo ne rende il percorso. Non lo rende
quando il file è ancora citato dalla storia di un invio, né quando l'allegato è il file di una stampa, che resta
dov'è.

---

### ⛔ L'allegato di un tentativo non si toglie

Si toglie solo l'allegato della bozza. Quello legato a una riga del registro è ciò che è partito con quel tentativo:
è storia, e il guard della tabella lo rifiuta anche quando la bozza è tornata modificabile.

---

### Codici errore

* `E_EMAIL_ALLEGATO_NOT_FOUND` — l'allegato non esiste o non si vede.
* `E_EMAIL_NON_BOZZA` — la mail non è più in bozza.
* `E_EMAIL_ALLEGATO_DI_UN_TENTATIVO` — dal guard della tabella.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — il percorso reso, il file ancora citato, la stampa.

---

{% include-markdown "signature-core.md" %}
