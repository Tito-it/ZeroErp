## 📘 Documentazione Concettuale – Funzione `script.fn_guard_super_admin`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — la regola che applica, la stessa del backend
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il gemello per le azioni di processo
> * [script.fn_guard_utente_stesso](/dbzero/script/funzioni/fn_guard_utente_stesso) — il gemello per le cose proprie di una persona
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) — da dove il verbo prende l'utente che passa al guard
>
> Guide:
>
> * [Architettura dei permessi — il permesso nel verbo di scrittura](/guide/architettura-permessi-e-autorizzazioni#74-il-permesso-nel-verbo-di-scrittura) — quale guard per quale verbo

---

### 🎯 Scopo Principale

Il guard con cui un verbo di scrittura chiede che chi agisce sia un super admin: si chiama nella prima riga del verbo, e se la risposta è no il verbo si ferma prima di toccare qualunque cosa.

---

### Le porte che non sono un'area

Serve dove un'operazione appartiene all'amministrazione del software e non a un'area funzionale: l'amministrazione non è un'area del catalogo, è una porta del backend riservata ai super admin. Un'azione di processo non avrebbe un'area a cui appartenere; il verbo chiede la stessa regola della porta.

Lo chiamano i verbi della gestione degli accessi e dell'impianto: profili d'accesso e loro legami, eccezioni del singolo utente, credenziali e secondo fattore, utenti tecnici, ambito delle aziende di un utente, porte d'accesso delle aziende, creazione degli operatori, la gestione delle vesti per i tipi che non hanno un'area, e le correzioni di struttura del catalogo. Il verbo generico del pannello di configurazione lo chiama per le tabelle riservate al super admin.

---

### Che cosa risponde

| Situazione | Esito |
| --- | --- |
| chi agisce è super admin, in veste OPERATORE | niente: il verbo prosegue |
| chi agisce non è super admin | `E_PERMESSO_NEGATO`, lo stesso codice del backend |
| è super admin ma entra in un'altra veste | `E_PERMESSO_NEGATO`: il controllo della veste è di `script.fn_is_super_admin` |
| nessun utente in sessione | `E_PERMESSO_NEGATO`, con il segno «senza utente» nel contesto |

L'utente arriva come parametro: il verbo lo legge con `script.fn_utente_di_sessione`.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non è super admin nella veste di sessione, o non c'è un utente in sessione.

---

### Test

* `db/pgtap/config/test-credenziale-blocco-admin-v1.sql` — il blocco della credenziale riservato al super admin.
* `db/pgtap/config/test-credenziali-porta-v1.sql` — le porte delle credenziali.

---

### Note di migrazione

* 2026-09-25 — nasce coi due verbi di blocco e sblocco della credenziale: era la seconda occorrenza dello stesso controllo, quindi un building block.

---

{% include-markdown "signature-core.md" %}
