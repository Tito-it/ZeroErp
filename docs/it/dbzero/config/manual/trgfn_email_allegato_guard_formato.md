## 📘 Documentazione Concettuale – Trigger function `config.trgfn_email_allegato_guard_formato`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — dove è montato
> * [config.email_formati_ammessi](/dbzero/config/tabelle/email_formati_ammessi) — l'elenco dei formati ammessi
> * [config.formati_file](/dbzero/config/tabelle/formati_file) — il vocabolario dei formati
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — gli allegati: formati e limiti

---

### 🎯 Scopo Principale

Il guard del formato: il tipo MIME di un allegato di una mail è fra i formati che la posta ammette.

---

### Un elenco solo, per ogni strada

I formati ammessi sono quelli elencati nella tabella di abbinamento della posta, sul vocabolario comune dei formati.
Vale per ogni origine dell'allegato (caricato, del template, della stampa) e per ogni strada che lo scrive.

Il confronto è in minuscolo. In modifica giudica solo il valore che cambia: il salvataggio che riscrive la riga
uguale passa.

---

### Codici errore

* `E_EMAIL_FORMATO_NON_AMMESSO` — col nome del file e il formato.

---

### Test

* `db/pgtap/config/test-email-allegato-formato-documento-v1.sql` — il formato ammesso, quello rifiutato, il
  maiuscolo, la riga riscritta uguale.

---

{% include-markdown "signature-core.md" %}
