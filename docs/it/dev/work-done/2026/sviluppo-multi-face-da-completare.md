# Multi-face auth — da completare (dominio portale/shop; la RLS è accesa)

> ⛔ **Archiviato il 2026-12-29** (Tid): superato. Non si riprende da qui.
>
> | Che cosa era aperto | Dove sta ora |
> | --- | --- |
> | Le fatture nell'area clienti (§2.4, §2.6), la prova fra clienti diversi (§2.7), i residui degli accessi (§2.5, §2.6), le guide (§2.8), le domande del §3 ancora senza decisione | [analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md) §11 |
> | Le scadenze per il cliente (§2.4) | [brief-incassi-riconciliazione-rate-promemoria](../../work-in-progress/brief-incassi-riconciliazione-rate-promemoria.md) §3.3 |
> | Il negozio: catalogo, carrello, ordine (§2.4, §2.6, §3) | [brief-negozio-area-clienti](../../work-in-progress/brief-negozio-area-clienti.md) |
> | Il portale fornitore e la RLS di `acquisti` (§1.4, §2.4, §2.6) | [analisi-simmetria-acquisti-vendite](../../work-in-progress/analisi-simmetria-acquisti-vendite.md) §4.1-bis e §11-bis |
> | Il resto del debito RLS (§1.4) | il registro `dbops.rls_perimetro_debito`, che fa fede sulle tabelle scritte qui |
>
> **Chiuso, anche dove qui sotto la casella è vuota** (riletto sul codice il 2026-12-29): i limiti di frequenza dedicati
> (§2.2, §2.5), le scritture degli operatori fuori dalla vista vecchia (§2.2), la CSP in Nginx (§2.5), l'iscrizione da sé
> (§3.6, resta il collaudo a video).
>
> ---
>
> **Scopo.** Documento di lavoro che raccoglie in un punto solo **cosa manca**
> per chiudere lo sviluppo multi-face auth (portale clienti/fornitori + shop
> B2C). Nato il 2026-05-30 come piano per **accendere la RLS**: quella parte è
> **superata** — la RLS è accesa dal 2026-06-01 e oggi copre 95 tabelle — e
> il documento è stato riscritto per dire che cosa resta *davvero*.
>
> ⚠️ **Perché la versione precedente sbagliava.** Diceva «RLS dormiente per
> scelta deliberata, si accende solo dopo le API portale». Il giorno dopo
> (2026-06-01) il team DB l'ha accesa **per un altro asse** — lo scope emittente
> fiscale degli **operatori**, che un consumatore lo aveva già — e da lì è
> cresciuta per ondate fino a oggi. Il documento non è stato riletto per tre
> mesi e la memoria dell'agente ha continuato a ripeterlo. *Un documento che
> descrive un blocco superato non è neutro: rimanda lavoro che non è più
> bloccato.*
>
> **Fonti.** Estratto e riorganizzato da:
> - [sviluppo-multi-face-auth.md](sviluppo-multi-face-auth.md) (in
>   `work-done` ma con checklist ancora aperte — è il vero WIP appeso)
> - [sviluppo-portale-shop.md](sviluppo-portale-shop.md)
> - [smoke-b1-invito-shop-checklist.md](smoke-b1-invito-shop-checklist.md)
> - **RLS, tre documenti di riferimento**:
>   [analisi-attivazione-rls-operatori.md](analisi-attivazione-rls-operatori.md)
>   (le decisioni, §11) ·
>   [analisi-attivazione-rls-db.md](analisi-attivazione-rls-db.md)
>   (il log DB, §15) ·
>   [architettura-multi-face-auth.md §6](../../../guide/architettura-multi-face-auth.md)
>   (il modello)
> - **Il presidio vivo**: `dbops.vw_rls_perimetro_scoperto` +
>   `dbops.rls_perimetro_debito` (CSV in `80_data/sql/dbops/`), che dicono
>   *oggi* che cosa è scoperto e perché.
>
> I riferimenti `§x.y` puntano alle sezioni dei doc di origine. **Aggiornato:
> 2026-12-27** (riletto contro il catalogo per il negozio: le note datate ai §0, §1.4, §2.4, §2.8, §3 e §4;
> lo stesso giorno il negozio è scorporato in una sua analisi, e i rimandi dei §2.4, §3.1 e §4 puntano lì).
> Prima: **2026-12-18** (il debito RLS del reseller; lo stato del resto letto dal catalogo di
> PostgreSQL di `dbdev` e dal codice il 2026-09-12, non a memoria).

---

## 0. Dove siamo (snapshot 2026-09-11)

**Fatto e stabile**

- PR-A (cutover DB+BE) e PR-B1..B4 (foundation auth + login multi-canale + FE
  profilo/stub shop) chiusi al 2026-04-21. Post-merge: **invito shop
  admin-driven** + stato/disattiva veste (`invita-portale`, `invita-shop`,
  `WebAccessiDrawer`, `PortaleAccessoPanel`).
- **Blocker di PR-C — RISOLTO 2026-04-21**: erano i 4 resolver ruolo-aware +
  `is_super_admin` (§13.7), non la RLS.
