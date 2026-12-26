## 📘 Documentazione Concettuale – Funzione `config.fn_check_email_allegato_documento`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — l'allegato che cita una stampa
> * [documenti.documenti_generati_file](/dbzero/documenti/tabelle/documenti_generati_file) — il file della stampa
>
> Approfondimento funzioni:
>
> * [config.trgfn_email_allegato_guard_documento](/dbzero/config/funzioni/trgfn_email_allegato_guard_documento) — la regola sull'allegato
> * [config.trgfn_email_outbox_guard_allegati_documento](/dbzero/config/funzioni/trgfn_email_outbox_guard_allegati_documento) — la regola sulla bozza che cambia
> * [script.fn_get_sorgente_controparte_sr_id](/dbzero/script/funzioni/fn_get_sorgente_controparte_sr_id) — la controparte del documento stampato
> * [script.fn_motivo_stampa_non_spedibile](/dbzero/script/funzioni/fn_motivo_stampa_non_spedibile) — i motivi che riguardano la stampa
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la controparte: di chi parla la mail
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — da dove viene la controparte

---

### 🎯 Scopo Principale

La check: il file di una stampa si può allegare a una mail di questa azienda e di questa controparte? Rende i motivi
del no, e un elenco vuoto se si allega.

---

### La regola

* La stampa deve essere **della stessa azienda** della mail. Una mail senza azienda, come quelle di sistema, non porta
  stampe.
* Il documento stampato deve avere **la controparte della mail**, o non averne.
* La stampa deve essere **spedibile per ciò che è**: non superata, e non di una fattura che lo SDI non ha ancora
  ricevuto. Questi due motivi li compone `script.fn_motivo_stampa_non_spedibile`, gli stessi del gesto «Invia per
  email».

⭐ Una mail ha una sola controparte: per questo l'ordine, la bolla e la fattura della stessa vendita si allegano
insieme, e il documento di un altro cliente no. L'azienda si giudica per prima, la stampa per ultima, e il motivo è
al più uno.

---

### Chi la legge

I due guard che tengono la regola nei due versi: quello sull'allegato, e quello sulla bozza che cambia azienda o
controparte. I valori della mail le arrivano come parametri, perché il guard della bozza la chiama prima che la riga
nuova sia scritta.

⭐ Il guard sull'allegato gira anche quando una bozza viene **confermata**: la conferma copia gli allegati sul
registro degli invii. Una bozza aperta quando la stampa era buona, e confermata dopo che è stata superata, è
rifiutata: si toglie l'allegato e si conferma di nuovo.

---

### ⭐ Perché legge coi diritti del proprietario

Il documento di un'altra azienda è proprio il caso da rifiutare, ed è quello che chi scrive non vede. Per la stessa
ragione i motivi di azienda e controparte **non portano valori**: del documento non esce niente. I motivi della
stampa portano il titolo, e arrivano solo a chi è dell'azienda e della controparte.

Un file che non esiste ha l'elenco vuoto: lo dice la chiave esterna. Non solleva di suo; solleva la lettura della
controparte se il catalogo delle sorgenti è incoerente.

---

### Codici errore

Come motivi, non sollevati: `E_EMAIL_ALLEGATO_ALTRA_AZIENDA`, `E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE`,
`E_EMAIL_DOCUMENTO_SUPERATO`, `E_EMAIL_FATTURA_NON_INVIATA_SDI`.

---

### Test

* `db/pgtap/config/test-email-allegato-formato-documento-v1.sql` — l'altra azienda, l'altra controparte, il
  documento senza controparte, la mail di sistema.
* `db/pgtap/documenti/test-stampa-non-spedibile-v1.sql` — l'allegato di una fattura non inviata, la conferma di una
  bozza con una stampa superata.

---

{% include-markdown "signature-core.md" %}
