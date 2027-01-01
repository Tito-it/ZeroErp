## 📘 Documentazione Concettuale – Funzione `config.fn_email_bozza_da_documento`

> **Ultimo aggiornamento**: 1 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [documenti.documenti_generati](/dbzero/documenti/tabelle/documenti_generati) — il documento stampato che si spedisce
> * [documenti.documenti_generati_file](/dbzero/documenti/tabelle/documenti_generati_file) — i suoi file, che la bozza cita
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la bozza che nasce
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni di riga, dove questa è iscritta
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la mail di un documento stampato
> * [Documenti e Stampe](/guide/documenti-e-stampe) — il documento generato e la sua storia

---

### 🎯 Scopo Principale

Apre la bozza della mail che accompagna un documento stampato: l'operatore la trova già con l'azienda, la
controparte, un destinatario proposto e i file della stampa allegati.

---

### Che cosa viene dal documento, e non si sceglie

* **L'azienda**: quella del documento.
* **La controparte**: quella del documento, letta dal catalogo dei tipi di documento. È ciò che mette la mail nello
  storico del cliente giusto.
* **Gli allegati**: tutti i file della stampa, citati e non copiati.
* **Il destinatario**, con una regola che dipende da chi scrive la bozza:
    * la bozza **di una persona** propone il contatto predefinito della controparte, se ha
      un indirizzo di posta ordinaria. Se non c'è, la bozza nasce senza destinatario e l'operatore lo scrive;
    * la bozza **del processo delle mail dell'area clienti**, che la prepara e la conferma senza che nessuno la
      guardi, qualunque sia l'ambito, prende fra i contatti
      predefiniti della controparte **il primo che ha un indirizzo**: dell'istanza del conto, poi del ruolo, poi
      del soggetto (`script.fn_contatto_predefinito_con_email`). Un predefinito senza indirizzo non ferma la ricerca.
      È lo stesso indirizzo che il lavoro del processo annuncia (`shop.fn_invio_lavoro`): la mail arriva a chi il
      lavoro ha detto.

---

### Che cosa sceglie chi chiama

* **L'ambito**: del reparto oppure personale. Chi non ha un reparto riceve sempre una bozza personale.
  Con l'ambito vanno il reparto e l'account di posta: li decide `config.fn_email_ambito_bozza`, la stessa regola
  di quando l'autore cambia l'ambito con `config.fn_email_bozza_modifica`.
* **Il testo**: oggetto e corpo arrivano già composti. La funzione non sceglie il template e non sostituisce le
  variabili: lo fa l'applicazione, che conosce il documento da descrivere.

---

### Quando rifiuta

Prima di creare qualunque cosa chiede alla check dell'azione, `script.fn_check_invia_email_documento`, se il documento
si può spedire, e solleva il primo motivo. Sono gli stessi motivi che la lista mostra accanto all'azione, letti da
`documenti.vw_documenti_generati_azioni`: chi vede l'azione libera non riceve un rifiuto.

I limiti di numero e dimensione degli allegati valgono anche qui.

---

### Codici errore

* `E_EMAIL_DOCUMENTO_NON_TROVATO` — il documento non esiste, o chi chiama non lo vede.
* `E_EMAIL_AZIENDA_NON_SCELTA` — non si sta lavorando dentro una sola azienda.
* `E_EMAIL_DOCUMENTO_SENZA_FILE` — il documento non ha un file da allegare.
* `E_VALIDAZIONE` — manca l'ambito.
* `E_EMAIL_BOZZA_AMBITO_NON_AMMESSO` — l'ambito non è né di reparto né personale (per esempio `SISTEMA`): non lo sceglie una
  persona, è il chiamante che sbaglia.
* Quelli dei verbi che compone: il permesso `invia_email`, i limiti degli allegati.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — la bozza di un documento: azienda, controparte, destinatario,
  allegati, i rifiuti.
* `db/pgtap/shop/test-area-clienti-fattura-mail-v1.sql` (27, 28) — il destinatario della bozza del processo è quello
  del suo lavoro; sulla stessa stampa, con lo stesso ambito, la bozza di un operatore resta senza.
* `db/pgtap/config/test-email-bozza-ambito-v1.sql` — l'ambito: reparto e account che lo seguono, chi lo cambia.
* `db/pgtap/dbops/test-azioni-riga-registro-v1.sql` — l'azione è iscritta col suo verbo e la sua check.

---

{% include-markdown "signature-core.md" %}
