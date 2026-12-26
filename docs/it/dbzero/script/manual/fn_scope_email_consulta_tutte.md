## 📘 Documentazione Concettuale – Funzione `script.fn_scope_email_consulta_tutte`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_outbox](/dbzero/config/tabelle/email_outbox) — le policy di lettura che la chiamano
> * [config.email_log](/dbzero/config/tabelle/email_log) — idem
>
> Approfondimento funzioni:
>
> * [script.fn_check_azione_processo](/dbzero/script/funzioni/fn_check_azione_processo) — la regola dell'azione
> * [script.fn_scope_email_consulta_perimetro](/dbzero/script/funzioni/fn_scope_email_consulta_perimetro) — chi riceve la sua risposta
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — due permessi: spedire, e leggere la posta dei colleghi
> * [Architettura permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — le azioni di processo

---

### 🎯 Scopo Principale

Chi guarda ha l'azione `consulta_email_tutte`, cioè legge le mail di reparto e personali dei colleghi nella sua
azienda?

---

### Il nome dell'azione, per la posta

La regola dell'azione è quella di tutte le azioni (profili, eccezioni, tetto d'area); qui sta il nome dell'azione per
la posta. Senza un utente la risposta è no.

---

### ⭐ Perché un involucro

Una policy che chiamasse direttamente la regola delle azioni potrebbe farla valutare per ogni riga. Questa funzione
dichiara il suo costo alto: le policy di lettura la calcolano una volta per istruzione e passano la risposta alla
lettura allargata.

---

### Test

* `db/pgtap/rls/test-rls-email-ambito-reparto-operatore.sql` — attraverso le policy: chi ha l'azione e chi no.

---

{% include-markdown "signature-core.md" %}
