## 📘 Documentazione Concettuale – Funzione `dbops.fn_pgtap_crea_stampa`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [documenti.documenti_generati](/dbzero/documenti/tabelle/documenti_generati) — la stampa che nasce
> * [documenti.documenti_generati_file](/dbzero/documenti/tabelle/documenti_generati_file) — il PDF principale
>
> Approfondimento funzioni:
>
> * [dbops.fn_pgtap_stampa_con_pdf](/dbzero/dbops/funzioni/fn_pgtap_stampa_con_pdf) — fa nascere la stampa col PDF
> * [documenti.fn_pubblica_template_documento_versione](/dbzero/documenti/funzioni/fn_pubblica_template_documento_versione) — pubblica la versione del modello
>
> Guide:
>
> * [Come si scrive un test pgTAP](/guide/pgtap-come-si-scrive-un-test) — le fixture

---

### 🎯 Scopo Principale

Fixture dei pgTAP: la stampa emessa di un documento, in un colpo. Rende la stampa e il suo file principale.

---

### Che cosa costruisce

Dato il tipo di documento, la sua chiave (l'id o l'uid, quello che la sorgente usa) e l'azienda, crea il modello
dell'azienda per quel tipo se manca, con una versione pubblicata dal verbo di pubblicazione, e fa nascere la stampa
col PDF principale. Per pubblicare concede a chi chiama il permesso di gestire i modelli.

Una seconda stampa dello stesso documento riusa il modello e prende il progressivo successivo.

---

### Quando non si usa

Nei test in cui la stampa è l'**oggetto** e non la premessa: la stampa senza PDF principale, la chiave del documento,
la coerenza col modello, la numerazione, il modello standard. Lì la stampa si costruisce a mano, perché è proprio la
riga che il test vuole sbagliare.

---

### ⭐ Scrive coi diritti di chi chiama

Le scritture passano dalle policy di chi chiama: l'azienda della stampa è quella del contesto aperto dal test. Un
test che vuole la stampa di un'altra azienda apre prima quel contesto.

Solo per i pgTAP.

---

### Test

* La usano i pgTAP della mail del documento stampato (`db/pgtap/config/test-email-*`), quelli dei file e della storia
  di una stampa (`db/pgtap/documenti/test-documenti-generati-file.sql`, `test-documenti-generati-eventi.sql`), dei
  formati dei suoi allegati (`test-documenti-vocabolari-forma-v1.sql`) e della row level security dei satelliti
  (`db/pgtap/rls/test-rls-documenti-satelliti.sql`).

---

{% include-markdown "signature-core.md" %}
