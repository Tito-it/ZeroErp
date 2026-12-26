## 📘 Documentazione Concettuale – Tabella `config.email_allegato`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la bozza a cui l'allegato appartiene
> * [config.email_log](/dbzero/config/tabelle/email_log) — il tentativo con cui l'allegato è partito
> * [documenti.documenti_generati_file](/dbzero/documenti/tabelle/documenti_generati_file) — il file di una stampa, che un allegato può citare
> * [config.formati_file](/dbzero/config/tabelle/formati_file) — il vocabolario dei formati
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — gli allegati, i formati e i limiti
> * [Documenti e Stampe](/guide/documenti-e-stampe) — il documento stampato che si spedisce

---

### 🎯 Scopo Principale

La tabella `config.email_allegato` registra i **file allegati** a una mail. Il file non sta nel database: la riga
porta i suoi dati (nome, formato, dimensione) e dove trovarlo.

---

### Tre origini, due modi di trovare il file

| Origine | Che cos'è | Dove sta il file |
| --- | --- | --- |
| `UPLOAD` | caricato dall'operatore | `file_path`, nello storage degli allegati email |
| `TEMPLATE` | allegato di default di un template | `file_path` |
| `DOCUMENTO` | un documento stampato | `documento_generato_file_id`: il file è quello della stampa |

Una riga ha **uno solo** dei due riferimenti, e l'origine `DOCUMENTO` va sempre col file della stampa. L'allegato di un
documento **cita** il file: non lo copia. Il file citato non si cancella finché una mail lo cita.

---

### Una riga è della bozza oppure di un tentativo

* La riga **della bozza** ha solo `email_outbox_id`. Si aggiunge e si toglie finché la bozza è `DRAFT`.
* La riga **di un tentativo** ha solo `email_log_id`. Nasce alla conferma, come copia degli allegati che la bozza ha in
  quel momento, ed è storia: non si modifica e non si toglie, in nessuno stato della bozza.

Quando un tentativo fallisce senza più riprove e la bozza torna `DRAFT`, l'operatore lavora sulle righe della bozza; quelle del tentativo fallito
restano sul registro. La conferma successiva ne copia di nuove sul nuovo tentativo.

Una riga di un tentativo si scrive solo prima che il tentativo abbia provato a partire.

⚠️ Il database ammette ancora la strada precedente ai verbi: agganciare la riga della bozza al suo primo tentativo,
a bozza confermata. Da quel momento la riga è del tentativo, e vale la regola qui sopra.

---

### Che cosa si può allegare

* **Il formato.** Solo i formati di `config.email_formati_ammessi`, per ogni origine. La lista l'applicazione la legge
  soltanto.
* **Il numero e la dimensione.** I verbi della bozza li confrontano con i parametri `email_allegati_max_numero` ed
  `email_allegato_max_mb`, letti per l'azienda della mail.
* **Il documento giusto.** Un documento stampato si allega solo a una mail della sua azienda. Se il documento ha una
  controparte, deve essere quella della mail; un documento senza controparte si allega a ogni mail della sua azienda.
  Una mail di sistema non allega documenti: non ha un'azienda.

---

### Quando si cancella il file

Il file di un allegato caricato lo cancella l'applicazione, ma è il database a dire quando: i verbi che tolgono un
allegato o annullano una bozza rendono i percorsi che nessun'altra riga cita più. Un file ancora citato da un
tentativo resta.

---

### Chi vede un allegato

Un allegato si vede se si vede la sua mail, la bozza o il tentativo. Lo **scrive** solo chi può scrivere la mail
secondo la regola d'ambito: chi ha la sola lettura allargata (`consulta_email_tutte`) legge gli allegati dei colleghi
e non li tocca. Un allegato senza né bozza né tentativo non lo vede nessuno, e non si può scrivere.

---

### Codici errore

* `E_EMAIL_ALLEGATO_NON_BOZZA` — si tocca l'allegato di una bozza che non è più in `DRAFT`; dai verbi, `E_EMAIL_NON_BOZZA`.
* `E_EMAIL_ALLEGATO_DI_UN_TENTATIVO` — si modifica o si toglie un allegato già partito con un tentativo.
* `E_EMAIL_FORMATO_NON_AMMESSO` — il formato non è nella lista.
* `E_EMAIL_ALLEGATI_LIMITE`, `E_EMAIL_ALLEGATO_TROPPO_GRANDE` — numero o dimensione oltre il parametro.
* `E_EMAIL_ALLEGATO_ALTRA_AZIENDA`, `E_EMAIL_ALLEGATO_ALTRA_CONTROPARTE` — il documento non è della mail.
* `E_EMAIL_FILE_STAMPA_NON_TROVATO` — il file della stampa non esiste, o chi chiama non lo vede.
* `E_EMAIL_ALLEGATO_NOT_FOUND` — l'allegato da togliere non esiste, o chi chiama non lo vede.

---

### Test

* `db/pgtap/config/test-email-allegato-formato-documento-v1.sql` — il formato, il documento della stessa azienda e
  della stessa controparte, nei due versi.
* `db/pgtap/config/test-email-guard-solo-bozza.sql` — bozza e tentativo: che cosa si tocca e quando.
* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — i limiti, la copia alla conferma, i percorsi resi.
* `db/pgtap/config/test-email-formati-ammessi-v1.sql` — la lista dei formati.

---

### Note di migrazione

* 2026-12-20 — con la mail del documento stampato: l'origine `DOCUMENTO` e il file citato, i formati in una lista del
  database, i limiti nei parametri. Prima l'allegato, alla conferma, veniva agganciato anche al registro e spostato a
  ogni nuovo tentativo: ora ogni tentativo ha le sue righe.

---

{% include-markdown "signature-core.md" %}
