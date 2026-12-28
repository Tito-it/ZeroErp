# Brief BE — Pratiche: il perimetro emittente letto anche lato Python

## ⏭️ Chi riparte — aggiornato al 2026-12-28

**Nessuno: il brief è chiuso e archiviato il 2026-12-28**, committato in `7f800d0c0`
(`dev/backend-tid`).

| # | Chi | Che cosa | Dove | Aspetta |
|---|---|---|---|---|
| 1 | ✅ BE | testata letta prima: wrapper, `get_pratica` nel service, i sei satelliti e la lista flussi | §4, punti 1 e 2 | — |
| 2 | ✅ BE | la lista pratiche: scope del server, emittente **obbligatorio** come prima | §4, punto 3 | — |
| 3 | ✅ BE | pagine `manual/`, `api.md`, catalogo BB | §4, punto 4 | — |
| 4 | ✅ BE | suite Django intera e archiviazione | §6 | — |

**Decisioni aperte di Tid:** nessuna.

> **Destinatari:** backend (`dev/backend-tid`). Nessuna richiesta al team DB:
> le policy RLS su `pratiche.*` ci sono già e reggono da sole (§2).
>
> **Tipo:** brief di cantiere, **differito per decisione di Tid del
> 2026-09-21** (*«per le pratiche al momento sono ferme, lo farei dopo»*).
> Nasce dal censimento dello stesso giorno sul filtro di scope applicativo
> (§1), che ha già allineato `vendite` — satelliti a 404 e lista offerte —
> e ha lasciato `pratiche` come unico dominio con un'anomalia di **forma**
> ancora aperta.
>
> **Stato:** chiuso il 2026-12-28 (§6). La condizione del differimento è caduta: il
> cantiere pratiche si riprende (Tid, 2026-12-28).
>
> **Riverificato sul codice il 2026-12-28:** prima dello sviluppo le tre anomalie del §3 erano ancora
> tutte aperte, e i satelliti erano **sei**, non cinque (§3.2, `get_percorso`).
> Decisione di Tid dello stesso giorno: la lista su più aziende non serve,
> l'emittente resta obbligatorio (§4, punto 3). Le policy sul DB non sono state
> riguardate in questo giro.
>
> **Riverificato sul codice il 2026-11-25:** il brief **non è superato**. Le
> tre anomalie del §3 sono ancora tutte aperte; righe e riferimenti sono
> riallineati al codice di quella data. L'unica parte cambiata nel frattempo
> è la lista flussi (§3.2): ora è paginata e dichiara già
> `lista_emittente_param`, ma continua a non leggere la testata.
>
> **Da leggere per primo: §2 — che cosa regge oggi, e perché non è urgente.**

---

## 1. Da dove viene

Il 2026-09-21 Tid ha chiesto di verificare se *ogni* endpoint DRF filtri per
utente/azienda anche lato Django, non solo via RLS. Il censimento (per metodo
Python che legge una delle 119 tabelle con RLS, `storico` escluso) ha dato:

| App | Metodi che leggono tabelle RLS | Con scope Python | Solo RLS |
| --- | --- | --- | --- |
| vendite | 154 | 16 | 138 |
| anagrafiche | 29 | 6 | 23 |
| **pratiche** | **20** | **0** | **20** |
| magazzino | 10 | 1 | 9 |
| pagamenti | 8 | 0 | 8 |

⚠️ Il numero **non è il problema**, ed è la cosa da non fraintendere: la regola
del progetto è *«RLS come cancello uniforme, filtro Python sulle liste di
testata e ordine di lettura sui satelliti»* ([api.md §«Scope
emittente»](../../api.md)). Il doppio filtro su ogni endpoint è esattamente il
pattern che l'analisi RLS ha dichiarato fragile
([analisi-attivazione-rls-operatori.md §2.3](analisi-attivazione-rls-operatori.md)).
Quello che il censimento ha trovato in `pratiche` sono **tre anomalie di
forma**, non venti buchi.

## 2. Che cosa regge oggi

