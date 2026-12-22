## 📘 Documentazione Concettuale – Funzione `config.fn_email_bozza_annulla`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la bozza che passa a `CANCELLED`
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — gli allegati che si tolgono, e quelli che restano
>
> Approfondimento funzioni:
>
> * [config.fn_email_bozza_togli_allegato](/dbzero/config/funzioni/fn_email_bozza_togli_allegato) — lo stesso gesto per un allegato solo
> * [config.fn_email_bozza_prendi](/dbzero/config/funzioni/fn_email_bozza_prendi) — la bozza bloccata, o il rifiuto
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — una bozza non si cancella: si annulla

---

### 🎯 Scopo Principale

Annulla una bozza di mail: toglie i suoi allegati e la porta a `CANCELLED`, nella stessa transazione. Rende i percorsi
dei file caricati che nessuna riga cita più.

---

### Chi la può chiamare

Chi ha l'azione `invia_email`: il permesso si controlla in prima riga, prima di leggere la bozza. Lavora coi diritti
di chi la chiama: la bozza deve essere fra quelle che vede, e una bozza che non esiste e una che non si vede ricevono
la stessa risposta.

---

### ⭐ Si annulla, non si cancella

Una bozza che ha già un tentativo d'invio ha una storia nel registro, e la storia non si perde: per questo la bozza
non si cancella mai, si annulla. Anche una bozza senza destinatario si annulla.

Gli allegati della bozza si tolgono; le loro copie legate alle righe del registro, cioè agli invii già tentati,
restano.

---

### I file da togliere dallo storage

Il file sul disco non lo cancella il database: il verbo rende i percorsi dei file caricati che nessuna riga cita più,
e chi chiama li toglie **dopo il commit**. Un file ancora citato dalla storia di un invio non è nell'elenco. Il file di
una stampa non è mai nell'elenco: resta dove la stampa lo conserva.

---

### Codici errore

* `E_EMAIL_BOZZA_NOT_FOUND` — la bozza non c'è o non si vede.
* `E_EMAIL_NON_BOZZA` — la mail è in invio, partita o già annullata.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — l'annullo, i percorsi resi, gli allegati di un tentativo che
  restano.

---

{% include-markdown "signature-core.md" %}
