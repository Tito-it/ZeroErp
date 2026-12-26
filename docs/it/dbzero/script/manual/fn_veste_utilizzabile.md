## 📘 Documentazione Concettuale – Funzione `script.fn_veste_utilizzabile`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste: interruttore e finestra
> * [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane) — il rapporto dell'operatore umano
>
> Approfondimento viste:
>
> * [anagrafiche.vw_accessi_altri](/dbzero/anagrafiche/views/vw_accessi_altri) — la mostra accanto allo stato della veste
>
> Approfondimento funzioni:
>
> * [script.fn_stato_veste](/dbzero/script/funzioni/fn_stato_veste) — a che punto è la veste, non se oggi apre
> * [script.fn_veste_della_sessione](/dbzero/script/funzioni/fn_veste_della_sessione) — la veste della sessione, rivalidata con questa regola
> * [script.fn_vesti_della_porta](/dbzero/script/funzioni/fn_vesti_della_porta) — le vesti che una porta apre
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — che cosa vuol dire «oggi»
> * [anagrafiche.fn_sync_auth_user_expired](/dbzero/anagrafiche/funzioni/fn_sync_auth_user_expired) — il batch notturno che riallinea la credenziale alle date
> * [script.fn_identita_super_admin_senza_scadenza](/dbzero/script/funzioni/fn_identita_super_admin_senza_scadenza) — l'anti-lockout, che non si fida delle date
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — stato e utilizzabilità di una veste
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le vesti di una credenziale

---

### 🎯 Scopo Principale

Dice se una veste vale oggi: accesa, nelle sue date, col soggetto attivo e, per l'operatore umano, col rapporto di
lavoro in corso. È la sola sede della regola: chi deve decidere se una veste lascia entrare, vede dei dati o tiene
accesa la credenziale chiede a questa funzione, e non riscrive le condizioni.

---

### Le quattro condizioni

| Condizione | Dove si legge |
| --- | --- |
| la veste è accesa | `identita_digitali.attivo` |
| oggi sta nella sua finestra, estremi compresi | `identita_digitali.valido_dal` / `valido_al` |
| il suo soggetto è attivo | `soggetti.attivo`, attraverso il ruolo del soggetto della veste |
| **solo per l'operatore umano**: il rapporto è attivo e oggi sta nella sua finestra | la risorsa umana dello stesso ruolo del soggetto (`risorse_umane.attivo`, `valido_dal`, `valido_al`) |

Risponde `false` per un id che non esiste e per `NULL`.

---

### Le scelte, e perché

* **Spenta e fuori date sono la stessa cosa.** Una veste ha un interruttore e una finestra, e può essere accesa ma
  scaduta, o non ancora valida. Per chi prova a entrare non cambia niente: in tutti i casi chiede
  all'amministratore, che le date le vede nel dettaglio. La funzione risponde sì o no, senza un motivo, e chi
  rifiuta usa un codice solo.
* **Per l'operatore conta il rapporto di lavoro.** Il drawer dell'operatore scrive la fine del rapporto, non quella
  della veste: con questa regola quella data chiude davvero l'accesso, senza tenere la stessa data in due tabelle.
  L'accesso finisce al più tardi quando finisce il rapporto.
* **L'identità tecnica di un processo non ha un rapporto.** È `OPERATORE` perché la row level security lo pretende,
  ma per costruzione non ha una risorsa umana: si riconosce da `identita_digitali.tecnica`, e per lei il rapporto
  non si chiede. Pretenderlo spegnerebbe i processi.
* **Un operatore umano senza rapporto non è utilizzabile.** Il modello non lo vieta (non c'è una chiave esterna fra
  veste e risorsa umana), la creazione dell'operatore non lo produce: davanti a uno stato che non dovrebbe esistere,
  la risposta è «no».
* **Il soggetto attivo.** Un soggetto si spegne solo quando nessun suo ruolo è acceso; quando si spegne o si
  riaccende, le credenziali delle sue vesti si riallineano (il trigger di sincronizzazione su
  `anagrafiche.soggetti`, che chiede questa regola).