Verificato sul DB vivo il 21-09 (struttura, non popolazione):

- `pratiche.pratiche` → `rls_pratiche_ef_whitelist`, **`FOR ALL`** (anche
  scrittura), su `fn_scope_ef_whitelist(current_user_id, emittente_fiscale_id)`;
- `pratiche.flussi` → `rls_flussi_ef_whitelist`, `FOR ALL`, via
  `fn_scope_ef_whitelist_via_pratica`;
- i satelliti (`sospensioni`, `note_pratiche`, `allegati_pratiche`,
  `calcoli_tempo`, `giornale`, `pratiche_sorgenti`, `allegati_flussi`,
  `note_flussi`) hanno ciascuno la propria policy — 10 tabelle su 23 dello
  schema, le altre 13 sono catalogo (definizioni, template, stati);
- l'app connette come `zeroerp_app` (né owner né `BYPASSRLS`), il middleware
  azzera i GUC per richiesta e rifiuta un ruolo con bypass
  (`E_DB_ROLE_UNSAFE`).

Al 2026-11-25 le policy di `pratiche.*` ci sono ancora, attive: l'ultimo
changeSet che le tocca (`20261123-34-update-policy-pratiche-utente-di-sessione`,
revisione ui giro 8b) le fa leggere l'utente da `script.fn_utente_di_sessione`,
senza toglierne nessuna.

⇒ Un operatore fuori perimetro **non legge e non scrive** una pratica altrui,
oggi, per qualunque via. Il brief non chiude una falla: chiude un'asimmetria
con `vendite` che, finché resta, si paga in due modi — un pannello **vuoto**
dove ci vorrebbe un 404, e un parametro del client che *sembra* un cancello e
non lo è.

## 3. Le tre anomalie, sul modello

### 3.1 `list_pratiche` riceve l'emittente dal client e non lo verifica

