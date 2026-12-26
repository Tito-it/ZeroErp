## 📘 Documentazione Concettuale – Funzione `script.fn_resolve_emittente_for_user`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — l'emittente configurato dell'operatore, al più uno
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'emittente restituito
>
> Approfondimento funzioni:
>
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — se l'azienda scelta in alto è valida per l'utente
> * [script.trgfn_default_emittente_fiscale](/dbzero/script/funzioni/trgfn_default_emittente_fiscale) — l'emittente proposto su una riga nuova
> * [pagamenti.fn_get_emittente_distinta](/dbzero/pagamenti/funzioni/fn_get_emittente_distinta) — l'emittente di una distinta
> * [anagrafiche.fn_crea_reseller](/dbzero/anagrafiche/funzioni/fn_crea_reseller) — la nascita di un reseller
> * [script.fn_check_user_can_create_ba](/dbzero/script/funzioni/fn_check_user_can_create_ba) — la stessa riga di configurazione, letta per la creazione dei billing account
> * [script.fn_get_user_profile](/dbzero/script/funzioni/fn_get_user_profile) — il profilo, il cui blocco dell'emittente non segue la sessione
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — l'emittente di chi agisce e la scelta dell'azienda in alto
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — l'emittente scelto in sessione

---

### 🎯 Scopo Principale

Restituisce l'emittente fiscale **di chi agisce**: l'azienda scelta in alto nella sessione, se è valida per l'utente, altrimenti l'emittente configurato dell'utente, oppure nulla.

È la sede della domanda «su quale azienda legge e scrive questo utente adesso?»: la usano i default delle righe nuove, l'emittente delle distinte, la nascita di un reseller e il backend, per le dashboard e le preferenze delle liste.

---

### Prima l'azienda scelta, poi quella configurata

La regola è una sola, con due rami in ordine.

1. **L'azienda scelta in alto.** Se la sessione porta un emittente scelto, e quell'emittente è nel perimetro dell'utente secondo [fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope), la risposta è quella. È il ramo del super admin che ha scelto un'azienda, e di chiunque la sessione restringa.
2. **L'azienda configurata.** Altrimenti la risposta è la riga di configurazione dell'utente, al più una per utente.

Il controllo del primo ramo passa dalla sede del perimetro: la scelta in alto può solo **restringere**, mai allargare, per costruzione e non per una convenzione del backend. Una scelta fuori perimetro non è un errore: si ignora, e vale il secondo ramo.

| Chi chiede | Risposta |
| --- | --- |
| un utente con un'azienda scelta in alto e valida per lui | quell'azienda |
| un operatore configurato, senza scelta o con una scelta non valida | la sua azienda configurata |
| il super admin in «tutte le aziende» (nessuna scelta, nessuna riga) | nulla |
| un operatore non configurato | nulla |
| un'installazione senza emittenti, in cui il gestore è l'emittente | nulla |

Il nulla non è un errore: il significato lo decide chi chiama. Nessun ripiego sul gestore globale: non è l'azienda di nessuno che agisca.

---

### Restituisce l'emittente, non il soggetto-ruolo

La risposta è sempre la chiave dell'emittente fiscale, non il soggetto-ruolo dell'emittente. Chi ha bisogno del soggetto-ruolo (le tabelle di legame dei billing account e delle utility) lo legge dall'emittente.

---

### L'emittente configurato è attivo per costruzione

Il secondo ramo non filtra sull'emittente attivo: una riga di configurazione non può nascere su un emittente spento, e un emittente con righe di configurazione non si può spegnere (i trigger generici del genitore attivo e dei figli ne sono il presidio). Lo stesso vale per [fn_check_user_can_create_ba](/dbzero/script/funzioni/fn_check_user_can_create_ba), che legge la stessa riga.

---

### Che cosa non fa

* Non è il blocco dell'emittente del profilo: quello descrive l'utente e non segue l'azienda scelta in alto ([fn_get_user_profile](/dbzero/script/funzioni/fn_get_user_profile)).
* Non decide chi può creare un billing account senza emittente: è [fn_check_user_can_create_ba](/dbzero/script/funzioni/fn_check_user_can_create_ba).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — utente nullo o non positivo.

---

### Test

`db/pgtap/script/test-fn-resolve-emittente-for-user.sql` (i due rami e i casi di nulla) e `db/pgtap/script/test-emittente-attivo-impersonazione-scope.sql` (l'azienda scelta in alto, valida e non valida).

---

### Note di migrazione

* 2026-04-08 — nasce col modello operatore ↔ emittente uno a uno: al più una riga di configurazione per utente.
* 2026-08-04 — la regola diventa unica: prima l'azienda scelta in alto, se valida, poi quella configurata.

---

{% include-markdown "signature-core.md" %}