- ⭐ **RLS: ACCESA, non dormiente.** Attivata il **2026-06-01** per lo scope
  emittente fiscale (EF) degli OPERATORI — Ondata 1 SR (`20260601-38`), Ondata 2
  PK (`-39/-40/-41`) — e poi estesa **per ondate** fino al `20260911-02`:
  satelliti fattura (2026-07-29, brief «rls-satelliti-fattura-portale»),
  commesse, DDT, resi, lotti, listini, note, `event_log`, `pagamenti.*`,
  `config.email_*`, `documenti.*`, `pratiche.*`. Le policy `ef_whitelist` sono
  `FOR ALL` dal 2026-06-03 (brief «ondata2-insert-bloccati»: una `FOR SELECT`
  sola manda in deny-all le scritture).

**Stato letto dal catalogo (`pg_class`/`pg_policy`, 2026-09-11 — fatto datato)**

| Cosa | Valore |
| --- | --- |
| Tabelle con `ENABLE ROW LEVEL SECURITY` | **95** — `vendite` 68 · `pratiche` 10 · `anagrafiche` 6 · `pagamenti` 6 · `documenti` 3 · `config` 2 |
| `FORCE ROW LEVEL SECURITY` | **0**, per decisione (§9 del brief DB): owner `titodb` e superuser `postgres` (pgAgent) restano esenti → migrazioni e job non si bloccano |
| Ruolo applicativo `zeroerp_app` | `NOBYPASSRLS` ✅ — la RLS morde davvero |
| Ruoli batch | `zeroerp_batch_fatturazione` **BYPASSRLS**, creato dal provisioning per-job (brief «contesto-sistema-batch-fatturazione-rls», 2026-06-17); processi automatici con identità propria dal 2026-09-04 (brief «processi-automatici-identita-e-perimetro») |
| Tabelle con policy **e RLS spenta** (`POLICY_INERTE`) | **3**: `acquisti.ddt`, `acquisti.ordini`, `shop.ricevute` — tutte **a debito dichiarato** il 2026-09-09 (§1.4) |
| Figlie di tabelle protette senza copertura | **7**, tutte `DEBITO_DICHIARATO`; **zero `NON_DICHIARATO`** |

> **Nota 2026-11-04**: il ruolo `zeroerp_batch_fatturazione` della riga «Ruoli batch» è **ritirato
> dal 2026-10-15** e non esiste più; il suo nome sopravvive solo nell'elenco delle porte dichiarate
> di [dbops.vw_processi_che_bypassano](/dbzero/dbops/views/vw_processi_che_bypassano).

> ⚠️ **Nota 2026-12-27** (letto da `pg_class` e `pg_policy` di `dbdev`, fatto datato): la riga
> `POLICY_INERTE` della tabella è superata per `shop.ricevute`, che ha la RLS **accesa** dal
> `20260912-42`. Con la policy scritta e la RLS spenta restano `acquisti.ordini` e `acquisti.ddt`. Anche i
> nomi del paragrafo qui sotto sono quelli di settembre: la veste del cliente è una sola, `CLIENTE`
> (2026-12-04), e le policy `*_shop` non ci sono più. I nomi di oggi stanno nella
> [guida multi-face](../../../guide/architettura-multi-face-auth.md) §6.1.

⭐ **Le branch portale/shop NON sono dry-run.** Sulle tabelle accese, le policy
`*_ba_ownership` (CLIENTE_PORTALE), `*_cliente_ownership` (CLIENTE_PORTALE),
`*_shop` (SHOP_CUSTOMER) sono policy permissive `FOR SELECT` che PostgreSQL
**applica già**, in OR con la `ef_whitelist`: `anagrafiche.billing_account`
(4 policy), `anagrafiche.clienti` (3), `vendite.fatture` + 12 satelliti (2
ciascuna), `vendite.ordini` + 5 satelliti (3 ciascuna), `vendite.note`,
`note_fatture`, `note_ordini`. Una sessione che entrasse con
`app.ruolo_applicativo = 'CLIENTE_PORTALE'` **oggi verrebbe filtrata** — lo prova
il caso 12 di `db/pgtap/rls/test-rls-fatture-satelliti-functional.sql` (veste
non proprietaria → zero righe). ⇒ **Manca il consumatore, non l'accensione.**

**Il vero blocco a monte — è lo stesso di maggio, ma è l'unico rimasto**

Le **API di dominio del portale/shop non esistono** (verificato su
`backend/apps/portale/api/urls.py` e `backend/apps/shop/api/urls.py`): il
portale e lo shop espongono la sola attivazione (i due stub sono ritirati dal 2026-12-10). Nessuna rotta legge fatture,
ordini, catalogo. La RLS le aspetta armata; il rischio di lockout di cui parlava
la versione precedente **non esiste**, perché la faccia OPERATORE ha la sua
branch `FOR ALL` su ogni tabella accesa.

---

## 1. RLS — che cosa è chiuso e che cosa resta

### 1.1 Prerequisiti dell'accensione (erano «non saltabili»: sono passati)

- [x] **GUC di sessione propagati** (PR-A): `set_jwt_gucs` in
      `backend/apps/core/api/jwt_audit_authentication.py`, 5 GUC, invariante
      tutto-o-niente.
- [x] **R-GUC — reset per richiesta, fail-closed** (2026-06-02, Stream A del
      piano BE/FE): senza questo i GUC session-scoped con `CONN_MAX_AGE`
      avrebbero perso fra richieste. Era il gate dell'`ENABLE`.
