## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_identita_digitali_sync_auth_user_active`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le vesti su cui il trigger scatta
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_sync_auth_user_is_active](/dbzero/anagrafiche/funzioni/fn_sync_auth_user_is_active) — la funzione a cui delega
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — la regola «la veste vale oggi»
> * [anagrafiche.trgfn_risorse_umane_sync_auth_user_active](/dbzero/anagrafiche/funzioni/trgfn_risorse_umane_sync_auth_user_active) — il gemello sul rapporto
> * [anagrafiche.fn_sync_auth_user_expired](/dbzero/anagrafiche/funzioni/fn_sync_auth_user_expired) — il passaggio periodico che copre ciò che il trigger non vede
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — vesti, credenziali e il blocco del login

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_identita_digitali_sync_auth_user_active` riallinea `django.auth_user.is_active` della credenziale
di una veste ogni volta che la veste nasce, se ne va o cambia in ciò che decide se è utilizzabile.

---

### Scatta su sette colonne, senza confrontarle

Il trigger scatta dopo l'inserimento e la cancellazione di una veste, e dopo ogni modifica che nomina `attivo`,
`valido_dal`, `valido_al`, `ruolo_applicativo`, `auth_user_id`, `soggetto_ruolo_id` o `tecnica`: le ultime due,
per l'operatore, cambiano il rapporto che la regola guarda. Non confronta il valore vecchio col nuovo: una modifica che
riscrive una di queste colonne con lo stesso valore lo fa scattare lo stesso. Non costa niente di più che una
lettura, perché `fn_sync_auth_user_is_active` scrive la credenziale solo se il suo stato cambia.

Le altre colonne (`meta`, `invito_inviato_at`, le colonne di audit) non lo fanno scattare.

---

### Guarda la credenziale che la veste ha, e quella che lascia

Il trigger passa a `fn_sync_auth_user_is_active` la credenziale della veste; sulla cancellazione quella che la veste
lascia, e quando la veste passa a un'altra credenziale **tutte e due**. Non decide niente da solo: che la credenziale
debba essere accesa lo calcola la funzione, sull'insieme di tutte le sue vesti. Una veste che si spegne spegne la
credenziale solo se non le resta un'altra veste utilizzabile; una credenziale rimasta senza vesti si spegne.

---

### Arriva dopo i controlli della riga

Il trigger è dell'ultima fase, dopo la scrittura: una veste che i controlli rifiutano (il tipo incoerente col ruolo,
la credenziale che mescolerebbe persona e macchina, l'ultimo amministratore) non arriva fin qui. Gira nella stessa
transazione di chi scrive, coi suoi permessi.

---

{% include-markdown "it/dbzero/anagrafiche/_sincronizzazione-accesso.md" %}

---

### Codici errore

Il trigger non ne solleva di suoi. `fn_sync_auth_user_is_active` rifiuta una credenziale assente o non positiva con
`E_PARAMETRO_INVALIDO`, ma qui la colonna `auth_user_id` è obbligatoria.

---

### Test

* `db/pgtap/anagrafiche/test-veste-operatore-spenta-v1.sql` — spegnere e riaccendere la veste operatore spegne e
  riaccende la credenziale.
* `db/pgtap/anagrafiche/test-sync-auth-user-is-active-multi-role.sql` e
  `db/pgtap/anagrafiche/test-fn-sync-auth-user-is-active-or.sql` — le vesti dei portali e dello shop, e più vesti
  sulla stessa credenziale. Sono **rossi** in baseline.

* `db/pgtap/anagrafiche/test-vesti-sync-e-guard-v1.sql` — la cancellazione dell'ultima veste spegne la
  credenziale; la veste spostata su un'altra credenziale spegne quella di prima e accende la nuova.

Nessun test prova il cambio di `soggetto_ruolo_id` o di `tecnica`.

---

### Note di migrazione

* 2026-04 — nasce con `identita_digitali`, accanto al trigger del ponte `risorse_umane_auth_user`.
* 2026-09-12 — il ponte è ritirato: le vesti sono l'unica sede del legame fra un ruolo e la credenziale.
* 2026-10-02 — `DISABILITATO` non è più un tipo di veste: una veste si spegne con `attivo = false`.
* 2026-11-25 — scatta anche sulla cancellazione e sul cambio di `soggetto_ruolo_id` e `tecnica`, e riallinea anche
  la credenziale che la veste lascia.

---

{% include-markdown "signature-core.md" %}
