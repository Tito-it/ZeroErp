## 📘 Documentazione Concettuale – Funzione `script.fn_get_user_profile`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste del profilo
> * [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane) — il rapporto di lavoro dell'operatore
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — l'emittente configurato dell'operatore
>
> Approfondimento funzioni:
>
> * [script.fn_veste_di_riferimento](/dbzero/script/funzioni/fn_veste_di_riferimento) — la veste OPERATORE quando la sessione non ne porta una
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — se la veste si può usare oggi
> * [script.fn_veste_della_sessione](/dbzero/script/funzioni/fn_veste_della_sessione) — la validazione della veste quando il backend scrive le GUC
> * [script.fn_get_soggetto_dati_by_ruolo](/dbzero/script/funzioni/fn_get_soggetto_dati_by_ruolo) — i dati del soggetto, della veste e dell'emittente
> * [script.fn_is_super_admin](/dbzero/script/funzioni/fn_is_super_admin) — il bypass, sensibile alla veste di sessione
> * [script.fn_get_user_permissions_map](/dbzero/script/funzioni/fn_get_user_permissions_map) — la mappa delle aree
> * [script.fn_get_user_actions_map](/dbzero/script/funzioni/fn_get_user_actions_map) — la mappa delle azioni
> * [script.fn_get_user_object_permissions_map](/dbzero/script/funzioni/fn_get_user_object_permissions_map) — la mappa degli oggetti
> * [script.fn_resolve_emittente_for_user](/dbzero/script/funzioni/fn_resolve_emittente_for_user) — l'emittente di chi agisce, che il blocco dell'emittente non è
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — le vesti di una credenziale
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — il contesto della sessione che il profilo legge

---

### 🎯 Scopo Principale

Restituisce in una chiamata il profilo dell'utente collegato, nella veste della sua sessione: credenziale, veste, soggetto, rapporto di lavoro ed emittente dell'operatore, permessi e obbligo di cambiare la password.

È la sede del profilo che il backend espone come «chi sono io»: i dati e i permessi arrivano insieme, dalle funzioni di dominio che li calcolano.

---

### Di quale veste è il profilo

Una credenziale porta più vesti: la stessa persona può essere operatore, e cliente di una o più aziende. Il profilo è di **quella con cui è entrata**.

| Chi chiede | La veste del profilo |
| --- | --- |
| la sessione della credenziale stessa, con la sua identità di sessione | quella della sessione, di qualunque tipo |
| nessuna identità di sessione (psql, un processo, un test), o la sessione di un altro operatore | la veste `OPERATORE` [di riferimento](/dbzero/script/funzioni/fn_veste_di_riferimento): l'accesa, o la spenta più recente |
| una sessione di portale senza la sua identità, o che chiede la credenziale di un altro | nessuna: rifiuto |
| una sessione che porta una veste ma non ne dichiara il tipo, o ne dichiara un altro | nessuna: rifiuto |

⛔ Le ultime due righe non sono casi da coprire con un ripiego. Il ripiego sull'operatore mostrerebbe a una sessione di portale il nome e i dati di un'altra veste. E il super admin e le mappe dei permessi leggono il tipo della sessione, non la veste: con una veste di cliente senza il suo tipo, il profilo direbbe `CLIENTE` coi poteri dell'operatore.

La veste della sessione non è un parametro: il backend l'ha già validata quando ha scritto il contesto ([fn_veste_della_sessione](/dbzero/script/funzioni/fn_veste_della_sessione)), e da lì la leggono anche i permessi del profilo.

---

### ⛔ Una veste che non si può usare oggi non entra

La veste del profilo deve essere **utilizzabile oggi** secondo [fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile): accesa e nelle sue date, col soggetto attivo e, per l'operatore, col rapporto di lavoro acceso e nelle sue date. Spenta o fuori date è lo stesso esito, con un codice solo: chi non entra chiede all'amministratore, che le date le vede nel dettaglio.

⭐ **La veste di operatore spenta non chiude quella di cliente.** Conta la sola veste della sessione: chi non lavora più per l'azienda, ma ne resta cliente, entra dal portale.

Una veste OPERATORE senza rapporto di lavoro è un difetto dei dati, non un accesso chiuso: si rifiuta prima, con un codice diverso.

