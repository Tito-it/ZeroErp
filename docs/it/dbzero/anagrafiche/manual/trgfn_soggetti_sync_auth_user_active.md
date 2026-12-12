## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_sync_auth_user_active`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — la tabella su cui è montato
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti sui ruoli del soggetto
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_sync_auth_user_is_active](/dbzero/anagrafiche/funzioni/fn_sync_auth_user_is_active) — la funzione che decide e scrive
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — «il soggetto è attivo» è una sua condizione
> * [anagrafiche.trgfn_soggetti_guard_ruoli_accesi](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_ruoli_accesi) — il soggetto si spegne solo coi ruoli spenti
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la sincronizzazione di `is_active`
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — «Lo spegnimento del soggetto»

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_sync_auth_user_active` è il trigger che, dopo lo spegnimento o la riaccensione di un
soggetto, riallinea l'accesso di ogni credenziale che ha una veste su un ruolo del soggetto.

---

### Perché il soggetto

Una veste è utilizzabile solo se il suo soggetto è attivo (`script.fn_veste_utilizzabile`). Il soggetto si spegne
solo coi ruoli spenti, ma la veste di un ruolo spento può essere ancora accesa: un fornitore spento col suo
accesso al portale. Senza questo trigger la credenziale resterebbe accesa fino al passaggio periodico.

Il trigger scatta dopo la modifica, solo quando `attivo` cambia davvero, nei due versi. Per ogni credenziale con
una veste su un ruolo del soggetto, una volta sola e in ordine, chiama `anagrafiche.fn_sync_auth_user_is_active`:
decide quella funzione, sull'insieme delle vesti della credenziale. Una credenziale che ha un'altra veste
utilizzabile, su un altro soggetto, resta accesa.

Il trigger non scrive `anagrafiche.soggetti`.

---

### Perché `SECURITY DEFINER`

Le vesti sono sotto la row level security dello scope emittente: l'operatore di un'azienda vede solo le vesti
della sua. Lo spegnimento del soggetto riguarda le credenziali di ogni azienda, e il trigger le cerca tutte, da
proprietario, col `search_path` fissato.

---

### Codici errore

Nessuno suo.

---

### Test

* `db/pgtap/anagrafiche/test-spegnimento-soggetto-v1.sql` (6) — la sincronizzazione scatta sul cambio di `attivo`
  del soggetto, dopo la modifica.
* `db/pgtap/rls/test-rls-vesti-scope-emittente-v1.sql` (16) — è fra le regole su tutte le vesti: `SECURITY
  DEFINER`, col `search_path` fissato, e `PUBLIC` non la esegue.

Il riallineamento di una credenziale vera allo spegnimento del soggetto non è costruito: il test lo prova sulla
forma del montaggio.

---

{% include-markdown "it/dbzero/anagrafiche/_sincronizzazione-accesso.md" %}

---

{% include-markdown "it/dbzero/anagrafiche/_soggetto-acceso.md" %}

---

{% include-markdown "signature-core.md" %}
