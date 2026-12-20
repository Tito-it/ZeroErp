## 📘 Documentazione Concettuale – Tabella `config.email_formati_ammessi`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.formati_file](/dbzero/config/tabelle/formati_file) — il vocabolario dei formati: tipo ed estensione
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — gli allegati, che devono essere in un formato ammesso
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — gli allegati di una mail

---

### 🎯 Scopo Principale

La tabella `config.email_formati_ammessi` è la lista dei formati di file che una mail può allegare: ogni riga indica
un formato del vocabolario `config.formati_file`.

---

### La lista è del software

L'applicazione la legge soltanto. Un formato nuovo arriva con un aggiornamento, insieme a ciò che serve per
trattarlo: non è una scelta di configurazione dell'azienda.

Il database rifiuta un allegato il cui formato non è nella lista, qualunque sia la sua origine: caricato, di un
template o documento stampato.

---

### Codici errore

* `E_EMAIL_FORMATO_NON_AMMESSO` — lo solleva il guard degli allegati, non questa tabella.

---

### Test

* `db/pgtap/config/test-email-formati-ammessi-v1.sql` — la lista, e la sola lettura per l'applicazione.
* `db/pgtap/config/test-email-allegato-formato-documento-v1.sql` — il rifiuto di un formato fuori lista.

---

### Note di migrazione

* 2026-12-20 — nasce con i formati che prima erano un elenco nel codice dell'applicazione.

---

{% include-markdown "signature-core.md" %}
