## 📘 Documentazione Concettuale – Funzione `script.fn_is_proprietario_tabella`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.trgfn_doc_stato_solo_dal_verbo](/dbzero/script/funzioni/trgfn_doc_stato_solo_dal_verbo) — un guard che la usa: lo stato di un documento cambia solo dal verbo
> * [magazzino.trgfn_documento_interno_guard_stato_strada](/dbzero/magazzino/funzioni/trgfn_documento_interno_guard_stato_strada) — un altro guard che la usa
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il guard che chiede chi agisce, non chi esegue
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — idem, per il super admin
>
> Guide:
>
> * [Architettura dei permessi — il permesso nel verbo di scrittura](/guide/architettura-permessi-e-autorizzazioni#74-il-permesso-nel-verbo-di-scrittura) — il modello «una scrittura = un verbo»

---

### 🎯 Scopo Principale

Risponde a una domanda sola: chi sta eseguendo questa istruzione è il proprietario della tabella?

È il modo in cui un guard capisce da dove arriva una scrittura. Nel modello «una scrittura = un verbo» l'app non scrive direttamente sulle tabelle protette: chiama un verbo, cioè una funzione che gira con i privilegi del proprietario. Dentro il verbo chi esegue è il proprietario, e la risposta è sì. Quando è l'app a scrivere da sola, la risposta è no.

---

### ⚠️ Il ruolo del database, non la persona

Non va confusa con `fn_guard_azione` e `fn_guard_super_admin`. Quelle guardano **la persona** che agisce (l'utente dichiarato dal backend). Questa guarda **il ruolo del database** che esegue: dice se la scrittura passa da un verbo, non chi l'ha chiesta.

---

### Che cosa risponde

| Situazione | Esito |
| --- | --- |
| dentro un verbo del proprietario, oppure durante il migrate | sì |
| un ruolo che ha i privilegi del proprietario, compreso un superuser | sì |
| l'app che scrive direttamente | no |
| tabella nulla o inesistente | no: nel dubbio, no |

È un predicato: risponde e non blocca. Chi la usa decide che cosa fare del no, di solito sollevando il proprio codice d'errore. In un trigger si passa la tabella su cui il trigger è montato.

Il proprietario non è scritto da nessuna parte: si legge dal catalogo, perché cambia da un database all'altro (chi migra è il proprietario).

---

### ⛔ Deve restare SECURITY INVOKER

Se girasse con i privilegi del suo proprietario, vedrebbe sempre il proprietario come esecutore e direbbe sì a chiunque. Il pgTAP lo controlla.

---

### Che cosa non protegge

Il limite è quello del modello: protegge da un backend **che sbaglia**, non da uno manomesso, e non ferma il proprietario. Un amministratore del database che scrive come proprietario passa. È voluto.

---

### Test

`db/pgtap/script/test-fn-is-proprietario-tabella-v1.sql` (le risposte, la forma INVOKER) e, fra i consumatori, `db/pgtap/magazzino/test-documenti-interni-guard-v1.sql`.

---

### Note di migrazione

* 2026-09-25 — nasce alla seconda occorrenza della stessa regola: la prima stava nel guard della dichiarazione `multi_emittente` delle liste, che nello stesso giro passa da qui.

---

{% include-markdown "signature-core.md" %}