---

### Gli stessi blocchi per ogni veste

Il profilo ha sempre gli stessi blocchi, qualunque sia la veste; cambia che cosa contengono.

| Blocco | Operatore | Cliente, fornitore |
| --- | --- | --- |
| `utente` | la credenziale | la credenziale |
| `ruolo_applicativo` | `OPERATORE` | il tipo della veste |
| `soggetto` | il soggetto del rapporto di lavoro | il soggetto per cui è entrato |
| `risorse_umane` | il rapporto di lavoro, con qualifica e unità organizzativa | vuoto |
| `emittente` | l'emittente configurato, o vuoto | vuoto |
| `is_super_admin` | secondo i profili | no |
| `permessi_area` | secondo i profili | `BLOCCATO` su ogni area |
| `azioni_abilitate` | secondo i profili | negata ogni azione |
| `permessi_oggetto` | secondo i profili, col tetto dell'area | `BLOCCATO` su ogni oggetto |
| `deve_cambiare_password` | della credenziale | della credenziale |

* Il tipo della veste e il soggetto si leggono dalla stessa riga: non possono dire cose diverse.
* Il super admin e le tre mappe dei permessi vengono dalle loro sedi, che leggono il contesto della sessione: fuori dalla veste OPERATORE il bypass non c'è e ogni voce è chiusa, anche per chi da operatore è super admin.
* I blocchi `soggetto` ed `emittente` portano l'impronta dell'immagine del loro soggetto ([soggetti_immagini](/dbzero/anagrafiche/tabelle/soggetti_immagini)): la foto della persona, il logo dell'azienda. Vuota se non c'è. Chi mostra il profilo sa da lì se chiedere l'immagine, e quando è cambiata. Si legge sotto la row level security: una sessione senza veste la trova sempre vuota.
* L'obbligo di cambiare la password è della **credenziale**, non della veste: la password è una sola.

---

### Il blocco dell'emittente è l'azienda configurata, non quella della sessione

Il blocco è l'emittente **configurato** dell'operatore: la sua riga di `config.user_emittenti_fiscali`, al più una per utente, con l'emittente attivo, completata dai dati del soggetto dell'emittente. Senza riga il blocco è vuoto: per il super admin, che è multi-emittente e non ha la riga, e per l'operatore non ancora configurato, che non ha nessuna azienda su cui scrivere.

⛔ Il gestore globale (l'emittente predefinito senza billing account) **non** entra nel blocco: non è l'azienda di nessuno che agisca.

Il blocco descrive l'utente, non la sessione: non segue l'azienda scelta in alto. L'emittente su cui chi agisce legge e scrive è [fn_resolve_emittente_for_user](/dbzero/script/funzioni/fn_resolve_emittente_for_user).

---

### Codici errore

* `E_ADMIN_VALIDAZIONE` — utente nullo o non positivo; credenziale inesistente; nessuna veste per il profilo (tabella qui sopra); la veste della sessione dichiara un tipo diverso dal suo; veste OPERATORE senza rapporto di lavoro.
* `E_UTENTE_DISABILITATO` — la veste del profilo non è utilizzabile oggi; il messaggio nomina lo username.

---

### Test

`db/pgtap/script/test-fn-get-user-profile-guc-aware.sql` (la veste della sessione, il ripiego, i rifiuti), `db/pgtap/script/test-fn-get-soggetto-dati-and-user-profile.sql` (i blocchi del profilo dell'operatore), `db/pgtap/anagrafiche/test-soggetti-immagini-v1.sql` (le impronte delle immagini), `db/pgtap/anagrafiche/test-veste-operatore-spenta-v1.sql` (la veste di operatore spenta e quella di cliente) e `db/pgtap/config/test-credenziale-login-v1.sql`.

---

### Note di migrazione

* 2026-04-10 — la lettura di credenziale, veste, rapporto di lavoro, qualifica e unità organizzativa passa in una sola interrogazione.
* 2026-11-25 — il gestore globale smette di essere il ripiego del blocco dell'emittente per chi non ha una riga: i form proponevano a un operatore non configurato di scrivere su un'azienda non sua.

---

{% include-markdown "signature-core.md" %}
