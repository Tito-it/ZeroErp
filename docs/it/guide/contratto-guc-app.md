# Guida — Contratto GUC `app.*`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> **Destinatari**: backend Django (authentication class, middleware), autori di funzioni DB e policy RLS
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [script.fn_current_identita_context](/dbzero/script/funzioni/fn_current_identita_context) — la tripla letta dal DB in un colpo solo, campo per campo
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) — `app.current_user_id` letto come id dell'utente, da funzioni, viste e policy
> * [script.fn_ruolo_applicativo_di_sessione](/dbzero/script/funzioni/fn_ruolo_applicativo_di_sessione) — `app.ruolo_applicativo` letto come veste, da funzioni e policy
> * [script.fn_identita_di_sessione](/dbzero/script/funzioni/fn_identita_di_sessione) — `app.current_identita_id` letto come id dell'identità
> * [script.fn_sessione_di_altra_veste](/dbzero/script/funzioni/fn_sessione_di_altra_veste) · [script.fn_operatore_nel_contesto](/dbzero/script/funzioni/fn_operatore_nel_contesto) — le due domande sulla veste: «la sessione è di un'altra veste?» e «in questa sessione l'utente è un operatore, ed è super admin?»
> * [script.fn_veste_della_sessione](/dbzero/script/funzioni/fn_veste_della_sessione) — la veste della sessione letta **prima** delle GUC: una riga se è della credenziale ed è utilizzabile oggi
> * [script.fn_get_user_profile](/dbzero/script/funzioni/fn_get_user_profile) — il profilo dell'utente, nella veste della sessione
> * [script.fn_denominazione_della_credenziale](/dbzero/script/funzioni/fn_denominazione_della_credenziale) — il nome di chi sta dietro una credenziale, anche dalle richieste anonime
> * [script.fn_get_identita_ba_perimetro](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) · [script.fn_scope_ba_perimetro](/dbzero/script/funzioni/fn_scope_ba_perimetro) — il perimetro del cliente: i conti della sua veste, con l'azienda della veste
> * [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) · [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il perimetro emittente dell'operatore, e il confronto che le policy fanno con l'azienda della riga
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la stessa domanda su un'azienda sola, per il guard di scrittura e i verbi: le policy non la chiamano
> * [script.trgfn_audit_data_user_generic](/dbzero/script/funzioni/trgfn_audit_data_user_generic) — il trigger audit che firma le righe con questi GUC
>
> **Vedi anche** — guide correlate:
>
> * [Architettura Permessi e Autorizzazioni §6.4](/guide/architettura-permessi-e-autorizzazioni#64-propagazione-identita-al-db-jwt-guc) — la propagazione dell'identità al DB
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — le identità digitali, le vesti e il claim `identita_id`
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — la sync di `auth_user.is_active`
> * [Architettura Permessi e Autorizzazioni §7.4, «Le porte»](/guide/architettura-permessi-e-autorizzazioni#le-porte) — le GUC delle porte dei guard (`zeroerp.*`), un'altra cosa: non dicono **chi** è l'utente ma **quale operazione su quale riga** passa un blocco, e valgono solo insieme al proprietario della tabella

---

## 1. Cosa sono i GUC `app.*`

I **GUC** (grand unified configuration) sono parametri di sessione PostgreSQL. Zero ERP usa
i GUC nel namespace `app.*` per propagare l'identità della sessione HTTP fino al database,
dove policy RLS, trigger e funzioni li leggono e applicano l'enforcement fail-closed.
L'utente, la veste e l'identità si leggono ciascuno da una funzione sola, la sua sede (§4.4).

Il backend Django li scrive nella authentication class, a ogni richiesta autenticata.

**Natura del contratto:**

* I GUC sono **di sessione, non di transazione.** `set_config(nome, valore, false)` — cioè
  `is_local = false` — li lega alla **connessione**, non al commit. È voluto, e c'è un
  lettore che dipende da questo: la riga di `dbops.request_log` si scrive **dopo** la
  risposta, quando la transazione di lavoro ha già chiuso, e prende l'emittente proprio da
  `app.current_emittente_id`. Con lo scope di transazione sarebbe già sparita.
* ⛔ **Proprio per questo c'è un reset a inizio richiesta.** Una GUC di sessione vive sulla
  connessione del pool: senza reset, la richiesta successiva — di un **altro** utente —
  erediterebbe l'identità (e l'eventuale impersonazione) di quella prima. Chi protegge dal
  riuso della connessione **non è il commit**: è il middleware, e se il reset fallisce la
  richiesta viene rifiutata (500, fail-closed).
* I GUC sono **obbligatori per ogni richiesta autenticata**: senza GUC il DB è in stato
  «identità sconosciuta» e la RLS fail-closed.
* I GUC sono **propagati verso il basso**: li scrive il BE, li legge il DB. Mai il contrario
  — non esiste «il DB che chiede al BE chi è l'utente».
* I GUC **non sono storage**: non persistono, non sono audit log, non sono cache. Sono un
  canale di sessione.

> ⚠️ Il namespace `app.*` è **di questo contratto**: le porte che una funzione apre per il
> tempo della propria transazione si chiamano `zeroerp.*`, e le due che stavano qui sono
> ritirate (vedi [Parametri personalizzati (GUC)](/postgresql/parametri-personalizzati-(GUC))). Una GUC
> `app.*` che non sta nella tabella qui sotto non è identità.

---

## 2. I 6 GUC d'identità

L'elenco canonico è **una tupla nel codice**, non questo documento:
`JWT_IDENTITY_GUCS` in `backend/apps/core/api/jwt_audit_authentication.py`. Da lì si deriva
il reset (`JWT_GUC_RESET_SQL`), e lì si aggiunge o si toglie una GUC.

| GUC                        | Tipo valore          | Da dove viene                                                                     | Chi lo legge                                              |
| -------------------------- | -------------------- | --------------------------------------------------------------------------------- | --------------------------------------------------------- |
| `app.current_identita_id`  | `bigint`             | claim JWT `identita_id`, validato su `identita_digitali`                          | policy RLS (il perimetro del cliente e del fornitore), sempre attraverso `script.fn_identita_di_sessione` |
| `app.ruolo_applicativo`    | `text` (valore ENUM) | `identita_digitali.ruolo_applicativo`: `OPERATORE`, `CLIENTE`, `FORNITORE_PORTALE`, `API_CLIENT` | policy RLS (il gate sulla veste), permessi, liste, sempre attraverso `script.fn_ruolo_applicativo_di_sessione` |
| `app.soggetto_ruolo_id`    | `bigint`             | `identita_digitali.soggetto_ruolo_id`                                             | `script.fn_current_identita_context`                      |
| `app.current_emittente_id` | `bigint`             | claim dell'emittente attivo (`emittenti_fiscali.id`), rivalidato a ogni richiesta | policy RLS dello **scope emittente**, `dbops.request_log` |
| `app.current_user_id`      | `integer`            | `auth_user.id`                                                                    | verbi, trigger di scope, viste e policy RLS, sempre attraverso `script.fn_utente_di_sessione` |
| `app.jwt_user`             | `text`               | `auth_user.username`                                                              | trigger audit                                             |

**La tripla** (`current_identita_id`, `ruolo_applicativo`, `soggetto_ruolo_id`) è
**tutto-o-niente**: la scrive una sola query, e se la coppia `(auth_user, identità)` non è
valida le tre colonne escono **vuote insieme**. Non è mai lecito avere
`current_identita_id` valorizzato e `ruolo_applicativo` vuoto.

⚠️ **L'emittente non fa parte della tripla**, e la differenza conta: può essere **vuoto
mentre la tripla è piena** — è il caso di chi non ha un emittente attivo selezionato (un
SUPER_ADMIN globale, o un job che gira senza emittente). La tripla invece o c'è tutta o non
c'è. Le due condizioni si leggono separatamente.

Gli ultimi due sono **legacy**: nascono prima del refactor multi-face e restano in uso dai
trigger audit generici. `app.jwt_user` non entra nelle policy RLS; `app.current_user_id` sì, ma
solo attraverso `script.fn_utente_di_sessione` (§4.4).

⭐ **Il cliente non ha una GUC dell'azienda.** La veste `CLIENTE` è di un'azienda sola: l'azienda
sta sulla veste stessa, e il perimetro del cliente la legge da lì (§4.1). `app.current_emittente_id`
resta l'azienda di lavoro dell'**operatore**: per una sessione cliente non decide niente. I valori
ritirati dell'elenco (`CLIENTE_PORTALE`, `SHOP_CUSTOMER`, `DISABILITATO`) restano nel tipo del
database, ma nessuna veste li porta più e nessuna policy li apre: una sessione che li scrivesse
non vedrebbe niente. Un valore che nel tipo non c'è, invece, è un errore (§4.4).

---

## 3. Chi popola cosa, quando

**Due attori, e solo due**, entrambi in `apps/core`:

| Attore                                      | Cosa fa                                               | Dove                                           |
| ------------------------------------------- | ----------------------------------------------------- | ---------------------------------------------- |
| `JwtAuditMiddleware`                        | **azzera** tutte le GUC d'identità a inizio richiesta | `apps/core/middleware/jwt_audit_middleware.py` |
| `JwtAuditAuthentication` → `set_jwt_gucs()` | **scrive** le GUC coi valori reali                    | `apps/core/api/jwt_audit_authentication.py`    |

Nessun service, nessuna view, nessun altro middleware deve settare i GUC d'identità.

**Sequenza di una richiesta autenticata:**

1. Il middleware di reset ripulisce le 6 GUC. Azzera **solo** se la connessione è già aperta
   (una connessione nuova nasce pulita) e **solo** sui path `/api/`. Se il reset fallisce, la
   richiesta **non viene servita**: 500 `E_GUC_RESET_FAILED`. È un fail-closed dichiarato —
   meglio un errore che servire dati con uno scope ereditato.
2. DRF riceve la request con header `Authorization: Bearer <jwt>`.
3. `JwtAuditAuthentication.authenticate()` valida il JWT e legge i claim `identita_id`,
   `ruolo_applicativo` e l'emittente attivo.
4. `set_jwt_gucs()` esegue **un'unica query** (una CTE) che fa tre cose insieme: valida la
   coppia `(identita_id, auth_user_id)` con `script.fn_veste_della_sessione` (la veste è della
   credenziale ed è utilizzabile oggi), **rivalida ad ogni richiesta** che l'emittente del claim
   sia ancora attivo, e scrive i 6 GUC con `set_config(..., false)`
   ([esempio](#area-tecnica-esempi)).

> ⛔ **La veste non si legge dalla tabella prima delle GUC.** Le vesti sono sotto la row
> level security: a una sessione senza utente si mostrano solo le vesti che non sono del
> cliente, e nella stessa istruzione che scrive le GUC valgono ancora quelle di prima. La
> veste del cliente non si troverebbe mai. Per questo la lettura passa da
> `script.fn_veste_della_sessione`, che risponde coi diritti del proprietario, come
> `script.fn_vesti_della_porta` al login. Le GUC non si scrivono da un terzo posto per
> poterla leggere. La stessa funzione serve dove la sessione deve ancora valere senza passare
> dall'authentication class: il refresh, il secondo passo del secondo fattore, il cambio
> password.
5. Identità non attiva → `E_IDENTITA_NON_ATTIVA` (401): il client deve rifare login.

> ⛔ **Senza `identita_id` esplicito le GUC non vengono toccate affatto.** Non è una
> dimenticanza: un `auth_user` può avere **più identità attive** (una per veste), quindi
> risolvere «la prima» sceglierebbe una veste al posto dell'utente — con la GUC sbagliata,
> in silenzio. Chi non ha l'identità la chiede al client, non la indovina.

**Request anonime.** Su una richiesta senza JWT valido le GUC d'identità **non vengono
scritte** dagli step 2-5, e quelle eventualmente rimaste dalla richiesta precedente sono già
state azzerate al passo 1. Quindi il DB legge valori vuoti: la tripla è `NULL`,
`fn_current_identita_context()` restituisce tre `NULL` e le policy RLS fail-closed. Il valore
che rende vera questa frase non è il `COMMIT` — è il reset. Ciò che una richiesta anonima deve
sapere di una credenziale lo chiede a una funzione del DB, non alla tabella delle vesti: il
nome per le email (il reset della password) a `script.fn_denominazione_della_credenziale`.

**Processi di sistema headless.** I management command e i cron non hanno un canale a parte:
si collegano come l'applicazione e, se toccano i dati di un'azienda, impostano gli stessi GUC
d'identità di una richiesta web, con l'**utente tecnico** di quell'azienda
([I lavori automatici](/guide/processi-automatici-classe-e-identita)). Nessun utente del
database scavalca la RLS al posto loro ([provisioning-db-roles](/dev/backend/provisioning-db-roles)).

**Canale della coda.** Il worker della coda di lavoro
(`apps/core/services/coda_lavori/context.py`) usa **lo stesso** `JWT_GUC_RESET_SQL` del
middleware per entrare e per uscire: scrive l'identità di chi ha chiesto il giro, esegue, e
azzera nel `finally` — anche quando il giro fallisce o l'identità non è più attiva.

---

## 4. Chi legge cosa

### 4.1 Policy RLS

Una policy non legge le GUC da sé: chiede ciascun valore alla sua **sede**, una funzione di
`script` che legge la GUC, la controlla e la restituisce nel suo tipo (§4.4). Alla sede passa il
proprio nome, `'<schema>.<tabella>.<policy>'`, così un valore rotto produce un errore che dice
dove si stava leggendo.

Lo schema è sempre lo stesso, e ha due pezzi:

1. **il gate sulla veste** —
   [`script.fn_ruolo_applicativo_di_sessione(…)`](/dbzero/script/funzioni/fn_ruolo_applicativo_di_sessione)
   confrontata con la veste a cui la policy si apre (`= 'OPERATORE'`, `= 'CLIENTE'`,
   `= 'FORNITORE_PORTALE'`). Il confronto è fra valori di `config.ruolo_applicativo`: una veste
   scritta male nella policy è rifiutata quando la policy nasce, non chiusa in silenzio;
2. **la chiamata allo scope**, che riceve l'utente da
   [`script.fn_utente_di_sessione(…)`](/dbzero/script/funzioni/fn_utente_di_sessione) o
   l'identità da
   [`script.fn_identita_di_sessione(…)`](/dbzero/script/funzioni/fn_identita_di_sessione):
   `NULL` se la GUC manca o è vuota, ed è il `NULL` a far scattare il fail-closed dentro la
   funzione di scope.

Tutte e due le letture stanno in una sottoquery non correlata, `(SELECT …)`, che il database
valuta una volta per istruzione e non per riga.

Un esempio completo di policy è in [Area tecnica](#area-tecnica-esempi).

**I perimetri, per veste.** Che cosa la sessione vede lo decide la funzione di scope, a partire
da una GUC sola:

| Veste | Il perimetro | Da quale GUC |
| --- | --- | --- |
| `OPERATORE` | le aziende del suo scope ([`fn_get_emittenti_scope_pk_ids`](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids)), ristrette all'azienda di lavoro se ce n'è una | `app.current_user_id` (e `app.current_emittente_id`) |
| `CLIENTE` | i **conti** del suo cliente con l'azienda della veste ([`fn_get_identita_ba_perimetro`](/dbzero/script/funzioni/fn_get_identita_ba_perimetro)): dalla veste su un'azienda non si vedono i conti dello stesso cliente con un'altra. Sulle righe che portano un soggetto, come l'immagine: il suo soggetto e quello dell'azienda della veste ([`fn_get_identita_soggetti_perimetro`](/dbzero/script/funzioni/fn_get_identita_soggetti_perimetro)) | `app.current_identita_id` |
| `FORNITORE_PORTALE` | il soggetto della veste ([`fn_get_identita_sr_perimetro`](/dbzero/script/funzioni/fn_get_identita_sr_perimetro)) | `app.current_identita_id` |

Una veste spenta, revocata o fuori dal periodo di validità non ha perimetro: `NULL`, nessuna riga.

**Le vesti stesse** (`anagrafiche.identita_digitali`) sono sotto la RLS: le vesti degli operatori
e dei processi le vedono tutti; una veste `CLIENTE` la vede l'operatore che ha la sua azienda nel
perimetro, e la sessione della credenziale che la porta (`app.current_user_id`). Le regole che
decidono su **tutte** le vesti di una credenziale (l'accensione dell'account, la natura della
credenziale) girano coi diritti del proprietario, e non dipendono da chi guarda
([Risorse umane e accessi](/guide/risorse-umane-e-accessi)).

### 4.2 Helper `fn_current_identita_context`

[`script.fn_current_identita_context()`](/dbzero/script/funzioni/fn_current_identita_context)
serve a chi ha bisogno di **più di un valore** della tripla: la restituisce come record tipato,
**campo per campo**. La veste e l'identità le chiede alle due sedi (§4.4); il soggetto della
veste, `app.soggetto_ruolo_id`, lo legge lei, ed è l'unica a farlo. Un valore che manca è `NULL`
e gli altri restano: che la tripla sia intera lo garantisce chi scrive le GUC (§2), non questa
lettura, quindi chi la usa controlla i campi che gli servono. Un valore che non si converte nel
suo tipo è un errore.

Così fa il profilo dell'utente,
[`script.fn_get_user_profile`](/dbzero/script/funzioni/fn_get_user_profile): il profilo è della
veste in `app.current_identita_id`, e una sessione di portale senza quel valore è rifiutata,
non ripiega sulla veste di operatore. È rifiutata anche una sessione dove la veste e
`app.ruolo_applicativo` non concordano: i permessi del profilo leggono il secondo.

### 4.3 Trigger audit

I trigger generici [`script.trgfn_audit_data_user_generic()`](/dbzero/script/funzioni/trgfn_audit_data_user_generic)
leggono `app.jwt_user`: è la firma delle righe, non un controllo di accesso. Restano fuori
dalle policy RLS.

### 4.4 Una sede per ogni valore

Una funzione, una vista o una policy che ha bisogno di un valore dell'identità non legge la GUC
da sé: lo chiede alla sua sede, passandole il proprio nome.

| Il valore | La GUC | La sede | Risponde |
| --- | --- | --- | --- |
| l'utente della richiesta | `app.current_user_id` | [`script.fn_utente_di_sessione('<chi legge>')`](/dbzero/script/funzioni/fn_utente_di_sessione) | l'id dell'utente |
| la veste della sessione | `app.ruolo_applicativo` | [`script.fn_ruolo_applicativo_di_sessione('<chi legge>')`](/dbzero/script/funzioni/fn_ruolo_applicativo_di_sessione) | un valore di `config.ruolo_applicativo` |
| l'identità della sessione | `app.current_identita_id` | [`script.fn_identita_di_sessione('<chi legge>')`](/dbzero/script/funzioni/fn_identita_di_sessione) | l'id dell'identità |

Le tre sedi rispondono allo stesso modo:

* **GUC assente o vuota → `NULL`.** Che cosa voglia dire «nessun valore» lo decide chi legge
  (§6).
* **Un valore che non è del suo dominio → `E_SCRIPT_CHIAMATA_NON_VALIDA`**, e il messaggio nomina
  chi leggeva (la funzione, o la policy con la sua tabella). Una veste che non è fra quelle di
  `config.ruolo_applicativo`, un id che non è un numero: sono un difetto di chi ha scritto la
  GUC, e un difetto si vede. Non diventa «nessuna riga», né «nessun permesso», né «tutte le
  vesti».

Sulla veste si fanno quasi sempre le stesse due domande, e hanno la loro funzione:

* [`script.fn_sessione_di_altra_veste(<veste>, '<chi legge>')`](/dbzero/script/funzioni/fn_sessione_di_altra_veste)
  — «la sessione è di una veste diversa da questa?». Senza veste (un processo, un job) risponde
  `false`: non è un'altra veste.
* [`script.fn_operatore_nel_contesto(<utente>, '<chi legge>')`](/dbzero/script/funzioni/fn_operatore_nel_contesto)
  — «in questa sessione l'utente ha un'identità di operatore, ed è super admin?». In una sessione
  di un'altra veste risponde no a tutte e due. È la premessa delle catene dei permessi (§7.2).

Un pgTAP del catalogo tiene ogni lettura nella sua sede, per funzioni, viste e policy.

---

## 5. Fail-closed: cosa succede se i GUC mancano

### 5.1 Caso: identita non popolata

**Sintomo:** `current_setting('app.current_identita_id', true) = ''`

**Effetto:**

* `fn_get_identita_ba_perimetro(NULL)` → `NULL`, e il confronto `fn_scope_ba_perimetro` → `false` (il cliente)
* `fn_get_identita_sr_perimetro(NULL, ...)` → `NULL`, e il confronto `fn_scope_sr_perimetro` → `false` (il fornitore)
* Policy RLS: `USING` clause falsa → **nessuna riga visibile**
* Tabelle sotto RLS FORCE: `SELECT` ritorna 0 righe, `INSERT/UPDATE/DELETE` falliscono

Risultato: l'utente non vede nulla, non puo' scrivere nulla. **Fail-closed
corretto.**

### 5.2 Caso: tripla parzialmente popolata

**Sintomo:** `current_identita_id = '108'` ma `ruolo_applicativo = ''`

**Effetto:**

* Le policy RLS che gate sulla veste (es. `= 'CLIENTE'`)
  falliscono il gate → nessuna riga visibile
* Le policy che leggono solo l'identità potrebbero passare: **questo
  e' un bug potenziale** se la policy e' mal scritta
* `fn_current_identita_context()` restituisce `NULL` nella sola componente
  mancante: chi la usa la controlla

**Responsabilita' BE:** l'authentication class **non deve mai** settare
parzialmente la tripla. Se la lettura di `identita_digitali` fallisce per
qualunque motivo, nessun GUC del gruppo multi-face viene settato.

### 5.3 Caso: identita disattivata a mezza sessione

**Sintomo:** il JWT e' ancora valido ma `identita_digitali.attivo = false`
(es. admin ha disattivato la veste durante la sessione).

**Effetto desiderato:** la request successiva deve essere respinta.

**Meccanismo:** l'authentication class chiede **ad ogni request**, non solo al login,
se la veste vale ancora (`script.fn_veste_della_sessione`: accesa, nelle sue date, soggetto
attivo, e per l'operatore il rapporto). Se non vale →
`AuthenticationFailed('E_IDENTITA_NON_ATTIVA')` (401). Il client deve
reloggare.

> **Importante:** non si puo' affidarsi a `auth_user.is_active = true` per
> questo check. `is_active` e' OR sulle identita dell'user (vedi
> [Multi-Face Auth §9](/guide/architettura-multi-face-auth#9-il-flag-di-login-di-django-auth_useris_active)):
> l'user potrebbe essere globalmente attivo ma con la veste specifica
> disattivata.

---

## 6. L'invariante tutto-o-niente, e come è difesa

L'invariante riguarda **la tripla** (§2): o i tre valori ci sono tutti, o non ce n'è nessuno. È
difesa su **entrambi i lati**, e in nessuno dei due si improvvisa.

* **Lato BE** — le GUC si scrivono in **una sola query**, che valida *e* scrive: se la coppia
  `(auth_user, identità)` non è attiva, le colonne escono vuote invece di uscire sbagliate. Il
  DB non può restare in uno stato parziale perché non esiste un momento in cui è stata scritta
  solo una parte dell'insieme ([esempio](#area-tecnica-esempi)).
* **Lato DB** — chi legge non ricompone la tripla: guarda i valori che gli servono, e un
  `current_identita_id` vuoto è la risposta fail-closed, da leggere come «questa sessione non ha
  un'identità utilizzabile». Ogni valore ha una sede sola (§4.4): l'utente, la veste e
  l'identità si leggono lì, da funzioni, viste e policy.
  [`script.fn_current_identita_context()`](/dbzero/script/funzioni/fn_current_identita_context),
  che restituisce i tre valori in un colpo, la usa il profilo dell'utente (§4.2).

⚠️ **«Nessuna veste» non vuol dire ovunque la stessa cosa, ed è chi legge a dirlo.** La sede
risponde `NULL` quando la GUC è vuota, e i lettori lo interpretano in due modi:

* **«chiamata fuori da una richiesta»** — `fn_is_super_admin` e le tre catene dei permessi
  rispondono per la credenziale, perché un processo o un job non ha una veste. È la lettura di
  `fn_sessione_di_altra_veste`: senza veste non è un'altra veste;
* **«sessione che non è da operatore»** — `dbops.fn_accoda_lavoro` rifiuta, e così il gate di una
  policy, che non è uguale a nessuna veste.

Chi scrive una lettura nuova sceglie quale dei due significati vuole, e usa la funzione che lo
porta.

⛔ **Nessuna cattura generica.** Un errore mentre si legge l'identità non deve diventare
«procedo senza GUC»: o l'identità c'è e si scrive, o la richiesta si ferma.

---

## 7. Chi consuma le GUC

### 7.1 Funzioni di scope (`script`) — non leggono le GUC

Ricevono il valore **come parametro**: è la policy RLS a leggere il GUC e a passarglielo.
Attenzione al **primo parametro**, perché le due famiglie non concordano:

| Famiglia                           | Firma                                                                                                                                                                                                 | Cosa le si passa                                                                                                         |
| ---------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| perimetro del cliente e del fornitore | `fn_get_identita_ba_perimetro(p_identita_id)` (i conti del cliente) · `fn_get_identita_sr_perimetro(p_identita_id, …)` (il fornitore), poi il confronto con `fn_scope_ba_perimetro` / `fn_scope_sr_perimetro` | `app.current_identita_id` |
| perimetro emittente dell'operatore | `fn_get_emittenti_scope_pk_ids(p_auth_user_id)` (o `fn_get_emittenti_scope_sr_ids` per le tabelle che puntano al soggetto_ruolo dell'azienda), poi il confronto con [fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) | `app.current_user_id`, letto con `fn_utente_di_sessione` |

Il perimetro si calcola **una volta per istruzione**, in una sottoquery della policy, e il confronto con la riga è
una funzione senza letture. Prendono lo stesso primo parametro anche
funzioni che nessuna policy chiama: `fn_check_user_emittente_scope` e `fn_scope_ef_via`, che la compone col risolutore
(l'`auth_user`), servono al guard di scrittura e ai verbi.

⚠️ **Il primo parametro non è lo stesso nelle due famiglie** — `identità` per il cliente e il
fornitore, `auth_user` per il perimetro emittente — e i due numeri si somigliano abbastanza da passare
inosservati. Scambiarli non solleva: la funzione risponde `false` e la policy **nasconde
righe**, in silenzio.

### 7.2 Helper del resolver (`script`) — l'utente arriva come parametro

`fn_get_profili_accesso_applicabili(auth_user_id)`, `fn_is_super_admin(auth_user_id)`,
`fn_get_uo_id_for_user(auth_user_id)`: l'utente lo ricevono come parametro esplicito dal
resolver Python, non dalle GUC. La veste invece la guardano, come **controllo di contesto**:

* `fn_is_super_admin` chiede a `fn_sessione_di_altra_veste` se la sessione è di una veste
  diversa da `OPERATORE`. Se lo è risponde `false`, perché il bypass del super admin non vale in
  una sessione da cliente o da fornitore; senza veste (una chiamata fuori da una richiesta, come
  un processo o un test) risponde per la credenziale, come `fn_is_super_admin_account`;
* le tre catene dei permessi — `fn_get_permessi_effettivi_aree`, `_oggetti`, `_azioni` — partono
  tutte da `fn_operatore_nel_contesto`: in una sessione di un'altra veste l'utente non ha
  permessi da operatore.

### 7.3 Policy RLS

Ogni policy legge la veste con `script.fn_ruolo_applicativo_di_sessione`, l'utente con
`script.fn_utente_di_sessione` e l'identità con `script.fn_identita_di_sessione`, e passa gli
ultimi due alle funzioni di sopra ([esempio](#area-tecnica-esempi)). Senza veste il gate non
passa; senza utente o senza identità lo scope riceve `NULL` e risponde senza righe. **Quante
siano e dove stiano è stato, non contratto**: si interroga `pg_policies`, non si tiene a mano
qui. Le policy dello storico le scrive `dbops.fn_storico_arma_scope`, nella stessa forma. Il
disegno d'insieme è in
[Multi-Face Auth §6.4](/guide/architettura-multi-face-auth#64-il-canale-di-origine-sui-dati-transazionali).

### 7.4 Trigger audit

[`script.trgfn_audit_data_user_generic()`](/dbzero/script/funzioni/trgfn_audit_data_user_generic)
— legge `app.jwt_user`, e con quello firma `user_insert` / `user_update`.

### 7.5 Funzioni e viste

Leggono i valori dalle sedi, come le policy (§4.4). In `dbops`, `fn_accoda_lavoro` chiede la
veste alla sede e accoda solo da una sessione da operatore; in `ui`, `fn_veste_corrente` è la
veste della sede, per le liste.

---

## 8. Diagnosi

### 8.1 «Vedo zero righe, ma dovrei vederne N»

Cinque cose da guardare, in quest'ordine: il claim `identita_id` nel token che il client sta
mandando davvero (decodifica del JWT); il valore di `app.current_identita_id` sulla connessione;
lo stato dell'identità in `anagrafiche.identita_digitali`; la USING clause della policy; e se la
RLS è **attiva** su quella tabella. Le query sono in [Area tecnica](#area-tecnica-esempi).

⚠️ **Il quinto controllo non si salta.** Una tabella con RLS non attiva non filtra niente,
qualunque cosa dicano le GUC — e «vedo tutto» e «vedo zero» portano a cercare in due posti
diversi.

### 8.2 «Login riuscito, ma la prima richiesta autenticata risponde 401»

Il token non porta il claim `identita_id` (o non porta il `sid`): è `E_JWT_SENZA_IDENTITA`, 401
per scelta. **Non esiste una finestra di compatibilità** per i token emessi prima del refactor:
senza `identita_id` le GUC non vengono toccate affatto (§3), quindi il token si rigenera con un
login nuovo.

### 8.3 «Il trigger audit salva NULL su `user_insert`»

`app.jwt_user` non è settato: la richiesta non è passata dall'authentication class (path
anonimo), oppure l'INSERT arriva da un management command o da una shell Django, dove una
request non esiste. In quel caso il trigger scrive l'**utente di connessione** di PostgreSQL
(`session_user`), che non cambia dentro una `SECURITY DEFINER` né con `SET ROLE`. La regola è
[script.fn_nome_utente_di_sessione](/dbzero/script/funzioni/fn_nome_utente_di_sessione).

---

## 9. Sviluppi aperti

* **`app.tenant_id`** — se Zero ERP diventasse multi-tenant servirebbe una GUC per il tenant
  corrente. Non è una modifica al contratto: si aggiunge alla tupla `JWT_IDENTITY_GUCS`, e il
  reset si deriva da lì.
* **Scorciatoia `app.is_super_admin`** — oggi il controllo costa una chiamata a
  `fn_is_super_admin(auth_user_id)`. Propagare al login un booleano precomputato eviterebbe la
  chiamata; la funzione però è `STABLE` e inlineable, quindi il guadagno va misurato prima di
  aggiungere un settimo valore al contratto.
* **`app.request_id`** — l'identificativo di richiesta oggi lo gestisce `RequestLogMiddleware`,
  fuori dall'authentication class. Unificarlo sotto lo stesso contratto è una scelta aperta, non
  una svista.

---

## Area tecnica — esempi

**Scrivere le GUC dell'identità** — una sola query, che valida la coppia `(auth_user, identità)`
*e* rivalida l'emittente attivo, poi scrive le 6 GUC. `false` = scope di sessione (la vita è
quella della connessione, non del commit):

```sql
WITH id_row AS (
    SELECT id, ruolo_applicativo, soggetto_ruolo_id
      FROM anagrafiche.identita_digitali
     WHERE id = %s AND auth_user_id = %s
       AND attivo = true
), ef_row AS (
    SELECT ef.id
      FROM anagrafiche.emittenti_fiscali ef
     WHERE %s::bigint IS NOT NULL
       AND ef.id = %s::bigint
       AND ef.attivo = true
)
SELECT
    set_config('app.jwt_user',             %s, false),
    set_config('app.current_user_id',      %s, false),
    set_config('app.current_identita_id',  COALESCE((SELECT id::text               FROM id_row), ''), false),
    set_config('app.ruolo_applicativo',    COALESCE((SELECT ruolo_applicativo::text FROM id_row), ''), false),
    set_config('app.soggetto_ruolo_id',    COALESCE((SELECT soggetto_ruolo_id::text FROM id_row), ''), false),
    set_config('app.current_emittente_id', COALESCE((SELECT id::text               FROM ef_row), ''), false),
    (SELECT COUNT(*) FROM id_row) AS identita_count;
```

**Azzera­re tutti i GUC d'identità** — il reset di inizio richiesta. Si **deriva** dalla tupla
`JWT_IDENTITY_GUCS`, non è una lista da tenere allineata a mano:

```python
JWT_GUC_RESET_SQL = "SELECT " + ", ".join(
    f"set_config('{guc}', '', false)" for guc in JWT_IDENTITY_GUCS
)
```

**Una policy RLS completa** — il gate sulla veste e la chiamata allo scope; la veste e il perimetro
dell'operatore in sottoquery non correlate, valutate una volta per istruzione, e per riga solo
il confronto con l'emittente della riga. La policy del cliente ha la stessa forma, coi conti: il
perimetro è `fn_get_identita_ba_perimetro(script.fn_identita_di_sessione(…))`, e per riga
`fn_scope_ba_perimetro` confronta il conto della riga:

```sql
CREATE POLICY rls_preventivi_ef_whitelist ON vendite.preventivi
    AS PERMISSIVE
    FOR SELECT
    USING (
        (SELECT script.fn_ruolo_applicativo_di_sessione('vendite.preventivi.rls_preventivi_ef_whitelist') = 'OPERATORE')
        AND script.fn_scope_ef_perimetro(
            (SELECT script.fn_get_emittenti_scope_pk_ids(
                script.fn_utente_di_sessione('vendite.preventivi.rls_preventivi_ef_whitelist'))),
            emittente_fiscale_id
        )
    );
```

**Leggere la tripla in una funzione** — i tre valori in un colpo, ciascuno `NULL` se la sua GUC
è vuota (è la lettura del profilo dell'utente; le policy chiedono ogni valore alla sua sede, §7.3):

```sql
SELECT current_identita_id, ruolo_applicativo, soggetto_ruolo_id
FROM script.fn_current_identita_context();
-- current_identita_id IS NULL → la sessione non ha un'identità utilizzabile: fail-closed
```

**Diagnosi: la sessione e la postura RLS di una tabella** — il primo dei cinque controlli del
§8.1 visto dal DB:

```sql
-- chi sono, per il database (in diagnosi si guarda il testo grezzo delle GUC:
--   un valore rotto qui si vede, mentre la sede lo rifiuterebbe)
SELECT current_setting('app.current_identita_id', true) AS identita_id,
       current_setting('app.ruolo_applicativo',   true) AS ruolo,
       current_setting('app.current_emittente_id', true) AS emittente_id;

-- l'identità è ancora attiva?
SELECT id, ruolo_applicativo, attivo
FROM anagrafiche.identita_digitali
WHERE id = NULLIF(current_setting('app.current_identita_id', true), '')::bigint;

-- la RLS è accesa su quella tabella? (e quali policy ha)
SELECT relrowsecurity, relforcerowsecurity FROM pg_class WHERE relname = '<tabella>';
SELECT polname, pg_get_expr(polqual, polrelid) AS using_clause
FROM pg_policy
WHERE polrelid = '<schema>.<tabella>'::regclass;
```

---

{% include-markdown "signature-core.md" %}
