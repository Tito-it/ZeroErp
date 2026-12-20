## 📘 Documentazione Concettuale – Funzione `script.fn_get_credenziale_per_email`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti della credenziale
>
> Approfondimento funzioni:
>
> * [script.fn_get_auth_user_id_for_email](/dbzero/script/funzioni/fn_get_auth_user_id_for_email) — trova la credenziale dell'email
> * [anagrafiche.fn_guard_riuso_credenziale_confermato](/dbzero/anagrafiche/funzioni/fn_guard_riuso_credenziale_confermato) — il rifiuto del riuso non confermato, che la legge
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la credenziale e le sue vesti

---

### 🎯 Scopo Principale

Dice quale credenziale porta un'email, con il suo username e le sue vesti. Serve all'amministratore che crea un
operatore o invita una persona e deve decidere se riusare l'accesso che quella persona ha già.

---

### Il dialog e il rifiuto mostrano la stessa cosa

È la sede unica di questa lettura. La leggono:

* il guard del consenso `anagrafiche.fn_guard_riuso_credenziale_confermato`, quando rifiuta un riuso non
  confermato con `E_CREDENZIALE_DA_CONFERMARE`; lo chiamano la creazione dell'operatore
  (`anagrafiche.fn_applica_crea_operatore`) e l'invito di una veste con l'email (`anagrafiche.fn_invita_veste`);
* il backend, per il dialog di conferma che mostra all'amministratore la credenziale trovata (creazione
  dell'operatore, invito al portale, primo amministratore).

---

### Che cosa risponde

| L'email… | Risposta |
| --- | --- |
| non ha una credenziale (anche NULL, vuota o di soli spazi) | nessuna riga |
| ha una credenziale senza vesti | una riga, con l'elenco delle vesti vuoto |
| ha una credenziale con delle vesti | una riga, con le vesti |

Ogni veste porta il ruolo applicativo, se è accesa e la denominazione del soggetto, in ordine di id. La credenziale
la trova `script.fn_get_auth_user_id_for_email`, con le sue regole: senza maiuscole, e con
`E_CREDENZIALE_EMAIL_AMBIGUA` se due credenziali portano la stessa email.

---

### ⭐ Nessun guard di permesso

Dire se un'email ha un accesso è un'informazione da amministratore, e la protegge la porta del backend riservata ai
super admin. Un guard qui cambierebbe il rifiuto del guard del consenso: chi non è super admin leggerebbe
`E_PERMESSO_NEGATO` al posto di `E_CREDENZIALE_DA_CONFERMARE`. La funzione è INVOKER: le vesti si leggono con la
visibilità di chi chiama.

---

### Codici errore

* `E_CREDENZIALE_EMAIL_AMBIGUA` — da `script.fn_get_auth_user_id_for_email`.

---

### Test

* `db/pgtap/script/test-fn-get-credenziale-per-email-v1.sql` — le tre risposte della tabella e l'ambiguità.

---

### Note di migrazione

* 2026-09-27 — nasce per il dialog di conferma del riuso: prima i dati del dialog stavano solo nel contesto
  dell'errore, che finisce nel log e al client non arriva.

---

{% include-markdown "signature-core.md" %}
