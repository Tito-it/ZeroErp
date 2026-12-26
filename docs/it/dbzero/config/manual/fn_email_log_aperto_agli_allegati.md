## 📘 Documentazione Concettuale – Funzione `config.fn_email_log_aperto_agli_allegati`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_log](/dbzero/config/tabelle/email_log) — la riga del registro
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — la bozza in invio
> * [config.email_allegato](/dbzero/config/tabelle/email_allegato) — l'allegato da legare
>
> Approfondimento funzioni:
>
> * [config.fn_email_bozza_conferma](/dbzero/config/funzioni/fn_email_bozza_conferma) — l'istante in cui gli allegati si copiano sul registro
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — il registro non si riscrive

---

### 🎯 Scopo Principale

La lettura del guard degli allegati: a questa riga del registro delle mail si può legare un allegato, adesso?

---

### I due casi

* **La copia sul registro.** L'allegato nasce legato alla sola riga del registro: passa solo se la riga non è mai
  stata tentata ed è legata a una bozza in invio. È l'istante della conferma: dopo il primo tentativo la storia di
  quella riga è chiusa.
* **L'aggancio dalla bozza.** L'allegato è di una bozza a cui si scrive la riga del registro: passa solo se la riga è
  di quella stessa bozza e la bozza è in invio.

Risponde sì o no, e no anche per la riga che non esiste. Non solleva.

---

### ⭐ Perché legge coi diritti del proprietario

Chi scrive l'allegato può non vedere la riga del registro o la bozza, e il guard deciderebbe su un'assenza solo
apparente. La lettura vede le righe come sono.

---

### Test

* `db/pgtap/config/test-email-guard-solo-bozza.sql` — attraverso il guard: la copia alla conferma, il rifiuto dopo
  il primo tentativo, l'aggancio di un'altra bozza.

---

{% include-markdown "signature-core.md" %}
