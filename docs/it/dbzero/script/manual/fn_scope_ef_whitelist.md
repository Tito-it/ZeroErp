## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ef_whitelist`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.scope_policy](/dbzero/config/tabelle/scope_policy) — il registro che la nomina come funzione della regola `EF_WHITELIST`
>
> Approfondimento funzioni:
>
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la domanda su un'azienda sola, a cui delega
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto che le policy usano al suo posto
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — il registro delle regole di scope
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Dice se un utente vede una certa azienda, passando la domanda a `fn_check_user_emittente_scope`: è la funzione della regola `EF_WHITELIST` nel registro `config.scope_policy`.

---

### Le risposte sono quelle della domanda su un'azienda sola

Non ha logica propria. Ne seguono le risposte:

| Chi chiede | Risposta |
| --- | --- |
| nessun utente | falso |
| super admin | vero |
| operatore senza veste utilizzabile | falso |
| operatore senza aziende assegnate | falso |
| operatore, azienda fra le sue | vero |
| operatore, azienda non sua | falso |
| un'azienda di lavoro in sessione, azienda diversa | falso, anche per il super admin |

---

### ⛔ Non si usa in una policy

In una policy ricalcolerebbe il perimetro dell'utente a ogni riga. Le policy usano `fn_scope_ef_perimetro`, col
perimetro calcolato una volta per istruzione, e il presidio delle policy non ammette questa funzione.

---

### ⚠️ Che cosa oggi non copre

* **Nessuno la chiama.** Nessuna policy, nessuna funzione e nessun file del backend la usa: la nominano solo la riga
  `EF_WHITELIST` di `config.scope_policy` e i pgTAP. Quel registro, a sua volta, non lo legge nessun oggetto del
  database: non governa le policy.
* **La descrizione della regola nel registro è falsa**: dice che senza aziende assegnate si vedono tutte, mentre la
  risposta è no.

---

### Test

* `db/pgtap/script/test-fn-scope-ef-whitelist.sql` — le risposte, caso per caso.

---

### Note di migrazione

* 2026-06-01 — smette di riscrivere la regola e la passa alla domanda su un'azienda sola; cambiano i parametri, da
  identità e soggetto_ruolo a utente e chiave dell'azienda.
* 2026-10-18 — le policy smettono di chiamarla e passano a `fn_scope_ef_perimetro`
  (`brief-db-plancache-funzioni-con-query-incorporate`).

---

{% include-markdown "signature-core.md" %}