- [x] `zeroerp_app` = `NOBYPASSRLS` — verificato sul catalogo 2026-09-11.
- [ ] **Un consumatore portale/shop** che legga le tabelle sotto la veste
      corretta. ⚠️ Non era un prerequisito dell'accensione (lo si credeva): è il
      prerequisito della **prova end-to-end** delle branch portale (§2.7).

### 1.2 Attivazione (team DB — CHIUSA per l'asse operatore)

> Azioni DDL/policy/migration: **mai eseguite dal backend agent**. Brief al team
> DB su `dev/db-tid` (regola `feedback_db_actions_passaggio_team`).

- [x] `ENABLE` **per famiglia di join atomica**, mai per tabella isolata (R9);
      changeset **kill-switch gemello** `DISABLE` per ogni ondata, policy
      preservate (mai `DROP POLICY` come rollback).
- [x] **No `FORCE`** — decisione §9 del brief DB, confermata dal catalogo.
- [x] ~~`BYPASSRLS` a `zeroerp_admin`/`zeroerp_migration`~~ → quei ruoli non
      esistono; il problema è risolto altrimenti: owner esente (no FORCE),
      pgAgent come `postgres`, ruoli **batch per-job** `zeroerp_batch_*`
      `BYPASSRLS` dal provisioning (`scripts/sql/provision_db_role_batch_*.sql`,
      mai da changeSet — regola in AGENTS.md).
- [x] **pgTAP**: 37 file `test-*rls*.sql` (`db/pgtap/rls/` + per schema),
      strutturali e funzionali; dal **2026-08-07 l'intera suite gira come
      l'applicazione** (`zeroerp_app` + contesto operatore, brief
      «pgtap-runner-rls-baseline»), quindi **ogni pgTAP passa sotto RLS**, non
      solo quelli che la nominano.
- [x] **Smoke operatore** `backend/scripts/tests/smoke-test-rls-emittente-operatore.sh`:
      lista filtrata, dettaglio fuori scope → 404, controprova in scope → 200.