* **«Oggi» è la data operativa** (`script.fn_data_operativa`): la data di oggi nel fuso dell'azienda, non in quello
  della sessione. Il backend non calcola date.
* **L'appartenenza della veste alla credenziale resta a chi chiama.** La funzione risponde sulla veste, non sulla
  sessione.

---

### ⚠️ Gira coi permessi di chi la chiama

È `SECURITY INVOKER`, e le vesti (`anagrafiche.identita_digitali`) sono sotto row level security: chi la chiama
senza vedere la veste riceve `false`, come per una veste che non esiste. Le altre tabelle che legge (ruoli del
soggetto, soggetti, risorse umane) non hanno row level security.

Non ne sono toccati i chiamanti `SECURITY DEFINER` del proprietario (`script.fn_veste_della_sessione`,
`script.fn_vesti_della_porta`, `script.fn_totp_obbligatorio`, `script.fn_get_identita_ba_perimetro`,
`anagrafiche.fn_sync_auth_user_is_active`), che vedono tutte le vesti. Per un chiamante `SECURITY INVOKER` la
risposta dipende da ciò che la sessione vede: «non la vedo» e «non vale» danno lo stesso `false`.

---

### Chi la legge

* **Accesso e sessione**: `script.fn_has_identita_attiva`, `script.fn_get_user_profile`,
  `script.fn_veste_della_sessione`, `script.fn_vesti_della_porta`, `script.fn_totp_obbligatorio`; nel backend il
  login, ogni richiesta, il refresh, il secondo passo del secondo fattore e il cambio password.
* **Super admin e profili**: `script.fn_is_super_admin_account`, `script.fn_identita_super_admin_senza_scadenza`
  (da cui passano i controlli dell'ultimo super admin), `script.fn_get_profili_accesso_applicabili`.
* **Perimetro e scope**: `script.fn_get_identita_sr_perimetro`, `script.fn_get_identita_ba_perimetro`,
  `script.fn_scope_identita_processo`, `ui.fn_lista_colonne_livello`, `script.fn_get_uo_id_for_user` (il reparto
  dell'operatore, per l'ambito delle mail).
* **Credenziale**: `anagrafiche.fn_sync_auth_user_is_active` e il batch notturno
  `anagrafiche.fn_sync_auth_user_expired`.
* **Viste e cruscotti**: `anagrafiche.vw_accessi_altri`, che la mostra come `utilizzabile` accanto allo stato della
  veste, e `script.fn_get_setup_status`.

---

### ⚠️ Il tempo non scrive niente

Una data che passa non fa scattare trigger. Per questo:

* la credenziale (`auth_user.is_active`) si riallinea alle date col batch notturno
  `anagrafiche.fn_sync_auth_user_expired`, che spegne gli scaduti e accende chi diventa valido quel giorno;
* l'anti-lockout chiede che resti sempre almeno un amministratore **senza scadenza**
  (`script.fn_identita_super_admin_senza_scadenza`): la data di fine si ferma quando viene scritta, perché il
  calendario non si ferma.

Non è inlineabile (un `EXISTS` è una sotto-interrogazione): il backend la chiama una volta per richiesta, le
funzioni di scope una volta per riga.

---

### Test

* `db/pgtap/script/test-fn-veste-utilizzabile-v1.sql` — la regola caso per caso (spenta, date, estremi, rapporto,
  identità tecnica, id assente o `NULL`), le sedi che rispondono come lei, il ritiro dei due codici delle date e il
  presidio che le sedi la leggano.

---

### Note di migrazione

* 2026-10-07 — nasce come sede unica: prima ogni punto ricopiava la regola a modo suo (chi guardava le date e chi
  no, chi il soggetto e chi no, e solo il profilo dell'utente guardava il rapporto). `E_UTENTE_NON_ATTIVO` ed
  `E_UTENTE_SCADUTO` si ritirano.

---

{% include-markdown "signature-core.md" %}
