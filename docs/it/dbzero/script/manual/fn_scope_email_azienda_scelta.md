## 📘 Documentazione Concettuale – Funzione `script.fn_scope_email_azienda_scelta`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — le bozze
> * [config.email_log](/dbzero/config/tabelle/email_log) — il registro
>
> Approfondimento funzioni:
>
> * [script.fn_scope_email_ambito_perimetro](/dbzero/script/funzioni/fn_scope_email_ambito_perimetro) — la regola d'ambito, che la compone
> * [script.fn_scope_email_consulta_perimetro](/dbzero/script/funzioni/fn_scope_email_consulta_perimetro) — la lettura allargata, che la compone
> * [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) — il perimetro di chi guarda
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la posta si guarda dentro un'azienda scelta

---

### 🎯 Scopo Principale

La posta si guarda dentro un'azienda scelta: vero quando il perimetro di chi guarda è di una sola azienda, ed è
quella della mail.

---

### ⭐ Nessuno vede la posta di tutte le aziende

Un perimetro senza limiti, cioè il super admin che non ha scelto un'azienda, risponde falso, come un perimetro vuoto o
di più aziende e come una mail senza azienda. Per la posta il perimetro senza limiti vale «nessuna», non «tutte»:
chi apre la gestione delle mail sceglie un'azienda. Il resto del sistema legge lo stesso perimetro a modo suo.

---

### Sede unica

La compongono la regola d'ambito e la lettura allargata: la domanda «lavora dentro l'azienda di questa mail?» ha una
risposta sola. È pura e non legge tabelle, perché la chiamano le policy.

---

### Test

* `db/pgtap/script/test-fn-scope-email-ambito-perimetro-v1.sql` — il perimetro di una, di più, nessuna azienda, e
  senza limiti.
* `db/pgtap/script/test-policy-funzioni-cost-v1.sql` — è fra le funzioni economiche delle policy.

---

{% include-markdown "signature-core.md" %}