- [~] ~~**§4.9.8 Benchmark formale** pre/post `ENABLE` (soglia ≤ 10%)~~ —
      **RITIRATO dal team DB il 2026-09-11** (`f7169c956`), non chiuso: la RLS
      operatori è in esercizio dal 02-06 senza che sia mai stato eseguito, e la
      premessa era falsa — il predicato RLS è una **chiamata di funzione per
      riga** (`fn_check_user_emittente_scope`, plpgsql), opaca al planner, non
      un confronto indicizzabile. Lo script `benchmark-rls-ondata1.sql` è
      **cancellato**. ⭐ La regola che lo sostituisce (`linee-guida-sql` §10.9):
      per la FK della colonna emittente una **decisione dichiarata** in
      `dbops.fk_index_policy` (seed CSV con `true`/`false` e il perché), e un
      indice si decide sulla **query dell'applicazione** che entra da quella
      colonna — mai sulla policy, mai a mano (`90_end` lo rimuoverebbe al
      primo migrate, com'è successo a 4 indici su 6 di `20260601-34`).

### 1.3 Decisioni di rilascio (erano aperte: chiuse)

- [x] Tutte insieme o a tranche? → **per ondate, una famiglia di join per
      volta**, ognuna con kill-switch.
- [x] Kill switch → changeset gemello `DISABLE ROW LEVEL SECURITY`.

### 1.4 Che cosa resta della RLS *per il multi-face* — tutto a debito dichiarato

Il presidio è `dbops.vw_rls_perimetro_scoperto`, con due criteri letti dal
catalogo; ciò che resta scoperto **per decisione** sta in
`dbops.rls_perimetro_debito`, che è un registro del debito e **deve calare**.
Al 2026-09-11 nessuna riga è `NON_DICHIARATO`. Le voci che toccano questo
cantiere:

| Tabella | Criterio | Perché è ferma | Chi la chiude |
| --- | --- | --- | --- |
| `shop.ricevute` | `POLICY_INERTE` + figlia di BA/ordine | Policy `SHOP_CUSTOMER FOR SELECT` c'è; accenderla costa **una riga** e non toglie niente a nessuno (`zeroerp_app` non ha GRANT sulla tabella). Ferma perché la decisione è del cantiere shop | **Stage D shop** (§3) |
| `acquisti.ordini`, `acquisti.ddt` | `POLICY_INERTE` | Policy `FORNITORE_PORTALE FOR SELECT` sola: accesa oggi chiuderebbe le tabelle all'OPERATORE, che ci scrive (`SELECT/INSERT/UPDATE/DELETE`). **Manca la colonna emittente**, quindi manca la branch operatore, quindi manca il modello — non l'accensione | **Cantiere `acquisti`** — 🔵 il prossimo, per decisione di Tid del 2026-09-11 (`PROJECT_CONTEXT.md`). Le due si armano insieme |
| `anagrafiche.emittenti_fiscali_billing_account` | figlia di BA | Definisce il legame da cui la whitelist si deriva: una policy si appoggerebbe a sé stessa. Domanda di modello (catalogo o dato di perimetro?) | decisione di Tid, fuori da questo cantiere |
| `anagrafiche.pdp`, `magazzino.assets`, `pagamenti.sepa_mandati` | figlia di BA/clienti/contratto | FK **nullable**: una policy su chiave nullable ha un buco esatto dove passa il NULL. Prima si decide il verso del perimetro | cantieri magazzino / pagamenti |
| `config.email_allegato` | figlia di `email_log`/`email_outbox` | Il perimetro lì è l'**ambito**, non l'emittente: policy a due rami | cantiere email |

> ⚠️ **Fatto datato, 2026-12-06** (letto sul CSV `rls_perimetro_debito.csv`, non sul
> catalogo): il registro del debito ha **cinque** righe, `emittenti_fiscali_billing_account`,
> `resellers_billing_account`, `pagamenti.sepa_mandati`, `acquisti.ddt`, `acquisti.ordini`.
> `shop.ricevute`, `anagrafiche.pdp`, `magazzino.assets` e `config.email_allegato` non ci sono
> più: la tabella qui sopra è quella dell'11-09. Per `shop.ricevute` va riletto anche il
> COMMENT della tabella, che cita ancora «shop canale B2C autonomo» (decisione revocata da
> M-3): è lavoro DB.
>
> Il 2026-12-18 la riga di `resellers_billing_account` esce col ritiro della tabella: il
> reseller diventa una colonna del billing account (brief-db-reseller). Le righe sono quattro.
>
> **2026-12-27**: `shop.ricevute` è uscita dal registro perché la RLS è accesa (`20260912-42`), non
> per una decisione del cantiere shop: la riga della tabella qui sopra non vale più.

E due lavori adiacenti, **non** di questo cantiere ma che lo toccano:

- [x] [brief-db-rls-storico-scope-congelato.md](brief-db-rls-storico-scope-congelato.md)
      — lo storico porta il proprio perimetro e non lo ricalcola: **APPLICATO
      il 2026-09-11** (passi 1-7, 37 shadow armate con `scope_emittente_fiscale_id`
      congelato alla scrittura e policy `FOR SELECT` generate da
      `dbops.fn_storico_arma_scope`; `audit_log` §8 applicato). ⏳ Restano la
      decisione §8.3 (registro tecnico o di dominio, di Tid) e i debiti §4d.
      ⇒ Per il portale conta: **la storia di una riga protetta è protetta come
      la riga** — le shadow delle tabelle con branch portale seguono la madre,
      non serve una policy a parte.
- [x] Utenti tecnici con emittente e `system_process_context` per i processi
      headless — chiuso 2026-09-04/06 (brief «processi-automatici-*»).

---

## 2. Sviluppo residuo (per chiudere PR-C / PR-D)

La RLS c'è. Perché serva al portale va costruito il dominio portale/shop
sopra. Raggruppato per livello; le caselle sono state **riverificate sul codice
il 2026-09-11**.

### 2.1 DB — modello identità/profili (§5.1, §13.3-13.4) — CHIUSO

- [x] `identita_digitali` è la tabella; `risorse_umane_auth_user` è una **vista**
      che ci legge sopra e la tabella vecchia è archiviata come
      `anagrafiche._legacy_risorse_umane_auth_user` (cutover 2026-04-19,
      §13.3.2). ✅ Il **drop fisico** è stato fatto il 12-09-2026 (§2.9).
- [x] Tabelle profili: `config.profili_accesso`, `profili_accesso_aree`,
      `profili_accesso_azioni`, `profili_accesso_bindings` (doc auto-gen in
      `docs/it/dbzero/config/tabelle/`). Il registro delle regole di scope
      (`scope_policy`, `identita_scope_bindings`) è ritirato il 2026-12-24: non lo
      leggeva nessuno, le regole sono le policy.

### 2.2 BE — auth, resolver, GUC, permission (§5.2-5.4, §13.4) — quasi chiuso

- [x] Resolver ruolo-aware + `is_super_admin` GUC-aware (blocker PR-C, 2026-04-21).
- [x] `JwtAuditAuthentication`: identità attiva → 5 GUC, 401 senza identità,
      **reset per richiesta** (2026-06-02).
- [x] `PortaleAPIView` / `ShopAPIView` (`apps/core/api/base_views.py`),
      `PortaleBasePermission` / `ShopBasePermission`
      (`apps/core/api/permissions.py`); routing `/api/portale/*` e `/api/shop/*`
      montato.
- [ ] Throttle **dedicati** agli endpoint shop pubblici: oggi esistono
      `LoginRateThrottle` e `PasswordResetRateThrottle` generici
      (`apps/core/api/throttling.py`); il register shop (§2.3) porterà il suo.
- [ ] Cleanup writer/repo amm_software ruolo-aware (§13.4.15-13.4.18) — *non
      riverificato in questa revisione*.

### 2.3 BE — servizi inviti/registrazione (§5.5-5.6)

- [x] Portale: `InvitoPortaleService`, token `INVITO_PORTALE` /
      `ATTIVAZIONE_PORTALE_CROSS`, `clienti/<id>/invita-portale/`,
      `fornitori/<id>/invita-portale/`, `attivazione/validate/` +
      `attivazione/conferma/`.
- [x] Shop **admin-driven**: `clienti/<id>/invita-shop/` + attivazione shop
      (`/api/shop/attivazione/*`), post-merge PR-B.
- [ ] ~~Shop **self-register** pubblico: `registrazione_service` (transazione
      atomica), email unica sui 3 mondi, token `VERIFICA_EMAIL_SHOP` (24h),
      `register` (throttle 3/1h per IP) + `verifica-email`.~~ ⚠️ Superata
      (2026-12-06): la registrazione del solo shop non esiste più. È
      l'**iscrizione da sé** dell'area clienti, una per privati e partite IVA,
      con l'anagrafica che nasce alla conferma:
      [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.6 e
      §5.15 (si costruisce a lotti; L1 … L3 applicati a DB, il BE/FE si consolida
      al lotto L9). Lo stub `ShopRegisterCheckEmailView` è
      ritirato il 2026-12-10.
- [x] ~~`profile/activate-shop/` dal portale: stub **501** «finché PR-C».~~ ✅ Ritirato il 2026-12-10.
      ⚠️ Superata, verificato sul codice il 2026-11-25: `ProfileActivateShopView` è costruita (B1 §13.7) e accende
      la veste shop subito, sullo stesso ruolo cliente della veste portale. Che cosa ne resta lo dice il §3.6.
- [ ] La registrazione da sé vale anche per il **portale** dei clienti con partita IVA, non solo per lo shop (Tid,
      2026-11-25): le regole al §3.6.

### 2.4 BE — API di dominio (§5.7-5.9) — **il blocco reale, nulla iniziato**

> ⭐ Non sono più «prerequisito della RLS»: sono il **consumatore** che la RLS
> armata sta aspettando. Ogni rotta qui sotto nasce già filtrata dal DB per la
> veste che la chiama; il backend non deve riscrivere nessun filtro di scope.

- [ ] **Portale cliente**: `me`, `billing-account`, `fatture` (lista/dettaglio/PDF),
      `scadenze`. Le tabelle sono tutte accese con branch `CLIENTE_PORTALE`
      (fatture + 12 satelliti, scadenze incluse).
- [ ] **Portale fornitore**: `ordini-ricevuti` (lista/dettaglio),
      `pagamenti-verso-di-me`. ⚠️ `acquisti.ordini`/`ddt` sono le due tabelle a
      **policy inerte**: questa parte dipende dal cantiere `acquisti` (§1.4).
- [ ] **Shop**: `catalogo` (pubblico) + `{sku}`, `carrello`, `checkout`
      (SHOP_CUSTOMER), `ordini`. Branch `SHOP_CUSTOMER` accese su BA, clienti,
      ordini + satelliti, note; `shop.ricevute` da accendere nello stesso gesto.
      ⚠️ Superata nei nomi e in un fatto (2026-12-27): la veste è `CLIENTE`, e `shop.ricevute` è
      già accesa. Che cosa manca al negozio, tabella per tabella, sta in
      [analisi-negozio-area-clienti](../../work-in-progress/analisi-negozio-area-clienti.md) §1 e §3.
- [ ] Export PDF fattura per il portale: il motore documentale e la **ristampa
      fedele** (`GET .../documenti/<id>/ristampa/`, 6 domini) esistono lato
      operatore — la decisione è se il portale riusa quella rotta sotto
      `PortaleAPIView` o ne ha una sua (§3.3).

### 2.5 BE — hardening (§5.10)

- [ ] Rate limit login portale (5/5min IP) e reset password shop (3/15min IP)
      — oggi valori generici in `throttling.py`.
- [ ] Email di sicurezza ad ogni cambio password (§2.2 portale-shop).
- [ ] Audit sessioni con la veste: `dbops.sessioni_utente` **non** ha una
      colonna `ruolo_applicativo` (ha `dettaglio jsonb`; se la veste finisce lì
      non è stato verificato). Tracciamento LOGIN/LOGOUT/REFRESH per veste →
      brief DB.
- [ ] Headers di sicurezza dedicati `/api/shop/*` e `/api/portale/*` (CSP,
      no-cache documenti sensibili).

### 2.6 FE (§6, §13.5)

- [ ] **Decisione architetturale**: bundle unico con router guard per ruolo
      **oppure** build separate portale/shop (§6.1.1 / §10.2). ⚠️ *De facto* i
      flussi auth stanno già nel bundle unico (`/attivazione-portale/:token`,
      `/attivazione-shop/:token`, `portale/profile`, stub `shop`); la decisione
      per il **dominio** non è registrata da nessuna parte. Sblocca il resto.
- [x] Store auth: `ruoloApplicativo`, `isSuperAdmin`, router guard per
      namespace (PR-B3).
- [x] **Il cliente entra dal form di login** — 2026-12-11: il canale lo dice la porta
      della pagina, `canaleDellaPagina`, e `/core/me/` rende il profilo della veste della
      sessione (R-PROFILO-1 in
      [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.15.16, A). Rilevato il 2026-12-06: `LoginView.vue`
      forzava il canale `ADMIN` e non montava il selettore, quindi dalla pagina di una porta
      il form chiamava `/api/v1/admin/token/` e il cliente riceveva «nessun accesso a questo
      canale». Il collaudo
      [collaudo-in-app-accessi-clienti-invito-e-porta](../../work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md)
      §4.1 lo prova dal form.
- [x] Admin: pannello accessi web su Cliente/Fornitore
      (`PortaleAccessoPanel.vue`, `WebAccessiDrawer.vue`,
      `portaleAdminApi.js`: invito, stato, reinvia, disattiva veste).
      `AttivaAccessoShopButton.vue` non c'è più nel FE (verificato il
      2026-12-06): il pulsante si ritira (analisi dell'area clienti §3.3).
- [ ] **Il drawer degli accessi dalle liste**: `WebAccessiDrawer` si apre oggi
      solo da `ClienteDrawer` e `FornitoreDrawer`; va aggiunto al menu di riga
      di `ClientiListView` e `FornitoriListView`. Non dipende dal drawer padre
      (`entitaTipo` + `entitaId`; l'email dell'invito la propone il BE,
      `email_suggerita`). Viene da §1.6.7 di
      [sviluppo-portale-shop](sviluppo-portale-shop.md), archiviato il 2026-12-06.
- [x] Auth flow: login multi-canale, pagina attivazione invito portale e shop,
      `ProfileView` portale con card «Accessi» (PR-B4).
- [ ] Portale cliente: layout dedicato, dashboard, «Le mie fatture»,
      scadenzario, tema distinto (§6.4). ⛔ Le liste passano da
      `<ListaConfigurabile>` come tutto il resto (AGENTS.md).
- [ ] Portale fornitore: layout, ordini ricevuti, pagamenti (§6.5).
- [ ] Shop: catalogo, prodotto, carrello, registrazione, verifica email, «I miei
      ordini», checkout (§6.6).
- [ ] Sezione «Profili di accesso» sotto Amm. Software (§6.3) — *non
      riverificato*.

### 2.7 Test (§7)

- [x] pgTAP RLS: 37 file, funzionali inclusi; la veste `CLIENTE_PORTALE` non
      proprietaria è provata (caso 12 di `test-rls-fatture-satelliti-functional`,
      `test-rls-ordini-multipolicy`, `test-perimetro-conti-veste-ruolo-aware-v1`).
- [x] Smoke RLS lato operatore (`smoke-test-rls-emittente-operatore.sh`).
- [ ] Unit/integration BE: API portale/shop, cross-role, register, rate limit
      (§7.2) — nascono con §2.3/§2.4.
- [ ] Smoke e2e multi-face (`smoke-test-multi-face-auth.sh`, **non esiste**):
      invito cliente, invito fornitore, register shop, **leak cross-user → con
      la RLS accesa deve dare ZERO righe, non 403**. ⚠️ Richiede §2.4: senza
      una rotta che legga, non c'è niente da provare end-to-end.

### 2.8 Doc (§7.4)

- [ ] Guide: «Portale Clienti», «Portale Fornitori», «Shop Online».
- [x] GUC documentati: `docs/it/guide/contratto-guc-app.md`,
      `guc_reference.md`, `parametri-personalizzati-(GUC).md`.
- [x] `api.md` con i namespace `/api/portale/*` e `/api/shop/*` (base view e
      permission class dedicate).
- [x] ⚠️ Chiusa (riletto il 2026-12-27): la guida non ha più quella nota né la parola
      «dormienti»; lo stato è al suo §12. Il testo qui sotto resta come storia.
      La nota «Aggiornamento giugno 2026 — RLS a due velocità» in
      `architettura-multi-face-auth.md` **§14** («Stato portale e shop») dice
      ancora «branch portale/shop dry-run/dormienti»: va riscritta come in §0
      qui — *armate, senza consumatore*; dormienti solo le tre `POLICY_INERTE`.

### 2.9 Rollout (§8) — *fuori scope finché non in produzione*

> ZeroErp non è in produzione (`project_no_produzione_solo_sviluppo`): niente
> staging/feature-flag/pilota, niente gradient di rilascio.

- [x] Drop fisico di `anagrafiche._legacy_risorse_umane_auth_user` — ✅
      **fatto il 12-09-2026** (`90_end/20260912-10`, con shadow `-08` e
      registrazioni `-09`; decisione Tid: «senza produzione è sporcizia», quindi
      non aspetta il rollout). ⚠️ Stava qui «fuori scope finché non in
      produzione»: era la ragione sbagliata, perché la tabella non era inerte
      (due FK `ON DELETE RESTRICT`, `storicizza` che la riarmava a ogni
      `ci_apply`). Storia in `work-done/2026/brief-db-rls-storico-scope-congelato.md`
      §10. *(Il «benchmark post-RLS > 10%» che stava qui è ritirato — §1.2.)*

---

## 3. Decisioni di dominio da chiudere prima di implementare (§3 portale-shop)

Nessuna di queste risulta decisa al 2026-09-11.

⚠️ **Rilette il 2026-12-06 contro le decisioni dell'area clienti del 2026-11-25**
([analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md) §2 e §4): portale e shop
non sono più due porte (M-3), il negozio è una **funzione dell'area clienti** e la
visibilità la decide il soggetto, non il canale. Quindi:

- la **3.2** è decisa nella parte sul documento (M-2): chi compra per un'azienda riceve
  la fattura, il privato la ricevuta e la fattura se la chiede; i prezzi IVA inclusa o
  esclusa seguono il soggetto. Restano aperti l'incasso e i resi, e la regola fiscale va
  confermata dal commercialista prima del checkout (analisi §3.4);
- la **3.1** e la **3.5** valgono per il negozio dentro l'area clienti, non per un canale a
  sé; quali clienti vedono il negozio è D-M6 dell'analisi;
- il «frontend separato/unico» dei 10.x va riletto con una porta clienti sola.

- [ ] **3.1 Catalogo shop**: flag `vendibile_shop` vs listino dedicato; pricing
      B2C (iva inclusa?); controllo stock real-time?
      ⚠️ **Decisa in parte** (Tid, 2026-12-27): «vendibile» sta in una tabella per azienda, non
      in un flag dell'articolo né nel listino. Il nome `vendibile_shop` non esiste nel database né
      nel codice. Le decisioni sono in [analisi-negozio-area-clienti](../../work-in-progress/analisi-negozio-area-clienti.md)
      §2; restano aperti i prezzi IVA inclusa e la giacenza.
- [ ] **3.2 Checkout**: ricevuta non-fiscale (`shop.ricevute`) vs fattura con CF a
      scelta; integrazione `pagamenti` (il giro incassi esiste dal 2026-08-28:
      distinte, abbinamento, registrazione); resi/rimborsi (oggi fuori modello).
- [ ] **3.5 Brand shop**: tema dedicato vs look admin; multilingua IT+EN da subito?
- [ ] **10.x questioni aperte**: frontend separato/unico, multilingua portale,
      scope agenti di vendita, API pubbliche `API_CLIENT`, notifiche in-app,
      collegamento `identita_digitali → anagrafiche.contatti`.

### 3.6 La registrazione da sé di privati e partite IVA (decise da Tid il 2026-11-25)

⚠️ Lo stesso giorno Tid ha deciso anche il modello che contiene queste regole: **una sola porta clienti**, il
documento scelto all'ordine, l'email come chiave d'ingresso. Sta in
[analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md), che **assorbe D-R3 e D-R6** qui sotto (§3.3
dell'analisi: il pulsante «Attiva shop» si ritira, la veste va sul soggetto che la persona dichiara).

Il cliente che nessuno conosce non può essere invitato: deve potersi iscrivere da solo. Il rischio da
chiudere: **l'email di conferma prova la casella, non il diritto ai dati**. Il portale B2B mostra fatture,
scadenze e ordini, e partita IVA e codice fiscale sono pubblici. Un'iscrizione che si aggancia a un cliente
esistente solo da quei due dati fa vedere i documenti di un'azienda a chiunque ne conosca la partita IVA.

| # | Decisione |
| --- | --- |
| R-1 | **Iscrizione libera per il cliente nuovo**, privato (shop) o con partita IVA (portale): nascono soggetto, ruolo cliente, billing account del canale e veste **spenta**. L'email di conferma la accende al primo accesso. Nessun intervento dell'operatore. ⚠️ **Rivista da D-IS-3** (Tid, 2026-12-03, brief-db-accessi-area-clienti §5.6.5): le stesse cose nascono **alla conferma**; prima la domanda aspetta in una tabella a parte, e quella mai confermata scade senza lasciare niente in anagrafica |
| R-2 | **Cliente già in anagrafica**: si aggancia da solo **solo se** l'email dell'iscrizione è già fra i contatti email di quel cliente, e allora basta la conferma. Altrimenti l'iscrizione diventa una **richiesta**, che l'operatore approva con l'invito di oggi |
| R-3 | **La partita IVA iscritta da sé resta «da completare»** (dati per la fattura elettronica, sede, regime) e non si fattura finché un operatore non la verifica |

Da decidere ancora (Tid):

> ⚠️ **D-R6 e D-R3 sono chiuse** (2026-12-06, riletto): le ha assorbite il §3.3 dell'analisi
> dell'area clienti, come dice il riquadro in testa a questo paragrafo. Il pulsante «Attiva shop»
> si ritira e la veste va sul soggetto che la persona dichiara all'iscrizione. Il pulsante non c'è
> più nel FE; `ProfileActivateShopView` (`portale/api/urls.py`, `profile/activate-shop/`) è
> ritirata dal BE il 2026-12-10. Il testo qui sotto resta come storia.

- **D-R6**: la veste shop di una persona sta sempre sul suo ruolo cliente **privato**, mai su quello
  dell'azienda? Oggi `ProfileActivateShopView` la mette sul ruolo della veste portale: se il cliente del
  portale è una società, gli acquisti «da privato» finiscono sull'azienda, contro la
  [guida multi-face](../../../guide/architettura-multi-face-auth.md) §2.1 (Mario Rossi è cliente B2B per la sua
  società e consumatore dello shop come persona). Proposta: sì. Il pulsante del portale diventa allora un pezzo
  della registrazione da sé (R-2), non un'eccezione.
- **D-R3**: il pulsante dal portale accende subito (D-4 del 2026-09-24, analisi accessi archiviata) o manda
  prima l'email di conferma (guida §8.2, S67 di `brief-db-revisione-anagrafiche`)? Con D-R6 a sì, l'email:
  crea un ruolo nuovo.
- Quale **emittente** riceve il cliente iscritto da sé, quando ce n'è più d'uno. → ✅ **decisa** (Tid, 2026-11-28):
  l'azienda viene dall'indirizzo della porta, l'utility fra quelle aperte all'iscrizione;
  [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.6.4.

Vincoli già scritti che la costruzione deve rispettare:

- l'indice unico su CF e P.IVA (S4, 2026-11-23): «esiste già» passa a R-2, non va in errore;
- **la revoca dell'amministratore tiene anche contro la reiscrizione**: un'iscrizione che ritrova una veste
  revocata la lascia spenta (R-4 di
  [brief-be-accessi-credenziale-e-vesti](brief-be-accessi-credenziale-e-vesti.md));
- il freno contro l'abuso (le iscrizioni automatiche) e la pulizia delle iscrizioni mai confermate.

✅ La [guida multi-face](../../../guide/architettura-multi-face-auth.md) §8.2 e §12 è allineata (2026-12-10): descrive
l'iscrizione da sé e non nomina più i due stub. ⚠️ Fino ad allora qui c'era che era indietro.

---

## 4. Ordine consigliato (riscritto: la RLS non è più un passo)

1. **API portale cliente (§2.4)** — è il consumatore che manca. Le policy
   `CLIENTE_PORTALE` sono già accese su fatture, satelliti, scadenze e BA: la
   prima rotta `GET /api/portale/fatture/` sotto `PortaleAPIView` è **già
   filtrata dal DB** il giorno in cui nasce.
2. **Decisione bundle FE (§2.6)** e poi portale cliente a video — «Le mie
   fatture» è la vetrina naturale, e usa liste e drawer che esistono già lato
   operatore.
3. **Smoke leak cross-user (§2.7)** appena esiste la prima rotta: zero righe,
   non 403. È la prova che il §0 promette e che nessun pgTAP può dare.
4. **Portale fornitore** → dopo il cantiere `acquisti` (colonna emittente su
   `acquisti.ordini`/`ddt`, branch operatore, `ENABLE`).
5. **Shop** → prima le decisioni §3, poi Stage D con `shop.ricevute` accesa
   nello stesso gesto (⚠️ è già accesa, e il negozio si progetta in
   [analisi-negozio-area-clienti](../../work-in-progress/analisi-negozio-area-clienti.md): 2026-12-27); il self-register (§2.3) e l'hardening (§2.5) vivono lì.

> ⚠️ **Riletto il 2026-12-06.** I punti 1, 2 e 5 parlano di «portale cliente» e
> «shop» come due cose: dalle decisioni del 2026-11-25 sono **una porta clienti**,
> col negozio come sua funzione, e le API e la UI si progettano su quella
> ([analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md) §3.2). L'iscrizione
> da sé non vive più nello shop: è il giro del
> [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md), già in
> costruzione. Il portale **fornitore** resta una porta a sé.
>
> Suggerimento doc sorgente: ogni blocco §2.x può diventare uno **sprint
> dedicato con WIP figlio**. Con la RLS accesa, il portale cliente non ha più
> nessuna dipendenza esterna: è il primo candidato.

---

## 5. Registro delle revisioni

| Data | Che cosa |
| --- | --- |
| 2026-12-29 | Archiviato: le voci aperte sono passate ai documenti elencati in testata |
| 2026-12-27 | Lo scorporo: il negozio esce dal §10 di `analisi-modello-area-clienti` in `analisi-negozio-area-clienti`. I rimandi dei §2.4, §3.1 e §4 puntano alla nuova, coi numeri di sezione nuovi |
| 2026-12-27 | Riletto contro il catalogo per il negozio: `shop.ricevute` è accesa (§0, §1.4, §2.4, §4); i nomi delle vesti e delle policy di settembre sono marcati; §2.8 la nota della guida non c'è più; §3.1 decisa in parte, col rimando all'analisi dell'area clienti §10 |
| 2026-05-30 | Prima stesura: piano per accendere la RLS «dopo le API portale» |
| 2026-12-06 | Riletto contro l'area clienti: §2.3 la registrazione del solo shop superata dall'iscrizione; §2.6 il pulsante «Attiva shop» non c'è più nel FE e il drawer degli accessi dalle liste (da `sviluppo-portale-shop` §1.6.7, archiviato); §3 la 3.2 decisa da M-2 nella parte sul documento; §3.6 D-R6 e D-R3 chiuse; §4 una porta clienti; §1.4 il registro del debito oggi ha cinque righe |
| 2026-12-03 | §3.6: R-1 rivista da D-IS-3 (l'anagrafica nasce alla conferma) |
| 2026-11-28 | §3.6: la domanda sull'emittente del cliente iscritto da sé rimanda alla proposta del brief DB accessi §5.6 |
| 2026-11-25 | §3.6: le decisioni di Tid sulla registrazione da sé (privati e partite IVA, R-1 … R-3) e le due aperte (D-R6, D-R3); §2.3: `activate-shop` non è più uno stub |
| 2026-09-12 | Integrato il merge DB #1563: benchmark RLS **ritirato** (§1.2, §2.9), storico-scope **applicato** (§1.4) |
| 2026-09-11 | Riscritto sullo stato reale: RLS accesa dal 2026-06-01 (asse operatore) e cresciuta a 95 tabelle; branch portale/shop **armate** sulle tabelle accese; 3 `POLICY_INERTE` a debito dichiarato; §2 riverificato sul codice; §4 riordinato. Stato letto dal catalogo di `dbdev` e da `urls.py`, non dai changeSet |