[views.py:89](../../../../../backend/apps/pratiche/api/views.py#L89) (`ApiPraticheList.get`) — la lista
pretende `emittente_fiscale_id` in query string, obbligatorio e `> 0`, e lo
passa al repository come **filtro**. Nessun punto Python lo confronta con la
whitelist dell'operatore (`get_emittenti_pk_ids`).

Regge perché la RLS interseca: un emittente fuori whitelist dà **zero righe**.
Ma la forma è sbagliata sul modello, e in due modi:

1. un parametro obbligatorio scelto dal client **non è uno scope**: è un
   filtro. Lo scope lo risolve il server dall'utente
   (`get_scope_user_id` → `add_emittente_scope_condition`), come in tutte le
   liste di `vendite`. Se la RLS su `pratiche` venisse spenta col kill-switch
   (`DISABLE ROW LEVEL SECURITY`, previsto dall'analisi §7), quel parametro
   diventerebbe un selettore libero **senza che nessun test lo dica**;
2. la view dichiara già `lista_codice = "pratiche.pratiche"`, quindi il
   cancello di perimetro di `DomainAPIView.initial()` gira — ma senza
   `lista_emittente_param` non sa che l'emittente è **già fissato** dalla
   query, e su un operatore multi-emittente chiede di sceglierne uno (422)
   mentre il client lo ha già detto. È lo stesso caso risolto sui tab-lista
   dei drawer emittente (`base_views.py`, attributo `lista_emittente_param`).

### 3.2 Sei satelliti rispondono `200 []` a una pratica fuori perimetro

Stessa classe dei dieci satelliti di `vendite` chiusi il 21-09: passano dritti
al repository senza leggere la testata.

| Service (`pratiche_service.py`) | Riga | Cosa manca |
| --- | --- | --- |
| `get_giornale` | 1065 | `_get_testata_or_raise` prima del repository |
| `get_note_pratica` | 1076 | idem |
| `get_allegati_pratica` | 1129 | idem |
| `get_sospensioni` | 1431 | idem |
| `get_calcoli_tempo` | 1440 | idem |
| `get_percorso` | 947 | idem: controlla solo `pratica_id > 0` (aggiunto il 2026-12-28) |

Le righe si sono spostate di una decina: al 2026-12-28 i primi cinque stanno a
1056, 1067, 1120, 1422 e 1431. Fa fede il nome della funzione.

Più `ApiPraticaFlussiList.get` ([views.py:409](../../../../../backend/apps/pratiche/api/views.py#L409)),
che chiama `PraticheRepository().list_flussi_pagina(pratica_id, …)` **dalla
view**, senza service e senza testata — due deviazioni in una riga (tre layer,
e ordine di lettura).

> 📅 **Cambiato dal 21-09 (rilevato il 2026-11-25).** La lista flussi non usa
> più `list_flussi`: è diventata una lista di catalogo paginata e ordinabile
> (`lista_codice = "pratiche.flussi"`, `list_flussi_pagina`), e dichiara già
> `lista_emittente_param = "emittente_fiscale_id"`: il cancello di perimetro
> non chiede più di scegliere l'emittente di una pratica già aperta
> (brief-db-liste-datatable-grezze §4.1). Resta aperta **solo** la parte di
> questo paragrafo: chiamata dalla view e testata non letta.

Il BB c'è già: `testata_o_not_found` in
`apps/core/services/testata_guard.py`, con il wrapper di dominio
`_get_testata_or_raise(repo, id, *, op)` — stesso nome in ordini, DDT,
preventivi, resi. In `pratiche` il codice è `E_PRATICA_NOT_FOUND` (già a
catalogo, classe `NON_TROVATO`), e la view di dettaglio
([views.py:204](../../../../../backend/apps/pratiche/api/views.py#L204)) contiene già
il blocco inline da cui il wrapper nasce.

### 3.3 Il dettaglio della pratica è scritto nella view

`ApiPraticaDetail.get` ([views.py:202](../../../../../backend/apps/pratiche/api/views.py#L202))
fa `repo.get_pratica` + `ErrorManager.require` **nella view** — il service non ha un `get_pratica`. È il punto in cui il wrapper del
§3.2 va a vivere: una volta che esiste nel service, la view torna a una riga.

## 4. Il lavoro, quando si apre

Tutto BE, nessun changeSet, nessun impatto FE dichiarato (il 404 sui
satelliti è già gestito da `useDrawerDetailLoad`; sul §3.1 il FE continua a
mandare `emittente_fiscale_id`, cambia solo cosa il server ne fa).

1. **`_get_testata_or_raise` in `pratiche_service`** su `testata_o_not_found`
   (`E_PRATICA_NOT_FOUND`, «Pratica non trovata.», `pratica_id`); `get_pratica`
   nel service; `ApiPraticaDetail.get` a una riga.
2. **I sei satelliti** del §3.2 lo chiamano prima del repository;
   `ApiPraticaFlussiList` passa da un metodo di service sopra
   `list_flussi_pagina` (stessa firma: `pratica_id`, ricerca, ordinamento,
   finestra) che legge prima la testata. Test: per ciascuno, testata `None` → `ServiceError`
   `E_PRATICA_NOT_FOUND` e repository non chiamato (calco:
   `OrdiniSatellitiTestataTests` in `test_ordini_service.py`).
3. **`list_pratiche`**: `emittente_fiscale_id` resta **obbligatorio** (decisione
   qui sotto); in più, lo scope lo mette il server con
   `add_emittente_scope_condition(..., auth_user_id=get_scope_user_id(request),
   column="p.emittente_fiscale_id", convention="pk")` nel repository, su righe
   **e** conteggio; `ApiPraticheList` dichiara `lista_emittente_param =
   "emittente_fiscale_id"` così il cancello di perimetro sa che è già fissato
   (la lista flussi lo dichiara già: va fatto solo sulla lista pratiche).
   ⚠️ Quando l'attributo c'è, va aggiornato il test del tool AI
   `test_fissato_ignorato_dove_la_view_non_lo_dichiara`
   (`apps/ai_assistant/tests/tools/test_tool_emittente_di_chi_agisce.py`), che
   oggi usa proprio `ApiPraticheList` come esempio di view che **non** lo
   dichiara.
   Test nei due versi (clausola presente con whitelist, assente con `None`,
   fail-closed con `[]`), calco: `test_offerte_scope_emittente.py`.
   ✅ **Deciso (Tid, 2026-12-28): il parametro resta obbligatorio, e la lista su
   più aziende non si fa.** È la regola delle altre liste: chi ha più aziende
   nel perimetro, il super admin compreso, ne sceglie una prima di entrare. Il
   `require` della view resta, il FE non cambia, e non serve toccare
   `pratiche.fn_lista_pratiche_per_contesto`, che pretende anch'essa
   l'emittente.
4. Aggiornare `docs/it/backend/pratiche/manual/` (scheda della lista) e la
   riga di `pratiche` in [api.md §«Scope emittente»](../../api.md).

Stima: **mezza giornata**, BE-only.

## 5. Cosa NON entra

- La lista pratiche su più aziende (Tid, 2026-12-28; §4, punto 3).
- La coda di lavoro (`ApiCodaLavoro`): riceve anch'essa un emittente
  obbligatorio dal client, e resta com'è per la stessa regola, un'azienda per
  volta. La lettura delle richieste all'amministratore su tutte le aziende
  (D-AO-5) è un'altra porta, già costruita, e non cambia.
- Nessun doppio filtro sui getter by-id (`get_pratica`, `get_flusso`): sono
  già 404 via RLS (`None` dal repository), come in `vendite`.
- Nessuna modifica alle policy: sono `FOR ALL` e coprono i satelliti.
- `pagamenti` e `magazzino` hanno lo stesso profilo «solo RLS» nel
  censimento, ma la loro **forma** (chi legge la testata, da dove arriva
  l'emittente) **non è stata esaminata** in questo giro: il 21-09 si è
  guardato `vendite` per intero e `pratiche` perché era l'unico dominio con un
  parametro di emittente scelto dal client. Se si vorrà, è un censimento a
  parte, con lo stesso metodo (§3.2: satellite → legge la testata?).

## 6. Fatto (2026-12-28)

- I tre punti del §4 come scritti. Le anomalie del §3 descrivono il codice di prima.
- **Oltre il brief:** `cerca_pratiche` ha altri due chiamanti, la coda approvazioni prezzo
  (`approvazioni_prezzo_service.lista_coda`) e il tool AI `cerca_pratiche`. `auth_user_id` è obbligatorio e
  senza default, quindi passano anche loro lo scope.
- `aggiorna_pratica` usa lo stesso wrapper: era una seconda copia del blocco «pratica non trovata».
- **Dalla `/verifica` dello stesso giorno:** il tool AI `cerca_flussi_pratica` rispondeva un elenco vuoto su una pratica
  non visibile, ora «Pratica non trovata.»; l'OpenAPI della lista dichiara anche `search`, `data_da`, `data_a` e
  l'ordinamento; i commenti che negavano la RLS di `pratiche.flussi` (c'è dal 2026-09-10) sono corretti. Una richiesta
  al team DB sul messaggio di un flusso creato su una pratica che non c'è: `gestione-pratiche-come-procedere` §3.
- **Guide verificate:** `gestione-pratiche` §Multi-company, coerente (un'azienda per volta, il filtro resta).
- Test: `pratiche/tests/services/test_pratiche_perimetro_emittente.py` (sette letture a 404, scope nei due versi).
  Suite Django intera coi test sul DB vero accesi, prima della `/verifica`: 8399 test, un rosso estraneo a questo giro
  (`test_ogni_colonna_ha_l_etichetta_in_entrambi_i_locales`: in `it.json` ed `en.json` mancavano le etichette
  `config_panel.campi` di `profilo_richiesto` e `riservata`). Etichette aggiunte nello stesso commit, test verde.
  Prima del commit, sui moduli toccati e sul DB vero: 381 test, verdi; vitest 2261, verdi. Un secondo
  giro della suite Django intera, dopo la `/verifica`, qui non è registrato. Nessuna prova a video.
