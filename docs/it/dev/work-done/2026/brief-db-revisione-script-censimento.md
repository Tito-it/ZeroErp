# Censimento dello schema `script` — i rapporti per area (2026-12-20)

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> Allegato di [brief-db-revisione-script](brief-db-revisione-script.md): qui stanno i fatti, una riga per oggetto e una
> voce per scoperta; il brief tiene il piano, le decisioni e i giri. Una scoperta si cita col suo id (`B-1`, `F-12`…).

Scritto dalla sessione DB il 2026-12-20, con nove agenti in sola lettura, uno per area. Le fonti sono il catalogo di
dbdev (`pg_get_functiondef`, `pg_depend`, `pg_trigger`, `pg_policy`), le schede auto-generate (allineate al catalogo
quel giorno: 467 funzioni, 13 viste), le pagine `manual/`, i COMMENT, le guide e le note di dominio.

⚠️ **Come leggere i rapporti.**

* «Verificato» = letto sul corpo vivo o sul catalogo; «sospetto» = il ragionamento regge sul catalogo, ma l'effetto non
  è stato eseguito. Nessun pgTAP è stato lanciato.
* La colonna «uso» viene da un primo censimento dei chiamanti che contava anche le menzioni nei commenti e non vedeva i
  chiamanti `BEGIN ATOMIC` (il loro `prosrc` è vuoto). L'elenco dei morti valido è quello del brief, §3.4, ricalcolato
  con `pg_depend` e i corpi senza commenti.
* I conteggi (righe, chiamanti, letture nelle policy) sono fatti datati al 2026-12-20, non motivi.
* Le verifiche a campione della sessione che coordina sono nel brief, §3.


## Rapporto A1 — permessi (schema `script`)

* Area: **A1_permessi** — guard, permessi effettivi ed ereditati, livelli e tetto d'area, azioni di processo, super admin, override.
* Oggetti: **42** (41 funzioni, 1 vista).
* Data: 2026-12-20. Sola lettura. Fonti: schede auto-generate (`docs/it/dbzero/script/funzioni|views/`), pagine `manual/`, guide, catalogo di dbdev interrogato con `q.sh`.
* Guida principale: `docs/it/guide/architettura-permessi-e-autorizzazioni.md`.

### 1. Tabella per oggetto

Legenda pagina: `ok`, `forma: <codici di manual_check.tsv>`, `manca`. Uso: `vivo` = chiamanti verificati (funzioni, trigger, policy, BE/FE).

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_ambiente_installazione | forma: C2-scopo0, C3, data | ok | ok | vivo | la pagina tratta due funzioni (con fn_ambiente_dichiarato); COMMENT con brief |
| fn_area_consente_azione | forma: C2-scopo-rev, data | **falsa** | ok | vivo | «il confronto è scritto solo qui»: è ripetuto in fn_guard_livello e fn_guard_livello_area (A1-9, A1-12) |
| fn_area_di_oggetto | forma: C2-scopo-rev, C3, data | **stantia** | ok | vivo | «il backend la riscrive in Python… finché non lo fa»: oggi il BE la chiama (A1-17) |
| fn_categoria_accesso | forma: C2-scopo0, C3, C5 | ok | ok | vivo | — |
| fn_categorie_accesso | forma: C6 sql | ok | ok | vivo (2 viste, BE) | 0 funzioni chiamanti ma letta da viste e BE |
| fn_check_almeno_un_super_admin_attivo | forma: C2-scopo-rev, C3, C4, data | **stantia** | ok | vivo | la pagina elenca 2 trigger chiamanti, sono 4; «id 384»; «su UPDATE attivo» (A1-20) |
| fn_check_azione_processo | forma: C2-scopo-rev, C3, data | ok | **difetto** (via sede) | vivo | super admin → true per un codename fuori catalogo (A1-2) |
| fn_check_operatore_invitabile | forma: C2-scopo0, C3, C4, C5, C6, data, vedi-anche | ok | ok | vivo | finestra della veste scritta inline (A1-15, sospetto) |
| fn_check_ultimo_super_admin_attivo | forma: C2-scopo0, C4 (h1, 12 h2), C5, C6, data | stantia (lieve) | ok | vivo | pagina vecchio formato: firma, algoritmo, dipendenze, path del changeSet nel corpo |
| fn_check_user_can_create_ba | ok | ok | ok | vivo | — |
| fn_get_ba_emittente_sr_id_installazione | forma: C5 | ok | ok | vivo | link a `/dbzero/script/manual/…` invece della scheda |
| fn_get_fattura_intestazione | forma: C2-scopo-rev, C3, data, vedi-anche | stantia (lieve) | ok | vivo | «Chi la usa» omette pagamenti.fn_crea_sistemazione |
| fn_get_override_scaduti | forma: C2-scopo-rev, C3, C4, C6, data | stantia | ok | **morto** | solo pgTAP (A1-10) |
| fn_get_permessi_effettivi_azioni | forma: C2-scopo-rev, data | **falsa** | **difetto** | vivo | «codename fuori catalogo → negata»: per il super admin è true (A1-2) |
| fn_get_permessi_effettivi_oggetti | forma: C2-scopo-rev, data | ok | ok | vivo | gate di contesto copiato (A1-13) |
| fn_get_permessi_ereditati_aree | **manca** | — | ok | vivo | DOC-MANCANTE (A1-24) |
| fn_get_permessi_ereditati_azioni | **manca** | — | ok | vivo | DOC-MANCANTE (A1-24) |
| fn_get_permessi_riepilogo_aree | forma: C2-scopo-rev, data | ok | ok | vivo (BE+FE) | — |
| fn_get_profili_accesso_applicabili | forma: C2-scopo-rev, C3, C4, C6, data | **falsa** | ok | vivo | chiamanti, vesti ritirate, «policy RLS sul livello» contro la guida (A1-7) |
| fn_get_uo_id_for_user | forma: C2-scopo-rev, C3, C4, C6 | stantia | **difetto** | vivo (2 policy) | «veste attiva» = solo `attivo`, non fn_veste_utilizzabile (A1-1) |
| fn_get_user_actions_map | forma: C2-scopo-rev, C3, data | ok | ok | vivo | simile a object_permissions_map: scartato (A1-16) |
| fn_get_user_object_permissions_map | forma: C2-scopo-rev, C3, data | ok | ok | vivo | idem |
| fn_get_user_permissions_map | forma: C2-scopo0, C4 (h1, 12 h2), C5, C6, data, vedi-anche | **falsa** | sospetto (duplicato) | vivo | riscrive la catena d'area invece di leggerla (A1-11); pagina con firma su tabella inesistente (A1-6) |
| fn_get_user_profile | forma: C2-scopo0, C4, C5, C6 json | ok | ok | vivo | filtro `ef.attivo` che fn_resolve_emittente_for_user rifiuta per coerenza (osservazione) |
| fn_guard_azione | forma: C2-scopo-rev, C3, C6 | **falsa** | ok | vivo | «Non controlla il livello d'area»: col tetto lo fa (A1-8) |
| fn_guard_campi_ammessi | ok | ok | ok | vivo | — |
| fn_guard_livello | forma: C2-scopo-rev, C6 | stantia | ok | vivo | «Chi la chiama: fn_pannello_scrivi»: sono 26; confronto inline (A1-12) |
| fn_guard_livello_area | ok | **falsa** + stantia | ok | vivo | chiamanti chiusi a 2-3 (sono 15) in pagina e COMMENT; «ricade sull'area solo se l'oggetto non ha un livello suo» (A1-19) |
| fn_guard_passaggio | forma: C2-scopo0, C3, C5, data | stantia | ok (scelta dichiarata) | vivo | consumatori: 5 elencati, 11 veri; riga senza azione = nessun permesso a DB (Domanda D-2) |
| fn_guard_soggetto_pf_pura | forma: C2-scopo-rev, C3, C4, C6, data | stantia | ok | vivo | origine «risorse_umane_auth_user»; due definizioni di «privato» (A1-14, sospetto) |
| fn_guard_soggetto_ruolo | forma: C2-scopo-rev, C3, C5, C6, data | **falsa** | **difetto** | vivo | la pagina dice che crea la relazione: non scrive nulla; segnaposto sbagliato (A1-3, A1-5) |
| fn_guard_super_admin | forma: C2-scopo-rev, C6 | stantia | ok | vivo | «Chi la chiama»: 2 elencati, 22 veri |
| fn_is_proprietario_tabella | forma: C2-scopo-rev, C3, C6 | ok | ok | vivo | — |
| fn_is_super_admin | forma: C2-scopo-rev, C3, C4, C6, data | **falsa** + stantia | ok | vivo | condizioni elencate non sono più quelle; esempi con GUC `app.jwt_user` (A1-4) |
| fn_is_super_admin_account | forma: C2-scopo-rev, C3, data | ok | ok | vivo | — |
| fn_livello_con_tetto_area | forma: C2-scopo-rev, data | ok | ok | vivo | — |
| fn_notify_permessi_catalogo | forma: C2-scopo-rev, C6, data | ok | ok | vivo | — |
| fn_resolve_emittente_for_user | forma: C2-scopo0, C4 (h1, 9 h2), C5, C6, data, vedi-anche | **falsa** + stantia | ok | vivo | la pagina ignora il primo ramo (emittente di sessione); chiamante elencato non la chiama più (A1-18) |
| fn_resolve_livello_area | forma: C2-scopo-rev, C3, C4, C6, data | **falsa** | sospetto (cast GUC) | vivo | ordine della catena, CURRENT_DATE, gate e veste OPERATORE mancanti (A1-6) |
| fn_resolve_livello_oggetto | forma: C2-scopo-rev, C3, data | ok | ok | vivo | 4° parametro morto, ritiro rimandato a Tid (Domanda D-4) |
| trgfn_notify_permessi_catalogo | forma: C2-scopo-rev, data | ok | ok | vivo (7 trigger) | — |
| vw_override_operatore_area | forma: C2-scopo-rev, data | ok | ok | vivo | — |

Trasversale: quasi tutti i COMMENT dell'area portano `Brief: brief-…`, `Rev 2026…`, id di changeSet o «post PR-B» (A1-21).

### 2. Scoperte

#### CODICE

**A1-1 — `fn_get_uo_id_for_user` giudica la veste con `attivo` invece che con `fn_veste_utilizzabile`.** *Verificato.*
Fatto: il corpo filtra `id.attivo = true AND ru.attivo = true` (più `ORDER BY ru.valido_dal DESC LIMIT 1`). Il building block `script.fn_veste_utilizzabile` (che usano `fn_has_identita_attiva`, `fn_is_super_admin_account`, `fn_get_profili_accesso_applicabili` nel ramo REPARTO) pretende anche le date di veste e rapporto e il soggetto attivo.
Perché: sono due definizioni di «veste operatore attiva». Una veste o un rapporto con `valido_al` passato danno ancora l'UO, e la UO entra nelle policy `rls_email_outbox_ambito` e `rls_email_log_ambito` (via `fn_scope_email_ambito_perimetro`). Il modello ammette `valido_al` sulla veste e sul rapporto. L'`ORDER BY … LIMIT 1` è difensivo contro un caso che R5 della guida risorse umane esclude (una risorsa umana per `soggetto_ruolo`).
Proposta: filtrare con `script.fn_veste_utilizzabile(id.id)` e togliere `ORDER BY/LIMIT`; riallineare la pagina (vedi A1-23).

**A1-2 — Super admin: `fn_check_azione_processo` risponde `true` per un codename che il catalogo non ha.** *Verificato con una query su dbdev:* `fn_check_azione_processo(<super admin>, 'azione_inesistente_xyz')` restituisce `t`.
Fatto: in `fn_get_permessi_effettivi_azioni` i rami `WHEN v_is_super THEN true` non guardano `v_azione_id`. Il COMMENT e la pagina dicono: «valorizzato -> una riga, anche per un codename fuori catalogo (negata)».
Perché: un codename sbagliato è «un chiamante rotto» (COMMENT di `fn_guard_azione`). Per il super admin il backend e le capability lo trattano come concesso, per tutti gli altri come negato. Così il difetto si vede solo da un operatore normale. Il verbo lo ferma comunque con `E_CONFIG_MANCANTE`, ma il controllo puntuale del backend no.
Proposta: nel ramo super admin `v_azione_id IS NOT NULL` (fuori catalogo → false), oppure correggere la doc se Tid vuole il bypass totale anche lì.

**A1-3 — `fn_guard_soggetto_ruolo`: il segnaposto di `E_COD_INT_RUOLO` riceve il letterale sbagliato.** *Verificato sul testo* (la resa del messaggio dipende da `fn_log_and_raise_error`).
Fatto: il messaggio `E_COD_INT_RUOLO` ha un `%s` («Ruolo con cd_int_ruolo = %s …»), e la chiamata passa `'codice_interno', coalesce(p_cd_int_ruolo,'NULL')`. Il primo argomento è la parola `codice_interno`, non il codice cercato.
Inoltre `v_tipo_ruolo_id integer` senza `%TYPE` (`config.tipi_ruoli.id`) e `LIMIT 1` su una colonna con `uq_tipi_ruoli_codice_interno`. Il parametro nullo rifiuta con `E_SOGGETTI_RUOLI` («non è stata assegnata la relazione»), non con un codice di parametro.
Proposta: passare il solo codice; `%TYPE`; togliere `LIMIT 1`.

**A1-4 — Gate di contesto: il cast `::config.ruolo_applicativo` dà un errore grezzo.** *Sospetto (basso).*
Fatto: `fn_resolve_livello_area`, `fn_get_permessi_effettivi_azioni`/`_oggetti` e `fn_get_user_permissions_map` fanno `NULLIF(current_setting('app.ruolo_applicativo', true), '')::config.ruolo_applicativo`. `fn_is_super_admin` invece confronta il testo.
Perché: una GUC con un valore fuori enum (un tipo ritirato rimasto in un token, un refuso del BE) produce `22P02` invece del rifiuto fail-closed delle altre strade. Va visto insieme ad A1-13.

#### DOC-FALSA

**A1-5 — Pagina `fn_guard_soggetto_ruolo`.** *Verificato.* La pagina dice: «se `NULL` o 0, verrà creato un nuovo record», «Restituisce l'ID… appena creato o già esistente», «Audit automatico: ogni inserimento registra user_insert». Il corpo non scrive niente: con un id NULL o ≤ 0 solleva `E_SOGGETTI_RUOLI`, e restituisce sempre l'id passato. La pagina nomina anche «`anagrafiche.oggetti`» e chiude con «Da completare». La nota `_guard-di-ruolo.md` invece è coerente. Proposta: riscrivere la pagina dal COMMENT e dalla nota.

**A1-6 — `fn_resolve_livello_area` e `fn_get_user_permissions_map`, pagine ferme a prima della veste OPERATORE e della sede unica.** *Verificato.*
* `fn_resolve_livello_area`: la catena parte dal super admin e poi guarda l'identità (nel codice: gate GUC → identità → super admin). Il gate di contesto non c'è. Dice «validità controllata con `CURRENT_DATE`» (il codice usa `fn_data_operativa()`) e dà il tipo del parametro come `anagrafiche.risorse_umane_auth_user.auth_user_id%TYPE`, una relazione che non esiste (`to_regclass` NULL). Manca che l'ereditato è della sola veste OPERATORE (`fn_get_permessi_ereditati_aree`).
* `fn_get_user_permissions_map`: «REPARTO/PORTALE priorità 2» (oggi 2 e 3); «legge `unita_organizzativa_id` una sola volta» (non lo legge); dipendenze da `risorse_umane_auth_user`; firma con `%TYPE` su quella relazione; nessun gate di contesto.

**A1-7 — Pagina `fn_get_profili_accesso_applicabili`.** *Verificato.*
* «Usata da fn_resolve_livello_area, fn_resolve_livello_oggetto, fn_check_azione_processo»: oggi la chiamano `fn_get_permessi_ereditati_aree`/`_azioni`, `fn_totp_obbligatorio`, `config.trgfn_profili_accesso_bindings_guard_coerenza` e `ui.fn_lista_colonne_livello`. La sezione «Stato corrente» più sotto lo sa: la pagina si contraddice.
* «Copre cliente portale, shop customer» ed esempi `'CLIENTE_PORTALE'`, `'SHOP_CUSTOMER'`: tipi ritirati, che `trgfn_identita_digitali_guard_coerenza` rifiuta.
* «Evoluzione attesa §4.9 — le prime policy RLS useranno … `fn_resolve_livello_*` per filtrare le righe in base al livello»: la guida §7.4 dice l'opposto («⛔ Perché non una policy RLS sul livello»).
* «Pass-through veste — i resolver dovranno propagare il GUC»: superato. I resolver passano `'OPERATORE'` fisso tramite gli ereditati (D-1).

**A1-8 — Pagina `fn_guard_azione`: «Non controlla il livello d'area. La forma "livello sull'oggetto" nascerà…».** *Verificato.* Col tetto d'area, `fn_check_azione_processo` nega l'azione se l'area non arriva a `livello_minimo_area`: il guard il livello d'area lo controlla. `fn_guard_livello` esiste da settembre. «Chi la chiama: il primo cantiere è magazzino»: i chiamanti sono 16, in magazzino, pagamenti, vendite e documenti.

**A1-9 — Pagina `fn_area_consente_azione`: «il confronto è scritto solo qui».** *Verificato.* `fn_guard_livello` e `fn_guard_livello_area` scrivono lo stesso confronto inline (`v_livello > p_livello_minimo`). Vedi A1-12.

**A1-4bis — COMMENT/pagina `fn_get_permessi_effettivi_azioni`, «fuori catalogo (negata)»**: falso per il super admin (A1-2).

#### MORTO

**A1-10 — `fn_get_override_scaduti`.** *Verificato.* Nessuna funzione chiamante, nessun file BE/FE, nessuna riga in `dbops.processi`, nessuna policy o vista. La usa solo `db/pgtap/script/test-permessi-funzioni-risoluzione.sql`. La pagina dice «Pensata per job schedulati (pgAgent) o API di monitoraggio», ma nessuno dei due esiste. Il modello non ne ha bisogno: un override scaduto non vale (`validita @> fn_data_operativa()`) e la storia sta in `storico` (§13.2). Proposta: ritiro della funzione, della pagina e del caso pgTAP, salvo che Tid voglia il job di segnalazione (Domanda D-5).

#### DUPLICATO / BB

**A1-11 — La catena d'area è scritta due volte: `fn_resolve_livello_area` e `fn_get_user_permissions_map`.** *Verificato.*
Fatto: la mappa ricalcola da sé gate → identità → super admin → override valido → ereditato → BLOCCATO, con un suo `CASE`. Il COMMENT dice «Stessa catena di fn_resolve_livello_area», cioè una copia. Azioni e oggetti hanno invece una sede unica (`fn_get_permessi_effettivi_azioni`/`_oggetti`) da cui leggono resolver, mappa e pannello. Per le aree la gemella manca, e `fn_get_permessi_riepilogo_aree` deve chiamare `fn_resolve_livello_area` per ogni (utente, area).
Proposta: BB `script.fn_get_permessi_effettivi_aree(p_auth_user_id, p_area_schema_db DEFAULT NULL)`, gemella delle altre due. Da lì leggono `fn_resolve_livello_area` (riga puntuale), `fn_get_user_permissions_map` (aggregazione) e il riepilogo; la copia nella mappa si ritira nello stesso giro.

**A1-12 — «Il livello arriva al minimo» è scritto tre volte.** *Verificato.* `fn_area_consente_azione` (`livello <= minimo`, NULL → false), `fn_guard_livello` e `fn_guard_livello_area` (`v_livello IS NULL OR p_livello_minimo IS NULL OR v_livello > p_livello_minimo`). È la stessa regola, con lo stesso trattamento dei NULL. Le due pagine dicono «scritto solo qui» proprio perché un verso sbagliato «concederebbe tutto a chi è bloccato».
Proposta: i due guard chiamano `fn_area_consente_azione`, che conviene rinominare in un nome generico (es. `fn_livello_basta`) dato che non vale più solo per le azioni.

**A1-13 — Il gate di contesto e la coppia «identità attiva + super admin» sono copiati in 5 funzioni.** *Verificato sul testo.* `fn_is_super_admin` (in forma testo) e `fn_resolve_livello_area`, `fn_get_permessi_effettivi_azioni`, `fn_get_permessi_effettivi_oggetti`, `fn_get_user_permissions_map` (in forma cast). Le ultime tre calcolano anche gli stessi due flag con lo stesso blocco `IF … ELSE`. La lettura della GUC ha già un BB, `script.fn_current_identita_context()`, che nessuna di queste usa.
Proposta: un BB del contesto (es. `script.fn_contesto_operatore(p_auth_user_id)` → `(ha_identita, super_admin)`, fail-closed sul gate) letto da tutte. Risolve anche A1-4. Se nasce A1-11, le funzioni che lo usano scendono a due.

**A1-14 — Due definizioni di «persona privata».** *Sospetto (da far decidere).* `fn_guard_soggetto_pf_pura` giudica sui dati (`partita_iva IS NULL` e `codice_fiscale IS NOT NULL`). `anagrafiche.fn_natura_e_privato` giudica sulla natura (`tipi_soggetto_dettaglio`: `PF` con `formato_piva = 'NON_APPLICABILE'`). `anagrafiche.fn_applica_crea_operatore` usa entrambe le idee (commento «PF pura: niente P.IVA» e dettaglio `PR`). Un soggetto PF con natura «con P.IVA» e la partita IVA ancora vuota passa il guard dell'operatore. La guida risorse umane R4 è coerente col codice attuale. Domanda D-3.

**A1-15 — La finestra della veste è scritta inline in `fn_check_operatore_invitabile`.** *Sospetto (basso).* Il predicato su `valido_dal/valido_al` ripete la parte «date» di `fn_veste_utilizzabile`, con una differenza: lì `valido_dal IS NULL` vale «aperto», nel BB `valido_dal` è confrontato senza NULL. Qui il BB intero non si può usare, perché l'invito è proprio per una veste spenta. Da guardare solo se nasce un BB «veste nelle sue date».

**A1-16 — Coppie simili scartate.** `fn_get_user_actions_map` / `fn_get_user_object_permissions_map` (0.876) aggregano due sedi diverse in due forme JSON diverse: è voluto. `fn_guard_super_admin` / `fn_guard_utente_stesso` (0.85) applicano due regole diverse con la stessa forma di rifiuto: è voluto. Lo spareggio `DISTINCT ON … ORDER BY priorita` di `fn_get_permessi_ereditati_aree`/`_azioni` e di `ui.fn_lista_colonne_livello` lavora su tre tabelle di concessione diverse: si accetta.

#### DOC-STANTIA

**A1-17 — `fn_area_di_oggetto`.** La pagina dice: «La stessa regola oggi la scrive anche il backend… Finché non lo fa, le copie sono due»; il COMMENT: «il backend è chiamato a passare da qui». Oggi `PermissionResolver.get_area_schema_db` esegue `SELECT script.fn_area_di_oggetto(...)`, verificato in `backend/apps/core/services/permissions_resolver.py:332`. «Chi la chiama: fn_guard_livello» omette `fn_get_permessi_effettivi_oggetti`.

**A1-18 — `fn_resolve_emittente_for_user`.** La pagina descrive solo la riga 1-a-1 e non il primo ramo (`app.current_emittente_id` validata da `fn_check_user_emittente_scope`): la tabella «Comportamento» è falsa per chi ha scelto un'azienda in alto. «Chi la chiama: `anagrafiche.trgfn_billing_account_link_ef`»: quella funzione non la chiama più. I chiamanti veri sono `anagrafiche.fn_crea_reseller`, `script.trgfn_default_emittente_fiscale` e `pagamenti.fn_get_emittente_distinta`. Pagina in formato vecchio (h1, firma SQL).

**A1-19 — `fn_guard_livello_area`: elenco chiuso dei chiamanti.** Pagina e COMMENT nominano `fn_annulla_sistemazione` e i verbi del lotto. I chiamanti sono 15: 14 verbi di `pagamenti` (`fn_modifica_distinta`, `fn_crea_riga_contabile`, `fn_apri_distinta`…) e `vendite.fn_guard_passaggio_lotto`. La pagina dice anche che `fn_guard_livello` «ricade sull'area solo se l'oggetto non ha un livello suo»: col tetto l'area vale sempre, e l'override sull'oggetto può solo restringere. Anche le pagine di `fn_guard_livello` (chiamanti: 1 elencato, 26 veri), `fn_guard_super_admin` (2 su 22) e `fn_guard_passaggio` (5 su 11: mancano contratto, offerta, cessazione, commessa, lotto, listino) hanno l'elenco fermo.

**A1-20 — `fn_check_almeno_un_super_admin_attivo` e `fn_check_ultimo_super_admin_attivo`.** I guard chiamanti sono quattro (bindings, identità, risorse umane, credenziali), la pagina ne elenca due «su UPDATE `attivo`». Citano l'«id 384» del messaggio, link al WIP e il path del changeSet nel corpo. «Il binding deve essere di tipo AD_HOC… il profilo SUPER_ADMIN ha tipo SUPER_ADMIN compatibile solo con AD_HOC» confonde il tipo del profilo con la forma del legame.

**A1-21 — Marcatori di cantiere nei COMMENT vivi.** `Brief: brief-…`, `Rev 2026…`, `D-1/R4`, `post PR-B 21-04-2026`, id di changeSet in: `fn_resolve_livello_area`, `_oggetto`, `fn_check_azione_processo`, `fn_get_permessi_effettivi_*`, `fn_get_permessi_ereditati_*`, `fn_livello_con_tetto_area`, `fn_area_consente_azione`, `fn_area_di_oggetto`, `fn_guard_azione`, `fn_guard_livello`, `fn_guard_super_admin`, `fn_guard_passaggio`, `fn_is_super_admin`, `fn_check_almeno_…`, `fn_check_ultimo_…`, `fn_get_profili_accesso_applicabili`, `fn_get_user_*_map`, `fn_get_permessi_riepilogo_aree`, `fn_notify_permessi_catalogo`, `trgfn_notify_permessi_catalogo`, `fn_check_operatore_invitabile`, `fn_ambiente_installazione`. Il cancello li boccia alla prima ricreazione: conviene toglierli quando si tocca la funzione, non in un giro a sé.

**A1-22 — `fn_is_super_admin`, pagina.** *Falsa e stantia.* «Condizioni verificate: `attivo = true`, in finestra `valido_dal <= today <= valido_al`»: oggi la regola sta in `fn_is_super_admin_account`, con `fn_veste_utilizzabile` (rapporto e soggetto compresi) e `NOT tecnica`. «Un binding SUPER_ADMIN su identità non-OPERATORE… il modello ammette»: oggi lo rifiuta `trgfn_profili_accesso_bindings_guard_coerenza`. Esempio di policy su `app.jwt_user` (la sede è `fn_utente_di_sessione`). Storia lunga di `risorse_umane_auth_user` e `ruolo_sistema` nel corpo. `CLIENTE_PORTALE` come veste viva.

**A1-23 — `fn_get_uo_id_for_user`, pagina.** Dice «utile come fondamenta per future policy RLS», ma la usano già due policy (email). Descrive fedelmente il filtro `attivo`, che è il difetto A1-1.

**A1-24bis — `fn_guard_soggetto_pf_pura`, pagina.** «Origine: logica di `trgfn_risorse_umane_auth_user_guard_persona_fisica`… due bridge distinti `risorse_umane_auth_user`»: il bridge non esiste più. «Trigger chiamanti» omette `anagrafiche.fn_applica_crea_operatore`.

#### DOC-MANCANTE

**A1-24 — `fn_get_permessi_ereditati_aree` e `fn_get_permessi_ereditati_azioni`: nessuna pagina `manual/`.** Sono concetti di dominio. La pagina dovrebbe raccontare: «ciò che l'operatore avrebbe dal solo profilo», sola veste OPERATORE, per ogni voce vince il profilo di priorità più bassa (AD_HOC 1, REPARTO 2, PORTALE 3), spareggio determinato dagli indici unici, nessun override né super admin, voce assente = la decide il chiamante. Sono la sede della colonna «ereditato» del pannello. Basta una pagina comune o due gemelle; i COMMENT sono già completi.

### 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `guide/architettura-permessi-e-autorizzazioni.md` §3 | **coerente** (catena, tetto, sede unica) |
| idem §2.3 | **guida indietro**: la tabella d'esempio usa `vendite.genera_fattura`, `approva_fattura`, `emetti_fattura`, `pagamenti.approva_rimessa`, tutte **ritirate** (`attivo = false`); i codename sono nudi (senza `vendite.`); «le azioni nascono nel codice Django (`Meta.permissions`) e si registrano in `auth_permission`» non trova riscontro (nessun legame di `config.azioni_processo` con Django) — sospetto, da verificare lato BE |
| idem §6.1 | **guida indietro** (lieve): «l'override sul singolo model **prevale** su quello sull'area» va letto col tetto (può solo restringere); «profilo `SUPER_ADMIN` (id 9100)» è un id di seed in una guida, il codice filtra per tipo |
| idem §7.3 | **guida indietro**: `fn_resolve_livello_area` «override area → profilo reparto → BLOCCATO» e «Entrambe applicano override individuale → profilo reparto → default» (le funzioni sono tre; il profilo è AD_HOC/REPARTO/PORTALE della sola veste OPERATORE; mancano gate e identità); «la prima … la seconda» su tre funzioni |
| idem §7.4 | **coerente** sui guard e sul modello; vedi Domanda D-1 (pagamenti col guard d'area su oggetti) e D-2 (passaggio senza azione) |
| idem §13.3 | **guida indietro**: l'anti-lockout è descritto come il solo trigger sui bindings che protegge «l'ultimo binding SUPER_ADMIN attivo»; oggi sono quattro guard e la condizione è «almeno un SUPER_ADMIN **senza scadenza**» (`_ultimo-super-admin.md` lo dice giusto) |
| `guide/contratto-guc-app.md` §7.2 | **guida indietro**: «`fn_get_profili_accesso_applicabili`, `fn_is_super_admin`, `fn_get_uo_id_for_user` … non leggono le GUC»: `fn_is_super_admin` legge `app.ruolo_applicativo` (è il suo gate di contesto) |
| `guide/architettura-multi-face-auth.md` | **coerente** (priorità 1/2/3, vesti utilizzabili, profilo personale solo OPERATORE, profilo della veste di sessione) |
| `guide/emittenti-fiscali.md` | **coerente** |
| `guide/fatturazione.md` | **coerente** (`fn_guard_livello_area` sul lotto) |
| `guide/gestione-dei-pagamenti.md` | **coerente** col codice (i verbi chiedono il livello d'area); vedi D-1 |
| `guide/modello-documento-di-vendita.md` §5-§6 | **coerente**: dichiara che la riga senza azione chiede il permesso solo al backend, eccezione il lotto |
| `guide/pgtap-come-si-scrive-un-test.md` | **guida indietro** (lieve): «il livello che `fn_guard_livello` **ricade a cercare**»: col tetto l'area si cerca sempre |
| `guide/risorse-umane-e-accessi.md` R4 | **coerente** col codice di `fn_guard_soggetto_pf_pura`; vedi D-3 |
| `anagrafiche/_ultimo-super-admin.md` | **coerente** |
| `anagrafiche/_guard-di-ruolo.md` | **coerente** (contraddice la pagina manual di `fn_guard_soggetto_ruolo`, che è quella sbagliata) |
| `anagrafiche/_veste-esterna.md` | **coerente** |
| `anagrafiche/_emittente-del-billing-account.md`, `_catena-delle-istanze.md`, `_chiave-unica-cliente.md` | **coerenti** |
| `anagrafiche/_identificativo-fiscale.md`, `_soggetto-da-verificare.md` | **coerenti** |

### 4. Domande per Tid

* **D-1 — Pagamenti: guard d'area su verbi che scrivono un oggetto.** 14 verbi di `pagamenti` (`fn_modifica_distinta`, `fn_crea_riga_contabile`, `fn_modifica_ente_incasso`…) chiamano `fn_guard_livello_area('pagamenti', 'TUTTO')`. Per §7.4 quel guard è per «l'endpoint che decide sull'area, senza un oggetto». Con il guard d'area, un override restrittivo sull'oggetto (es. `BLOCCATO` sulla distinta) non ferma il verbo. Se le view di pagamenti dichiarano un modello, il DB dice una cosa diversa dal backend. Va confermato che quelle view non dichiarano un oggetto, o si passa a `fn_guard_livello`.
* **D-2 — Passaggio di stato senza azione: nessun permesso a DB.** `fn_guard_passaggio` lascia passare la riga manuale senza azione («il permesso sul documento lo controlla il backend»). La pagina lo motiva con «l'operatore dei pgTAP è bloccato su più aree, e un `fn_guard_livello` nel verbo romperebbe ogni fixture»: è un motivo di test, non di modello. Il lotto chiude il buco con `fn_guard_livello_area`; gli altri 10 verbi di stato no. Si vuole il livello sul documento anche nel guard comune?
* **D-3 — «Persona privata»: dati o natura?** Il guard dell'operatore guarda P.IVA e CF, `fn_natura_e_privato` guarda la natura. Quale delle due è la regola, e l'altra la chiama?
* **D-4 — `fn_resolve_livello_oggetto(…, p_area_schema_db)`.** Il quarto parametro è morto dal 04-10 («il ritiro lo decide Tid»), e `fn_guard_livello` calcola ancora `v_area` per passarlo. Si ritira?
* **D-5 — `fn_get_override_scaduti`.** Si ritira (A1-10) o serve un processo di segnalazione degli override scaduti?
* **D-6 — Super admin e azione fuori catalogo (A1-2).** Il bypass totale vale anche per un codename che non esiste? Se no, è un fix di una riga; se sì, si corregge la doc.


## Rapporto A2 — accessi (credenziali, vesti, porte, login e freno, TOTP, password, utente tecnico, identità e utente di sessione)

* Area: A2_accessi — 58 oggetti, tutti funzioni di `script`
* Data: 2026-12-20
* Fonti: corpi e COMMENT dal catalogo di dbdev (`pg_get_functiondef`, `obj_description`, `pg_constraint`, `pg_trigger`, `pg_class.relrowsecurity`), pagine `docs/it/dbzero/script/manual/`, guide `architettura-multi-face-auth`, `contratto-guc-app`, `risorse-umane-e-accessi`, `processi-automatici-classe-e-identita`, `architettura-permessi-e-autorizzazioni`, `emittenti-fiscali` e le note `docs/it/dbzero/anagrafiche/_*.md` che nominano gli oggetti.
* Non ripeto i difetti di forma già in `manual_check.tsv`: in tabella compaiono solo come codici.

### 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note |
| --- | --- | --- | --- | --- | --- |
| fn_applica_crea_utente_tecnico | forma: C5 | ok | ok | vivo (verbo + fixture) | primitiva, senza EXECUTE per l'app (verificato) |
| fn_azzera_tentativi_credenziale | forma: C2, C3, data | ok | ok | vivo (2 verbi) | «Storia» al posto di «Note di migrazione» |
| fn_blocca_credenziale | forma: C2, C3, data | ok | ok | vivo | COMMENT con brief (A2-12) |
| fn_check_blocco_login | forma: C2, data | ok | ok | vivo (BE) | COMMENT con brief e «§13.5 (b)» |
| fn_check_credenziale_bloccabile | forma: C2, C3, data | ok | ok | vivo | COMMENT con brief |
| fn_check_credenziale_eliminabile | forma: C2, C3 | ok | ok | vivo | — |
| fn_check_ponte_django_presente | manca | COMMENT ok | ok | vivo (1 fn + pgTAP) | dettaglio interno (A2-17) |
| fn_check_totp_recovery_hash | forma: C2, C3, data | ok | ok | vivo | — |
| fn_crea_utente_tecnico | forma: C2, C3, C6 (+ link a `/manual/`) | stantia | ok | vivo | «Origine: brief…», esempio SQL, link alle `manual/` invece delle schede (A2-13) |
| fn_credenziale_ha_vesti | forma: C2, C3, data | ok | ok | vivo | — |
| fn_credenziali | forma: C2, C3, C5, data | ok | ok | vivo (2 viste) | COMMENT con brief |
| fn_credenziali_con_nome_di_ruolo | ok | ok | ok | vivo (vista) | — |
| fn_current_identita_context | forma: C2, C3, C4, C6 | falsa | ok | vivo (solo `fn_get_user_profile`) | BB dichiarato e non seguito (A2-4, A2-7) |
| fn_denominazione_della_credenziale | manca | COMMENT ok | ok | vivo (BE) | regola «quale veste» terza variante (A2-9) |
| fn_elimina_credenziale | forma: C2, C3, data | ok | ok | vivo | COMMENT con brief |
| fn_get_auth_user_id_for_email | forma: C2, C3, C4, C5, data, vedi-anche | stantia | ok | vivo | chiamante `fn_crea_operatore` non più vero (A2-14) |
| fn_get_auth_user_id_for_risorsa_umana | forma: C2, data | stantia | ok | vivo (1 fn) | «due chiamanti»: il trigger non la usa più (A2-14); ordine diverso da `fn_veste_di_riferimento` (A2-9) |
| fn_get_auth_user_stato | forma: C3, C4, C5, data | stantia | ok | vivo (2 viste + 1 fn) | «unico consumatore», vista ritirata nominata come viva (A2-14) |
| fn_get_credenziale_per_email | forma: molti (C2…C6) | stantia; COMMENT falso | ok | vivo | COMMENT nomina `fn_crea_operatore_v2`, che non esiste (A2-5) |
| fn_get_deve_cambiare_password | forma: C2, data | ok | ok | vivo | — |
| fn_get_operatore_detail | forma: molti (C2…C6) | stantia | ok | vivo (BE) | pagina in forma vecchia; commento del corpo parla di `ruolo_sistema` che non esiste più (A2-15) |
| fn_get_setup_status | forma: molti (C2…C6) | falsa | difetto | vivo (BE + FE) | super admin globali contati «non assegnati» (A2-1, A2-6) |
| fn_get_totp_device | forma: C2, C3, data | ok | ok | vivo | — |
| fn_guard_utente_stesso | forma: C2, C3, data | stantia (riga «Uso» del corpo) | ok | vivo | l'esempio d'uso legge la GUC a mano (A2-16) |
| fn_has_identita_attiva | forma: C2, C3, C4, C6, data | stantia | ok | vivo | chiamanti, ruoli ritirati, «§4.8 futuro» (A2-14) |
| fn_identita_super_admin_senza_scadenza | forma: C2, C3, C5, data | ok | ok | vivo | COMMENT con brief |
| fn_imposta_deve_cambiare_password | forma: C2, data | ok | ok | vivo | nessun guard, dichiarato |
| fn_imposta_totp_obbligatorio | forma: C2, C3 | ok | ok | vivo (BE) | — |
| fn_iscrizione_parametri | manca | COMMENT ok | ok | vivo (1 fn) | gemella di `fn_login_parametri` (A2-10) |
| fn_login_attesa_secondi | forma: C2, data | ok (fotografia dei valori di partenza) | ok | vivo | A2-18 |
| fn_login_freno_passo | forma: C2, data | indietro | ok | vivo | la pagina non dice che la usa anche l'iscrizione (A2-14) |
| fn_login_parametri | forma: C2, data | ok | ok | vivo | A2-10 |
| fn_nome_utente_di_sessione | ok | ok | ok | vivo | — |
| fn_password_inutilizzabile | manca | COMMENT ok | ok | vivo | A2-17 |
| fn_porta_dell_indirizzo | manca | COMMENT ok | ok | vivo | concetto di dominio (A2-17) |
| fn_porta_indirizzo_canonico | manca | COMMENT ok | ok | vivo | A2-17 |
| fn_porta_manutenzione_aperta | ok | ok | difetto (minore) | vivo (7 trigger) | `E_GENERICO` (A2-3) |
| fn_porta_url_canonico | manca | COMMENT ok | ok | vivo | A2-17 |
| fn_registra_tentativo_login | forma: C2 | ok | ok | vivo | `cleanup_at` alla nascita lo scrive il trigger m50 (verificato) |
| fn_riattiva_utente_tecnico | manca | COMMENT falso | difetto | vivo (BE) | non controlla eleggibilità né pezzi (A2-2) |
| fn_sblocca_credenziale | forma: C2, C3, data | ok | ok | vivo | — |
| fn_stato_veste | forma: C2, C3, C5 | COMMENT falso; tabella spezzata | ok | vivo (vista + BE/FE) | A2-5, A2-13 |
| fn_totp_conferma_device | forma: C2, C3, data | ok | ok | vivo | — |
| fn_totp_consuma_recovery | forma: C2, C3, data | ok | ok | vivo | — |
| fn_totp_disabilita_device | forma: C2, C3, data | ok | ok | vivo | — |
| fn_totp_obbligatorio | forma: C2, C3 | ok | ok | vivo (vista + BE) | — |
| fn_totp_registra_device | forma: C2, C3, data | ok | ok | vivo | — |
| fn_totp_registra_uso | forma: C2, C3, data | ok | ok | vivo | il passo NULL su device confermato lo esclude `chk_auth_totp_device_confermato_passo` (verificato) |
| fn_totp_ricifra_segreto | forma: C2, C3, data | ok | ok | vivo (BE) | — |
| fn_totp_rigenera_recovery | forma: C2, C3, data | ok | ok | vivo | — |
| fn_url_porta_principale | manca | COMMENT ok | ok | vivo | A2-17 |
| fn_username_di_default | manca | COMMENT ok | ok | vivo (1 fn) | A2-17 |
| fn_utente_di_sessione | ok | ok | ok | vivo (142 fn, 187 policy) | — |
| fn_veste_della_sessione | manca | COMMENT ok | ok | vivo (BE) | concetto di dominio (A2-17) |
| fn_veste_di_riferimento | forma: C2, C3, C5, data | ok | ok | vivo | A2-9 |
| fn_veste_di_sistema | forma: C2, C3, C5 | ok | ok | vivo | chiamata da `fn_categorie_accesso` (BEGIN ATOMIC: verificato sul `pg_get_functiondef`) |
| fn_veste_utilizzabile | forma: C2, C3, C5 | falsa | ok | vivo (13 fn + vista) | «Legge solo tabelle senza RLS» (A2-8) |
| fn_vesti_della_porta | manca | COMMENT ok | ok | vivo (BE) | concetto di dominio (A2-17) |

Nessun oggetto morto: ognuno ha almeno un chiamante vero fra funzioni, viste o backend.

### 2. Scoperte

#### CODICE

**A2-1 — `fn_get_setup_status` conta come «non assegnati» i super admin globali** (verificato)
* Fatto: `operatori_non_assegnati = greatest(operatori_totali - operatori_assegnati, 0)`, e `operatori_totali` conta tutte le vesti OPERATORE utilizzabili, super admin compresi. Il banner del frontend (`OperatoriListView.vue:208`) mostra proprio quel campo. La guida `emittenti-fiscali` §«Chi non è ancora assegnato» dice: «"Non assegnato" non è "globale"», e il controllo gemello `dbops.vw_operatori_senza_emittente` esclude `fn_is_super_admin`.
* Perché: per il modello un super admin non ha l'azienda (vede tutte le aziende). Contarlo fra quelli da assegnare invita a dargli un'azienda, cioè a togliergli la vista sulle altre: è quello che la guida vieta con «l'ultimo super admin non si sposta». In più nel totale entrano gli utenti tecnici (OPERATORE con `tecnica`): il banner parla di persone.
* Proposta: un'unica regola di «operatore da assegnare» (persona, non super admin, senza riga in `user_emittenti_fiscali`), letta sia dal banner sia dal presidio (vedi A2-6).

**A2-2 — `fn_riattiva_utente_tecnico` non controlla né l'eleggibilità del processo né i pezzi che dichiara di pretendere** (verificato sul corpo)
* Fatto 1: il corpo controlla solo che il processo esista (`E_PROCESSO_NON_TROVATO`). Il commento del corpo dice «"Non c'e'" e "non e' eleggibile" sono due cose diverse (DB-8)», ma il secondo controllo non c'è. La compagna `fn_applica_crea_utente_tecnico` rifiuta un processo obsoleto (`fn_e_obsoleto`), di classe diversa da `DOMINIO` o su canale `CODA` (`E_PROCESSO_NON_ELEGGIBILE_UTENTE_TECNICO`). Si può quindi riaccendere il tesserino di un processo che non potrebbe più averne uno: per esempio un processo ritirato, o passato a un canale `CODA`, dove l'identità deve essere quella dell'operatore che accoda.
* Fatto 2: il COMMENT dice «se manca un pezzo la coppia e' rotta (E_UTENTE_TECNICO_NON_TROVATO)». Il corpo però verifica solo l'utente Django e il perimetro. Se mancano la veste tecnica o la riga di `dbops.processi_identita` per quel processo, le tre `UPDATE` non toccano nessuna riga e la funzione restituisce l'`auth_user_id` come se avesse riacceso tutto. È il guasto che il commento del corpo stesso descrive: un utente «inerte in un modo che non si vede».
* Fatto 3 (sospetto, da far decidere): `fn_crea_utente_tecnico` lascia passare la sessione del migratore senza guard, `fn_riattiva_utente_tecnico` no. Il seed può creare un utente tecnico ma non riaccenderlo.
* Proposta: lo stesso guard di eleggibilità della primitiva di creazione, da una sede sola (vedi A2-11). Dopo le `UPDATE`, un controllo che la veste tecnica e il legame per il processo esistano, altrimenti `E_UTENTE_TECNICO_NON_TROVATO`.

**A2-3 — `fn_porta_manutenzione_aperta` solleva `E_GENERICO`** (verificato, minore)
* Fatto: con parametri NULL chiama `fn_log_and_raise_error('script', 'fn_porta_manutenzione_aperta', 'E_GENERICO', …)`, senza lo schema nel nome. Nello stesso caso le funzioni della famiglia usano `E_SCRIPT_CHIAMATA_NON_VALIDA` (`fn_utente_di_sessione`, `fn_url_porta_principale`).
* Proposta: `E_SCRIPT_CHIAMATA_NON_VALIDA`, col nome qualificato. Vanno aggiornate anche la pagina manual/ (§Codici errore) e il COMMENT.

**A2-4 (sospetto) — lettura della veste di sessione con semantiche diverse.** Vedi A2-7: le copie inline di `app.ruolo_applicativo` danno a una GUC assente due significati opposti. `fn_is_super_admin` la tratta come «può essere operatore»: il ramo `CASE` scatta solo se la GUC è valorizzata e diversa da OPERATORE. `dbops.fn_accoda_lavoro` la tratta come «non operatore» (`IS DISTINCT FROM 'OPERATORE'`). È da verificare caso per caso, in area A1.

#### DOC-FALSA

**A2-5 — Due COMMENT nominano chiamanti che non esistono o non chiamano più** (verificato)
* `fn_get_credenziale_per_email`: «la leggono la madre anagrafiche.fn_crea_operatore_v2». `to_regproc` dà NULL. Il chiamante vero è `anagrafiche.fn_guard_riuso_credenziale_confermato`, come dice la pagina manual/.
* `fn_stato_veste`: «La leggono anagrafiche.vw_accessi_altri, script.fn_get_operatore_detail…». Il corpo di `fn_get_operatore_detail` (plpgsql) non la chiama.

**A2-6 — Pagina `fn_get_setup_status`** (verificato)
* Dice che `operatori_admin_globali` sono gli «Operatori `ruolo_sistema = ADMIN`», ma il codice usa `fn_is_super_admin` e `ruolo_sistema` non esiste più. Dice anche che le dipendenze sono `anagrafiche.risorse_umane_auth_user` («bridge HR-auth con ruolo_sistema»), vista ritirata il 2026-09-12, con «2 scan su `risorse_umane_auth_user × django.auth_user`». Il codice legge `identita_digitali` + `fn_veste_utilizzabile`. Rimanda a un «refactor WIP §9.5» come chiamante «previsto».
* Proposta: riscriverla nella cornice, con la regola di A2-1.

**A2-7 — `fn_current_identita_context` e la guida `contratto-guc-app` promettono una sede che nessuno usa** (verificato)
* Pagina manual/: la funzione centralizza la lettura «usato dalle policy RLS, dalle funzioni `fn_scope_*`», con un esempio di policy che la chiama. COMMENT: «§4.7 WIP multi-face-auth», «Se UNO e' NULL le policy fn_scope_* falliscono».
* Guida `contratto-guc-app` §6: «Lato DB — chi ha bisogno della tripla non ricompone tre `current_setting` a mano: chiama `script.fn_current_identita_context()`».
* Codice vivo: l'unico chiamante è `script.fn_get_user_profile`. Le policy leggono `current_setting('app.ruolo_applicativo')` inline 340 volte e `app.current_identita_id` 26 volte. Leggono `app.ruolo_applicativo` a mano anche `fn_get_permessi_effettivi_azioni`, `fn_get_permessi_effettivi_oggetti`, `fn_get_user_permissions_map`, `fn_is_super_admin`, `fn_resolve_livello_area`, `dbops.fn_accoda_lavoro` e `dbops.fn_storico_arma_scope`. La stessa guida, al §7.3, dice che le policy leggono le altre GUC con `NULLIF(current_setting(...))`: si contraddice.
* Sempre in `contratto-guc-app`, §7.2: «`fn_is_super_admin(auth_user_id)`… non leggono le GUC». Il corpo di `fn_is_super_admin` legge `app.ruolo_applicativo` (righe 24-25 del sorgente).
* Nell'esempio in fondo alla guida (`SELECT identita_id, ruolo_applicativo, soggetto_ruolo_id FROM script.fn_current_identita_context()`) il nome della colonna è sbagliato: la funzione rende `current_identita_id`.
* Proposta: è una decisione di modello (domanda 1). In ogni caso la guida va allineata al codice.

**A2-8 — `fn_veste_utilizzabile`: «Legge solo tabelle senza RLS»** (verificato)
* La pagina manual/ (§Forma) lo afferma, ma `anagrafiche.identita_digitali` ha `relrowsecurity = true`. La funzione è INVOKER: chi la chiama senza vedere la veste riceve `false`. I chiamanti DEFINER (`fn_veste_della_sessione`, `fn_vesti_della_porta`, `fn_totp_obbligatorio`) non ne sono toccati. Quelli INVOKER sì: `fn_has_identita_attiva`, `fn_get_setup_status`, `fn_get_identita_sr_perimetro`, che è INVOKER e passa dalle policy di cliente.
* L'elenco «Chi la legge», nella pagina e nel COMMENT, è indietro:
  * mancano `fn_totp_obbligatorio`, `fn_vesti_della_porta`, `fn_veste_della_sessione` e `anagrafiche.trgfn_soggetti_sync_auth_user_active`;
  * la pagina nomina `fn_check_ultimo/almeno_un_super_admin_attivo` come lettori diretti, ma oggi passano da `fn_identita_super_admin_senza_scadenza`.
* Proposta: correggere la frase sulla RLS e dire che cosa vale per un chiamante INVOKER. L'elenco dei lettori conviene toglierlo dal COMMENT (si interroga `pg_depend`/`prosrc`) o tenerlo aggiornato.

#### DUPLICATO / BB

**A2-9 — «Quale veste si guarda» ha tre regole diverse** (verificato sui corpi)
* `fn_veste_di_riferimento`: accesa, poi la spenta più recente per `data_insert DESC, id DESC`. Il COMMENT la dichiara building block (regola del 2).
* `fn_get_auth_user_id_for_risorsa_umana`: dalla risorsa umana alla veste OPERATORE, `attivo DESC, id DESC`. È la stessa domanda nel verso opposto (al più una veste accesa per soggetto_ruolo), ma con un ordine diverso dal BB.
* `fn_denominazione_della_credenziale`: OPERATORE prima, poi accesa, «a parità la più vecchia» (`id` ASC).
* Le prime due dicono la stessa regola: la seconda dovrebbe passare dal BB, oppure dire perché `id` e non `data_insert`. La terza ha una domanda diversa (il nome di una persona, non la veste di un tipo), ma sceglie la più vecchia dove le altre scelgono la più recente: va argomentato.

**A2-10 — Parametri interi del default nudo** (candidato BB, sospetto)
`fn_login_parametri` (5 parametri), `fn_iscrizione_parametri` (4) e `dbops.fn_idempotency_soglia_secondi` (1) ripetono lo stesso gesto: «leggi `default_value` da `config.parameters` per codice, poi `fn_intero_positivo_da_testo` (fail-loud)». La conversione è già un BB. Manca la lettura per codice: un `script.fn_parametro_default_intero_positivo(code, chi)`. Le due funzioni `*_parametri` sono gemelle volute (insiemi di codici diversi, COMMENT esplicito) e restano. Il guadagno è piccolo: lo segnalo, non lo spingo.

**A2-11 — Guard ripetuti nella famiglia della credenziale** (candidato BB)
* «`p_auth_user_id` NULL o `<= 0` → `E_AUTH_CHIAMATA_NON_VALIDA` con frase "credenziale assente o non valida"» è scritto inline in 20 funzioni (`fn_azzera…`, `fn_blocca…`, `fn_sblocca…`, le check, i `fn_totp_*`, `fn_get/imposta_deve_cambiare_password`…).
* «Esiste in `django.auth_user`? altrimenti `E_CREDENZIALE_NON_TROVATA`» è ripetuto in 6 funzioni: `fn_blocca_credenziale`, `fn_sblocca_credenziale`, `fn_imposta_deve_cambiare_password`, `fn_imposta_totp_obbligatorio`, `fn_registra_tentativo_login`, `fn_totp_registra_device`.
* Un `script.fn_guard_credenziale(p_auth_user_id, p_chi, p_deve_esistere boolean)` le terrebbe in una sede. Oggi le copie sono coerenti fra loro, quindi il beneficio è prevenire una divergenza, non correggerne una.
* Collegato: l'eleggibilità del processo all'utente tecnico (A2-2) va scritta una volta e letta da creazione e riattivazione.

**Coppie testualmente simili scartate**
* `fn_totp_conferma_device` / `fn_totp_registra_uso` (0.92), `fn_totp_consuma_recovery` / `fn_totp_registra_uso` (0.86): stessa forma «UPDATE … RETURNING, poi EXISTS per distinguere due errori», significati diversi (conferma, anti-replay, consumo di un codice). Non sono duplicati.
* `fn_guard_super_admin` / `fn_guard_utente_stesso` (0.85): due regole diverse, gemelle dichiarate.
* `fn_iscrizione_parametri` / `fn_login_parametri` (0.88): vedi A2-10.

#### DOC-STANTIA

**A2-12 — 28 COMMENT su 58 portano brief, «Rev …», «WIP §…», «Fase N», date di nascita.** Fra questi:
* `fn_get_operatore_detail`: un COMMENT di ~2.300 caratteri fatto di revisioni («Fase 1 P1 2026-04-29», «Rev 20260925-54», «Rev 20261007-27»…);
* `fn_get_setup_status` («Refactor §4.6.B.10»), `fn_has_identita_attiva` («§4.6.B.0 WIP»), `fn_current_identita_context` («§4.7 WIP»);
* `fn_get_auth_user_id_for_risorsa_umana` («Nata il 12-09-2026»);
* tutti i `fn_totp_*` e i verbi della credenziale («Brief: brief-db-…»).

Il cancello dei COMMENT ricreati li boccerebbe alla prima riscrittura. Proposta: togliere le marche quando si tocca la funzione, non un giro dedicato.

**A2-13 — Pagine fuori cornice con codice e residui di cantiere.** Oltre ai codici di `manual_check`:
* `fn_crea_utente_tecnico` chiude con «Origine: `docs/it/dev/work-done/…brief-db-processi-automatici…`» e linka le `manual/` invece delle schede;
* `fn_get_operatore_detail` linka un WIP e un changeSet, e ha la sezione «Follow-up backend: sostituire il blocco SQL inline…», fatto da mesi;
* `fn_stato_veste` ha la riga `REVOCATA` staccata dalla sua tabella, dopo un paragrafo: esce come una tabella a una riga senza intestazione.

**A2-14 — Chiamanti e nomi superati nelle pagine** (verificati sul catalogo)
* `fn_has_identita_attiva`: elenca come chiamanti `fn_resolve_livello_oggetto`, `fn_check_azione_processo`, `fn_check_user_emittente_scope`, `fn_get_emittenti_scope_sr_ids` e `fn_get_user_actions_map`, che non la chiamano più. Oggi la chiamano `fn_get_permessi_effettivi_oggetti/_azioni`, `fn_get_user_permissions_map`, `fn_resolve_livello_area` e `fn_get_emittenti_scope_pk_ids`. Cita i ruoli `CLIENTE_PORTALE` e `SHOP_CUSTOMER`, vietati dal CHECK `chk_identita_digitali_ruolo_non_ritirato`, e un «refactor futuro §4.8».
* `fn_get_credenziale_per_email`: l'esempio usa `CLIENTE_PORTALE`, ritirato.
* `fn_get_auth_user_stato`: dice che `vw_processi_roster` è «per ora unico consumatore», ma la leggono anche `dbops.vw_credenziali_da_sanare` e `script.fn_scope_identita_processo`. Nomina `anagrafiche.risorse_umane_auth_user` come vista esistente («Era già la forma giusta»): è ritirata.
* `fn_get_auth_user_id_for_risorsa_umana`: «Due funzioni (`fn_notify_cambio_reparto`, `trgfn_risorse_umane_sync_auth_user_active`)». Il trigger oggi chiama `fn_sync_auth_user_is_active` per ogni veste OPERATORE del ruolo, e il chiamante resta uno.
* `fn_get_auth_user_id_for_email`: dice che la madre `fn_crea_operatore` la chiede per riusare la credenziale. I chiamanti veri sono `fn_crea_auth_user`, `fn_applica_credenziale_dell_email`, `fn_esito_conferma_iscrizione` e `fn_get_credenziale_per_email`. Il COMMENT è giusto, la pagina no.
* `fn_login_freno_passo`: la pagina parla solo delle due coppie del login. Il COMMENT e la nota `_iscrizione.md` dicono che la usa anche `anagrafiche.fn_registra_iscrizione`.

**A2-15 — Il commento nel corpo di `fn_get_operatore_detail` descrive codice che non c'è.** «Il campo ruolo_sistema (output text, contratto BE invariato) viene calcolato inline con CASE WHEN…»: la colonna non è nel `RETURNS TABLE` e il `CASE` non esiste. Stessa sorte per «Drop output column rinviato a Chunk B». Da togliere alla prossima riscrittura.

**A2-16 — Riga «Uso» di `fn_guard_utente_stesso`** (e di `fn_guard_super_admin`, `fn_guard_azione`, `fn_guard_livello`, fuori area). L'esempio d'uso nel corpo legge la GUC a mano (`NULLIF(current_setting('app.current_user_id', true), '')::integer`), contro la regola di `fn_utente_di_sessione` che i chiamanti veri seguono. Il COMMENT di `fn_guard_utente_stesso` dice «p_utente, che il chiamante legge da app.current_user_id», senza nominare il BB. È solo commento, ma è l'esempio che si copia.

**A2-18 — `fn_login_attesa_secondi`, pagina:** «Con i valori di partenza (tetto 20, base 2 secondi, massimo 60)». Oggi coincide con `config.parameters`, ma è la fotografia di un parametro configurabile. Meglio dire la regola con le lettere e rimandare a `fn_login_parametri`.

#### DOC-MANCANTE

**A2-17 — 12 oggetti senza pagina manual/**, tutti con un COMMENT ricco e corretto.
* Concetti di dominio, che meritano una pagina o l'include di una nota:
  * le tre funzioni della porta (`fn_porta_dell_indirizzo`, `fn_porta_indirizzo_canonico`, `fn_porta_url_canonico`) e `fn_url_porta_principale`: la regola è già in `_porte-azienda.md`, basterebbe cornice + Scopo + include;
  * `fn_vesti_della_porta` (quali vesti apre una porta);
  * `fn_veste_della_sessione` (la veste rivalidata a ogni richiesta, DEFINER perché le GUC non ci sono ancora);
  * `fn_riattiva_utente_tecnico` (i livelli riaccesi insieme, il perimetro che non si sposta);
  * `fn_username_di_default` e `fn_password_inutilizzabile` (la credenziale che nessuno ha scelto: coperte da `_credenziale-dell-email.md`).
* Dettagli interni, per cui basta il COMMENT con una pagina di Scopo minima per l'indice: `fn_check_ponte_django_presente`, `fn_denominazione_della_credenziale`, `fn_iscrizione_parametri`.

### 3. Guide e note

| guida / nota | esito |
| --- | --- |
| guide/architettura-multi-face-auth.md | coerente su porte, vesti, `fn_veste_utilizzabile`, `fn_totp_obbligatorio`, `fn_url_porta_principale`. §6.2 «`fn_current_identita_context()` legge la tripla»: vero, ma lascia intendere che le policy la usino (A2-7) |
| guide/contratto-guc-app.md | **guida indietro / contraddetta dal codice**: §6 «Lato DB… chiama `fn_current_identita_context()`» contro 366 letture inline nelle policy e 7 funzioni; §7.2 «`fn_is_super_admin`… non leggono le GUC» è falso; nell'esempio finale la colonna dovrebbe essere `current_identita_id`, non `identita_id` (A2-7). §4.4 su `fn_utente_di_sessione` e §5.3 su `fn_veste_della_sessione`: coerenti |
| guide/risorse-umane-e-accessi.md | coerente (natura persona/macchina con `fn_veste_di_sistema`, stato e utilizzabile separati, revoca e riattivazione, login) |
| guide/processi-automatici-classe-e-identita.md | **guida indietro**: «Un tesserino si spegne a quattro livelli (il legame, l'identità, il ruolo, l'utente)… `fn_riattiva_utente_tecnico` li riaccende tutti insieme». Il corpo ne riaccende tre («I TRE LIVELLI»), e `soggetti_ruoli` non ha un `attivo`. Va allineato il numero, o detto quale sia il quarto (il soggetto?). Sul resto coerente, ma promette un gesto che A2-2 mostra incompleto |
| guide/architettura-permessi-e-autorizzazioni.md | coerente (`fn_guard_utente_stesso`, `fn_porta_manutenzione_aperta`, `fn_crea_utente_tecnico` col SUPER_ADMIN). La riga 884 sulla lettura «fail-soft campo per campo» è giusta |
| guide/emittenti-fiscali.md | regole delle porte coerenti. **Contraddetta dal codice** sul banner: la guida dice «"Non assegnato" non è "globale"», `fn_get_setup_status` conta i super admin globali fra i non assegnati (A2-1) |
| dbzero/anagrafiche/_porte-azienda.md | coerente |
| dbzero/anagrafiche/_credenziale-dell-email.md | coerente |
| dbzero/anagrafiche/_iscrizione.md | coerente (`fn_login_freno_passo` + `fn_iscrizione_parametri`) |
| dbzero/anagrafiche/_reset-password.md | coerente (`fn_azzera_tentativi_credenziale` senza provenienza azzera tutte le coppie) |
| dbzero/anagrafiche/_veste-esterna.md | coerente |
| dbzero/anagrafiche/_ultimo-super-admin.md | coerente |
| dbzero/anagrafiche/_sincronizzazione-accesso.md | coerente |
| dbzero/anagrafiche/_soggetto-acceso.md | coerente |
| dbzero/anagrafiche/_cambio-di-natura.md | coerente |
| dbzero/anagrafiche/_emittente-del-billing-account.md | coerente |

### 4. Domande per Tid

1. **La veste di sessione ha una sede?** `fn_utente_di_sessione` è la sede di `app.current_user_id` e un pgTAP la difende. Per `app.ruolo_applicativo` / `app.current_identita_id` la guida dice che la sede è `fn_current_identita_context`, ma le policy (366 letture) e 7 funzioni le leggono a mano, con due significati diversi della GUC assente. Le strade sono due:
   * (a) un BB «veste di sessione» sul modello di `fn_utente_di_sessione` (anche con una sottoquery `(SELECT …)` nelle policy), con il suo presidio;
   * (b) la lettura inline resta lecita nelle policy, `fn_current_identita_context` si riduce a ciò che è (il profilo utente) e la guida lo dice.
2. **Riattivare un tesserino richiede che il processo sia ancora eleggibile?** Per esempio non obsoleto e non passato a un canale `CODA`. Il codice oggi non lo chiede (A2-2). E la sessione del migratore deve poter riattivare come può creare?
3. **Il banner di setup conta le persone da assegnare o le vesti operatore?** Va deciso se `fn_get_setup_status` e `dbops.vw_operatori_senza_emittente` diventano una regola sola: con o senza super admin, con o senza tecnici, con `attivo` o con `fn_veste_utilizzabile` (A2-1).


## Rapporto area B — perimetro (scope emittente, vesti di controparte, guard di scrittura)

Area **B_perimetro** · **58 oggetti** · 2026-12-20 · sola lettura (catalogo dbdev, schede autogen, manual/, guide).

Fonti verificate: `pg_get_functiondef` di tutti i 58 corpi (copia in `B_defs.sql`), `pg_policy`, `pg_trigger`,
`proacl`, il registro `dbops.emittente_modi`, i corpi di tutte le funzioni (`src_fn.tsv`) per i chiamanti
letterali e dinamici, `backend/`, `frontend/`, `db/pgtap/`.

### 1. Tabella per oggetto

Legenda pagina: codici di `manual_check.tsv` (non rifatti). Uso: vivo = chiamanti DB (funzione, policy, trigger).

| oggetto | pagina | contenuto | codice | uso | note brevi |
|---|---|---|---|---|---|
| fn_applica_user_emittenti_scope | forma: C5 | ok | ok | vivo | primitiva, EXECUTE solo owner: coerente con «l'app non la esegue» |
| fn_change_user_emittenti_scope | forma: C5 | ok | ok | vivo (BE + verbo) | simile 0,909 a `config.fn_lega_profilo_identita`: stessa forma, regola diversa (B-16) |
| fn_check_ba_visible_for_emittenti | forma: C2-rev,C3,C5,data | falsa | sospetto | solo BE | COMMENT nomina lettori che non ci sono; NULL = nessuno (B-6, B-12) |
| fn_check_user_emittente_scope | forma: C2-rev,C3,C4,C6,data | falsa | ok | vivo (56 funzioni) | COMMENT/manual/guida: «la usano le policy» (B-7) |
| fn_get_emittenti_scope_pk_ids | forma: C2-scopo0,C3,C4×3,C5,C6,data | falsa | ok | vivo (179 policy) | firma senza DEFINER/COST, tabella `_sr_ids` superata (B-8) |
| fn_get_emittenti_scope_sr_ids | forma: C2-rev,C3,C4,C6,data | falsa + stantia | ok | vivo (7 policy) | elenco tabelle del COMMENT superato (B-8) |
| fn_get_identita_ba_perimetro | manca | ok (COMMENT) | ok | vivo (24 policy) | B-20 |
| fn_get_identita_sr_perimetro | forma: C2-rev | ok | sospetto lieve | vivo (2 policy) | INVOKER, regge su una policy permissiva (B-5) |
| fn_get_user_emittenti_scope | forma: C5,C6 | ok | sospetto | solo BE (+FE) | super admin con riga: SINGLE mostrato, «tutti» applicato (B-3); EXECUTE a PUBLIC (B-4) |
| fn_predicato_soggetto_ruolo_visibile | forma: C2-rev,C3,C5,data | stantia (brief nel COMMENT) | ok | vivo | |
| fn_scope_ba_ownership | forma: C4 | ok | ok | morto (registro non letto + pgTAP) | B-11 |
| fn_scope_ba_perimetro | manca | ok | ok | vivo (23 policy) | B-20 |
| fn_scope_coda_lavori_perimetro | ok | ok | ok | vivo (1 policy) | |
| fn_scope_ef_perimetro | forma: C2-rev,C3,C5,C6,data | falsa lieve | ok | vivo (181 policy) | riceve anche perimetri in soggetto_ruolo (B-9) |
| fn_scope_ef_whitelist | forma: C2-rev,C3,C4,C6 | falsa | ok | morto (registro non letto + pgTAP) | semantica del manual capovolta (B-6, B-11) |
| fn_scope_ef_whitelist_via_asset | forma: C1,C2-rev,C3,data | falsa (COMMENT) | ok | morto | B-10, B-13 |
| fn_scope_ef_whitelist_via_attivita_fatturabile | manca | stantia | ok | morto (nessuno, neanche pgTAP) | B-10 |
| fn_scope_ef_whitelist_via_commessa | forma: C2-rev,C3,C4,C6 | stantia | ok | vivo (2 verbi) | B-13 |
| fn_scope_ef_whitelist_via_commessa_attivita | manca | stantia | ok | morto (solo pgTAP) | B-10 |
| fn_scope_ef_whitelist_via_contratto | manca | stantia | ok | vivo (4 verbi) | B-13 |
| fn_scope_ef_whitelist_via_contratto_riga | manca | stantia | ok | morto (solo pgTAP) | B-10 |
| fn_scope_ef_whitelist_via_ddt | manca | stantia | ok | vivo (3 verbi) | B-13 |
| fn_scope_ef_whitelist_via_ddt_riga | manca | stantia | ok | morto (solo pgTAP) | B-10 |
| fn_scope_ef_whitelist_via_documento_generato | manca | falsa (COMMENT) | ok | morto (solo pgTAP) | B-10 |
| fn_scope_ef_whitelist_via_efba | forma: C2-rev,C3,C4,C6 | falsa | ok | vivo (1 trigger fn) | B-6 |
| fn_scope_ef_whitelist_via_evento_asset | forma: C1,C2-rev,C3,data | falsa (COMMENT) | ok | morto | B-10 |
| fn_scope_ef_whitelist_via_fattura | forma: C2-rev,C3,C4,C6 | falsa | ok | vivo (4 verbi) | «delega a via_sr» (B-6) |
| fn_scope_ef_whitelist_via_fattura_sdi | manca | falsa (COMMENT) | ok | morto | B-6, B-10 |
| fn_scope_ef_whitelist_via_flusso | manca | falsa (COMMENT) | ok | morto (solo pgTAP) | B-10 |
| fn_scope_ef_whitelist_via_inventario | forma: C1,C2-rev,C3,data | falsa (COMMENT) | ok | morto | B-10 |
| fn_scope_ef_whitelist_via_listino | forma: C2-rev,C3,C6,data | stantia | ok | morto (solo pgTAP) | B-10 |
| fn_scope_ef_whitelist_via_listino_versione | manca | stantia | ok | vivo (4 verbi) | |
| fn_scope_ef_whitelist_via_lotto | manca | falsa | ok | vivo (6 verbi) | è il lotto di FATTURAZIONE, la guida magazzino lo mette fra i suoi (B-14) |
| fn_scope_ef_whitelist_via_magazzino | forma: C1,C2-rev,C3,data | ok (COMMENT riscritto) | ok | vivo (9 funzioni magazzino) | l'unico adattatore col COMMENT al presente |
| fn_scope_ef_whitelist_via_movimento | forma: C1,C2-rev,C3,data | falsa (COMMENT) | ok | morto | B-10 |
| fn_scope_ef_whitelist_via_offerta | manca | stantia | ok | vivo (2 verbi) | |
| fn_scope_ef_whitelist_via_offerta_eccezione | manca | stantia | ok | morto (solo pgTAP) | B-10 |
| fn_scope_ef_whitelist_via_ordine | manca | stantia | ok | vivo (2 verbi) | |
| fn_scope_ef_whitelist_via_ordine_riga | manca | stantia | ok | morto (solo pgTAP) | B-10 |
| fn_scope_ef_whitelist_via_pratica | manca | falsa (COMMENT) | ok | morto (citata in un commento di uno smoke BE) | B-6, B-10 |
| fn_scope_ef_whitelist_via_preventivo | manca | stantia | ok | vivo (3 verbi) | |
| fn_scope_ef_whitelist_via_preventivo_riga | manca | stantia | ok | morto | B-10 |
| fn_scope_ef_whitelist_via_reso | manca | stantia | ok | vivo (2 verbi) | |
| fn_scope_ef_whitelist_via_reso_riga | manca | stantia | ok | morto (solo pgTAP) | B-10 |
| fn_scope_ef_whitelist_via_rettifica | forma: C1,C2-rev,C3,data | falsa (COMMENT) | ok | morto | B-10 |
| fn_scope_ef_whitelist_via_sr | forma: C2-rev,C3,C4,C6-nudo,data | stantia | ok | vivo (3 fn anagrafiche + BE pagamenti) | |
| fn_scope_ef_whitelist_via_trasferimento | forma: C1,C2-rev,C3,data | falsa (COMMENT) | ok | morto | B-10 |
| fn_scope_email_ambito | manca | ok | ok | solo BE (email) | B-20 |
| fn_scope_email_ambito_perimetro | forma: C2-rev,C3,data | ok | ok | vivo (2 policy) | |
| fn_scope_fornitore_ownership | forma: C2-rev,C3,C4,C6,data | stantia | ok | morto (registro non letto + pgTAP) | B-11 |
| fn_scope_identita_processo | forma: C2-rev,C3,vedi-anche | ok | ok | vivo (2 policy, 2 fn) | |
| fn_scope_note_cliente_perimetro | manca | ok | ok | vivo (1 policy) | B-20 |
| fn_scope_note_ef_perimetro | manca | ok | ok | vivo (1 policy) | simile 0,943 alla gemella di magazzino: scartato (B-16) |
| fn_scope_note_magazzino_ef_perimetro | forma: C2-rev,C3,data | ok | ok | vivo (1 policy) | |
| fn_scope_sr_perimetro | manca | ok | ok | vivo (2 policy) | B-20 |
| trgfn_guard_emittente_scope | forma: C2-rev,C3,C4,C6 | stantia | difetto | vivo (36 trigger) | il montaggio non si verifica (B-1) |
| trgfn_guard_riferimento_stesso_emittente | manca | ok | ok | vivo (14 trigger su 7 tabelle) | B-20 |
| trgfn_righe_guard_erogazione_perimetro | manca | ok | ok | vivo (4 trigger) | riguarda il perimetro dell'articolo, non dell'emittente: nel gruppo solo per il nome |

### 2. Scoperte

#### CODICE

**B-1 — `trgfn_guard_emittente_scope`: con una colonna sbagliata nel montaggio il guard si spegne senza dire niente.** *Verificato sul corpo.*
Fatto: `v_col_value := (to_jsonb(NEW) ->> v_col_name)::bigint; IF v_col_value IS NULL THEN RETURN NEW;`. Il guard non controlla
`TG_NARGS`, `TG_WHEN`/`TG_LEVEL`, né che `TG_ARGV[1]` sia una colonna della tabella. Un nome di colonna sbagliato dà
NULL a ogni riga, e la riga passa senza nessun controllo del perimetro.
Perché: è proprio il caso che il risolutore dichiara di voler chiudere: `fn_resolve_emittente_fiscale_id` alza un errore sui modi
sconosciuti perché «un refuso in un montaggio spegnerebbe il guard». Il guard gemello `trgfn_guard_riferimento_stesso_emittente`
verifica il montaggio (`E_TRIGGER_ARGOMENTI_INVALIDI`, con `v_new ? colonna`). Il presidio `dbops/test-emittente-modi-registro-v1`
copre il **modo** (test 13); la **colonna** la copre solo per i bersagli dei processi (test 14), non per i 36 trigger.
Proposta: stesso blocco 0) del gemello, cioè BEFORE ROW INSERT/UPDATE, 2 argomenti e colonna presente in NEW, che alza `E_TRIGGER_ARGOMENTI_INVALIDI`.

**B-2 — `fn_check_ba_visible_for_emittenti`: qui NULL vuol dire «nessuno», nel resto della famiglia «tutti».** *Verificato. Il comportamento è dichiarato (manual §«NULL qui significa nessuno»).*
Fatto: `IF p_emittente_ids IS NULL OR array_length(...) IS NULL THEN RETURN false`. I quattro chiamanti BE
(`billing_account_repository`, `clienti_repository`, `soggetti_repository`, `istanze_utility_repository`) devono quindi
riscrivere ciascuno il ramo «tutti» con `%s::bigint[] IS NULL OR …`.
Perché: è chiuso in caso di errore (fail-closed), ma la convenzione del perimetro va ricostruita a mano a ogni chiamata, mentre
`fn_scope_ef_perimetro(sr_ids, fn_get_ba_emittente_sr_id(ba))` dice la stessa cosa con la convenzione giusta. Si risolve con B-12.

**B-3 — Un super admin con un'azienda assegnata: il drawer mostra «SINGLE», il perimetro resta «tutte».** *Verificato sul corpo. È una decisione di modello.*
Fatto: `fn_get_user_emittenti_scope` restituisce `SINGLE` più l'emittente quando la riga in `config.user_emittenti_fiscali` c'è,
anche per un super admin. `fn_applica_user_emittenti_scope` permette di dare la riga a un super admin.
`fn_get_emittenti_scope_pk_ids` però chiede `fn_is_super_admin` **prima** di leggere la riga e restituisce NULL, cioè tutte le aziende.
La riga di un super admin serve quindi solo da azienda di lavoro (`fn_resolve_emittente_for_user`), non da restrizione.
Perché: la guida emittenti-fiscali dice che «Tutti gli emittenti» è il caso del super admin senza assegnazione, e non dice
che cosa significhi un super admin con l'assegnazione. Il drawer promette una restrizione che il DB non applica.
Proposta: decidere (vedi Domande). Poi o il drawer mostra GLOBAL con l'azienda di lavoro, o la riga restringe.

**B-4 — `fn_get_user_emittenti_scope`: EXECUTE a PUBLIC e nessun guard.** *Sospetto, gravità bassa.*
Fatto: `proacl = {=X/zeroerp_owner,…}`. È SQL INVOKER e legge `config.user_emittenti_fiscali`, che non ha RLS, per qualunque
`p_auth_user_id`. Qualunque sessione applicativa può quindi leggere a quale azienda è assegnato un altro operatore.
Perché: il verbo gemello `fn_change_user_emittenti_scope` chiede il SUPER_ADMIN. La lettura è usata solo dal drawer di amministrazione.
Proposta: chiedere a Tid se l'assegnazione è un dato riservato. Se sì, revocare PUBLIC e aggiungere un guard sul livello.

**B-5 — `fn_get_identita_sr_perimetro` è INVOKER, la gemella `fn_get_identita_ba_perimetro` è DEFINER.** *Sospetto: fragilità, chiusa in caso di errore.*
Fatto: legge `anagrafiche.identita_digitali`, che ha la RLS accesa. La riga FORNITORE_PORTALE si vede solo grazie alla
policy permissiva `rls_identita_digitali_non_cliente` (`ruolo_applicativo <> 'CLIENTE'`).
Perché: se quella policy si stringe, il perimetro del fornitore diventa NULL senza errori (nessuna riga). La gemella CLIENTE è DEFINER proprio per non dipendere da questo.
Proposta: allinearla alla gemella (DEFINER con `search_path` bloccato), oppure dire nel COMMENT da quale policy dipende.

#### DOC-FALSA

**B-6 — COMMENT e pagine degli adattatori descrivono deleghe che non esistono più.** *Verificato su corpo e COMMENT.*
- `fn_scope_ef_whitelist` (manual, aggiornato «9 dicembre 2026»): la tabella «Semantica» dice `auth_user_id NULL → true (nessun filtro)` e
  `whitelist vuota → true (accesso globale legacy)`. Il codice dà **false** in tutti e due i casi (Q-1 e P-2a). Il manual la chiama anche
  «entry-point delle policy RLS», e il COMMENT «entry-point policy … Adapter SR/via_fattura in changeSet -06/-07». Nessuna policy la usa.
  Il seed di `config.scope_policy`, riga EF_WHITELIST, dice ancora «whitelist vuota = accesso globale».
- `via_fattura` (COMMENT e manual): «delega a fn_scope_ef_whitelist_via_sr». Il corpo invece fa `check(u, resolve('fattura', id))`.
  `via_lotto` (COMMENT): «delega a via_sr… Via SR e non la canonica». `via_fattura_sdi`: «delega a via_fattura».
  `via_pratica`: «delega a fn_scope_ef_whitelist… dentro una policy». Tutte e quattro chiamano direttamente la canonica col risolutore.
- `via_efba`: il COMMENT dice «Riusa fn_get_emittenti_scope_sr_ids ∩ fn_check_ba_visible_for_emittenti», ma il corpo usa `fn_scope_ef_perimetro` più
  `fn_get_ba_emittente_sr_id`. Il manual dice «LANGUAGE plpgsql» (è sql) e «auth_user_id NULL → true», mentre il COMMENT dice false.
- `fn_check_ba_visible_for_emittenti` (COMMENT): «Usata da fn_search_soggetti_universale e fn_get_search_detail (ramo CL) e dalla policy RLS
  via_efba». Non ha chiamanti DB: la ricerca usa `fn_predicato_soggetto_ruolo_visibile` e la policy usa `fn_scope_ef_perimetro`. I lettori veri
  sono 4 repository BE.
Proposta: riscrivere COMMENT e pagine al presente, o farli sparire con B-13.

**B-7 — «Le policy delegano a `fn_check_user_emittente_scope`»: è falso da D-3b-2.** *Verificato.*
Il COMMENT dice «la usano gli adapter RLS (fn_scope_ef_whitelist e famiglia)». Il manual riga 40 dice `p_auth_user_id` «(o `NULL` per job batch)»,
e l'esempio a riga 94 ha «Job batch (nessun utente)», contro la regola 1 della pagina stessa. La guida architettura-permessi §7.1 dice: «la delegano sia il write-guard
sia le policy RLS in lettura, quindi correggerla qui la propaga a entrambi i lati». Le policy usano `fn_get_emittenti_scope_pk_ids` più
`fn_scope_ef_perimetro`, e la sede delle regole è `_pk_ids`. Correggere `fn_check_user_emittente_scope` (per esempio la scorciatoia
dell'emittente attivo) **non** arriva alle policy.

**B-8 — `fn_get_emittenti_scope_pk_ids` / `_sr_ids`: la firma e la tabella «quando usare quale» sono superate.** *Verificato.*
Il manual di `_pk_ids` scrive la firma `LANGUAGE plpgsql STABLE`. Mancano `SECURITY DEFINER`, `SET search_path` e `COST 5000`.
La sua tabella e il COMMENT di `_sr_ids` dicono che fatture, ordini, commesse e listini si filtrano con `_sr_ids`. Le loro policy invece usano
`_pk_ids` più `fn_resolve_emittente_fiscale_id('soggetto_ruolo', …)` (fatture, commesse, listini) o `emittente_fiscale_id` (ordini).
`_sr_ids` è usata solo dalla famiglia BA (7 policy: identita_digitali, billing_account, clienti, istanze_dati_precontrattuali,
iscrizioni, attivita_consumi, resellers).

**B-9 — `fn_scope_ef_perimetro`: la documentazione nomina solo il perimetro in PK.** *Verificato, gravità lieve.*
COMMENT e manual dicono «il perimetro (script.fn_get_emittenti_scope_pk_ids …)». Nelle 7 policy della famiglia BA però riceve
`fn_get_emittenti_scope_sr_ids` e un soggetto_ruolo come `p_emittente_fiscale_id`. Il nome del parametro e la doc nascondono la seconda convenzione.

**B-14 — Guida gestione-magazzino, riga 83: `via_lotto` è messo fra gli adattatori di magazzino.** *Verificato.*
`via_lotto` risolve il modo `lotto` = `vendite.fatturazione_lotti` (SR). Il lotto di magazzino è il modo `lotto_magazzino`, che non ha
adattatori. Lo stesso errore è nel registro dei residui (vedi B-15).

#### MORTO

**B-10 — 19 adattatori `fn_scope_ef_whitelist_via_*` senza nessun chiamante.** *Verificato.*
`asset, attivita_fatturabile, commessa_attivita, contratto_riga, ddt_riga, documento_generato, evento_asset, fattura_sdi, flusso,
inventario, listino, movimento, offerta_eccezione, ordine_riga, pratica, preventivo_riga, reso_riga, rettifica, trasferimento`.
Controlli fatti:
- nessuna policy li nomina (`pg_policy`);
- nessun corpo li chiama, né per nome letterale né costruendo il nome con `format`/`EXECUTE`. Ho cercato `whitelist_via_` in tutti i corpi: le uniche occorrenze sono chiamate letterali degli altri 13;
- `dbops.fn_storico_arma_scope` costruisce le policy delle shadow con `fn_scope_ef_perimetro`;
- `dbops.fn_genera_risolutori_emittente` genera solo il risolutore;
- `backend/` e `frontend/` non li usano: c'è solo un commento in `backend/scripts/tests/smoke-pratica-doc-sorgente-cross-emittente.py`;
- li nominano solo i pgTAP `rls/test-rls-*-satelliti` (9 file), o nessuno (asset, attivita_fatturabile, evento_asset, fattura_sdi,
  inventario, movimento, preventivo_riga, rettifica, trasferimento).

Li hanno sostituiti `fn_scope_ef_perimetro((SELECT _pk_ids), fn_resolve_emittente_fiscale_id('<modo>', …))` nelle policy (20261018-33/-50)
e, nelle policy delle note, gli smistatori `fn_scope_note_*`.
**Sono usati, dai verbi, in `WHERE … AND via_x(utente, t.id) FOR UPDATE` o dai guard**: `commessa, contratto, ddt, fattura,
listino_versione, lotto, magazzino, offerta, ordine, preventivo, reso` (verbi vendite/magazzino), `sr` (3 funzioni anagrafiche più
`pagamenti_repository.py`), `efba` (`trgfn_doc_guard_emittente_ba`).
Proposta: ritirarli con B-13. Se Tid tiene la famiglia, ritirare almeno i 19.

**B-11 — `fn_scope_ef_whitelist`, `fn_scope_ba_ownership`, `fn_scope_fornitore_ownership`: vivono solo come voci di un registro che nessuno legge.** *Verificato.*
Le nomina solo `config.scope_policy.funzione_db`. Nessuna funzione e nessuna vista legge `config.scope_policy` o `config.identita_scope_bindings`. Nel
backend c'è solo il modello Django (`apps/config/models.py`). Il fatto datato: `identita_scope_bindings` su dbdev ha 0 righe, ed è solo un fatto, non il motivo.
La guida architettura-multi-face-auth lo dice onestamente: «Le policy RLS non passano dal registro».
Il registro quindi non governa niente, e le tre funzioni sono vive solo nei pgTAP. È una decisione di modello (Domande).

#### DUPLICATO / BB

**B-13 — I 32 adattatori `via_*` (tutti tranne `efba`) sono una sola composizione scritta 32 volte, e la stessa composizione è scritta inline in ≥17 verbi.** *Verificato.*
Fatto: ogni corpo è `SELECT script.fn_check_user_emittente_scope(p_auth_user_id, script.fn_resolve_emittente_fiscale_id('<modo>', p_id))`.
Cambia solo il letterale del modo, e i modi sono già righe di `dbops.emittente_modi`. Intanto `pagamenti.fn_crea_sistemazione`,
`fn_get_cliente_fattura_da_abbinare`, `fn_prenota_fatture_distinta` e `fn_get_ripensamento_fuori_capienza` scrivono inline `resolve('fattura', …)`,
mentre i verbi del lotto usano `via_fattura`. `pagamenti.fn_conferma_sistemazione`, `fn_annulla_sistemazione`, `fn_modifica_ente_incasso` e
`vendite.fn_applica_cancellazione_fondo_fattura` scrivono inline `resolve('soggetto_ruolo', …)`, mentre `anagrafiche.*` usa `via_sr`.
Gli altri 8 verbi di pagamenti scrivono `resolve('contabile', …)`, che non ha un adattatore.
Perché: è la regola del 2. I nomi parlanti servivano alle policy, che non li usano più (il presidio test 5 lo vieta). Oggi ci sono due
scritture della stessa domanda, e i COMMENT delle copie sono già andati alla deriva (B-6).
Proposta: tenere come forma canonica la composizione `fn_check_user_emittente_scope(u, fn_resolve_emittente_fiscale_id(modo, id))`, già
presidiata dal test 13 che legge i modi letterali nei corpi. In alternativa un solo BB `script.fn_scope_ef_via(p_auth_user_id, p_modo, p_valore)`.
Con l'una o con l'altra si ritirano i 32 adattatori e si portano i 13 punti vivi più `pagamenti_repository.py`, che è BE e va in richiesta.
La scelta fra composizione inline, BB unico e nomi parlanti è di Tid.

**B-12 — Tre scritture di «il BA è nel perimetro»: `fn_check_ba_visible_for_emittenti`, `via_efba`, `rls_billing_account_ef_whitelist`.** *Verificato. La proposta è sospetta: decide Tid o il BE.*
Le tre forme sono `fn_get_ba_emittente_sr_id(ba) ∈ sr_ids`. La prima ha il NULL capovolto (B-2) e il BE la applica **sopra** la RLS della stessa
tabella. Il commento di `billing_account_repository.py` lo chiama «defense-in-depth». Il commento di `titoli_iva_repository.py` dichiara la regola opposta: «non si
ri-filtra in Python… due verità».
Proposta: il BE si affida alla RLS, oppure chiama `via_efba`. Poi si ritira `fn_check_ba_visible_for_emittenti`. Richiesta BE con 5 file.

**Osservazioni, senza lavoro proposto:**
- per le tabelle in convenzione SR le policy hanno due forme equivalenti: `_sr_ids` diretto (famiglia BA) e `_pk_ids` più `resolve('soggetto_ruolo')`
  (documenti). Stesso significato, non è un errore;
- circa 20 chiamanti scrivono `coalesce(fn_check_user_emittente_scope(…), false)`, ma la funzione non restituisce mai NULL;
- `vendite.fn_annulla_ordine` e altri verbi chiamano `via_ordine(u, t.id)` su una testata che ha già `emittente_fiscale_id`, mentre i verbi di
  magazzino scrivono `fn_check_user_emittente_scope(u, mg.emittente_fiscale_id)`. Sono due stili e non cambia il risultato. Il loro commento «predicato della
  policy» però è superato.

**B-16 — Simili scartati:**
- `fn_scope_note_ef_perimetro` / `fn_scope_note_magazzino_ef_perimetro` (0,943): smistano due padri diversi con mappe `target_tipo→modo` diverse. È voluto;
- `fn_change_user_emittenti_scope` / `config.fn_lega_profilo_identita` (0,909): stessa forma «guard SUPER_ADMIN + primitiva», regole diverse;
- `fn_scope_email_ambito` → `_perimetro`, `fn_scope_ba_ownership` → `fn_scope_ba_perimetro`, `fn_scope_coda_lavori_perimetro` → `fn_scope_ef_perimetro`:
  composizioni di una sede unica. Non sono copie.

#### DOC-STANTIA

**B-15 — Il residuo del registro conta sei COMMENT con «rev», ma sono 32 adattatori su 33 più altri 7 oggetti.** *Verificato.*
`registro-residui-aperti.md` (riga 82) elenca sei `via_*` (asset, evento_asset, inventario, **lotto**, rettifica, trasferimento) il cui COMMENT
comincia con «⭐ rev 2026-10-18 (20261018-…)». In realtà la marca c'è in **tutti** gli adattatori tranne `via_magazzino`, cioè 32 su 33.
Lo stesso vale per `fn_check_user_emittente_scope` e `fn_get_emittenti_scope_sr_ids`, che cominciano con «⭐ rev». Hanno rev, brief o changeSet nel corpo del COMMENT
anche `fn_scope_ef_perimetro`, `fn_scope_ef_whitelist`, `fn_scope_fornitore_ownership`, `fn_check_ba_visible_for_emittenti`,
`fn_predicato_soggetto_ruolo_visibile` e `trgfn_guard_emittente_scope` («Lotto 2», «rev 04-09»).
Le 11 dell'«ondata 2» (`asset`, `documento_generato`, `evento_asset`, `flusso`, `inventario`, `movimento`, `pratica`, `rettifica`, `trasferimento`…)
hanno in più una frase copiata e falsa: «l'emittente dal risolutore DEFINER (via_efba: … in convenzione soggetto_ruolo)».
Proposta: correggere il residuo (numero e «lotto»). Se passa B-13, il residuo sparisce col ritiro.

**B-17 — `trgfn_guard_emittente_scope`: le fotografie nel COMMENT e nel corpo sono superate.** *Verificato.* Il COMMENT dice «montato … su 24+ tabelle».
Oggi sono 36 trigger su 33 tabelle, ed è un conteggio nel testo. L'intestazione del corpo elenca 6 modi («soggetto_ruolo, fattura, fiscale, contabile, listino,
magazzino (Lotto 2)»), mentre i montaggi usano anche `asset`, e il registro ne ha 36. Proposta: rimandare al registro `dbops.emittente_modi`, senza elenchi.

**B-18 — Commenti BE superati (correzione dal lato DB ammessa dalla memoria).** `backend/apps/anagrafiche/db/titoli_iva_repository.py:21` dice che
le tre tabelle hanno una policy su `script.fn_scope_ef_whitelist(user, emittente_fiscale_id)`. Le policy usano `fn_scope_ef_perimetro((SELECT _pk_ids), …)`.

#### DOC-MANCANTE

**B-20 — 28 oggetti senza pagina manual/.** Che cosa dovrebbero raccontare:
- **concetto di dominio, pagina da scrivere**:
  - `fn_get_identita_ba_perimetro` più `fn_scope_ba_perimetro`: il perimetro della veste CLIENTE, cioè i conti del cliente con l'azienda della veste; qui NULL vuol dire nessuno, al contrario dell'operatore;
  - `fn_scope_sr_perimetro`: la gemella del fornitore, la cui altra metà ha già una pagina;
  - `trgfn_guard_riferimento_stesso_emittente`: BB montato su 7 tabelle. Regola: «il riferimento (lotto, seriale) è dell'emittente della riga». Risponde uguale a inesistente e altrui, per non rivelare niente;
  - `fn_scope_note_ef_perimetro` e `fn_scope_note_cliente_perimetro`: lo smistamento delle note del padre partizionato `vendite.note` e l'`ELSE false`. La gemella di magazzino ha la pagina;
- **dettaglio interno, basta il COMMENT**: `fn_scope_email_ambito` (composizione di `_perimetro`, che ha la pagina), `trgfn_righe_guard_erogazione_perimetro` (la regola sta in `fn_check_riga_erogazione`);
- **nessuna pagina** per i 21 `via_*` che non ce l'hanno, se passa B-13. Altrimenti una sola pagina di famiglia, non 32.

### 3. Guide

| guida / nota | esito |
|---|---|
| `guide/architettura-permessi-e-autorizzazioni.md` | **guida indietro**: §7.1 «la delegano sia il write-guard sia le policy RLS… correggerla qui la propaga a entrambi». La sede delle regole è `_pk_ids`, e le policy passano da `fn_scope_ef_perimetro` (B-7). Il resto di §7.1 e §7.2 è coerente |
| `guide/emittenti-fiscali.md` | **coerente** sul verbo e sul fail-closed. Lacuna: non dice che cosa fa la riga di un super admin (B-3, decisione di modello) |
| `guide/contratto-guc-app.md` | **guida indietro**: il riquadro in testa dice «fn_scope_ba_ownership · fn_scope_ef_whitelist · fn_check_user_emittente_scope — gli scope che le policy interrogano». La tabella «Ricevono il valore come parametro: è la policy RLS a…» elenca `fn_scope_ef_whitelist/_via_sr/_via_fattura`. §5.1 usa ancora `fn_scope_ef_whitelist(NULL)` come esempio. Le righe 437-447 invece sono già alla forma nuova |
| `guide/architettura-multi-face-auth.md` | **coerente**: la tabella operatore/cliente/fornitore è giusta e dice che le policy non passano dal registro. Resta da decidere se il registro serve (B-11) |
| `guide/gestione-magazzino.md` | **guida indietro**: riga 83, `via_lotto` fra gli adattatori di magazzino (B-14). Se passa B-13, cade la riga intera |
| `guide/gestione-dei-pagamenti.md` | **coerente** sul guard. I verbi di pagamenti scrivono la composizione inline (B-13) |
| `guide/risorse-umane-e-accessi.md` | **coerente** (fail-closed, verbo SUPER_ADMIN) |
| `guide/processi-pgagent-funzionali.md` | **coerente** (guard senza utente) |
| `guide/soggetti-e-ruoli-anagrafici.md` | **coerente** nelle righe lette (585-586, riquadro). La tabella §5b, da cui la pagina `_pk_ids` copia «fatture/ordini/commesse con `_sr_ids`», non l'ho letta per intero: è sospetta come B-8 |
| `guide/righe-del-documento.md` | **coerente** (`fn_scope_note_cliente_perimetro`) |
| `linee-guida-sql.md` | §2 (riga 163) **indietro**: «Gli adapter dello scope ci sono per tutte e due le forme (`fn_scope_ef_whitelist` per la PK, `via_sr` per il ruolo)». Le policy usano `fn_scope_ef_perimetro` con `_pk_ids`+resolve o `_sr_ids`. §10.3 (righe 1880-2011) **coerente**, compreso «gli adattatori restano per la domanda su un emittente, non nelle policy» |
| `dbzero/anagrafiche/_identificativo-fiscale.md`, `_veste-esterna.md` | **coerenti**: nominano `via_sr`, che è vivo. Da toccare solo se passa B-13 |

### 4. Domande per Tid

1. **Gli adattatori `via_*` (B-13)**: una composizione canonica inline (`check(u, resolve(modo, id))`), un BB unico `fn_scope_ef_via(u, modo, id)`
   o i nomi parlanti per tipo di documento? Dalla risposta dipende se si ritirano 32 funzioni o 19.
2. **Il registro `config.scope_policy` / `identita_scope_bindings` (B-11)**: nessuno lo legge. Si ritira con le tre funzioni
   (`fn_scope_ef_whitelist`, `fn_scope_ba_ownership`, `fn_scope_fornitore_ownership`), o deve tornare a governare qualcosa?
3. **Il super admin con un'azienda assegnata (B-3)**: la riga è solo l'azienda di lavoro (perimetro «tutte») o restringe? Oggi il drawer
   mostra SINGLE e il DB applica «tutte».
4. **Il filtro BE sopra la RLS dei billing account (B-12)**: la difesa in profondità dichiarata resta, con il NULL capovolto, o il BE si affida alla RLS
   come prescrive il commento di `titoli_iva_repository.py`?


## Rapporto C1 — modello del documento (schema `script`)

* Area: C1_modello_doc — `fn_doc_*`, `trgfn_doc_*`, `fn_available_actions_*`, `fn_stato_*_id`, `vw_stati_*`, stato della testata
* Oggetti: 48 (45 funzioni, 3 viste)
* Data: 2026-12-20. Sola lettura. Codice letto con `pg_get_functiondef`/`pg_get_viewdef` su dbdev, montaggi da `pg_trigger`
* Guida principale: `docs/it/guide/modello-documento-di-vendita.md` (16-12-2026), più le guide `gestione-*`

⚠️ **Nota di metodo per chi raccoglie i rapporti.** `chiamanti.tsv` ha due limiti, e tutti e due hanno contato
in questa area:

1. Conta anche le **menzioni nei commenti**. Per esempio le capability che «chiamano» `fn_doc_passaggio`
   la nominano solo in un commento.
2. **Non vede i chiamanti `BEGIN ATOMIC`**, che hanno `prosrc` vuoto. Per esempio `vendite.fn_partite_merce`
   legge `vw_stati_doc_ddt_merce_partita` e non compare.

Per questo ogni chiamante citato qui sotto è riverificato sul corpo vivo, senza i commenti, oppure con `pg_depend`.

---

### 1. Tabella per oggetto

Le codifiche della colonna «pagina» sono quelle di `manual_check.tsv`, che qui non si rifanno.

| oggetto | pagina | contenuto | codice | uso | note |
| --- | --- | --- | --- | --- | --- |
| fn_available_actions_commessa | forma: C2-rev,C3,data,vedi-anche | **falsa** | sospetto | vivo | pagina del 16-06: niente enabled/reasons/permesso; `'CHIUSA'` letterale; can_change solo abilitate (C1-2, C1-4, C1-7) |
| fn_available_actions_contratto | forma: C2-0,C3,C4,C5,C6 sql | stantia | ok | vivo | pagina vecchio formato, senza `fn_doc_azioni_permesse` (C1-7) |
| fn_available_actions_ddt | forma: C2-rev,C3,C4,C5 | stantia | ok | vivo | permesso assente dalla pagina |
| fn_available_actions_documento_interno | ok | stantia | ok | vivo (via involucri) | commento «DUE famiglie», sono tre (C1-16) |
| fn_available_actions_inventario | forma: C2-rev,C3,data | stantia | ok | vivo (BE) | «altri otto domini», «due famiglie» |
| fn_available_actions_lotto | forma: C2-rev,C3,data,vedi-anche | **falsa** | **sospetto** | vivo | motivi scelti da `action_key`; ristampa solo su `'DEFINITIVA'` (C1-3); COMMENT «tipo_lotto compatibile» (C1-10) |
| fn_available_actions_offerta | forma: C4 h2=2 | ok | ok | vivo | unica pagina che nomina `fn_doc_azioni_permesse` |
| fn_available_actions_ordine | forma: C2-0,C3,C4,C5,C6 sql | **falsa** | ok | vivo | «Algoritmo» passo 2 legge la matrice da sé (C1-7) |
| fn_available_actions_preventivo | forma: C2-0,C3,C4,C5,C6 sql | stantia | sospetto | vivo | non emette `can_change_state` (C1-2) |
| fn_available_actions_reso | forma: C2-rev,C3,C4,C5 | stantia | ok | vivo | `reasons` null invece di `[]`; ordine dei motivi diverso (C1-B1) |
| fn_available_actions_rettifica | forma: C2-rev,C3,data | ok | ok | solo BE | involucro voluto |
| fn_available_actions_trasferimento | ok | ok | ok | solo BE | involucro voluto |
| fn_doc_azione_passaggio | forma: C2-0,C3,C5,data | ok | ok | solo BE | — |
| fn_doc_azioni_permesse | forma: C2-0,C3,C5,data | ok | ok | vivo | COMMENT esatto (8 capability) |
| fn_doc_colonna_ferma_dal_montaggio | ok | ok | ok | vivo | — |
| fn_doc_date_consegna_anteriori | forma: C2-rev,C5,data | stantia | ok | vivo | COMMENT con storia di rev; mappa propria (C1-B4) |
| fn_doc_indirizzi_sede | **manca** | **falsa** (COMMENT) | ok | vivo | il COMMENT promette la colonna «ambito» ritirata e i codici vecchi (C1-9) |
| fn_doc_lock_colonna_bloccata | forma: C2-rev,C3,C5,data | stantia | ok | vivo | «sei vocabolari» |
| fn_doc_lock_condizione_vale | **manca** | ok (COMMENT) | ok | vivo | — |
| fn_doc_lock_montaggi | forma: C1,C2-rev,C3,C5 | ok | ok | vivo | — |
| fn_doc_lock_regola | forma: C2-rev,C3,C5 | ok | sospetto | vivo | `PARALLEL SAFE` su catena unsafe (C1-5) |
| fn_doc_passaggio | forma: C2-0,C3,C5,data | stantia | ok | vivo | COMMENT: «le capability ddt/reso» non la chiamano più (C1-11) |
| fn_doc_scrivi_stato | forma: C2-0,C3,C5,data | ok | ok | vivo | — |
| fn_doc_stato_codice | forma: C2-0,C3,C5,data | stantia | ok | vivo | COMMENT «Consumatore: il backend»; sono 10 a DB |
| fn_doc_stato_id | forma: C2-0,C3,C5,data | stantia | ok | vivo | elenco dei consumatori: 5 di 23 |
| fn_doc_stato_iniziale_id | forma: C2-0,C3,C5,data | stantia | ok | vivo | consumatori incompleti |
| fn_doc_stato_modello | forma: C2-0,C3,C5,data | stantia | ok | vivo | elenco dei consumatori: 4 di 14 |
| fn_doc_terminali_con_uscita_manuale | forma: C2-0,C5 | ok | ok | vivo | regola assente dalla guida (G) |
| fn_doc_testata_in_stato | forma: C2-rev,C3,C5,data | ok | ok | vivo | — |
| fn_get_stato_push_segment | forma: C2-rev,C3,C5,C6,data | ok | ok | vivo | COMMENT pieno di rev/brief |
| fn_get_stato_testata_documento | forma: C3,C5,C6 | **falsa** (COMMENT) | ok | vivo | chiamanti inesistenti o che non chiamano; codici vecchi (C1-8); copia della mappa (C1-B4) |
| fn_stato_abortito_id | forma: C2-0,C3,C5,data | stantia | ok | vivo | mancano `fn_annulla_ddt` e `fn_annulla_reso`; gemelli: 3 di 5 |
| fn_stato_accettazione_id | forma: C2-0,C3,C5,data | stantia | ok | vivo | consumatori incompleti |
| fn_stato_cessazione_id | forma: C2-0,C3,C5,data | ok | ok | vivo | gemelli: 3 di 5 |
| fn_stato_emissione_id | forma: C2-0,C3,C5,data | **falsa** | ok | vivo | «il reso non si emette»: falso (C1-6) |
| fn_stato_iniziale_id | **manca** | stantia (COMMENT) | ok | vivo | linkata dalla guida §3; consumatori incompleti; copia della lettura (C1-B2) |
| fn_stato_per_colonna_id | forma: C2-0,C3,C5,data | stantia | ok | vivo (solo dalle 6 porte) | il COMMENT elenca 4 porte, sono 6 |
| fn_stato_proposto_id | forma: C2-rev,C3 | ok | ok | vivo | ⚠️ **fuori area**: lo stato è la nazione (`config.stati`), non lo stato del documento |
| fn_stato_rifiuto_id | forma: C2-0,C5,data | ok | ok | solo BE | — |
| fn_stato_scadenza_id | forma: C2-0,C3,C5,data | ok | ok | vivo | assente dalla guida (G) |
| trgfn_doc_guard_emittente_ba | forma: C3,C5,C6,data | stantia | **difetto** | vivo (9 montaggi) | etichetta `DDT_VENDITA` nel messaggio (C1-1); la fattura manca nel COMMENT |
| trgfn_doc_guard_listino_documento | **manca** | stantia (COMMENT) | ok | vivo (4 montaggi) | COMMENT: codici vecchi, rev |
| trgfn_doc_stato_iniziale | forma: C2-0,C3,C5,data | stantia | ok | vivo (12 montaggi) | «otto vocabolari», «dieci testate» |
| trgfn_doc_stato_solo_dal_verbo | forma: C2-0,C3,C5,data | ok | ok | vivo (10 montaggi) | — |
| trgfn_doc_terminale_senza_uscita_manuale | **manca** | ok (COMMENT) | ok | vivo (14 montaggi) | non c'è su commessa e fiscale (D-2) |
| vw_stati_doc_ddt_merce_partita | forma: C2-rev,C3,data | ok | ok | vivo | gemella (C1-B5) |
| vw_stati_doc_reso_merce_rientrata | **manca** | ok (COMMENT) | ok | vivo (3 viste) | gemella (C1-B5) |
| vw_stati_estesi | forma: C1,C4,C6,data | ok | ok | **morto** | fuori area (nazioni) (C1-12) |

---

### 2. Scoperte

#### CODICE

**C1-1 — `trgfn_doc_guard_emittente_ba` sulla bolla: il messaggio all'operatore dice `DDT_VENDITA 123`.** *Verificato.*

* Fatto. Il corpo compone la frase con `v_documento := v_tipo || ' ' || <numero>`, e `v_tipo` è `TG_ARGV[0]`,
  «etichetta del documento». In `pg_trigger` gli argomenti sono:
  * su `vendite.ddt`: `DDT_VENDITA` (il codice della sorgente);
  * su tutti gli altri montaggi: un'etichetta leggibile (`Ordine`, `Contratto`, `Preventivo`, `Offerta`,
    `Reso`, `Fattura`, `Commessa`, `Seriale`).
* Il messaggio `E_DOC_EMITTENTE_BA_INCOERENTE` comincia con `%s:`. Sulla bolla l'operatore legge quindi
  «DDT_VENDITA 123: l'azienda che emette …».
* Perché. È quasi certamente un residuo della rinomina dei codici dell'ottobre (DDT → DDT_VENDITA), passata
  anche su un argomento che era un'etichetta.
* Proposta. Rimontare con `DDT`. Meglio ancora: leggere l'etichetta da `config.sorgenti.etichetta` via
  `TG_RELID`, come fanno già `trgfn_doc_stato_iniziale` e `trgfn_doc_stato_solo_dal_verbo`, e togliere
  l'argomento [0], perché un'etichetta passata nel montaggio è la seconda copia di un dato che sta in
  `config.sorgenti`. Il seriale di magazzino, che non è una sorgente, resta da valutare a parte.

**C1-2 — `can_change_state`: tre contratti diversi sotto la stessa chiave.** *Verificato.*

* Commessa e lotto contano le sole azioni **abilitate** (`EXISTS … enabled`).
* Contratto, DDT, offerta, ordine, reso e documento interno contano **anche quelle spente**
  (`jsonb_array_length(v_actions) > 0`). Il documento interno lo motiva con le linee guida §12.2 punto 2:
  «la barra deve comparire proprio per mostrare il pulsante grigio col suo motivo».
* Il preventivo **non emette la chiave**.
* Perché. È la stessa regola detta in due modi opposti. Il frontend legge la chiave in modo generico
  (`useEntityCapabilities.js`), quindi con la stessa barra la commessa sparisce dove l'ordine resta.
* Proposta. Una regola sola, quella di §12.2, dentro il building block di C1-B1.

**C1-3 — `fn_available_actions_lotto`: motivi scelti dal nome dell'azione, ristampa da uno stato scritto nel codice.**

* *Verificato.* `enabled` e `reasons` si scelgono con `CASE t.meta->>'action_key' WHEN 'annulla' … WHEN 'riporta_a_draft'`.
  * Le altre sette capability scelgono dal **significato** della destinazione (`sa.is_abortito`, `sa.emissione`).
  * Qui, se si rinomina un `action_key` nella matrice, il motivo si spegne in silenzio e il pulsante appare abilitato.
* *Sospetto, da decidere.* La ristampa compare solo con `v_stato_cod = 'DEFINITIVA'`, e il commento la motiva
  con «quando le fatture sono numerate».
  * In `config.stati_doc_fiscale` anche `INVIATA` e `REGISTRATA` hanno `congela_fiscale = true`, cioè fatture numerate.
  * La ristampa sparisce quindi proprio nel resto della vita del lotto numerato.
  * La guida §4 vieta lo stato con un significato scritto nel codice.
* Proposta.
  * Motivi dal significato della destinazione (`is_abortito`, `iniziale`).
  * Ristampa da una colonna del vocabolario: `congela_fiscale`, oppure una nuova se il significato è un altro.

**C1-4 — `fn_available_actions_commessa`: `'CHIUSA'` letterale.** *Verificato.*

* `WHEN sa.codice_interno = 'CHIUSA' THEN v_mot_chiudi`. Il commento dice «CHIUSA resta sul codice
  (chiude_commessa vale anche per l'annullo)».
* Perché. È uno stato con un significato (la chiusura) che il vocabolario `vendite.stati_commessa` non
  marca con una colonna sua. È un buco del vocabolario, e la guida §4 lo vieta.
* Proposta. Decide Tid (domanda D-1).

**C1-5 — `fn_doc_lock_regola` è dichiarata `PARALLEL SAFE`, ma la sua catena non lo è.** *Sospetto minore.*

* Chiama `fn_doc_stato_modello` e `fn_stato_iniziale_id`, che sono `PARALLEL UNSAFE`. Quest'ultima, in caso
  d'errore, chiama `fn_log_and_raise_error`, che è `VOLATILE` e scrive il log.
* Oggi i chiamanti (`fn_doc_lock_montaggi` e i trigger) sono unsafe, quindi il caso non si presenta.
* Proposta. Togliere `PARALLEL SAFE`.

#### DOC-FALSA

**C1-6 — `fn_stato_emissione_id`: «il reso non si emette, NULL» è falso.** *Verificato.*

* COMMENT: «NULL se il documento non si emette (vocabolario senza la colonna: reso, commessa, fattura)».
  La pagina manual/, riga 29, dice lo stesso.
* Codice: `config.stati_doc_reso` **ha** la colonna `emissione`.
  * `vendite.fn_conferma_reso` chiama `fn_stato_emissione_id('vendite.resi')`.
  * `fn_available_actions_reso` legge `sa.emissione`.
* Per il reso la funzione restituisce lo stato di conferma, non NULL.
* Proposta. Togliere il reso dall'elenco e dire che per il reso l'emissione è la conferma. Coerente con la
  guida §10: «la conferma fa da emissione».

**C1-7 — Pagine manual/ delle capability di vendita: manca la regola del permesso, e l'ordine descrive un algoritmo ritirato.** *Verificato.*

* 7 pagine su 8 non nominano `fn_doc_azioni_permesse`, né il fatto che un passaggio con un'azione di processo
  si **nasconde** a chi non ha l'azione. Fa eccezione l'offerta. È la regola della guida §6, e il codice la
  applica dal 27-10.
* `fn_available_actions_ordine.md`, «Algoritmo» punto 2: «`jsonb_agg` su `config.transizioni_stati_ordini`
  filtrata per … `manuale IS NOT FALSE`». Il codice legge da `fn_doc_azioni_permesse`, con `manuale IS TRUE`
  e il permesso. La sezione «Dipendenze» elenca id di changeSet e «popola le 3 transizioni».
* `fn_available_actions_commessa.md` (rev 16-06):
  * l'output dichiarato è `{key, target_state, label_key, requires_confirm, outlined}`, senza `enabled`,
    `reasons`, `target_state_descrizione` né `stato_info_key`;
  * dice `can_change_state = ≥1 transizione manuale ammessa`, mentre il codice conta le sole abilitate.
* Proposta. Riscrivere le 7 pagine sul contratto vero, preferibilmente dopo C1-B1, così che le pagine
  rimandino al building block invece di ripetere la forma.

**C1-8 — COMMENT di `fn_get_stato_testata_documento`.** *Verificato.*

* «Tipi ammessi: DDT | ORDINE | … | EMAIL_BOZZA» sono i codici vecchi; il corpo usa `DDT_VENDITA`,
  `ORDINE_VENDITA`, `OFFERTA_COMMERCIALE`, `RESO_VENDITA`, `EMAIL`.
* «Chiamanti» elenca:
  * `vendite.trgfn_ddt_righe_prelievi_guard` e `vendite.trgfn_resi_righe_rientri_guard`, che non la chiamano
    più (0 occorrenze nel corpo);
  * `script.trgfn_righe_guard_aggiunta_fuori_listino`, che **non esiste**.
* I chiamanti veri a DB sono 23. Lo stesso elenco è ripetuto nel corpo («Chi lo chiama (2026-10-04)»).
* Il resto del COMMENT è una storia di rev.
* Proposta. COMMENT e commento d'intestazione al presente, chiamanti per categoria e non per nome.

**C1-9 — COMMENT di `fn_doc_indirizzi_sede`.** *Verificato.*

* La prima frase promette «l'ambito di config.tipi_indirizzi_allowed», ma la colonna è ritirata:
  `RETURNS TABLE` ne ha tre.
* Il selettore elenca «DDT, ORDINE, … OFFERTA», codici vecchi.
* L'oggetto non ha pagina manual/ (vedi DOC-MANCANTE).

**C1-10 — COMMENT di `fn_available_actions_lotto`: «lo STESSO predicato del guard … meta.tipo_lotto compatibile».** *Verificato.*

* Le azioni vengono da `fn_doc_azioni_permesse`, senza filtro su `tipo_lotto`.
* La guida §5 dice che una condizione sul tipo di lotto sta solo sui passaggi di processo.
* Proposta. Il COMMENT si allinea alla guida.

**C1-11 — COMMENT di `fn_doc_passaggio`: «lettore unico per … le capability (fn_available_actions_ddt / _reso)».** *Verificato.*

* Nessuna capability la chiama più: passano tutte da `fn_doc_azioni_permesse`.
* I chiamanti veri sono `fn_doc_azioni_permesse`, `fn_guard_passaggio`, `fn_guard_passaggio_lotto`,
  `fn_doc_azione_passaggio`, `fn_cessa_contratto`, `fn_conferma_reso`, `fn_annulla_reso`,
  `fn_fattura_proietta_stato` e la fixture.

#### MORTO

**C1-12 — `script.vw_stati_estesi`.** *Verificato.*

* Zero dipendenti in `pg_depend`, zero file BE/FE/pgTAP. Nel repo compare solo nel baseline e in due brief.
* È una proiezione di `config.stati`, cioè delle **nazioni**: è fuori area, finita qui per il nome.
* Nessun sostituto da indicare: nessuno la legge.
* Proposta. Ritiro, con la sua pagina manual/.

#### DUPLICATO / BB

**C1-B1 — La famiglia `fn_available_actions_*`: manca un building block, e le copie hanno già divergito.** *Verificato.*

Come si compone la famiglia:

* **Volute.** Le 3 funzioni di magazzino (`_inventario`, `_rettifica`, `_trasferimento`) sono involucri di
  `fn_available_actions_documento_interno`. Esistono perché il backend chiama per entità. Il documento
  interno ha un modello suo (stati `varchar`, matrice in `magazzino.fn_documento_interno_transizioni`) e
  non entra in questo discorso.
* **Le 8 di vendita** (preventivo, offerta, contratto, ordine, ddt, reso, commessa, lotto) ripetono la
  stessa ossatura:
  1. leggono testata e riga del vocabolario (stato, codice, `meta->>'nessuna_azione_key'`);
  2. prendono `FROM script.fn_doc_azioni_permesse(<testata>, v_stato_id) t JOIN <vocabolario> sa`;
  3. costruiscono lo stesso oggetto: `key`, `target_state`, `target_state_descrizione`, `label_key`,
     `requires_confirm`, `outlined`, `enabled = len(motivi)=0`, `reason`/`reason_key` = primo motivo,
     `reasons`;
  4. aggiungono il motivo `DOCUMENTO_SENZA_RIGHE` su `meta.requires_righe` (5 volte);
  5. aggiungono `pdf {mode, allow_allegati}` (5 volte), `can_edit_testata`/`non_editable_fields` da
     `fn_doc_testata_in_stato` e `can_edit_*` da `fn_doc_riga_modificabile` (6 volte);
  6. calcolano `can_change_state`.

**Divergenze già presenti fra le copie**, cioè la stessa regola che dà risposte diverse:

* `can_change_state` ha 3 contratti (C1-2).
* `reason` e `reason_key` mancano sulle azioni di commessa e lotto, presenti sulle altre sei.
* `reasons` vale `null` nel reso quando non spegne la merce o l'annullo, `[]` altrove.
* Il motivo «senza righe» ha:
  * `codice = NULL` nel contratto e `E_ORDINE_CONFERMA_SENZA_RIGHE` nell'ordine;
  * una precedenza diversa: ordine e preventivo mettono annullo, emissione, senza righe; il reso mette
    annullo, senza righe, emissione. Quindi il primo motivo mostrato cambia per documento.
* Il lotto sceglie i motivi dall'`action_key`, gli altri dal significato della destinazione (C1-3).
* Il filtro è `meta ? 'action_key'` in sei funzioni e `(meta->>'action_key') IS NOT NULL` in due.
  Equivalente, ma è un segno della copia.

**Che cosa resta davvero di ogni documento:** quali check vanno su quale significato della destinazione
(annullo, emissione, iniziale…), e i flag in più (push, genera ddt, revisione, riconsegna…).

**Proposta.** Un building block che legga la matrice e restituisca l'array delle azioni già nella forma
comune, ricevendo i motivi per significato della destinazione e il «ha righe»: per esempio
`script.fn_doc_azioni_capability(p_testata, p_stato_id, p_motivi jsonb, p_ha_righe boolean)`.
Insieme, una regola unica per `can_change_state`. In alternativa minima, `fn_doc_azioni_permesse` potrebbe
già restituire `descrizione`, `ordine` e le marche della destinazione, togliendo la seconda JOIN al
vocabolario.

È ciò che chiede la guida §11: «prima di ricopiare una regola nelle capability … si valuta se può vivere in
un building block comune che legge la matrice».

**C1-B2 — La famiglia `fn_stato_*_id` è voluta, non una copia.** *Verificato.*

* I 6 lettori con il nome (emissione, abortito, cessazione, accettazione, rifiuto, scadenza) sono una riga
  ciascuno sopra `fn_stato_per_colonna_id`. Lo dice la decisione di Tid del 31-10, «regola del 2».
* Il nome è la porta: guida e messaggi parlano di «stato di emissione», e il messaggio d'errore nomina il
  lettore chiamato. `fn_stato_per_colonna_id` è chiamata **solo** dai 6, come promette il suo «⛔ non si
  chiama dai consumatori».
* Resta una copia: `fn_stato_iniziale_id` rifà la stessa lettura (`EXECUTE format('SELECT s.id FROM %s s WHERE s.iniziale')`)
  a livello di **vocabolario**, perché il trigger della nascita è montato anche sulle testate d'acquisto,
  che sono fuori mappa.
* Proposta, osservazione. Dare a `fn_stato_per_colonna_id` un nucleo per vocabolario, comune ai due
  ingressi (per testata e per vocabolario). Non corregge un errore di oggi.

**C1-B3 — Il preambolo «mappa o errore» ripetuto 9 volte.** *Verificato.*

* Le funzioni sono `fn_doc_stato_id`, `_codice`, `_iniziale_id`, `fn_stato_per_colonna_id`,
  `fn_doc_azioni_permesse`, `fn_doc_passaggio`, `fn_doc_scrivi_stato`, `fn_doc_azione_passaggio`,
  `fn_doc_terminali_con_uscita_manuale`.
* Tutte ripetono `SELECT … FROM script.fn_doc_stato_modello(p_testata)`, poi `IF … IS NULL` →
  `E_SCRIPT_CHIAMATA_NON_VALIDA` con la stessa frase.
* È questo preambolo che spiega i simili 0.94 e 0.89 fra `fn_doc_stato_id`, `fn_doc_stato_codice` e
  `fn_doc_stato_iniziale_id`. Quelle due sono gemelle inverse volute, non doppioni.
* Proposta, candidato BB minore. Per esempio `script.fn_doc_stato_modello_di(p_testata, p_lettore)`, che
  solleva lei. Valore basso: la frase è identica ovunque.

**C1-B4 — Quattro mappe dei documenti, con chiavi diverse.** *Verificato.*

* Le mappe:
  * `fn_doc_stato_modello`, per regclass: colonna di stato, vocabolario, matrice;
  * `fn_get_stato_testata_documento`, per codice sorgente: 8 rami `IF/ELSIF` con tabella, colonna di stato e
    vocabolario scritti a mano;
  * `fn_doc_indirizzi_sede`, per codice sorgente: tabella degli indirizzi;
  * `fn_doc_date_consegna_anteriori`, per codice sorgente: testata e righe.
* I 7 rami-documento di `fn_get_stato_testata_documento` ricopiano la terna (testata, colonna di stato,
  vocabolario) di `fn_doc_stato_modello`. Confrontati ramo per ramo: coincidono.
* Il ponte esiste già: `fn_doc_lock_regola` va da `config.sorgenti.target_table` a `fn_doc_stato_modello`.
* Proposta. `fn_get_stato_testata_documento` diventa generica: testata da `config.sorgenti`, colonna e
  vocabolario dalla mappa, etichetta da `config.sorgenti.etichetta` + numero o codice. Resta a parte solo
  il ramo `EMAIL`. Le altre due mappe restano: dicono cose che la mappa non ha.

**C1-B5 — `vw_stati_doc_ddt_merce_partita` e `vw_stati_doc_reso_merce_rientrata` sono gemelle.** *Verificato, da valutare.*

* Stesso corpo: `COALESCE(NOT is_abortito AND ordine >= <ordine dello stato con emissione>, false)`, su due
  vocabolari.
* I nomi parlanti hanno un senso: «partita» e «rientrata» sono domande diverse.
* La regola «dall'emissione in poi, non annullato» però è una sola. Alla seconda occorrenza la regola del 2
  chiede di valutare un lettore per testata (per esempio `fn_doc_stato_dopo_emissione(p_testata, p_stato_id)`),
  e le due viste resterebbero come nomi.

**Scartati, simili nel testo ma diversi nel significato:**

* `trgfn_doc_guard_listino_documento` / `trgfn_doc_guard_listino_con_righe` (0.926): due check diverse sopra
  lo stesso `fn_raise_primo_motivo_se_presente`, è il pattern voluto;
* `fn_doc_stato_id` / `fn_doc_stato_codice`: gemelle inverse dichiarate;
* `fn_stato_proposto_id` / `fn_tipo_contatto_proposto_id`: fuori area, dominio anagrafico.

#### DOC-STANTIA

**C1-13 — Elenchi dei consumatori nei COMMENT, indietro.** *Verificato sul corpo senza commenti.*

| Funzione | Che cosa dice il COMMENT | Che cosa c'è |
| --- | --- | --- |
| `fn_stato_abortito_id` | elenco dei verbi d'annullo | mancano `fn_annulla_ddt` e `fn_annulla_reso` |
| `fn_stato_emissione_id` | elenco dei consumatori | mancano `fn_chiudi_preventivi_scaduti`, `fn_contratti_addebiti_maturati_con_provenienza`, `fn_conferma_reso`, `fn_ordine_proietta_stato_evasione` |
| `fn_stato_accettazione_id` | elenco dei consumatori | mancano `fn_preventivo_proietta_stato_smistamento` e `trgfn_preventivi_guard_transizione` |
| `fn_doc_stato_codice` | «Consumatore: il backend» | 10 funzioni a DB |
| `fn_doc_stato_id` | 5 nomi | 23 chiamanti |
| `fn_doc_stato_modello` | 4 nomi | 14 chiamanti |
| `fn_stato_iniziale_id` | elenco | manca `fn_doc_lock_regola` |
| `fn_doc_stato_iniziale_id` | elenco | mancano `trgfn_ddt_riga_legame_guard`, `trgfn_doc_guard_delete_solo_bozza`, `fn_riporta_lotto_a_draft` |
| `trgfn_doc_guard_emittente_ba` | elenco dei documenti | non nomina la fattura, che è montata |

* Proposta. Gli elenchi nominativi dei consumatori nel COMMENT invecchiano a ogni chiamante nuovo: meglio la
  categoria («i verbi d'annullo») che i nomi.

**C1-14 — Gemelli incompleti.** Il COMMENT di `fn_stato_per_colonna_id` elenca 4 porte, ma sono 6: mancano
rifiuto e scadenza. Lo stesso vale per i COMMENT di abortito, emissione, cessazione e accettazione. La pagina
manual/ di `fn_stato_per_colonna_id` invece è giusta. *Verificato.*

**C1-15 — Fotografie nei COMMENT e nei commenti.** *Verificato.*

* `fn_stato_iniziale_id`, `trgfn_doc_stato_iniziale`: «otto vocabolari». Sono 9, più i 2 d'acquisto montati.
* `fn_doc_lock_colonna_bloccata`, `fn_doc_lock_regola`: «sei vocabolari».
* `fn_doc_terminali_con_uscita_manuale`, `trgfn_doc_terminale_*`: «sette vocabolari». Oggi è esatto, ma è
  una fotografia.
* `fn_get_stato_testata_documento`: «sette testate (sei documenti e una mail)». Sono 7 documenti più la mail.
* `fn_doc_stato_modello`: «le otto di vendita col lotto».

**C1-16 — Documento interno.** *Verificato.*

* `fn_available_actions_documento_interno`: «inventario o rettifica», «serve DUE famiglie», «(INVENTARIO |
  RETTIFICA, validato dal guard…)». Le famiglie sono tre, col trasferimento.
* `fn_available_actions_inventario`: «una sola per le due famiglie», «come negli altri otto domini».

**C1-17 — Marcatori di rev e di brief nei COMMENT.** *Verificato.*

* 24 COMMENT su 45 portano `brief-…`, `rev 2026-…` o id di changeSet. Il cancello sui COMMENT ricreati li
  boccia.
* Il caso peggiore è `fn_available_actions_commessa`: il COMMENT è una cronologia di rev 08-04 … 10-27, più
  una nota su `check_i18n_keys.py`.
* Si allineano quando l'oggetto si tocca.

**C1-18 — Forma delle pagine manual/.** Dati da `manual_check.tsv`, non rifatti: 39 pagine su 42 hanno
almeno un difetto. In sintesi:

* `C2-scopo0`: 21 pagine. Lo scopo comincia con «(25-10-2026 — brief …)» al posto del «🎯 Scopo Principale»
  della cornice.
* `C5-firma`: 31 pagine.
* `C6` (codice SQL/JSON): 7 pagine.
* `ordine`, `preventivo` e `contratto` sono nel formato vecchio, con `#`, più `##` e blocchi `sql`/`jsonc`.

#### DOC-MANCANTE

Oggetti senza pagina manual/, con ciò che la pagina dovrebbe raccontare:

* **`fn_stato_iniziale_id`** — concetto di dominio, priorità alta: la guida §3 la linka come «l'unico lettore
  dello stato iniziale». La pagina dice: riceve il vocabolario e non la testata, perché serve anche fuori
  mappa (acquisti); NULL contro errore.
* **`trgfn_doc_terminale_senza_uscita_manuale`** — regola del modello: «da uno stato terminale non esce un
  passaggio a mano», trigger differito che giudica vocabolario e matrice insieme. Manca anche nella guida (G).
* **`trgfn_doc_guard_listino_documento`** — regola di dominio: il listino di un documento è della sua utility
  e del suo emittente (F-2).
* **`vw_stati_doc_reso_merce_rientrata`** — concetto di dominio, la gemella ha la pagina.
* **`fn_doc_lock_condizione_vale`** — dettaglio del blocco fuori bozza: le note da stampare. Basta un rimando
  alla guida delle righe.
* **`fn_doc_indirizzi_sede`** — dettaglio interno, la mappa degli indirizzi. Prima della pagina va corretto il
  COMMENT (C1-9).

---

### 3. Guide

| Guida / nota | Esito | Che cosa |
| --- | --- | --- |
| `guide/modello-documento-di-vendita.md` | **guida indietro** | (a) §4 elenca i significati «inizio, emissione, annullo, cessazione, accettazione, rifiuto»: manca la **scadenza**, e nel «Vedi anche» mancano `fn_stato_scadenza_id` e `fn_stato_per_colonna_id`. (b) La regola «da uno stato terminale non esce un passaggio a mano» (`trgfn_doc_terminale_senza_uscita_manuale`, `fn_doc_terminali_con_uscita_manuale`) non è scritta da nessuna parte; §4 dice solo che il vocabolario dice «se è terminale», ma commessa e fiscale non hanno la colonna (D-2). (c) §10 «Stato al 27 ottobre 2026»: è una fotografia. (d) §12 linka tre brief: una guida non rimanda ai brief. (e) §6 «e domani quelle degli altri documenti» |
| `guide/gestione-commesse.md` | **guida indietro** | Dice: azioni «chiudi / riapri / annulla»; «escono da `vendite.transizioni_stati_commessa` filtrando…»; «sugli stati terminali `can_change_state` è false». Manca «rendi pronta», manca il permesso (`cambia_stato_commessa`, permesso → nascondi), mancano enabled e reasons |
| `guide/gestione-ordini.md` §4–5 | guida indietro (lieve) | «restituisce solo le azioni davvero disponibili»: in realtà restituisce anche quelle spente, col motivo. Il permesso invece è detto bene |
| `guide/gestione-ddt.md` §4.4 | guida indietro (lieve) | Stessa frase «solo le azioni disponibili», col permesso detto bene |
| `guide/gestione-preventivi.md`, `gestione-offerte-commerciali.md` | coerente | Rimandano alla capability senza dirne il contratto |
| `guide/gestione-magazzino.md` | coerente | Le tre famiglie, la matrice in `fn_documento_interno_transizioni` |
| `guide/emittenti-fiscali.md`, `fatturazione.md`, `dbzero/anagrafiche/_emittente-del-billing-account.md` | coerente | Regola dell'emittente; il difetto C1-1 è di montaggio, non di regola |
| `guide/righe-del-documento.md` | coerente | `fn_doc_lock_condizione_vale`, le note da stampare |
| `guide/gestione-degli-indirizzi.md`, `dbzero/anagrafiche/_indirizzo-libero-o-dettaglio.md` | coerente | `fn_stato_proposto_id`, fuori area |

Nessuna guida è **contraddetta dal codice** in un punto che sia un cambio di modello.

---

### 4. Domande per Tid

* **D-1 — Chiusura della commessa.** Il vocabolario `vendite.stati_commessa` non marca la chiusura con una
  colonna sua (`chiude_commessa` vale anche per l'annullo), e la capability scrive `'CHIUSA'` (C1-4).
  Va aggiunta una marca, come `cessazione` per il contratto, o il letterale è accettato?
* **D-2 — La regola del terminale su commessa, fattura e lotto.** `vendite.stati_commessa` e
  `config.stati_doc_fiscale` non hanno la colonna `terminale`, quindi la regola «da un terminale non si esce a
  mano» non è montata su di loro. È voluto (la commessa riapre da CHIUSA?) o i due vocabolari entrano nella
  regola?
* **D-3 — Ristampa del lotto.** La ristampa deve comparire anche su `INVIATA` e `REGISTRATA` (fatture già
  numerate), o solo su `DEFINITIVA`? Da qui dipende con quale colonna del vocabolario sostituire il
  letterale (C1-3).
* **D-4 — Building block delle capability (C1-B1).** Si apre un cantiere per portare le 8 capability di
  vendita su un building block comune, con un contratto unico per `can_change_state`, `reason`/`reasons` e
  la precedenza dei motivi? Tocca il contratto JSON letto dal backend, quindi serve una richiesta al team
  BE/FE.


## Rapporto C2 — le check dei documenti (schema `script`)

Area **C2_check_doc** · **56 oggetti** · 2026-12-20 · sola lettura (corpi da `docs/it/dbzero/script/funzioni/*.md`,
catalogo dbdev via `q.sh`, pagine `manual/`, guide).

Legenda forma: i codici sono quelli di `manual_check.tsv` (non ricontrollati). «debito FE» = frase che dice che una
`reason_key` manca dai locales: **tutte le 104 `reason_key` emesse dai corpi dell'area sono presenti in `it.json` e
`en.json`** (verificato con script sul file), quindi ogni «debito» residuo è stantio.

### 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_check_attivita_riportabile_da_emettere | forma: C2-scopo-rev,C3,C6,data | stantia | ok | vivo | COMMENT «colonna generata prevista dal lotto L3b»: `fatturato` esiste già; corpo «verificato sul lotto 13338» |
| fn_check_commessa_annullabile | forma: C1,C2,C3,data | stantia | ok | vivo | forma motivo senza `valori`; «tutte e cinque»; consumatori senza `fn_documento_ritira_legami` |
| fn_check_commessa_chiudibile | forma: C1,C2,C3,data | stantia | ok | vivo | come sopra; gemella testuale dell'annullabile ma regola diversa (C2-14) |
| fn_check_commessa_pronta_fatturazione | forma: C1,C2,C3,data | stantia | ok | vivo | predicato «riga emittibile» inline (C2-12) |
| fn_check_contratto_sovrapposto | forma: C2,C3,data | stantia | ok | vivo | COMMENT: debito FE |
| fn_check_ddt_emittibile | forma: C2,C3,C5 | falsa (minore) | **difetto** | vivo | punto 5b non filtra la riga attiva (C2-2); COMMENT elenca 3 guard su 4 |
| fn_check_ddt_merce | manca | — | ok | vivo | rietichetta il primo motivo delle primitive (C2-10) |
| fn_check_ddt_rendibile | forma: C1,C5 | ok | ok | vivo | |
| fn_check_documento_escludibile_da_giro | forma: C2,C3,C6,data | ok | ok | vivo | messaggio di E_LOTTO_NON_PRE_FISCALE parla di «fatture» (C2-7) |
| fn_check_documento_interno_registrabile | ok | ok | ok | vivo | 4 rietichettature (C2-10) |
| fn_check_famiglia_documento_disattivabile | forma: C3,C5 | **falsa** | ok | vivo | manual: tabelle da `schema_tabella/nome_tabella` + `to_regclass` (C2-4); debito FE |
| fn_check_famiglia_documento_struttura_modificabile | forma: C3,C5,data | **falsa** | ok | vivo (0 pgTAP) | «cinque colonne», due ritirate il 2026-10-20 (C2-3) |
| fn_check_fattura_eliminabile_da_lotto | forma: vedi-anche | ok | ok | vivo | consumatore reimplementa il raise (C2-9) |
| fn_check_fattura_emettibile | forma: C1,data | ok | ok | vivo | motivi senza `reason_key` (solo guard: dichiarato) |
| fn_check_fatture_con_plafond_consumato | forma: C2,C3 | stantia | ok | vivo | corpo: debito FE |
| fn_check_fatture_con_rettifiche | manca | stantia | ok | vivo | corpo: debito FE |
| fn_check_indirizzi_documento_cliente | manca | stantia | ok | vivo | COMMENT: codici `DDT/ORDINE/OFFERTA` vecchi + debito FE |
| fn_check_legame_distinta_chiudibile | ok | ok | ok | vivo | corpo: «Vedi l'intestazione del changeSet» |
| fn_check_listino_cambiabile | forma: C2,C3,C5,data | **falsa** | ok | vivo | ADESIONE blocca ma doc dice solo OVERRIDE/ESCLUSIONE (C2-5) |
| fn_check_listino_congelabile | manca | ok | ok | vivo | |
| fn_check_listino_documento | manca | ok | ok | vivo | motivi senza `reason_key` |
| fn_check_lotto_annullabile | forma: vedi-anche | ok | ok | vivo | motivi 2-5 copiati dalla gemella (C2-8) |
| fn_check_lotto_fatture_pre_fiscali | forma: C2,C3,data,vedi | ok | ok | vivo | |
| fn_check_lotto_riportabile_a_draft | forma: vedi-anche | ok | ok | vivo | gemella (C2-8) |
| fn_check_offerta_annullabile | manca | ok | sospetto | vivo | nessun guard sull'id: NULL → `[]` (C2-15) |
| fn_check_ordine_annullabile | ok | ok | ok | vivo | |
| fn_check_ordine_confermabile | forma: C1,C2,C3 | stantia | ok | vivo | manual: debito FE `iva_mancante` |
| fn_check_ordine_data_consegna_confermata | forma: C1,C5 | ok | sospetto | vivo | riga non verificata come riga dell'ordine (C2-16) |
| fn_check_ordine_evadibile | forma: C1,C5 | ok | ok | vivo | |
| fn_check_preventivo_accettabile | forma: C2-scopo0,C3,C5,data | ok | ok | vivo | validità inline (C2-11) |
| fn_check_preventivo_annullabile | ok | **falsa** | **difetto** | vivo | motivi senza `valori` → «%s» letterale (C2-1); consumatore «porta» inesistente (C2-6) |
| fn_check_preventivo_emettibile | forma: C1,C2,C3,data | **falsa** | ok | vivo | manual: «non esiste fn_check_preventivo_accettabile» (C2-6); validità inline |
| fn_check_registro_chiuso | ok | ok | ok | vivo | |
| fn_check_registro_disattivabile | manca | ok | ok | vivo | 8 FK = 8 guard, ordine verificato su `pg_trigger` |
| fn_check_registro_forma_modificabile | forma: C3,C5,data | stantia | ok | vivo | debito FE; gemella testuale della famiglia ma regola diversa (C2-14) |
| fn_check_registro_serie_ammessa | manca | stantia | ok | vivo | COMMENT: debito FE |
| fn_check_reso_annullabile | ok | ok | ok | vivo | |
| fn_check_reso_merce | manca | — | ok | vivo | 2 rietichettature (C2-10) |
| fn_check_rinuncia_reversibile | forma: C2,C3,C5,data | ok | ok | vivo | |
| fn_check_scarto_chiudibile | ok | stantia | ok | vivo | manual: debito FE |
| fn_check_versione_listino_attivabile | forma: C2-scopo0,C3 | ok | ok | vivo | |
| fn_check_versione_listino_chiudibile | forma: C2-scopo0,C3 | ok | ok | vivo | |
| fn_check_versione_listino_clonabile | forma: C2-scopo0,C3,data | stantia | ok | vivo (0 pgTAP) | corpo rimanda all'«intestazione del changeSet 20261029-03» |
| fn_check_versione_listino_eliminabile | forma: C2-scopo0,C3,data | ok | ok | vivo | |
| fn_data_consegna_ammessa | forma: C1,C2,C5,data | ok | ok | vivo | IMMUTABLE corretta (non legge tabelle) |
| fn_e_obsoleto | manca | ok | ok | vivo | nessun confronto `obsoleto_dal` inline nei corpi/viste (verificato) |
| fn_get_cliente_testata_documento | manca | stantia | ok | vivo (0 pgTAP) | COMMENT: codici vecchi + nota rev |
| fn_gruppi_di_commessa_nel_lotto | forma: C2,C3,C6,data | stantia | ok | vivo | COMMENT: «misurato il 2026-09-08: zero corrispondenze su quattro documenti» |
| fn_gruppi_trascinati_da_uscita | forma: C2,C3,C6,data | ok | ok | vivo | |
| fn_indirizzo_documento_fuori_cliente | manca | ok | ok | vivo | |
| fn_magazzino_documenti_aperti | ok | ok | sospetto | vivo | INVOKER sotto RLS dentro un guard di ritiro (C2-17) |
| fn_resolve_indirizzo_documento | forma: C2,C3,data | stantia | ok | vivo | COMMENT: «piano-db-satelliti-fattura C-14b, Fase 2.0-b» |
| fn_storia_datata_chiusura | ok | ok | ok | vivo | |
| fn_tabelle_che_trattengono | forma: C2-scopo0,C3,data | ok | ok | vivo (0 pgTAP) | |
| fn_validita_finita | manca | stantia | ok | vivo | «sede unica» ma 4 copie inline (C2-11) |
| trgfn_guard_date_validita | manca | stantia | ok | vivo | COMMENT: «Brief: brief-db-guard-date-validita.md» |

Nessun oggetto **morto**: tutti hanno almeno un chiamante vero fra funzioni, guard o viste (i conteggi di
`chiamanti.tsv` includono anche le citazioni nei commenti, ma ogni oggetto ha almeno un chiamante reale verificato).

### 2. Scoperte

#### CODICE

**C2-1 — `fn_check_preventivo_annullabile`: i due motivi non portano `valori`, e un consumatore li solleva con
l'helper → il messaggio esce col «%s» letterale.** *Verificato sui corpi, non eseguito.*
Fatto: i motivi `E_PREV_ORDINE_GIA_GENERATO` e `E_PREV_ANNULLA_COMMESSA_EMESSA` hanno solo `codice, reason,
reason_key, dettaglio`. Le frasi a catalogo sono «Preventivo %s: e' gia' stato generato un ordine…» e «Preventivo %s:
alcune righe…». `vendite.fn_annulla_preventivo` chiama per prima cosa `vendite.fn_documento_ritira_legami('PREVENTIVO',…)`,
che fa `v_motivi := script.fn_check_preventivo_annullabile(p_id)` e poi `script.fn_raise_primo_motivo_se_presente(…)`.
L'helper passa `VARIADIC` i soli `valori` (vuoti), e `fn_log_and_raise_error` con zero valori non chiama `format()`
(«IF array_length(p_valori,1) IS NOT NULL»): all'operatore arriva «Preventivo %s: …».
Il guard `trgfn_preventivi_guard_annullamento` non ha il difetto perché compone lui i valori (numero, dettaglio), ma
nel percorso del verbo parla prima `fn_documento_ritira_legami`.
Perché: §12.5.2 «il codice e la sua frase escono dallo stesso posto». Ordine, commessa e offerta portano già i
`valori`: il preventivo è rimasto indietro. I pgTAP controllano il codice, non la frase.
Proposta: aggiungere `'valori', [numero o id]` ai due motivi (il numero c'è già nella SELECT sul uid).

**C2-2 — `fn_check_ddt_emittibile`, punto 5b: il motivo `E_DOC_COMPONENTI_PENDING_VALORIZZAZIONE` conta i componenti
attivi anche sulle righe SPENTE.** *Verificato sul corpo; da confermare che nessun trigger spenga i componenti con la
riga (non ne ho trovati).*
Fatto: `… JOIN vendite.ddt_righe_componenti drc ON drc.riga_ddt_id = dr.id WHERE dr.ddt_id = p_ddt.id AND drc.attivo =
TRUE AND drc.prezzo_unitario IS NULL` — manca `dr.attivo IS TRUE`, che tutti gli altri punti della check hanno. Il
punto 5a (`fn_check_prezzi_autorizzati`) filtra `r.attivo IS TRUE AND c.attivo IS TRUE`, e la pagina manual dice
«contano solo i componenti attivi di righe attive».
Perché: una riga tolta dal documento non trasporta niente; un suo componente senza prezzo blocca l'emissione senza
rimedio visibile (la riga non è più a video). Il modello lo ammette: `ddt_righe.attivo` e
`ddt_righe_componenti.attivo` sono colonne indipendenti.
Proposta: aggiungere `AND dr.attivo IS TRUE` al punto 5b.

#### DOC-FALSA

**C2-3 — `fn_check_famiglia_documento_struttura_modificabile`: pagina, COMMENT e Scopo del corpo dicono «cinque
colonne protette: schema_tabella, nome_tabella, colonna_numero, colonna_billing_account, colonna_serie».**
*Verificato.* Le colonne `schema_tabella` e `nome_tabella` non esistono più su `vendite.famiglie_documento`
(catalogo); il guard `vendite.trgfn_famiglie_documento_guard_struttura` dice da solo «ritirate (20261020-33)» e protegge
le altre tre. Proposta: tre colonne in pagina, COMMENT e intestazione del corpo.

**C2-4 — `fn_check_famiglia_documento_disattivabile`, manual §«Nessun elenco di tabelle»: «le tabelle si leggono
dalla famiglia stessa (`schema_tabella`, `nome_tabella`, `colonna_numero`) … si usa `to_regclass`».** *Verificato.*
Il corpo dal 2026-10-20 legge la tabella da `config.fn_sorgente_tabella(codice_interno)` e non usa `to_regclass`; il
COMMENT è già corretto. Proposta: riscrivere la sezione (la sorgente dichiara la tabella).

**C2-5 — `fn_check_listino_cambiabile`: pagina e COMMENT dicono che la rimozione del listino è bloccata dalle
eccezioni «OVERRIDE o ESCLUSIONE»; il codice conta anche `ADESIONE`.** *Verificato.*
`count(*) FILTER (WHERE r.tipo_eccezione IN ('OVERRIDE','ESCLUSIONE','ADESIONE'))`. Il vocabolario ha quattro tipi
(CHECK: ESCLUSIONE/ADESIONE senza prezzo, OVERRIDE/AGGIUNTA con prezzo): l'adesione a un articolo di listino dipende
dal listino, quindi il codice ha ragione e la doc è incompleta. Anche l'intestazione del corpo dice ancora
«selettore (CONTRATTO | OFFERTA)» mentre il codice accetta `OFFERTA_COMMERCIALE`.
Proposta: «tutte le eccezioni tranne le AGGIUNTE» in pagina e COMMENT.

**C2-6 — Preventivo: consumatori e gemelle descritti in modo falso.** *Verificato.*
* `fn_check_preventivo_annullabile` (COMMENT, intestazione del corpo, pagina «Vedi anche»): «la porta
  `vendite.fn_cambia_stato_preventivo` la chiama». Il corpo della porta non la chiama più (cita le righe nel guard dal
  20261025-50); il terzo consumatore vero è `vendite.fn_documento_ritira_legami`, che manca.
* `fn_check_preventivo_emettibile`, manual §Rev 2026-09-24: «non esiste una `fn_check_preventivo_accettabile`, e non
  se ne crea una con un solo motivo». Esiste dal 2026-10-31, e il guard la chiama
  (`fn_check_preventivo_accettabile(NEW.id, NEW.validita_al)`). Stessa pagina: «la gemella sulle FATTURE … lì non esiste
  ancora un cancello IVA all'emissione»: c'è, `fn_check_fattura_emettibile` motivo 2. COMMENT: «il documento senza righe
  lo ferma la porta `fn_cambia_stato_preventivo`»: ora è il guard di transizione.
Proposta: aggiornare la pagina dell'emettibile e i consumatori dell'annullabile.

**C2-7 — Frasi del catalogo errori scritte per una porta e riusate dalla gemella.** *Verificato su
`config.messaggi_errore`.*
* `E_LOTTO_FATTURE_NUMERATE`: «riportarlo in bozza aprirebbe un buco…», sollevato anche da `fn_check_lotto_annullabile`
  (annullamento).
* `E_LOTTO_NON_PRE_FISCALE`: «non si possono più togliere fatture», riusato da `fn_check_documento_escludibile_da_giro`,
  che toglie un documento dal giro.
* `E_LOTTO_NON_RIPORTABILE_A_DRAFT`: «ammesso solo su un lotto in bozza o emesso». È l'elenco di stati che il codice ha
  ritirato a favore di `congela_fiscale`.
Proposta: frasi neutre sull'azione («l'operazione…») o un codice per porta. Si può fare in una passata col C2-8.

**Minore** — `fn_check_ddt_emittibile` COMMENT: «Li sollevano i guard della bolla (causale_emissione,
indirizzi_obbligatori, transizione_approvazione) e il verbo». Manca `trgfn_ddt_guard_transizione`, che solleva
`E_DDT_EMISSIONE_SENZA_RIGHE` (543); l'intestazione del corpo dice «i 4 guard».

#### MORTO

Nessuno.

#### DUPLICATO / BB

**C2-8 — Lotto, coppia `annullabile` / `riportabile_a_draft` (ratio 0.965): duplicato parziale.** *Verificato.*
Le due funzioni differiscono **solo** nel motivo 1 (`stato <> 'DRAFT'` contro `NOT pre_fiscale`). I motivi 2-5 sono
la stessa sequenza copiata, con commenti quasi identici: pre-fiscali delegato, il conteggio delle fatture numerate
scritto due volte inline, rettifiche delegate, plafond delegato. `fn_check_lotto_fatture_pre_fiscali` si dichiara già
«i motivi, sul versante FATTURE, che impediscono di demolire il contenuto di un lotto», ma ne contiene uno solo.
Proposta: la sede «fatture del lotto demolibili» assorbe numerate, rettifiche e plafond (o nasce una
`fn_check_lotto_fatture_demolibili` che le compone); le due porte restano col loro motivo 1 più una riga.
`fn_check_fattura_eliminabile_da_lotto` resta a parte: è la forma singolare, dichiarata.

**C2-9 — Il «solleva il primo motivo» è reimplementato a mano in 5 consumatori delle check di quest'area.**
*Verificato (`v_motivi -> 0 ->> 'codice'` + `fn_log_and_raise_error`).*
`vendite.fn_annulla_lotto_da_draft`, `vendite.fn_riporta_lotto_a_draft`, `vendite.fn_elimina_fattura_da_lotto`,
`vendite.fn_riporta_attivita_da_emettere`, `vendite.trgfn_preventivi_guard_annullamento`. Compongono i segnaposti dal
`dettaglio` invece che dai `valori`: per questo le check del lotto, dell'attività e del preventivo non hanno `valori`, e
il C2-1 nasce da qui. Le altre check dell'area seguono già il §12.5.2 (`valori` nella check + helper).
Proposta: dare i `valori` alle check (lotto ×3, fattura_eliminabile, attivita_riportabile, preventivo_annullabile) e
passare i 5 siti a `script.fn_raise_primo_motivo_se_presente`. È lavoro BE-free, ma tocca `vendite.*`.

**C2-10 — «Rietichetta il primo motivo di una check primitiva»: lo stesso blocco ripetuto 10 volte.** *Verificato.*
Il blocco: `codice` della primitiva, `reason`/`reason_key` del documento, `dettaglio` della primitiva fuso con le chiavi
del documento e con `riga_reason`/`riga_reason_key`, `valori` della primitiva. Compare in `fn_check_ddt_merce` (3:
riga_magazzino, registro_chiuso, disponibilità), `fn_check_reso_merce` (2), `fn_check_reso_annullabile` (1) e
`fn_check_documento_interno_registrabile` (4). Lo stesso accade in forma ridotta in `fn_check_fattura_eliminabile_da_lotto`
(sostituzione della sola `reason_key`). Il significato è identico: è la forma di un motivo «delegato».
Proposta: un BB in `script` (es. `fn_motivo_rietichettato(p_motivo, p_reason, p_reason_key, p_dettaglio_extra)`).
Anche il pezzo «primo articolo col registro chiuso nel giorno del documento» si ripete identico in ddt_merce 4-bis e in
reso_merce 3-bis, e lì `fn_check_registro_chiuso` viene chiamata due volte per articolo (nel WHERE e nella SELECT).

**C2-11 — «La validità è finita» scritta inline in 4 corpi mentre `script.fn_validita_finita` esiste.** *Verificato.*
Il predicato `x_al IS NOT NULL AND x_al < (SELECT script.fn_data_operativa())` è identico al BB. Compare in
`fn_check_preventivo_accettabile`, `fn_check_preventivo_emettibile`, `vendite.fn_chiudi_preventivi_scaduti` e
`vendite.fn_cessa_contratti_scaduti`. Le check del preventivo dicono di sé «lo stesso confronto del job»: è la regola del
2 dichiarata e non applicata. Il COMMENT del BB la limita alle «versioni di listino». `fn_get_override_scaduti` ha una
tolleranza in giorni: è un'altra regola, va scartata.
Proposta: le 4 sedi chiamano `fn_validita_finita` e il COMMENT si allarga. Nei due job conviene verificare che il
filtro resti indicizzabile: il BB è SQL `BEGIN ATOMIC` STABLE.

**C2-12 — Predicato «riga di commessa emittibile» (`APPROVATA` ∧ `NON_EMESSA` [∧ `tipo_doc_fiscale_id`]) inline.**
*Sospetto, da completare.* È letterale in `fn_check_commessa_chiudibile`, `fn_check_commessa_pronta_fatturazione`,
`vendite.trgfn_commesse_attivita_guard_tipo_doc_emittibile` e `vendite.fn_approva_commessa_attivita`. La pronta dichiara
«le tre condizioni sono quelle di `fn_list_emittibili_lane`», che non ho letto. Il motivo per volerne una sede sola è
che chiusura, ingresso in PRONTA e lane devono vedere le stesse righe. Proposta: censire la lane e, se il predicato è lo
stesso, farne un BB di riga.

**C2-13 — DDT: quattro guard chiamano ciascuno l'intera `fn_check_ddt_emittibile` e scelgono «i propri» codici a
mano.** *Verificato.* La partizione dei 12 codici fra `trgfn_ddt_guard_transizione`, `_causale_emissione`,
`_indirizzi_obbligatori` e `_transizione_approvazione` oggi è completa (ho controllato codice per codice). Un motivo
nuovo della check che nessuno aggiunge a un guard spegne il pulsante ma lascia passare la transizione, in silenzio.
Inoltre il primo motivo della capability e il primo errore sollevato possono divergere, perché scatta il guard che viene
prima in ordine di nome. È l'unico documento dell'area che non segue il §12.5.2. Proposta: un guard solo con
`fn_raise_primo_motivo_se_presente` (vedi Domande).

**Scartati (simili nel testo, diversi nel significato):**
* **C2-14** `fn_check_commessa_annullabile` / `_chiudibile` (0.956): regole diverse (`EMESSA` esiste contro `APPROVATA`
  ∧ `NON_EMESSA` esiste). In comune c'è solo il preambolo (guard di parametro e lettura del codice per la frase).
  `fn_check_famiglia_documento_struttura_modificabile` / `fn_check_registro_forma_modificabile` (0.875): predicati
  diversi e dichiarati («esiste un registro, anche spento» contro «ha consegnato un numero, `last_numero > 0`»).
  Coerenti fra loro, nessuna regola copiata.
* «Riga con prezzo senza aliquota» in ordine, preventivo, DDT e fattura: 4 copie con perimetri diversi, ognuno uguale a
  quello del riepilogo IVA del proprio documento (`quantita` nullable solo sui preventivi, la fattura su ogni riga).
  Le pagine lo argomentano («non è una copia»). Un BB per `regclass`, sul modello di `fn_check_prezzi_autorizzati`,
  sarebbe possibile ma non corregge errori: resta un'osservazione.
* «Soli oneri» in `fn_check_ordine_confermabile` e in `fn_check_ddt_emittibile` 1-bis: stessa regola, ma una natura
  sconosciuta è trattata in modo opposto (`bool_or … IS NOT TRUE` contro `IS NOT FALSE`). Non è raggiungibile perché
  `natura_vendita_id` è NOT NULL con FK. Osservazione.

#### Forma comune delle check (chi la reimplementa / chi se ne discosta)

* Raise del primo motivo a mano: C2-9 (5 siti). Partizione a mano dei codici: C2-13.
* Motivi senza `reason_key`: `fn_check_fattura_emettibile`, `fn_check_listino_cambiabile`, `fn_check_listino_documento`,
  e il motivo interno `E_MAG_ASSET_POSIZIONE_INCOERENTE` di `fn_check_documento_interno_registrabile`. Oggi li
  consumano solo guard, quindi nessun tooltip resta vuoto. Il giorno che una capability li legge, il §12.3 morde.
* Motivi senza `valori` letti dall'helper: C2-1.
* Codice per «chiamata non valida» in cinque varianti per lo stesso caso: `E_PARAMETRO_INVALIDO`,
  `E_VENDITE_CHIAMATA_NON_VALIDA` (famiglia, registri, reso_annullabile), `E_MAG_CHIAMATA_NON_VALIDA`,
  `E_SCRIPT_CHIAMATA_NON_VALIDA` (scarto) ed `E_VALIDAZIONE` (`fn_resolve_indirizzo_documento`). Il guard
  `id IS NULL OR id <= 0` è scritto inline in circa 290 corpi del database. Sospetto da verificare: se le classi dei 5
  codici differiscono (TECNICO o DATO_ERRATO), il BE riceve lo stesso errore di programmazione con classi diverse.
* Documento inesistente, tre politiche: `[]` (preventivi, ordini, fattura, versioni di listino, legame, scarto,
  offerta), raise (lotto, famiglia, registri, reso_annullabile) oppure motivo (`fn_check_rinuncia_reversibile`). Ognuna
  è motivata localmente nel proprio commento: resta un'osservazione.

#### Altri sospetti CODICE (bassa gravità)

**C2-15 — `fn_check_offerta_annullabile` non ha il guard di parametro.** Con `p_offerta_id` NULL risponde `[]`
(«annullabile»), mentre tutte le sorelle sollevano `E_PARAMETRO_INVALIDO`. Oggi i chiamanti passano `NEW.id` o un id
validato. *Sospetto.*

**C2-16 — `fn_check_ordine_data_consegna_confermata(p_ordine_id, p_ordine_riga_id)`** giudica lo stato dell'ordine
passato e il lucchetto della riga passata senza verificare che la riga sia di quell'ordine. *Sospetto*: dipende dai
chiamanti (`fn_check_ordine_riga_data_consegna_confermata`, fuori area), che probabilmente ricavano l'ordine dalla riga.

**C2-17 — `fn_magazzino_documenti_aperti` è INVOKER**, e la leggono il guard di ritiro del magazzino
(`magazzino.trgfn_magazzini_guard_ritiro` via `fn_check_magazzino_ritirabile`) e `trgfn_magazzini_guard_usa_ubicazioni`,
anche loro INVOKER. `vendite.ddt`, `vendite.resi` e le tabelle dei documenti interni hanno la RLS per emittente. Se un
documento di un emittente può partire da un magazzino di un altro, il guard non lo vede e lascia ritirare. È il
fail-open che `fn_check_registro_disattivabile` e `fn_check_famiglia_documento_disattivabile` evitano con DEFINER.
*Sospetto*: dipende dal modello (Domande).

#### DOC-STANTIA

* **«Debito verso il frontend» ovunque, ma le chiavi ci sono tutte.** Pagine: `fn_check_preventivo_emettibile`
  (`iva_mancante`), `fn_check_ordine_confermabile` (`iva_mancante`), `fn_check_scarto_chiudibile`,
  `fn_check_registro_forma_modificabile`, `fn_check_famiglia_documento_disattivabile`. COMMENT:
  `fn_check_contratto_sovrapposto`, `fn_check_indirizzi_documento_cliente`, `fn_check_registro_serie_ammessa`. Corpi:
  `fn_check_fatture_con_rettifiche`, `fn_check_fatture_con_plafond_consumato`.
* **Codici di documento della grammatica vecchia nei COMMENT**, con una «rev» in coda che dice di tradurli:
  `fn_check_indirizzi_documento_cliente` («DDT | ORDINE | … | OFFERTA»), `fn_get_cliente_testata_documento` e
  `fn_check_listino_cambiabile` (anche nell'intestazione del corpo).
* **Fotografie di dati e futuri superati**:
  * `fn_gruppi_di_commessa_nel_lotto` COMMENT: «misurato il 2026-09-08: zero corrispondenze su quattro documenti noti»;
  * `fn_check_attivita_riportabile_da_emettere` COMMENT: «con la colonna generata prevista dal lotto L3b». La colonna
    `fatturato` è già GENERATED;
  * stesso corpo: «Verificato il 12-09 sul lotto 13338».
* **Pagine commessa** (annullabile, chiudibile, pronta): la forma del motivo è `{codice, reason, reason_key,
  dettaglio}` «per tutte e cinque», ma dal 2026-09-09 i motivi portano anche `valori` e le check sono molte più di cinque.
* **Brief, lotti e changeSet nel COMMENT o nel corpo** (vietati fuori da «Note di migrazione» per le pagine; nei COMMENT
  sono la stessa classe):
  * COMMENT: `trgfn_guard_date_validita`, `fn_resolve_indirizzo_documento`, `fn_check_versione_listino_clonabile`;
  * corpi: «Vedi l'intestazione del changeSet» in `fn_check_versione_listino_clonabile`, `_eliminabile`,
    `fn_tabelle_che_trattengono` e `fn_check_legame_distinta_chiudibile`.
  Un rimando al changeSet non dice niente a chi legge il catalogo.
* **Consumatori incompleti** (COMMENT e pagine): `fn_check_commessa_annullabile` e `fn_check_ordine_annullabile` non
  nominano `vendite.fn_documento_ritira_legami`, che le chiama.

#### DOC-MANCANTE (14 oggetti senza pagina manual/; tutti con COMMENT ricco)

| oggetto | che cosa dovrebbe raccontare | tipo |
| --- | --- | --- |
| fn_check_ddt_merce | i motivi fisici di una bolla che muove merce, uno solo, rietichettati dalle primitive del magazzino | dominio |
| fn_check_reso_merce | come sopra per il rientro, col tetto per prelievo fra resi vivi | dominio |
| fn_check_fatture_con_rettifiche | le 4 figlie NO ACTION delle righe di fattura e l'eccezione dell'auto-riferimento interno | dominio |
| fn_check_indirizzi_documento_cliente | l'indirizzo d'anagrafica che non è del cliente, motivo d'emissione comune | dominio |
| fn_check_listino_congelabile | la versione con cui un'offerta o un contratto parte | dominio |
| fn_check_listino_documento | utility ed emittente del listino rispetto al documento | dominio |
| fn_check_offerta_annullabile | annullo dell'offerta con contratti o ordini vivi | dominio |
| fn_check_registro_disattivabile | gli 8 figli e l'ordine dei guard | dominio |
| fn_check_registro_serie_ammessa | perché la serie è vietata sulle famiglie senza colonna serie | dominio |
| fn_e_obsoleto | il predicato del ritiro (la guida uso-di-obsoleto lo copre già) | BB, pagina breve |
| fn_validita_finita | il predicato della fine della validità (vedi C2-11) | BB, pagina breve |
| fn_get_cliente_testata_documento | il lettore DEFINER del cliente di un documento | dettaglio interno |
| fn_indirizzo_documento_fuori_cliente | ALTRO_CLIENTE / ALTRA_FORNITURA | dettaglio interno |
| trgfn_guard_date_validita | la regola del periodo (automazione-db §DATE_VALIDITA la copre) | dettaglio interno |

### 3. Guide

| guida / nota | esito |
| --- | --- |
| guide/modello-documento-di-vendita.md | coerente (offerta e reso: motivi d'annullo giusti). Guida indietro minore: §6 «le azioni per riga (…e **domani** quelle degli altri documenti)», ma `config.azioni_riga` serve già listini e pagamenti |
| guide/gestione-preventivi.md | **guida indietro**: righe ~619-621, «i prezzi… chiamati da `trgfn_preventivi_guard_transizione` per l'accettazione». Ora passano da `fn_check_preventivo_accettabile`, chiamata dal guard (il Vedi anche a riga 19 è già giusto) |
| guide/gestione-commesse.md | coerente |
| guide/gestione-contratti.md | coerente |
| guide/fatturazione.md | coerente (2 motivi, ordine giusto) |
| guide/iva-risolutore-di-riga.md | coerente |
| guide/gestione-ddt.md | coerente (3 motivi d'annullo del reso) |
| guide/gestione-magazzino.md, dbzero/magazzino/_documenti-interni.md, _dominio-magazzino.md | coerenti |
| guide/gestione-listini.md | coerente |
| guide/gestione-dei-pagamenti.md | coerente (solo citazione) |
| guide/distinta-dei-kit.md, guide/unita-di-misura.md | coerenti |
| guide/automazione-db.md | coerente (DATE_VALIDITA; data di consegna confermata) |
| guide/uso-di-obsoleto.md, emittenti-fiscali.md, gestione-conti-bancari.md | coerenti («nessuno riscrive il confronto a mano»: verificato, zero confronti inline su `obsoleto_dal`) |
| dbzero/anagrafiche/_soggetto-da-verificare.md | coerente |
| dev/backend/catalogo-building-block-backend.md | coerente sulle righe che citano l'area |
| linee-guida-sql.md §12.4 (fuori area, collegata) | **guida indietro**: la tabella dice ⛔ reason per `fn_available_actions_commessa` e `_lotto`, che ora espongono `reasons` dalle check dell'area |

### 4. Domande per Tid

1. **DDT (C2-13)**: va bene che l'emissione della bolla sollevi il **primo** motivo della check, cioè lo stesso del
   tooltip? Oggi solleva il codice del guard che scatta prima per nome. Cambia quale errore vede l'operatore quando i
   motivi sono più d'uno.
2. **Magazzino (C2-17)**: una bolla, un reso o un documento interno di un emittente può muovere merce da o verso un
   magazzino di un altro emittente? Se sì, il ritiro del magazzino va giudicato DEFINER, come la disattivazione di
   registri e famiglie.


## Censimento schema `script` — area D (righe del documento)

* Area: D_righe — righe di documento, componenti di kit, check di riga e d'articolo, posizioni, note,
  imponibile, IVA ed esigibilità, UoM.
* Oggetti: 65 (`area_D_righe.txt`).
* Data: 2026-12-20. Sola lettura: corpi da `pg_get_functiondef` su dbdev, trigger da `pg_get_triggerdef`,
  COMMENT da `obj_description`, pagine `manual/`, guide.
* Verificato = letto nel corpo vivo, o nel catalogo (colonne, CHECK, trigger e loro ordine). Sospetto = il
  ragionamento sta in piedi sul catalogo ma l'effetto non è stato eseguito (niente prove né pgTAP lanciati).
* La forma delle pagine (C1…C6, data mancante) è già in `manual_check.tsv`: nella tabella compaiono solo i codici,
  e qui sotto non si ripetono.

### 1. Tabella per oggetto

Legenda uso: vivo = ha chiamanti DB o trigger montati. «non appr.» = corpo letto di corsa: niente di anomalo a
prima vista, ma non confrontato riga per riga con la pagina.

| oggetto | pagina | contenuto | codice | uso | note |
| --- | --- | --- | --- | --- | --- |
| fn_arrotonda_importo | forma: C3,C4,C5,data | ok | ok | vivo | VOLATILE motivata nella pagina; COMMENT con brief e changeSet (D-27) |
| fn_articolo_riga_contesto | ok | ok | ok | vivo | il fallback dell'etichetta è copiato in 3 punti (D-25) |
| fn_capability_promo_articolo | ok | ok | non appr. | vivo | — |
| fn_check_articolo_riga | ok | falsa | difetto (ereditato) | vivo | la pagina si contraddice sul kit senza componenti (D-17); l'array contiene motivi senza reason_key (D-3) |
| fn_check_articolo_riga_su_contesto | forma: C2,C3 | ok | difetto | vivo | concatena i motivi di fn_check_riga_erogazione, che non hanno reason_key (D-3) |
| fn_check_ddt_riga_correggi_qta_evasa | manca | — | non appr. | vivo | D-31 |
| fn_check_documento_riga_scambiabile | manca | — | ok | vivo | D-31 |
| fn_check_esclusione_articolo_documento | forma: C2 | falsa | ok | vivo | consumatore ritirato nel COMMENT; «OFFERTA»; data «oggi» (D-14) |
| fn_check_listino_riga_rettificabile | forma: C2 | non appr. | non appr. | vivo | — |
| fn_check_listino_riga_scrivibile | forma: C2 | non appr. | non appr. | vivo | — |
| fn_check_offerta_kit_con_componenti | manca | — | ok | vivo | D-31; coerente con l'init (salta le righe a quantità NULL, ADESIONE ed ESCLUSIONE) |
| fn_check_ordine_riga_data_consegna_confermata | manca | — | non appr. | vivo | D-31 |
| fn_check_prezzi_autorizzati | forma: C2,C3,data | non appr. | non appr. | vivo | COMMENT con brief (D-27) |
| fn_check_prezzi_in_attesa | forma: C2,data | ok | ok | vivo | filtro sul BB, nessuna copia |
| fn_check_riga_contabile_eliminabile | ok | ok | ok | vivo | motivi = pagina |
| fn_check_riga_contabile_eliminabile_su_distinta | ok | ok | ok | vivo | motivi = pagina |
| fn_check_riga_contabile_lavorabile | ok | ok | ok | vivo | motivi = pagina |
| fn_check_riga_contabile_modificabile | ok | ok | ok | vivo | — |
| fn_check_riga_documento_su_contesto | manca | — | ok | vivo | D-31; il COMMENT promette che ogni motivo abbia la sua reason_key: falso per l'erogazione (D-3) |
| fn_check_riga_erogazione | manca | falsa (COMMENT) | difetto | vivo | motivi senza reason_key (D-3); COMMENT «OFFERTA» (D-16) |
| fn_check_riga_magazzino | forma: C1,C2,C3,data | ok | non appr. | vivo | E_MAG_CHIAMATA_NON_VALIDA non è in pagina (codice tecnico) |
| fn_check_riga_ripensabile | ok | ok | ok | vivo | motivi = pagina |
| fn_check_righe_documento | manca | — | ok | vivo | D-31 |
| fn_check_righe_offerta_in_ordine | manca | — | ok | vivo | D-31 |
| fn_doc_riga_modificabile | forma: C2,C3,C5 | ok | ok | vivo | — |
| fn_documento_riga_vicina | manca | — | ok | vivo | D-26 (elenco chiuso in due copie), D-31 |
| fn_esigibilita_iva | forma: C2,C3,data | ok | ok | vivo | l'elenco dei chiamanti nel COMMENT è impreciso (D-19) |
| fn_esigibilita_iva_documento | forma: C2,C3,data | ok | ok | vivo | — |
| fn_fattore_uom_alla_data | ok | ok | ok | vivo | — |
| fn_imponibile_riga | forma: C2,C3,data | ok | ok | vivo | COMMENT con brief e «oggi» (D-27) |
| fn_natura_e_merce | manca | — | ok | vivo | D-31 (concetto di dominio) |
| fn_note_riga_testata | manca | — | ok | vivo | D-31 |
| fn_note_righe_copia | manca | — | ok | vivo | D-31 |
| fn_regime_fiscale_documento | forma: C2,C3,data | ok | ok | vivo | — |
| fn_ricalcola_prezzo_padre_da_componenti | forma: C2,C3,C4,C5,C6,data | falsa | sospetto | vivo | la pagina mostra ancora la formula vecchia (D-11); prezzo scritto sotto un padre senza prezzo proprio (D-4) |
| fn_riga_posizione_in_coda | manca | — | ok | vivo | copia della ricerca FK→testata (D-23) |
| fn_riga_sezione_documento | manca | — | ok | vivo | D-31 (concetto di dominio: le sezioni) |
| fn_righe_posizioni_applica | manca | — | ok | vivo | D-23 |
| fn_scrivi_riga_da_jsonb | forma: C2,C3 | ok | ok | vivo | BB generico, fuori tema per l'area |
| trgfn_componenti_calcola_quantita | forma: C5,C6,data | falsa | sospetto | vivo (5 trg) | D-5, D-10 |
| trgfn_componenti_check_prezzo_obbligatorio | forma: C2,C4,C5,C6,data | ok | ok | vivo (5 trg) | regola ricopiata in 2 init (D-24); COMMENT con «(444)» (D-28) |
| trgfn_componenti_guard_coerenza_bom | ok | stantia | sospetto | vivo (5 trg) | gira su ogni UPDATE (D-6); la pagina cita E_DOC_COMPONENTE_NON_ESPOSTO, ritirato; vicino a D-22 |
| trgfn_componenti_guard_obbligatorio | forma: C2,C4,C5,C6,data | ok | ok | vivo (5 trg) | COMMENT con «(443)» (D-28) |
| trgfn_componenti_guard_pending | forma: C5,data | falsa | difetto | vivo (2 trg) | denylist rimasta indietro (D-1); 3 copie vive in vendite (D-21); D-13 |
| trgfn_componenti_propaga_qta | forma: C5,C6,data | falsa | ok | vivo (5 trg) | la pagina dice ancora «UPDATE OF quantita» (D-9) |
| trgfn_componenti_ricalcola_padre | forma: C5,C6,data | falsa | ok | vivo (5 trg) | D-12 |
| trgfn_doc_guard_listino_con_righe | forma: C2,C3,C5,data | ok | ok | vivo | gemello testuale di _listino_documento: regola diversa, scartato |
| trgfn_doc_righe_guard_data_consegna | forma: C2,C5,data | ok | ok | vivo | D-25 |
| trgfn_doc_testata_guard_data_consegna_righe | forma: C2,C5,data | ok | ok | vivo | D-25 |
| trgfn_listini_righe_comp_guard_coerenza_bom | forma: C2,C4,C5,C6 | ok | ok | vivo (1 trg) | D-22 |
| trgfn_qta_from_operativa | ok | ok | sospetto | vivo (6 trg) | l'UPDATE ignora il cambio d'articolo (D-2) |
| trgfn_righe_default_erogazione_da_articolo | manca | — | ok | vivo (2 trg) | D-31 |
| trgfn_righe_default_fonte_qta | forma: C1 | falsa | ok | vivo (2 trg) | D-8 |
| trgfn_righe_default_periodicita_da_listino | manca | — | ok | vivo (2 trg) | il «solo se vuota» sta nel WHEN del trigger, non nel corpo: coerente; D-31 |
| trgfn_righe_default_posizione_descrizione | manca | — | ok | vivo (7 trg) | D-31 (lo racconta già la guida) |
| trgfn_righe_guard_articolo_ammesso | forma: C2,C3,C6 | ok | ok | vivo (7 trg) | non è montato su resi_righe (domanda 6) |
| trgfn_righe_guard_erogazione_obbligatoria | forma: C2,data | falsa | ok | vivo (2 trg) | «oggi OVERRIDE e AGGIUNTA» (D-15); famiglia gemella: D-22b |
| trgfn_righe_guard_esclusione_immutabile | forma: C2,data | ok | ok | vivo (2 trg) | — |
| trgfn_righe_guard_esclusione_senza_dati | forma: C2,data | falsa (COMMENT) | ok | vivo (2 trg) | «_a05_» invece di _a03_ (D-18) |
| trgfn_righe_guard_pending | forma: C2,C3,C5,data | ok | ok | vivo (3 trg) | il modello giusto per D-21 (allowlist) |
| trgfn_righe_guard_periodicita_canone | forma: C2,C3 | ok | ok | vivo (2 trg) | D-22b |
| trgfn_righe_guard_posizione | manca | — | ok | vivo (5 trg) | D-31 |
| trgfn_righe_guard_quantita_per_fonte | manca | — | ok | vivo (2 trg) | D-22b, D-31 |
| trgfn_righe_natura_vendita | forma: C2,C3,C6,data | ok | ok | vivo (3 trg) | D-30 |
| trgfn_righe_rinumera_dopo_cancellazione | manca | — | ok | vivo (5 trg) | D-31 |

Nessun oggetto dell'area è morto: tutti hanno chiamanti DB o trigger montati.

### 2. Scoperte

#### CODICE

**D-1 — `trgfn_componenti_guard_pending`: la denylist ha perso tre colonne.** *Verificato.*
Il corpo blocca in PENDING un elenco fisso di colonne e dice da sé: «Se la tabella viene estesa con nuove colonne
struttura, aggiornare la denylist». Su `vendite.contratti_righe_componenti` e
`offerte_commerciali_eccezioni_componenti` sono arrivate `listino_versione_id`, `listino_riga_id` e
`prezzo_resolver_context`, e nell'elenco non ci sono: con un prezzo in attesa di approvazione si cambia la provenienza
del prezzo. Il gemello di riga `trgfn_righe_guard_pending` usa un'allowlist su `to_jsonb` e non ha questo problema.
*Proposta*: un solo guard ad allowlist per tutti i componenti (vedi D-21).

**D-2 — `trgfn_qta_from_operativa`: un UPDATE che cambia l'articolo non ricalcola niente.** *Sospetto (la logica è
verificata sul corpo, l'effetto non è stato eseguito).*
L'uscita anticipata dell'UPDATE guarda solo `qta_operativa`, `uom_operativa_id` e `factor_to_base` («IF TG_OP =
'UPDATE' AND NEW.qta_operativa IS NOT DISTINCT FROM OLD… RETURN NEW»). Su `preventivi_righe`, `ordini_righe`,
`ddt_righe` e `contratti_righe` l'`articolo_id` si cambia in bozza: non è fra i lucchetti di
`dbops.automation_lock_columns`, e `trgfn_righe_guard_articolo_ammesso` e `trgfn_righe_natura_vendita` gestiscono
proprio quel cambio. Così la riga tiene l'unità e il fattore dell'articolo vecchio, e la quantità base resta
calcolata con quelli: la fotografia del fattore appartiene all'articolo, non alla riga. Allo stesso modo, un UPDATE
che porta la fonte a `FISSA` senza `qta_operativa` lascia `quantita` NULL senza `E_QTA_MISSING`, mentre
all'INSERT lo stesso caso è rifiutato.
*Proposta*: il cambio d'articolo (e il passaggio a una fonte che porta la quantità) entrano nella condizione che
rilegge il fattore. Prima va provato con un pgTAP sul controesempio. Domanda 1.

**D-3 — `fn_check_riga_erogazione`: motivi senza `reason_key`.** *Verificato.*
Costruisce i suoi due motivi (`E_RIGA_TIPOLOGIA_FUORI_UTILITY`, `E_RIGA_EROGAZIONE_FUORI_PERIMETRO`) senza la chiave
`reason_key` (0 occorrenze nel corpo). `fn_check_articolo_riga_su_contesto` li concatena nel proprio array, quindi
l'uscita di `fn_check_articolo_riga` non rispetta il contratto «{codice, reason, reason_key, dettaglio, valori}»
scritto nel suo COMMENT. Lo stesso vale per il `motivo_riga` di `fn_check_righe_documento`, di cui il COMMENT di
`fn_check_riga_documento_su_contesto` dice «col suo codice e la sua reason_key». Il frontend riceve un motivo che non
sa tradurre.
*Proposta*: aggiungere `reason_key` (`vendite.righe.articolo_reason.tipologia_fuori_utility` /
`…erogazione_fuori_perimetro`) e le chiavi i18n. Va scritto nel brief come richiesta al FE.

**D-4 — Componenti sotto una riga senza prezzo proprio: nessun guard di tabella.** *Sospetto.*
`fn_ricalcola_prezzo_padre_da_componenti` (AFTER su ogni componente) scrive sul padre `prezzo_unitario`,
`origine_prezzo = 'COMPONENTI'` e i campi listino a NULL. Su `contratti_righe` e `offerte_commerciali_eccezioni` i CHECK
`chk_*_prezzo_per_tipo_eccezione` vogliono il prezzo NULL su `ADESIONE` ed `ESCLUSIONE`. La regola «niente componenti
sotto ADESIONE ed ESCLUSIONE» sta solo nel verbo `vendite.fn_offerta_eccezione_componenti_init` («rev 2026-10-29 …
anche l'ADESIONE»). Nessun trigger delle tabelle `*_componenti` la tiene. Un INSERT diretto (o un altro verbo) finisce
in un 23514 grezzo, oppure, sull'ESCLUSIONE, in un `E_CONTRATTO_ESCLUSIONE_NON_MODIFICABILE` che parla d'altro.
*Proposta*: un guard `a10` sui componenti con un codice del catalogo, oppure la regola dentro
`trgfn_componenti_guard_coerenza_bom`. Domanda 2.

**D-5 — Kit sotto un padre senza quantità: due risposte diverse.** *Sospetto.*
`trgfn_componenti_calcola_quantita` scrive `coeff_qta_snapshot * COALESCE(v_qta_padre, 1)`. Il padre ha `quantita`
NULL quando la fonte è a valle (contratti, eccezioni d'offerta: colonna nullable, `trgfn_qta_from_operativa` la porta
a NULL). L'init dell'offerta invece non crea componenti su un padre a quantità NULL. Se la fonte cambia dopo, il
`propaga_qta` scrive `coeff * NULL`, ma il BEFORE `calcola_quantita` lo riscrive come `coeff * 1`. Il risultato è un
componente che dichiara una quantità mentre il padre non ne ha.
*Proposta*: decidere il modello (domanda 3), poi una sola regola nei due punti.

**D-6 — `trgfn_componenti_guard_coerenza_bom` rigiudica il catalogo a ogni UPDATE.** *Sospetto.*
Il trigger è `BEFORE INSERT OR UPDATE` senza elenco di colonne. Il guard 4 chiede `catalogo.fn_distinta_alla_data`
(legame `attivo` e in vigore alla data della testata). Anche gli UPDATE interni, come `propaga_qta` su un cambio di
quantità del padre o un cambio di prezzo, rigiudicano quindi il legame vivo del catalogo. La guida distinta-dei-kit
§5 dice: «Da lì in poi il documento tiene la sua copia, e una versione nuova della distinta non cambia i documenti
già scritti». Un'offerta con `validita_dal` futura, dopo la chiusura del legame, non si lascia più toccare.
*Proposta*: `UPDATE OF articolo_componente_id, componente_id, <fk padre>`. Domanda 4.

**D-7 — Prefissi accorciati: la fase non ordina i trigger.** *Verificato sull'ordine. L'effetto non è stato provato.*
linee-guida-trigger (riga 105): «Il prefisso è il nome intero della tabella». Ordini letti da `pg_trigger`:
* `*_righe_componenti` (contratti, preventivi, ordini, ddt): `trg_contrighe_comp_a10_*`, `trg_prevrighe_comp_*`,
  `trg_ordrighe_comp_*` e `trg_ddtrighe_comp_*` (prezzo obbligatorio, obbligatorio, a20 provenienza) girano **dopo**
  `…_m50_calcola_quantita`, l'audit e il `gen_tx_id`. Sulle offerte (`trg_offerte_commerciali_eccezioni_componenti_*`)
  l'ordine è quello giusto. Su tabelle gemelle l'ordine è quindi diverso.
* `offerte_commerciali_eccezioni`: gli 11 trigger `trg_offerte_eccezioni_a10_*` dell'area girano dopo
  `…_audit_data_user_upd` e `…_gen_tx_id_ins_upd`. Su `contratti_righe`, che è gemella, girano prima.
*Proposta*: rinominare col prefisso intero, nella stessa sessione in cui si toccano quelle tabelle. Il presidio
`test-immutabilita-parla-per-prima` oggi non li vede, perché non sono lucchetti.

#### DOC-FALSA

**D-8 — pagina `trgfn_righe_default_fonte_qta`.** *Verificato.*
(a) «La stessa lista … vive due volte: qui, e nel CHECK `chk_contrighe_coerenza_fonte_erogazione`»: quei CHECK non
esistono più, e la matrice è un dato (`config.erogazioni_fonti`). (b) Nella tabella dei default, «qualsiasi altro,
`NULL` compreso → FISSA»: il corpo lascia la fonte NULL e lo dice («prima diventava FISSA»). (c) «la colonna è
`NOT NULL`»: è nullable. (d) «Gli errori arrivano dai CHECK di tabella»: la fonte fuori perimetro la rifiuta
`trgfn_righe_guard_erogazione_perimetro` (`fn_check_riga_erogazione`). (e) La matrice ricopiata «al 2026-10-31» è
una fotografia di dati. (f) Non nomina `trgfn_righe_default_erogazione_da_articolo`, che riallinea la fonte prima di
lei. *Proposta*: riscrivere la pagina.

**D-9 — pagina `trgfn_componenti_propaga_qta`.** *Verificato.* Scrive «AFTER UPDATE OF quantita … efficiente — il
trigger non scatta per UPDATE su altre colonne». Il montaggio è `AFTER UPDATE … WHEN (OLD.quantita IS DISTINCT FROM
NEW.quantita)`, ed è proprio la correzione del difetto (UPDATE OF non vede la colonna riscritta da un BEFORE).

**D-10 — pagina `trgfn_componenti_calcola_quantita`.** *Verificato.* Spiega il `COALESCE(v_qta_padre, 1)` così: «se
il padre non viene trovato (situazione teoricamente impossibile)». In realtà il caso vero è il padre con quantità NULL
(D-5). L'ordine «guard `_a10_` → calcola `_m50_` → audit → tx_id» è falso su 4 tabelle su 5 (D-7).

**D-11 — pagina `fn_ricalcola_prezzo_padre_da_componenti`.** *Verificato.* La sezione «Algoritmo» mostra ancora
`COALESCE(SUM…, 0)` e dice «Nessun componente attivo → 0: COALESCE gestisce…», e così contraddice il proprio
riquadro «tre casi». Non dice che la funzione scrive anche la provenienza (`origine_prezzo = 'COMPONENTI'`, listino
NULL). Parla di «4 sorgenti», ma le tabelle sono 5 (manca l'offerta).

**D-12 — pagina `trgfn_componenti_ricalcola_padre`.** *Verificato.* Descrive il prezzo come una SUM pura (manca il
caso NULL). Cita `trgfn_preventivi_righe_guard_pending`, che non esiste: oggi è `script.trgfn_righe_guard_pending`.

**D-13 — `trgfn_componenti_guard_pending`, pagina e COMMENT.** *Verificato.* «generalizzazione di 5 guard
domain-specific»: è montata su 2 tabelle, e le altre 3 copie sono vive (D-21). Il COMMENT porta «Rev 2026-05-26»; la
pagina cita il changeSet `20260526-23-12`.

**D-14 — `fn_check_esclusione_articolo_documento`.** *Verificato.* Il COMMENT e il commento nel corpo nominano il
consumatore `script.trgfn_righe_guard_esclusione_figlio_bundle`, che non esiste. Oggi la regola arriva da
`fn_check_articolo_riga_su_contesto` → `trgfn_righe_guard_articolo_ammesso`, e la pagina ha ragione. La pagina dice
«(`CONTRATTO`, `OFFERTA`)», ma il codice è `OFFERTA_COMMERCIALE`. Dice anche «valido **oggi** nella versione», mentre
il corpo legge `greatest(fn_data_operativa(), lv.valido_dal)`; il COMMENT su questo è corretto.

**D-15 — `trgfn_righe_guard_erogazione_obbligatoria`, COMMENT e pagina.** *Verificato.* «ogni tipo che non è
ESCLUSIONE: oggi OVERRIDE e AGGIUNTA». L'enum ha anche `ADESIONE`, che si fattura e vuole l'erogazione. La pagina
cita solo OVERRIDE e AGGIUNTA.

**D-16 — COMMENT di `fn_check_riga_erogazione`.** *Verificato.* «di offerta (OFFERTA)»: il codice accetta solo
`OFFERTA_COMMERCIALE` e per il resto solleva `E_DOC_TIPO_NON_GESTITO`.

**D-17 — pagina `fn_check_articolo_riga`.** *Verificato.* La pagina si contraddice. Prima scrive che senza distinta
vuol dire «senza un legame attivo in vigore oggi o in futuro» (`fn_articolo_padre_di_distinta_da_oggi`, ed è ciò che
fa il corpo). Poco sotto scrive: «“vuoto” vuol dire nessun legame attivo nella distinta, **a qualunque data**». La
seconda frase è quella vecchia.

**D-18 — COMMENT di `trgfn_righe_guard_esclusione_senza_dati`.** *Verificato.* «l'UPDATE di un'esclusione lo rifiuta
il guard _a05_»: è `trgfn_righe_guard_esclusione_immutabile`, fase `_a03_`, come dice la pagina di quel guard.

**D-19 — COMMENT di `fn_esigibilita_iva`.** *Verificato, minore.* Fra i chiamanti nomina
`vendite.fn_esigibilita_iva_fattura`, che passa invece da `fn_esigibilita_iva_documento`, e tace
`vendite.trgfn_fatture_righe_guard_normalize`, che la chiama direttamente.

**D-20 — Pagine con codici d'errore ritirati o mancanti.** *Verificato.* La pagina di
`trgfn_componenti_guard_coerenza_bom` racconta `E_DOC_COMPONENTE_NON_ESPOSTO`, che non è nel catalogo, come regola
passata fuori da «Note di migrazione». La pagina di `trgfn_listini_righe_comp_guard_coerenza_bom` conserva il
«Guard 5» IVA come tabella barrata e storico di changeSet nel corpo: va in «Note di migrazione».

#### MORTO

Nessuno. Le tre copie `vendite.trgfn_{preventivi,ordini,ddt}_righe_componenti_guard_pending` non sono morte: sono
montate (D-21).

#### DUPLICATO / BB

**D-21 — Guard del prezzo in attesa sui componenti: quattro copie e due strategie.** *Verificato.*
`script.trgfn_componenti_guard_pending` (denylist, montata su contratti e offerte) dichiara di aver generalizzato i
guard di dominio. Però `vendite.trgfn_preventivi_righe_componenti_guard_pending`,
`vendite.trgfn_ordini_righe_componenti_guard_pending` e `vendite.trgfn_ddt_righe_componenti_guard_pending` sono vivi e
montati: stesso corpo, colonna FK scritta nel codice (diff letto). Per la riga intera esiste già
`script.trgfn_righe_guard_pending`, ad allowlist e robusta alle colonne nuove. Per la regola del 2 deve restare una
sola sede.
*Proposta*: `trgfn_righe_guard_pending` diventa il guard unico (o una sua sorella con il codice
`E_COMPONENTE_PREZZO_PENDENTE` passato dal montaggio), montato sulle 5 tabelle `*_righe_componenti`. Le 3 copie
`vendite` e la denylist si ritirano nello stesso cantiere. Chiude anche D-1.

**D-22 — Coerenza del legame di distinta: documento contro listino.** *Verificato (significato).*
`trgfn_componenti_guard_coerenza_bom` (righe dei documenti) e `trgfn_listini_righe_comp_guard_coerenza_bom` (prezzi
bundle) dicono in parte la stessa regola: «il legame esiste, è del padre, il figlio coincide, il padre è composito».
Le differenze sono vere: il documento la giudica alla data della testata (`fn_distinta_alla_data`), il listino affida
il periodo alla FK temporale e controlla solo `attivo`. Il padre il documento lo ricava dalla riga, il listino lo
porta in colonna. I codici divergono (quattro `E_DOC_COMPONENTE_*` contro un solo `E_LISTINO_COMPONENTE_COERENZA_BOM`,
che porta la causa come testo libero `format(...)` nei valori del messaggio).
*Proposta*: un BB `fn_check_legame_distinta(articolo_componente_id, padre, figlio[, data])` che restituisce i motivi.
I due guard sollevano il primo motivo. Candidato, non urgente.

**D-22b — Famiglia `trgfn_righe_guard_erogazione_obbligatoria` / `_periodicita_canone` / `_quantita_per_fonte`
(somiglianza testuale 0,86–0,93).** *Verificato: scelta voluta, scartato come duplicato.* Ognuna ha un predicato
diverso, un codice suo (`E_RIGA_EROGAZIONE_OBBLIGATORIA`, `E_RIGA_CANONE_SENZA_PERIODICITA`,
`E_RIGA_QUANTITA_CON_FONTE_A_VALLE`) e un `campo` suo, e ha come rete un CHECK speculare (verificati tutti e tre). La
somiglianza viene dall'impalcatura di `fn_log_and_raise_error`. Fonderle vorrebbe dire passare il predicato come dato,
cioè SQL dinamico, che è peggio. Osservazione minore, senza effetto: `_erogazione_obbligatoria` non ha `WHEN` sul
trigger, mentre `_periodicita_canone` ce l'ha e ripete il test nel corpo. La stessa conclusione vale per
`trgfn_doc_guard_listino_con_righe` / `trgfn_doc_guard_listino_documento` (0,926): due regole diverse con lo stesso
involucro.

**D-23 — La testata di una tabella di righe, cercata dalla FK, in due copie.** *Verificato.*
`fn_riga_posizione_in_coda` e `fn_righe_posizioni_applica` hanno la stessa query su `pg_constraint` (FK a una colonna
da `v_fk` → `confrelid`, `attname`) e lo stesso lucchetto `FOR NO KEY UPDATE` sulla testata. Il lucchetto è anche,
scritto a mano, in `vendite.fn_documento_riga_scambia`.
*Proposta*: un BB `script.fn_testata_della_riga(p_tabella, p_colonna) RETURNS (testata regclass, colonna name)`.

**D-24 — «Componente obbligatorio a prezzo zero» ricopiato nei verbi.** *Verificato.*
`vendite.fn_contratto_riga_componenti_init` e `vendite.fn_offerta_eccezione_componenti_init` sollevano da sé
`E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO` («IF v_prezzo = 0 AND v_comp.obbligatorio»). È la regola di
`trgfn_componenti_check_prezzo_obbligatorio`, che scatta comunque sull'INSERT. *Proposta*: togliere il controllo dai
verbi, oppure dire nel verbo perché deve parlare prima del trigger. Le due init sono a loro volta quasi gemelle (fuori
area).

**D-25 — Il fallback dell'etichetta del documento, in 3 punti.** *Verificato.*
`COALESCE(v_etichetta, initcap(…documento…) || ' #' || id)` dopo `fn_get_stato_testata_documento` sta in
`fn_articolo_riga_contesto`, `trgfn_doc_righe_guard_data_consegna` e `trgfn_doc_testata_guard_data_consegna_righe`.
*Proposta*: il fallback va dentro `fn_get_stato_testata_documento`, oppure in un BB `fn_etichetta_documento`.

**D-26 — L'elenco chiuso «documento → tabella delle righe, FK».** *Osservazione.* L'elenco sta in
`fn_documento_riga_vicina` (quattro rami statici, scelti per scendere l'indice) e in `vendite.fn_documento_riga_scambia`
(una `VALUES`). Un quinto documento con le frecce va aggiunto in due posti. Si può tenere, ma va dichiarato nei due
COMMENT.

#### DOC-STANTIA

**D-27 — COMMENT con brief, changeSet, «rev» o «oggi».** *Verificato.* (Il cancello dei COMMENT ricreati li boccia.)
fn_arrotonda_importo, fn_check_articolo_riga («oggi»), fn_check_articolo_riga_su_contesto («oggi»),
fn_check_esclusione_articolo_documento («oggi»), fn_check_prezzi_autorizzati, fn_check_prezzi_in_attesa,
fn_check_riga_documento_su_contesto, fn_check_riga_erogazione, fn_check_righe_documento, fn_esigibilita_iva,
fn_esigibilita_iva_documento, fn_imponibile_riga, fn_natura_e_merce, fn_regime_fiscale_documento,
fn_scrivi_riga_da_jsonb, trgfn_componenti_check_prezzo_obbligatorio, trgfn_componenti_guard_obbligatorio,
trgfn_componenti_guard_pending, trgfn_componenti_propaga_qta, trgfn_doc_guard_listino_con_righe,
trgfn_righe_default_erogazione_da_articolo, trgfn_righe_default_fonte_qta, trgfn_righe_default_periodicita_da_listino,
trgfn_righe_guard_erogazione_obbligatoria, trgfn_righe_guard_esclusione_senza_dati,
trgfn_righe_guard_periodicita_canone, trgfn_righe_guard_quantita_per_fonte, trgfn_righe_natura_vendita (28).
*Proposta*: COMMENT al presente; la provenienza va in «Note di migrazione» della pagina.

**D-28 — Numeri al posto dei codici.** *Verificato.* `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO (444)` e
`E_DOC_COMPONENTE_OBBLIGATORIO (443)` nei COMMENT dei due guard dei componenti: sono id di riga del catalogo, che
nessuno legge.

**D-29 — Commenti nel corpo con nomi di brief e changeSet.** *Osservazione.* Per esempio
`trgfn_righe_default_erogazione_da_articolo` (§D.4, 20261007-66, F-7), `trgfn_righe_guard_quantita_per_fonte` («Rev
2026-10-21 (brief…§I.1)») e `fn_fonte_porta_quantita`. Non sono documentazione pubblicata, ma alla prossima
riscrittura conviene ripulirli.

**D-30 — «Oggi» nella pagina `trgfn_righe_natura_vendita`.** *Sospetto.* «Oggi la scrivono solo i tre verbi DB … il
backend non conosce la colonna». È un'affermazione sul BE senza riscontro (in `backend/` la colonna compare, almeno
sul lato catalogo). Va riscritta come regola: «il modo CHIAMANTE si fida di chi scrive», senza il censimento.

#### DOC-MANCANTE

**D-31 — 21 oggetti senza pagina `manual/`.** Il COMMENT c'è per tutti ed è sostanzioso (tranne D-14, D-16, D-18).
Ecco cosa dovrebbe raccontare ciascuna pagina:
* **Concetti di dominio** (pagina vera):
  * `fn_natura_e_merce`: «merce = va all'ordine», sulla natura congelata.
  * `fn_riga_sezione_documento`: le due sezioni (articoli, oneri) e perché un onere sta dopo.
  * `fn_check_riga_erogazione`: il perimetro erogazione × fonte dell'articolo, e la tipologia contro la utility.
  * `fn_check_riga_documento_su_contesto`: la riga intera, articolo più erogazione.
  * `fn_check_righe_documento`: le righe già scritte, rigiudicate al passo successivo.
  * `fn_check_righe_offerta_in_ordine`: «Genera ordine» spiega il no prima del clic.
  * `fn_check_offerta_kit_con_componenti`: un kit con prezzo suo vuole i componenti.
  * `fn_check_ordine_riga_data_consegna_confermata`.
  * `fn_check_ddt_riga_correggi_qta_evasa`.
  * `trgfn_righe_default_erogazione_da_articolo`: la riga eredita l'erogazione dall'articolo, e la scelta
    dell'operatore vince.
  * `trgfn_righe_default_periodicita_da_listino`: ADESIONE e OVERRIDE ereditano la periodicità dal listino.
  * `trgfn_righe_guard_quantita_per_fonte`: con una fonte a valle la riga non porta quantità.
* **Dettagli interni**, già raccontati dalla guida righe-del-documento (basta una pagina breve che rimandi):
  `fn_check_documento_riga_scambiabile`, `fn_documento_riga_vicina`, `fn_riga_posizione_in_coda`,
  `fn_righe_posizioni_applica`, `trgfn_righe_guard_posizione`, `trgfn_righe_rinumera_dopo_cancellazione`,
  `trgfn_righe_default_posizione_descrizione`, `fn_note_riga_testata`, `fn_note_righe_copia`.

### 3. Guide

| guida / nota | esito |
| --- | --- |
| guide/righe-del-documento.md | **coerente**: posto, sezione, frecce, rinumerazione, descrizione dall'articolo e note corrispondono ai corpi. Minore: «la descrizione è sempre presente, se non la dà chi scrive è quella dell'articolo». Su `fatture_righe` l'articolo è nullable, e senza articolo né descrizione resta il NOT NULL grezzo |
| guide/distinta-dei-kit.md | **coerente** nel testo. Il §5 («il documento tiene la sua copia») è **contraddetto in parte dal codice**: D-6. Decide Tid (domanda 4) |
| guide/iva-risolutore-di-riga.md | **coerente** con `fn_esigibilita_iva` (cliente non noto → NULL/NULL, scissione → S). Non nomina gli oggetti dell'area |
| guide/unita-di-misura.md | **coerente** sul §5. Tace sul cambio d'articolo con quantità invariata (D-2): si aggiorna quando Tid avrà deciso (domanda 1) |
| guide/gestione-listini.md | **guida indietro**: §6.1 «bloccata da `trgfn_<sorgente>_righe_componenti_guard_pending`» descrive le copie per dominio (D-21) e non dice che su contratti e offerte il guard è generico. §5.2.1 «ricalcolato … come `SUM(prezzo_componente × coeff)`» tace il caso NULL (prezzo che manca su un componente) e la provenienza `COMPONENTI` |
| guide/gestione-contratti.md, gestione-offerte-commerciali.md, gestione-preventivi.md, gestione-ordini.md, gestione-ddt.md, uso-di-obsoleto.md | **coerenti** per le righe che nominano oggetti dell'area (link e descrizione in mezza riga) |
| guide/gestione-dei-pagamenti.md | **coerente**: i motivi delle check di riga contabile coincidono |
| guide/fatturazione.md | **coerente** su `fn_arrotonda_importo` |
| dbzero/magazzino/_dominio-magazzino.md, guide/gestione-magazzino.md | non approfondite (`fn_check_riga_magazzino` letta solo di corsa) |

### 4. Domande per Tid (decisioni di modello)

1. **Cambio d'articolo su una riga di documento (D-2)**: unità e fattore sono una fotografia dell'articolo. Se
   l'articolo cambia, si rilegge tutto (unità base del nuovo articolo, fattore alla data), oppure il cambio d'articolo
   è vietato quando c'è una fotografia?
2. **Componenti sotto una riga senza prezzo proprio (D-4)**: «niente componenti sotto ADESIONE ed ESCLUSIONE»
   diventa una regola di tabella, con un guard e un codice, o resta del solo verbo?
3. **Kit su una riga a quantità a valle (D-5)**: un kit su una riga a fonte LETTURE/MANUALE/TIMESHEET è ammesso? Se
   sì, che quantità hanno i componenti (NULL o il coefficiente)? Oggi l'init dice «nessun componente» e il trigger
   dice «coeff × 1».
4. **Coerenza del componente di documento con la distinta (D-6)**: si giudica solo quando il legame nasce o cambia,
   come dice la guida, oppure a ogni modifica del componente?
5. **Guard unico del prezzo in attesa (D-21)**: componenti e righe tengono due codici (`E_COMPONENTE_PREZZO_PENDENTE`
   / `E_RIGA_PREZZO_PENDENTE`) o ne basta uno?
6. **Resi**: `trgfn_righe_guard_articolo_ammesso` non è montato su `vendite.resi_righe`, e
   `fn_articolo_riga_contesto` non conosce `RESO_VENDITA`. È voluto (il reso eredita dalla bolla) o è un buco?


## Rapporto EH — sorgente polimorfa, segment key, check di dominio (pagamenti, magazzino, titoli IVA, utility, catasto, conti)

* Area: `EH_sorgente_e_domini` — **42 oggetti** (38 funzioni, 4 viste), tutti in `script`
* Data: 2026-12-20 — sola lettura; corpi letti da `pg_get_functiondef` / `pg_get_viewdef` su dbdev
* Fuori perimetro ma letti: i tre changeSet non committati `20261219-27/-28/-29` (§ DUPLICATO/BB)

⚠️ **Nota per chi aggrega**: `chiamanti.tsv` non vede i chiamanti `BEGIN ATOMIC` (il loro `prosrc` è vuoto).
`fn_segment_key_riga` vi risulta a zero chiamanti, ma `pg_depend` dà `vendite.fn_af_merce_per_riga` e
`dbops.fn_pgtap_provenienza_da_chiave`. Ogni «candidato morto» delle altre aree va riverificato su `pg_depend`
(`refclassid = 'pg_proc'`), non solo sui corpi.

---

### 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note |
| --- | --- | --- | --- | --- | --- |
| fn_bersaglio_di_riga | ok (link a `/dbops/manual/` invece della scheda) | stantia | ok | vivo | COMMENT e pagina nominano 2 chiamanti su 7 (EH-10) |
| fn_check_sorgente_chiudibile | ok | ok | ok | vivo | corpo: «Da L5», «fino al 2026-09-09» |
| fn_fonte_porta_quantita | manca | COMMENT stantio | ok | vivo | brief, F-1.3, id changeSet nel COMMENT |
| fn_get_sorgente_emittente_sr_id | ok | ok | ok | vivo | preambolo duplicato con le due nuove (EH-12) |
| fn_get_testata_id_di_riga | forma: C3,C5,C6,data | **falsa** | ok | vivo | codici tipo vecchi; elenco duplicato del catalogo (EH-5, EH-13) |
| fn_segment_key | manca | COMMENT incompleto | **difetto** | vivo | il segmento `:A:` si compone fuori dal BB (EH-2) |
| fn_segment_key_riga | manca | COMMENT con brief | ok | vivo | 2 chiamanti `BEGIN ATOMIC` che chiamanti.tsv non vede |
| fn_segment_key_sorgente | manca | COMMENT con brief/«L2e-2» | ok | vivo | |
| fn_segment_key_uid | manca | ok | ok | vivo | documenta `:A:`, che il costruttore non conosce |
| fn_sorgente_chiave | manca | ok | ok | vivo | |
| fn_sorgente_chiave_id | ok | ok | ok | vivo | gemella per specie di _uuid: scelta voluta |
| fn_sorgente_chiave_uuid | ok | stantia | ok | vivo | «tabelle con la chiave in testo» non esistono più (EH-20) |
| fn_sorgente_documento | manca | ok | ok | vivo | BB centrale, senza pagina |
| fn_sorgente_documento_da_chiave | manca | ok | ok | vivo | |
| fn_sorgente_guard_argomenti | manca | ok | ok | vivo | dettaglio interno |
| fn_sorgente_guard_montaggi | manca | ok | ok | vivo | dettaglio interno |
| fn_sorgente_provenienza | manca | ok | ok | vivo | 13 chiamanti, la guida non la nomina (GUIDA) |
| trgfn_guard_sorgente | manca | ok | ok | vivo | montato su 19 tabelle |
| trgfn_sorgente_in_uscita | manca | ok | ok | vivo | montato su 34 tabelle |
| vw_flusso_doc_sorgente | manca | ok | ok | vivo (BE) | gemella di vw_pratica_doc_sorgente |
| vw_lotto_documento_righe | forma: C2,C3,C6,data | stantia | ok | vivo | nomina un BB diverso da quello che usa (EH-17) |
| vw_pratica_doc_sorgente | ok | ok | ok | vivo | |
| vw_stato_sorgente | ok | ok | ok | vivo | |
| fn_check_accredito_annullabile | forma: C2,C3,C6,data | ok | ok | vivo | COMMENT con brief §45, C-3 |
| fn_check_annullo_movimento_titolo_iva | forma: C2,C3,data | COMMENT stantio | **difetto** | vivo | guard di parametro con un codice di dominio (EH-1) |
| fn_check_contabile_validabile | ok | stantia | ok | vivo | «debito verso il FE» già chiuso (EH-18) |
| fn_check_disponibilita_uscita | ok | stantia (lieve) | ok | vivo | «la chiamano in due»: sono 4 (EH-21) |
| fn_check_ente_incasso_ritirabile | ok | ok | ok | vivo | |
| fn_check_importo_in_capienza | ok | ok | ok | vivo | |
| fn_check_magazzino_ritirabile | ok | ok | ok | vivo | INVOKER sotto RLS per emittente: corretto (magazzino di un solo emittente) |
| fn_check_scadenza_di_fattura | ok | **falsa** (lieve) | ok | vivo | regola sul `search_path` inventata; un chiamante non citato (EH-9) |
| fn_check_utility_istanza_coerenza | forma: C2,C3,C4,C5,data | ok | ok | vivo | link `/it/guide/…` e `/vendite/manual/…` |
| fn_clone_catasto_from_parent_by_istanza | forma: C2,C3,C4,C5,C6 | **falsa** | ok | vivo | la pagina dice che solleva, il codice risponde NULL (EH-6) |
| fn_conti_soggetto_ruolo_azienda | manca | COMMENT incompleto | ok | vivo | un chiamante non citato (EH-22) |
| fn_get_catasto_source_by_istanza | forma: C4,C5,C6,data | **falsa** | sospetto | vivo (solo dal clone) | VOLATILE giustificato male, owner `titodb` (EH-3, EH-8) |
| fn_get_contabile_stato_origine | ok | ok | ok | vivo | |
| fn_get_conto_bancario_predefinito | forma: C1,C2,C3,C4,C5,C6 | **falsa** | ok | **morto** (solo pgTAP) | la guida la prescrive (EH-7, EH-11) |
| fn_get_sistemazione_di_contabile | ok per il controllo meccanico | stantia | ok | vivo | «lotto 6», «D15-e» nel corpo; mancano Test e Codici |
| fn_guard_utility_tipo_ruolo | forma: C2,C3,C6,data | ok | ok | vivo | |
| fn_magazzino_dell_emittente | manca | ok | ok | vivo | |
| fn_normalizza_codice_bancario | manca | ok | ok | vivo (+BE) | |
| trgfn_guard_utility_tipo_ruolo_by_cols | forma: C5,C6,data,vedi-anche | ok | ok | vivo | corpo: «Fix: E_GENERICO → E_CODICE» |

---

### 2. Scoperte

#### CODICE

**EH-1 — `fn_check_annullo_movimento_titolo_iva`: il guard di parametro solleva un codice di dominio.** *verificato*
* Fatto: con `p_movimento_id IS NULL OR <= 0` il corpo solleva `E_TITOLO_IVA_ANNULLO_INCOERENTE`, e il commento
  accanto dice «quindi e' TECNICO». In `config.messaggi_errore` quel codice ha `causa` «La riga di annullo non
  corrisponde al movimento che dichiara di annullare»: è la regola di coerenza dell'annullo, non un chiamante rotto.
* Perché: un codice usato per due cose sono due codici (api.md §tassonomia, «leggere la funzione che solleva»).
  Il BE mappa lo status su un significato che, in questo ramo, non è quello vero.
* Proposta: un codice tecnico di chiamata (quello del dominio anagrafiche, o `E_PARAMETRO_INVALIDO` come le
  sorelle `fn_check_*`). La metà BE è da scrivere nel brief come richiesta.

**EH-2 — `fn_segment_key` si dichiara «il SOLO costruttore», ma un pezzo della grammatica si compone fuori.** *verificato*
* Fatto: `vendite.fn_contratto_canone_pezzi` scrive `v_uid_chiave := v_c.uid::text || ':A:' || p_articolo_id::text`
  e lo passa come `p_uid` a `script.fn_segment_key('CONTRATTO', v_uid_chiave, p_riga_id)`. Il COMMENT di
  `fn_segment_key` dà la grammatica `<sorgente>:<uid>[:R:<riga>][:D:<giorno>]`, senza `:A:`. Quello di
  `fn_segment_key_uid` invece la documenta: `[:R:<riga>][:A:<articolo>][:D:<giorno>]`.
* Perché: la chiave d'idempotenza ha un costruttore unico proprio perché la grammatica sta in un posto solo.
  Qui un segmento vive dentro un chiamante e passa da un parametro che si chiama `uid`, mentre i lettori
  (`_uid`, `_riga`) devono già sapere che esiste.
* Proposta: un parametro `p_articolo` in `fn_segment_key` (dopo `p_riga`), e il COMMENT con la grammatica intera.

**EH-3 — `fn_get_catasto_source_by_istanza`: lettura pura dichiarata VOLATILE, parametro `bigint` senza ancora.** *osservazione*
* Fatto: `vol=v` per un lookup senza scritture; `p_istanza_utilities_id bigint` senza `%TYPE`, mentre il chiamante
  `fn_clone_catasto_from_parent_by_istanza` è ancorato. Il clone rilegge già `parent_istanza_id` sotto `FOR UPDATE`,
  e poi la funzione sorgente lo rilegge una seconda volta.
* Perché: non è un errore sul modello: VOLATILE in lettura costa solo ottimizzazione. Lo segnalo perché la
  pagina lo motiva con una regola falsa (EH-8).
* Proposta: `STABLE` e `%TYPE` al prossimo giro sul catasto. Valutare se assorbirla nel clone, che è il suo unico
  chiamante.

#### DOC-FALSA

**EH-5 — pagina `fn_get_testata_id_di_riga`: i tipi ammessi non sono quelli del codice.** *verificato*
* Pagina: la tabella dei tipi elenca `OFFERTA`, `RESO`, `ORDINE`, `DDT`. Codice: rami `OFFERTA_COMMERCIALE`,
  `RESO_VENDITA`, `ORDINE_VENDITA`, `DDT_VENDITA`. Chi passa `'OFFERTA'` riceve `E_DOC_TIPO_NON_GESTITO`.
  Il COMMENT ha lo stesso problema: elenca i codici vecchi e li corregge solo in una «rev» in coda.
* Pagina: «Chi la chiama: solo `vendite.trgfn_doc_righe_lock_fuori_bozza`». La chiama anche
  `vendite.trgfn_ddt_riga_legame_guard`.
* Forma: blocco `sql` di esempio, sezione «Storia» con id di changeSet e brief, data assente.
* Proposta: riscrivere la pagina sui codici di `config.sorgenti`; il COMMENT al presente, senza storia.

**EH-6 — pagina `fn_clone_catasto_from_parent_by_istanza`: dice che solleva dove il codice tace.** *verificato*
* Pagina, §Logica punto 5 e §Gestione errori: «parent senza catasto agganciato → `fn_log_and_raise_error` con
  `CATASTO_SOURCE_NOT_FOUND`». Corpo: `IF v_src.id IS NULL THEN RETURN NULL` («no-op (non blocca il flusso
  cliente/istanza)»). Il COMMENT («ritorna NULL senza errore») e la guida `catasto-delle-istanze.md` («se non c'è,
  fine») stanno col codice: a sbagliare è solo la pagina.
* La pagina chiama inoltre il codice `ERRORE_PARAMETRI`; quello vero è `E_ERRORE_PARAMETRI`.

**EH-7 — pagina `fn_get_conto_bancario_predefinito`: «non replica la logica di priorità, la delega alla vista».** *verificato*
* Pagina, §Comportamento funzionale: «La funzione non replica la logica di priorità tra ruoli e soggetti: la delega
  interamente alla vista». È il contrario: la cascata in sei gradini (ruolo+istanza, ruolo, soggetto, poi gli stessi
  tre su `GENERICO`) sta nella funzione, e la guida dice della vista «non ne sceglie una». Il COMMENT parla di
  «cascata 7 livelli», ma i gradini sono sei più il «nessun conto».
* Forma: è la pagina più lontana dallo standard (C1–C6, titolo con la firma, tre blocchi `sql`).

**EH-8 — pagina `fn_get_catasto_source_by_istanza`: tre affermazioni false.** *verificato*
* «Volatilità dichiarata: VOLATILE (… coerente con funzioni che leggono tabelle)»: per una lettura la volatilità
  giusta è STABLE.
* «Owner: `titodb`»: il proprietario è `zeroerp_owner`.
* «Note per Test — casi minimi consigliati»: nessun pgTAP la chiama. La prova solo
  `test-simula-subentro.sql`, in modo indiretto.

**EH-9 — pagina `fn_check_scadenza_di_fattura`: una regola di progetto che non esiste.** *verificato*
* Pagina: «`SET search_path TO 'pg_catalog', 'pg_temp'` è obbligatorio, ed è la forma di ogni `SECURITY DEFINER`
  del progetto». Su dbdev 253 DEFINER su 300 hanno `public` nel path, comprese due di quest'area
  (`fn_get_sorgente_emittente_sr_id`, `fn_get_testata_id_di_riga`). Le linee guida (§ riga 272) regolano solo
  quando `public` serve. Non c'è rischio, perché `public` non è scrivibile da PUBLIC; è falsa l'affermazione.
* «Chi la usa: il guard della rata»: la legge anche `pagamenti.fn_get_saldo_rata`. Anche il COMMENT riporta
  marcatori come «S2-3 del cantiere incassi, decisione D14-b».

#### MORTO

**EH-11 — `fn_get_conto_bancario_predefinito`: nessun lettore, e la guida la prescrive.** *verificato*
* Fatto: zero chiamanti nei corpi e in `pg_depend`, nel BE (`backend/apps`) e nel FE; la chiamano solo 4 pgTAP.
  Il BE legge le candidate da `vw_conti_bancari_per_ruolo` per la tendina (`pagamenti_repository.py:2023`), che
  è un'altra domanda. `gestione-conti-bancari.md` dice «è la funzione che si interroga quando serve "il" conto» e,
  fra le buone pratiche, «Leggere il conto con `fn_get_conto_bancario_predefinito`». Il brief WIP
  `brief-incassi-riconciliazione-rate-promemoria.md` la prevede come risolutore.
* Proposta: decide Tid (domanda 3).

#### DUPLICATO / BB

**EH-12 — «Il documento di questo tipo, fail-closed»: lo stesso preambolo in tre funzioni, e presto in cinque.** *verificato (corpi vivi e YAML non committati)*
* Fatto: `fn_get_sorgente_emittente_sr_id` e le nuove `fn_get_sorgente_controparte_sr_id` e
  `fn_get_sorgente_altre_parti` (20261219-28/-29, non committate) hanno lo stesso preambolo di circa 40 righe:
  tipo `> 0`, poi `config.fn_sorgente_livelli`, `attivo`/tabella → `E_SORG_CONF`, chiave assente →
  `E_SORG_KEY_MISSING`, `fn_sorgente_documento` → id del documento, `EXECUTE format('SELECT t.%I … WHERE t.id = $1')`.
  `fn_sorgente_chiave` e `trgfn_guard_sorgente` ripetono gli stessi controlli di tipo e chiave, con gli stessi codici.
* Le copie già divergono:
  * documento assente: `E_SORG_EMITTENTE_NON_RISOLTO` nell'emittente, `E_SORG_NOT_FOUND` nella controparte;
  * l'emittente non controlla `codice_interno`/`key_selector` NULL, `fn_sorgente_chiave` sì.
* Due filosofie per la stessa domanda («quale colonna porta la parte X?»): l'emittente sceglie la colonna **per
  presenza** (tre nomi in ordine), la controparte **per dichiarazione** di catalogo (`controparte_selector`, e
  `fn_sorgente_colonna_parte` legge la FK). Oggi, per presenza, i tipi di magazzino e d'acquisto danno `E_SORG_CONF`
  alla domanda «chi lo emette».
* Sulle tre funzioni nuove: `fn_sorgente_colonna_parte` **non duplica** niente di `script`. Si sovrappone in
  parte a `dbops.fn_foreign_keys_info`, che però è di manutenzione e non filtra le FK a una colonna né il secondo
  salto (vettori): va bene che resti a sé.
* Proposta: un BB `script.fn_sorgente_documento_obbligatorio(tipo, id, uid)` che risponde
  `(relid, schema, tabella, codice, documento_id)` e solleva i tre codici. Le tre «chi è» leggono solo la loro
  colonna. Conviene farlo **prima** che le due nuove si committino. Domanda 1.

**EH-13 — `fn_get_testata_id_di_riga` ricopia a mano ciò che `config.sorgenti` già dichiara.** *verificato*
* Fatto: i sei rami (CONTRATTO→`contratti_righe.contratto_id`, OFFERTA_COMMERCIALE→`offerte_commerciali_eccezioni.offerta_id`,
  PREVENTIVO, ORDINE_VENDITA, DDT_VENDITA, RESO_VENDITA) coincidono uno per uno con `righe_table`/`righe_fk_column`
  del catalogo, già esposti da `config.fn_sorgente_livelli`. Il motivo dichiarato per l'elenco chiuso («nessun SQL
  dinamico in una DEFINER») vale contro un nome passato dal chiamante, non contro un nome letto dal catalogo.
  `fn_get_sorgente_emittente_sr_id`, anch'essa DEFINER, fa già SQL dinamico guidato dal catalogo.
* Proposta: leggere tabella e colonna da `config.fn_sorgente_livelli`, così un tipo nuovo entra dal catalogo.
  È una scelta di sicurezza: domanda 2.

**EH-14 — `vendite.fn_get_sorgente_documento_ref` (fuori area): passa la chiamata a `script.fn_sorgente_documento_da_chiave` togliendo una colonna.** *verificato*
* Un solo lettore DB (`vendite.vw_dash_competenza_gruppi`), più due commenti BE. Il COMMENT parla di «una riga a
  sorgente polimorfa che scrive la chiave come testo», cosa che dal 2026-11-08 nessuna tabella fa più.
* Proposta: candidata al ritiro. La vista legge il ponte di `script`.

**EH-15 — «L'id del tipo dal codice», scritto inline in 27 funzioni.** *sospetto (il valore del BB va visto sito per sito)*
* Fatto: `config.sorgenti … codice_interno = '<LETTERALE>'` compare in 27 corpi (19 `vendite`, 4 `script`, 4 `dbops`;
  per esempio `script.fn_check_ordine_annullabile` ×2, `fn_check_reso_annullabile`, `fn_check_preventivo_annullabile`,
  `fn_check_ddt_merce`, i `fn_list_*_da_pushare`). Un codice sbagliato o rinominato dà NULL, e in una `fn_check_*`
  questo diventa «zero motivi», cioè un fail-open silenzioso. I codici sono già stati rinominati il 2026-10-19.
  L'unico punto fail-closed è `fn_sorgente_provenienza` (`E_SORG_CONF`), che però lo fa solo insieme alla chiave.
* Proposta: un BB `fn_sorgente_tipo_id(codice)` che solleva `E_SORG_CONF`, adottato almeno nelle `fn_check_*`.

**Scartati, simili nel testo ma voluti**
* `fn_sorgente_chiave_id` / `fn_sorgente_chiave_uuid` (0,962): sono gemelle per specie, con ritorni diversi
  (bigint/uuid) e una ragione scritta (forma canonica, plpgsql). Non si fondono.
* `vw_pratica_doc_sorgente` / `vw_flusso_doc_sorgente`: stessa LATERAL verso `vw_stato_sorgente`, ma partizione e
  regola d'ancora diverse, documentate come gemelle. Al più la LATERAL potrebbe diventare una vista comune
  «link + stato». Non è un difetto.

#### DOC-STANTIA

* **EH-10** — `fn_bersaglio_di_riga`. COMMENT («Lo chiamano i guard ATTIVO …») e pagina citano 2 chiamanti, ma
  sono 7: mancano `anagrafiche.trgfn_emittenti_fiscali_guard_ritiro_gestore`, `anagrafiche.trgfn_soggetti_guard_soggetto_contatti`,
  `anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti`, `dbops.trgfn_child_requires_non_obsolete_via_ponte`,
  `vendite.trgfn_contratti_guard_rinnovo_emittente_ritirato`. Meglio dire «i guard che rifiutano una riga» invece di
  un elenco chiuso. La pagina punta a `/dbzero/dbops/manual/…` invece che alla scheda.
* **EH-17** — `vw_lotto_documento_righe`. La pagina dice che la chiave si costruisce con
  `vendite.fn_build_gruppo_fatturabile_key`, ma la vista usa `vendite.fn_gruppo_fatturabile_key_di_attivita`.
  Contiene la fotografia «Misurato il 2026-09-08: zero su quattro … quattro su quattro», il brief nello Scopo e in
  coda, e `(latest review …)` come primo paragrafo. Il COMMENT ha la stessa misura datata.
* **EH-18** — `fn_check_contabile_validabile`. Pagina e COMMENT dicono che le `reason_key …validazione_reason.*`
  sono «un debito verso il frontend (FE-6)». Le voci ci sono: `frontend/src/locales/it.json:5020-5021`. Nel COMMENT
  restano marcatori: §12.5.1, D14-a-bis, D20-a, brief.
* **EH-19** — COMMENT con brief, rev, lotti o id di changeSet (finiscono nell'indice e nel catalogo):
  * `fn_fonte_porta_quantita`: brief, F-1.3, `20261021-45`, I-D1;
  * `fn_get_testata_id_di_riga`: tre brief, `20261019-41`, «lotto 2a»;
  * `fn_segment_key_riga` e `fn_segment_key_sorgente`: brief §13.3, «L2e-2 = (a)»;
  * `fn_check_annullo_movimento_titolo_iva`: tutta la storia del rinomino `E_UN_ANNULLO`, due «Piano: brief»;
  * `fn_check_accredito_annullabile`: brief §45, C-3;
  * `fn_check_scadenza_di_fattura`: S2-3, D14-b;
  * `fn_check_utility_istanza_coerenza`: rev, brief R-1, D-2.

  Nei corpi: `fn_get_sorgente_emittente_sr_id` («brief-db-sorgente-documento-e-riga §7.2 giro 0.3»),
  `fn_check_sorgente_chiudibile` («Da L5»), `trgfn_guard_utility_tipo_ruolo_by_cols` («Fix: E_GENERICO → E_CODICE»).
* **EH-20** — `fn_sorgente_chiave_uuid`. Il COMMENT cita, fra gli usi, «le tabelle che hanno la chiave solo in
  testo»; la testata del corpo dice «forma testuale, come in pratiche_sorgenti.sorgente_uid». Dal 2026-11-08
  `pratiche_sorgenti.sorgente_uid` è uuid (`vw_pratica_doc_sorgente` lo confronta con `sorgente_chiave_uuid`), e su
  dbdev nessuna tabella ha `sorgente_uid` text: lo hanno solo le viste.
* **EH-21** — pagina `fn_check_disponibilita_uscita`: «La chiamano in due». Sono quattro: mancano
  `script.fn_check_documento_interno_registrabile` e `script.fn_check_reso_annullabile`.
* **EH-22** — COMMENT di `fn_conti_soggetto_ruolo_azienda`: fra i lettori manca
  `anagrafiche.trgfn_efba_guard_vesti_accese_conto`, che pure la nota `_emittente-del-billing-account.md` nomina.
* `fn_get_sistemazione_di_contabile`: «lotto 6» e «D15-e» nel corpo della pagina (un C3 che il controllo
  meccanico non vede); mancano le sezioni Test e Codici errore.

#### DOC-MANCANTE (17 oggetti senza pagina)

Concetti di dominio, servono una pagina:
* `fn_sorgente_chiave` — il BB che scrive: una chiave qualsiasi, tradotta nella specie del tipo.
* `fn_sorgente_provenienza` — la terna da scrivere a partire dal codice del tipo; è la porta che usano i verbi.
* `fn_sorgente_documento` — il BB che risolve: una riga sempre, mai un errore, NULL anche per «non visibile».
* `fn_sorgente_documento_da_chiave` — il ponte per le chiavi che sono testo per costruzione.
* `trgfn_guard_sorgente` — il guard unico: ordine forma→esistenza, livello minimo limitato ai livelli del tipo.
* `trgfn_sorgente_in_uscita` — BLOCCA/CANCELLA come un ON DELETE; prima conta, poi cancella; DEFINER come una FK.
* `vw_flusso_doc_sorgente` — l'ancora per flusso: ROOT prima, poi la stessa regola della gemella.
* `fn_segment_key` — la grammatica della chiave d'idempotenza del push. Nessuna guida la descrive, e
  `gestione-commesse.md` usa come esempio una chiave fuori grammatica.
* `fn_magazzino_dell_emittente` — «nessuna operazione attraversa due emittenti»; INVOKER di proposito, così il
  rifiuto non rivela niente.
* `fn_normalizza_codice_bancario` — la forma di confronto di IBAN, BIC e codici banca/filiale; la usa anche il BE.
* `fn_fonte_porta_quantita` — FISSA contro le fonti «a valle»; l'elenco è tenuto in rete dai CHECK.
* `fn_conti_soggetto_ruolo_azienda` — la sede unica di «i conti di un ruolo con un'azienda».

Dettagli interni, basta il COMMENT (che è corretto): `fn_sorgente_guard_argomenti`, `fn_sorgente_guard_montaggi`,
`fn_segment_key_riga`, `fn_segment_key_sorgente`, `fn_segment_key_uid`.

---

### 3. Guide

| guida / nota | esito |
| --- | --- |
| `guide/sorgente-polimorfa.md` | **guida indietro**: il §4 («che cosa scrivo?») e il §7.2 nominano solo `fn_sorgente_chiave`. La porta che usano i verbi è `fn_sorgente_provenienza` (13 chiamanti, nata il 2026-11-06), assente anche dal «Vedi anche». Il resto è coerente: guard, lato in uscita e §6 (le 6 tabelle fuori dal guard sono esattamente quelle su dbdev: acquisti ×4, `reconcile_errori`, `fatture_stampa_coda`). Quando entrano le funzioni della controparte serve una riga «di chi è?» nel §4 |
| `guide/gestione-conti-bancari.md` | **guida indietro rispetto all'uso**: la cascata a 6 gradini è descritta giusta, ma la prescrizione «leggere il conto con `fn_get_conto_bancario_predefinito`» non ha nessun lettore (EH-11) |
| `guide/catasto-delle-istanze.md` | coerente («se non c'è, fine»); a sbagliare è la pagina manual (EH-6) |
| `guide/generazione-cliente.md` | coerente (solo link) |
| `guide/modello-documento-di-vendita.md` | coerente («elenco chiuso; un tipo nuovo entra col primo blocco»); va rivista se passa EH-13 |
| `guide/gestione-pratiche.md` | coerente |
| `guide/gestione-magazzino.md`, `dbzero/magazzino/_dominio-magazzino.md` | coerenti (i due motivi dell'uscita, il ritiro «vuoto in ogni posizione») |
| `guide/gestione-dei-pagamenti.md` | coerente (validabile, capienza, scadenza, stato/origine, sistemazione) |
| `guide/uso-di-obsoleto.md` | coerente |
| `guide/gestione-delle-istanze-utility.md` | coerente |
| `guide/emittenti-fiscali.md` | coerente |
| `guide/automazione-db.md` | coerente (montaggio di `trgfn_guard_utility_tipo_ruolo_by_cols`; bersaglio) |
| `guide/iva-risolutore-di-riga.md` | coerente |
| `guide/gestione-commesse.md` | **guida indietro**: l'esempio `p_segment_key => 'ORD-1001-RIGA-1'` è fuori grammatica, e la guida non dice che la chiave la costruisce solo `fn_segment_key` |
| `dbzero/anagrafiche/_soggetto-acceso.md`, `_filiale-e-iban.md`, `_emittente-del-billing-account.md` | coerenti |

---

### 4. Domande per Tid

1. **EH-12** — Per «chi è la parte X di un documento», la regola è una o sono due? L'emittente si trova per
   presenza di colonna, la controparte per dichiarazione nel catalogo (`controparte_selector`). Si dichiara anche
   un `emittente_selector`? E il preambolo comune diventa un BB **prima** di committare 20261219-28/-29?
2. **EH-13** — `fn_get_testata_id_di_riga` deve leggere righe e FK da `config.sorgenti` (SQL dinamico guidato dal
   catalogo, in una DEFINER) o restare un elenco chiuso a mano?
3. **EH-11** — `fn_get_conto_bancario_predefinito` resta in attesa del cantiere incassi, e allora la guida lo dice,
   oppure si ritira e la guida smette di prescriverla?
4. **EH-2** — Il segmento `:A:<articolo>` entra nella grammatica del costruttore come parametro, o la quota per
   articolo cambia forma?


## Rapporto area F — anagrafiche (CF/P.IVA, indirizzi e snapshot, stradario, contatti, BA/emittente, cliente, ricerca, viste geografiche)

* Oggetti: **48** (45 funzioni, 3 viste), tutti in `script`
* Data: 2026-12-20, censimento in sola lettura (corpi e COMMENT da `pg_get_functiondef`/`obj_description` su dbdev)
* Fonti: corpi vivi, pagine `docs/it/dbzero/script/manual/`, guide `soggetti-e-ruoli-anagrafici`, `gestione-degli-indirizzi`,
  `gestione-dei-contatti`, `generazione-cliente`, `catasto-delle-istanze`, `emittenti-fiscali`, `configurazione-e-gestione-parametri`,
  `architettura-multi-face-auth`, note `anagrafiche/_contatto-predefinito`, `_emittente-del-billing-account`, `_identificativo-fiscale`,
  `_iscrizione`, `_guard-di-ruolo`
* I difetti di FORMA delle pagine (C1…C6, data) sono quelli di `manual_check.tsv`: qui sono solo riportati in tabella.

### 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note |
| --- | --- | --- | --- | --- | --- |
| fn_check_codice_fiscale_coerente | manca | COMMENT ok | ok | vivo (guard soggetti, BE) | sede unica del confronto: verificato |
| fn_check_indirizzo_duplicato | forma: C2,C4,C5,C6,data,vedi-anche | ok | sospetto (F-4) | vivo (BE) | flusso B senza CAP guarda una via sola |
| fn_cliente_dal_billing_account | forma: C3,C5,C6 | stantia (COMMENT con brief) | ok | vivo (3 trigger) | F-15 |
| fn_codice_fiscale_calcolato | manca | ok | ok | vivo (BE) | |
| fn_codice_fiscale_cognome | manca | ok | ok | vivo | |
| fn_codice_fiscale_controllo | manca | ok | ok | vivo | sede unica dell'algoritmo: verificato |
| fn_codice_fiscale_data | manca | ok | ok | vivo | |
| fn_codice_fiscale_luogo | manca | ok | ok | vivo | |
| fn_codice_fiscale_nome | manca | ok | ok | vivo | |
| fn_disdetta_cliente | forma: C1,C2,C3,data | falsa + stantia (F-9, F-15) | ok | solo pgTAP (verbo del modello, la guida lo descrive) | trigger ritirato nominato nel corpo |
| fn_get_ba_emittente_sr_id | ok | ok | ok | vivo (policy) | |
| fn_get_ba_id_da_coppia | forma: C2,C3,data | stantia (F-15, F-16) | ok | vivo (policy, storico) | |
| fn_get_ba_nuovo_emittente_sr_id | ok | ok | ok | vivo | |
| fn_get_contatti | forma: C1,C2,C3,C6 | ok | ok | vivo (BE portale) | VOLATILE perché solleva: coerente col resto |
| fn_get_contatto_default | forma: C2,C3,C5,C6 | ok | ok | vivo (BE portale) | |
| fn_get_entita_ruolo_detail | forma: C1,C4,C5,C6 | ok | ok | vivo (FE via fn_get_search_detail) | |
| fn_get_indirizzi_by_ruolo | forma: C2,C3,C6,data | ok | ok | vivo (solo da fn_get_indirizzo) | |
| fn_get_indirizzi_by_soggetto | forma: C2,C3,C6,data | stantia (COMMENT «rev 20261010-31») | ok | **morto** (solo pgTAP) | F-11 |
| fn_get_indirizzo | forma: C3,C5,C6,data | ok; guida contraddetta (F-7) | duplicato semantico (F-12) | vivo (fn_get_search_detail) | |
| fn_get_indirizzo_by_soggetto | forma: C2,C3,C5,C6,data | ok | ok | vivo (solo da fn_get_indirizzo) | |
| fn_get_or_create_soggetto_ruolo | forma: C2,C3,C6,data | stantia (esempio con funzione ritirata) | **difetto** (F-2) | vivo | RETURNS integer |
| fn_get_soggetto_dati_by_ruolo | forma: C1,C4,C5,C6,data | **falsa** (F-8) | **difetto** (F-3) | vivo (fn_get_user_profile) | RAISE grezzo |
| fn_get_stradario | forma: C5,data | ok | sospetto (VOLATILE in lettura) | **morto** (solo pgTAP) | F-11 |
| fn_id_fiscale_univoco_cf_piva | manca | ok | ok | vivo (colonna generata, iscrizione) | |
| fn_identificativo_fiscale_forma | manca | ok | ok | vivo | |
| fn_indirizzi_obbligatori_mancanti | forma: C2,C3,data | stantia (F-10, F-15) | ok | vivo (fatture, DDT) | COMMENT solo storia |
| fn_norm_via | forma: C2,C3,data | falsa (F-9) + COMMENT NULL | sospetto (F-6) | vivo (trigger stradario_generale) | |
| fn_ragione_sociale_completa | manca | ok | ok | vivo | |
| fn_resolve_codice_postale | forma: C4,C5,C6,data,vedi-anche,h1 | **falsa** (F-9) | ok | **morto** | F-11 |
| fn_resolve_controparte_ba_id | manca | COMMENT ok | ok | vivo (17 policy) | F-18 |
| fn_resolve_emittente_fiscale_id | ok | ok | ok (generata) | vivo | |
| fn_resolve_emittente_sr_id | ok | ok | ok (generata) | vivo | |
| fn_search_soggetti_universale | forma: C1,C4,C5,C6 | stantia (F-15) | ok | vivo (BE, FE) | |
| fn_search_stradario | forma: C2,C3,C4,C6 | falsa minore (esempio «VIA ROMA») | **difetto** (F-1) | vivo (BE) | |
| fn_search_stradario_generale | forma: C4,C5,C6,data,vedi-anche,h1 | ok | **difetto** (F-1) | vivo (BE) | |
| fn_snapshot_indirizzo | forma: C2,C5,C6,data,vedi-anche | stantia (F-10, F-15) | ok | vivo (BE, fn_resolve_indirizzo_documento) | gemella: F-13 |
| fn_snapshot_indirizzo_soggetto | forma: C2,C3,data | stantia (F-10, F-15) | ok | vivo (fn_resolve_indirizzo_documento) | gemella: F-13 |
| fn_stato_id_da_iso2 | forma: C2,data | stantia (F-10) | ok | vivo | |
| fn_subentro_cliente | forma: C2,C3,C4,C6,data | ok | sospetto (F-5) | solo pgTAP (verbo del modello) | |
| fn_tipo_contatto_proposto_id | ok | ok | ok | vivo | famiglia BB: F-14 |
| fn_valida_codice_fiscale | ok | ok | sospetto (F-17) | vivo | |
| fn_valida_partita_iva | forma: C1,C5,data | ok | ok | vivo | sede unica del Luhn: verificato |
| fn_validate_cf_piva_it | forma: C1,C4,C5,C6,data,h1 | **falsa** (F-8) | ok | vivo (trigger dispatch) | |
| trgfn_default_emittente_fiscale | forma: C3,C4 | stantia (F-16) | ok | vivo (12 trigger) | |
| trgfn_sync_stato_iso2 | forma: C1,C5,C6,data | ok | ok | vivo (2 trigger in config) | |
| vw_indirizzo_completo | forma: C1,C5,C6,data | ok | ok | vivo (2 viste, BB indirizzo) | |
| vw_ita_province_regioni | forma: C1,C4,C6,data | non verificato | ok | **morto** | F-11 |
| vw_stradario_esteso | forma: C1,C5,C6,data | ok | ok | vivo (in vw_indirizzo_completo) | |

### 2. Scoperte

#### CODICE

**F-1 — La ricerca vie confronta un termine grezzo con una colonna normalizzata** · verificato
`fn_search_stradario` e `fn_search_stradario_generale` fanno `sg.indirizzo_normalizzato ILIKE '%' || v_search || '%'`, con
`v_search := NULLIF(BTRIM(p_search), '')`. La colonna la scrive `config.trgfn_stradario_generale_normalize` con `script.fn_norm_via`,
cioè `fn_norm_testo`: minuscole, **accenti tolti, punteggiatura sostituita da spazio**. Il termine non passa dalla stessa funzione.
Prova sul meccanismo: `fn_search_stradario_generale('sant''angelo')` → 0 righe, `('sant angelo')` → 2 righe
(`DELL'ARTIGIANATO` è salvata come `via dell artigianato`). Ogni via con apostrofo o accento non si trova scrivendola com'è.
Perché sul modello: la colonna esiste per la ricerca, e la regola di normalizzazione ha una sede sola; chi cerca deve usarla.
Proposta: `v_search := script.fn_norm_testo(p_search)` nelle due funzioni (e la pagina `fn_search_stradario` corregge l'esempio «VIA ROMA»).

**F-2 — `fn_get_or_create_soggetto_ruolo` restituisce `integer` per un id `bigint`** · verificato
Firma `RETURNS integer`; `anagrafiche.soggetti_ruoli.id` è bigint (la variabile interna è `%TYPE`). Oltre 2³¹ la chiamata muore con
`integer out of range` in sei chiamanti (crea_cliente, conferma iscrizione, specializzazioni…). Anche la pagina manual/ dichiara integer.
Proposta: `RETURNS anagrafiche.soggetti_ruoli.id%TYPE` (cambio di firma: §5f, DROP+CREATE, censire i chiamanti).
Nello stesso corpo `fn_log_and_raise_error` riceve `'fn_get_or_create_soggetto_ruolo'` senza schema (osservazione).

**F-3 — `fn_get_soggetto_dati_by_ruolo` solleva con `RAISE EXCEPTION` grezzo** · verificato
`RAISE EXCEPTION 'p_soggetto_ruolo_id obbligatorio e > 0 (ricevuto: %)' USING ERRCODE = 'invalid_parameter_value'`: nessun codice del
catalogo, nessun log. È l'unico oggetto dell'area che lo fa; la regola (§5) vuole `script.fn_log_and_raise_error` con un codice
(`E_PARAMETRO_INVALIDO`, come le vicine). Proposta: sostituire il RAISE.

**F-4 — Il controllo duplicati indirizzo, senza CAP, guarda una via sola fra quelle della terna** · verificato sul corpo
`fn_check_indirizzo_duplicato`, flusso B senza `p_codice_postale_id`: `SELECT s.id … WHERE stradario_generale_id = … AND comune_id = …
AND obsoleto_dal IS NULL ORDER BY s.id LIMIT 1`. Il modello ammette la stessa via generale nello stesso comune con CAP diversi
(per questo la chiave di `config.stradario` è la terna): un civico già registrato sotto l'altro CAP non viene segnalato.
La pagina lo dice («prende primo stradario per comune+via»), quindi è una scelta scritta, ma la funzione promette «uguale o simile».
Proposta: senza CAP, cercare su tutte le vie vive della coppia (`stradario_id = ANY(…)`).

**F-5 — `fn_subentro_cliente`: insieme dei candidati da chiudere scritto con un letterale** · sospetto
Il cliente da chiudere è `sc.codice_interno <> 'AN'` con periodo aperto alla data. Rientrano così anche un `CH` con chiusura futura
(disdetta programmata), e `CM`/`CW`/`CF`: il grafo `config.transizioni_stati_cliente` non ha `CH→CH` né `CM/CW/CF→CH`, quindi il
subentro muore sul guard di stato invece di rispondere. La disdetta invece delega al grafo. Il COMMENT dichiara che la domanda è
diversa da `anagrafiche.fn_ricalcola_catena_istanze_pdp` e che le due vanno guardate insieme; esiste anche
`anagrafiche.fn_check_pdp_occupato` («un cliente occupa il PDP in un giorno?»), che è la stessa domanda del filtro.
Contesto d'errore anomalo: `jsonb_build_object('p_pdp_id non può essere NULL', 'indicare un valore valido')` (frasi come chiavi).
Decisione di modello: domanda 2.

**F-6 — `fn_norm_via` è IMMUTABLE su un `unaccent` non qualificato** · sospetto (l'oggetto colpevole è `fn_norm_testo`, fuori area)
`fn_norm_via` (IMMUTABLE) chiama `script.fn_norm_testo` (IMMUTABLE, `lower(unaccent(...))` senza schema e senza `SET search_path`).
`unaccent` è STABLE e dipende dal dizionario; nell'area, le funzioni del CF che lo usano sono dichiarate STABLE con
`search_path = pg_catalog, public` proprio per questo. Una sessione senza `public` nel search_path rompe il trigger di
`config.stradario_generale`. Proposta: `public.unaccent` e `SET search_path` su `fn_norm_testo`; la volatilità va decisa con chi
la rende IMMUTABLE (la pagina di `fn_norm_via` la giustifica con un indice di espressione che non esiste: F-9).

**F-17 — `fn_valida_codice_fiscale` non controlla la struttura posizionale** · sospetto
La validità formale è «16 caratteri A-Z/0-9 + carattere di controllo». Un codice con lettere al posto delle cifre di data/luogo
(fuori dall'alfabeto di omocodia `LMNPQRSTUV`) o una cifra al posto della lettera del mese passa, se il controllo torna. Il confronto
con i dati (`fn_check_codice_fiscale_coerente`) lo ferma solo se il dato c'è: la data e il comune di nascita sono facoltativi sul
soggetto, quindi il buco è raggiungibile. COMMENT e pagina descrivono esattamente il codice: non è doc falsa, è la regola che è
più stretta del nome «formato». Decisione: domanda 3.

#### DOC-FALSA

**F-7 — La guida indirizzi indica `fn_get_indirizzo` per i processi, ma i documenti usano un'altra catena** · verificato
`gestione-degli-indirizzi.md` r. 806: «Per la lettura di indirizzi nei processi (fatturazione, spedizione), usa `fn_get_indirizzo`».
Fatture e DDT usano `script.fn_resolve_indirizzo_documento` (chiamata da `vendite.fn_snapshot_indirizzi_fattura`,
`vendite.trgfn_fatture_guard_uscita_draft`, `vendite.fn_snapshot_intestazione_fattura`), che la guida non nomina. Le due catene
non danno la stessa risposta: vedi F-12.

**F-8 — Tre pagine descrivono un codice che non c'è più** · verificato
* `fn_validate_cf_piva_it`: la pagina dice `INTO STRICT` (il corpo legge senza STRICT e tace su natura inesistente), condizione
  «`formato_piva` non NULL» (il corpo: `<> 'NON_APPLICABILE'`), CF sempre con `fn_valida_codice_fiscale` (il corpo smista per
  `formato_cf`: `ALFANUM_16` CF, `NUM_11` Luhn della P.IVA, altri accettati), codici `PIVA_NON_VALIDA`/`CF_NON_VALIDO` (sono
  `E_PIVA_NON_VALIDA`/`E_CF_NON_VALIDO`), e «controlli su data di nascita o sesso delegabili al backend» (li fa il DB,
  `fn_check_codice_fiscale_coerente`). Il COMMENT invece è giusto.
* `fn_get_soggetto_dati_by_ruolo`: la pagina (r. 93) mappa `default_contatto_id` su `soggetti.default_contatto_id`: la colonna non
  esiste (il valore si legge da `anagrafiche.contatti`, come dicono COMMENT e la nota `_contatto-predefinito`); r. 130 «nessun
  errore»/r. 50 «`invalid_parameter_value`» descrivono il RAISE grezzo di F-3. Il commento interno del corpo dice «Modello:
  vw_soggetti_ruoli_dettaglio + vw_dati_societari», ma il corpo legge le tabelle e non usa nessuna delle due viste.
* `fn_resolve_codice_postale`: «Unica source of truth per la logica CAP (prima nel watcher Vue)», «Usato da: Frontend, Import
  batch» (anche nel commento del corpo): nessun chiamante (F-11).

**F-9 — Affermazioni false minori** · verificato
* `fn_disdetta_cliente`: pagina «Gli stati sono risolti per `codice_interno` (`AT` → `CH`)»: da quale stato si chiude lo decide il
  grafo (AT, SF, SC → CH); il corpo nomina `trgfn_clienti_sync_stato_pdp`, che non esiste; il COMMENT dice «I trigger aggiornano
  periodo, PDP e storico», mentre la pagina dice che l'occupazione del PDP si legge dal periodo e non la scrive nessuno.
* `fn_norm_via`: pagina «in un indice di espressione significa riga non indicizzata»: nessun indice usa `fn_norm_via`/`fn_norm_testo`;
  la funzione riempie la colonna `indirizzo_normalizzato` da trigger (il motivo dei `coalesce` resta valido: la colonna sarebbe NULL).
* `fn_snapshot_indirizzo_soggetto`: «Vedi anche» porta `anagrafiche.indirizzi` e `soggetti_ruoli`; la funzione legge il layer soggetto
  (`anagrafiche.vw_indirizzi_resolved_soggetto` / `indirizzi_soggetti`).
* `fn_search_stradario`: esempio `indirizzo_normalizzato` «VIA ROMA»: il valore è minuscolo («via roma»).

#### MORTO

**F-11 — Quattro oggetti senza chiamanti** · verificato su `pg_depend`, `prosrc` di tutti gli schemi, `backend/`, `frontend/src`,
CSV del seed e `dbops.processi` (cataloghi `ui` non scansionati per nome)
* `fn_resolve_codice_postale`: zero chiamanti, nemmeno pgTAP. Nessun sostituto diretto trovato (il CAP oggi arriva dalla via scelta
  in `fn_search_stradario`, che restituisce `codice_postale_id`).
* `fn_get_stradario`: solo un pgTAP. Sostituita da `fn_search_stradario` (per comune, vie vive, toponomastica attiva, LIMIT) e
  `fn_search_stradario_generale` (senza comune): stessa domanda, più nuove e usate dal BE. È anche VOLATILE pur essendo di sola lettura.
* `fn_get_indirizzi_by_soggetto`: solo un pgTAP; la guida indirizzi la elenca fra le letture dirette, ma la stessa guida (r. 807)
  manda le letture dirette alle viste `vw_indirizzi_resolved_*`, di cui è un filtro.
* `script.vw_ita_province_regioni`: nessuna vista, funzione, file BE/FE o pgTAP la legge.
Proposta: ritiro nello stesso cantiere, con pagine manual/ e voci di guida (`gestione-degli-indirizzi` r. 172, 601).

`fn_disdetta_cliente` e `fn_subentro_cliente` hanno solo pgTAP (il BE le nomina solo in `error_policies_generated.py`), ma sono
**verbi del modello** descritti da `generazione-cliente` e `catasto-delle-istanze`: non morti, in attesa del chiamante.

#### DUPLICATO / BB

**F-12 — Due catene per «quale indirizzo di tipo X per questo ruolo»** · verificato
* `script.fn_get_indirizzo`: istanza → ruolo generico → soggetto, **con** la catena di fallback fra tipi
  (`config.tipi_ruolo_tipi_indirizzo`, `config.tipi_soggetto_dettaglio_tipi_indirizzo`); restituisce la riga ricca.
* `script.fn_resolve_indirizzo_documento` (fuori area, si dichiara «Catena UNICA»): istanza → generico → soggetto, **senza** fallback
  fra tipi; restituisce lo snapshot.
Stessa domanda, risposte diverse quando un tipo ha un fallback configurato: il documento non lo segue, il dettaglio della ricerca sì.
Inoltre il loop di fallback è scritto tre volte (FASE 1 e FASE 2 di `fn_get_indirizzo`, `fn_get_indirizzo_by_soggetto`).
Proposta: una catena sola (la risoluzione dell'id dell'indirizzo, con o senza fallback per decisione), da cui escono la riga ricca e lo
snapshot. Decisione: domanda 1.

**F-13 — Lo shape dello snapshot indirizzo è ricopiato nelle due gemelle** · verificato
`fn_snapshot_indirizzo` e `fn_snapshot_indirizzo_soggetto` ripetono identici il calcolo di `via` e il `jsonb_build_object` a sette chiavi
con `NULLIF(btrim(...))`; i COMMENT dicono «deve restare identica nello shape», e la pagina racconta un difetto (il btrim) corretto
prima in una e poi nell'altra. È la regola del 2 tenuta a mano. Proposta: un BB che compone lo snapshot dai componenti (o una vista
unica dei due layer con la stessa proiezione), chiamato dalle due; le firme diverse restano (la chiave naturale del layer soggetto è voluta).

**F-14 — Famiglia «proposto da parametro»: tre copie dello stesso schema** · verificato
`script.fn_tipo_contatto_proposto_id`, `script.fn_stato_proposto_id`, `anagrafiche.fn_garanzia_tipo_proposto`: leggono un parametro con
`fn_parametro_obbligatorio_di_sessione`, lo cercano per `codice_interno` in una tabella, sollevano `E_DEFAULT_ERRATO` con
(tabella, parametro, valore). Il registro `config.parameter_fk_surrogate` già dice parametro → tabella → colonna. La parte comune
(lookup + E_DEFAULT_ERRATO) può diventare un BB guidato dal registro, lasciando i nomi parlanti come involucri sottili
(i nomi servono ai chiamanti). Differenze vere: `fn_stato_proposto_id` passa da `fn_stato_id_da_iso2` (ISO2 non univoco), la garanzia
rende il codice e non l'id. Candidato BB, non urgente: domanda 4.

**F-19 — Il predefinito del contesto del soggetto è scritto tre volte** · verificato
La stessa sottoquery (`contatti` con `soggetto_ruolo_id IS NULL AND istanza_utility_id IS NULL AND is_default`) sta in
`anagrafiche.vw_soggetti_ruoli_dettaglio`, `anagrafiche.vw_risorse_umane_dettaglio` e `script.fn_get_soggetto_dati_by_ruolo`.
`gestione-dei-contatti` (r. 254) chiede di leggere i contatti con le funzioni, non con query dirette. Proposta: un BB
`fn_contatto_predefinito_soggetto_id(soggetto_id)` (o far leggere a `fn_get_soggetto_dati_by_ruolo` la vista che il suo commento già
nomina).

Scartati (simili nel testo, diversi nel significato): `fn_resolve_emittente_fiscale_id`/`fn_resolve_emittente_sr_id` (gemelli generati da
`dbops.fn_genera_risolutori_emittente`, doppio binario PK/SR dichiarato); famiglia CF (`fn_codice_fiscale_*`, `fn_valida_*`,
`fn_check_codice_fiscale_coerente`, `fn_validate_cf_piva_it`): **nessuna copia** dell'algoritmo in `anagrafiche`, `dbops` o altrove,
la fixture `dbops.fn_pgtap_cf_libero` riusa le parti; `fn_get_ba_id_da_coppia` contro `script.fn_check_utility_istanza_coerenza`
(stessa coppia, ma domanda di fatto DEFINER contro esistenza visibile INVOKER); l'INSERT diretto in `soggetti_ruoli` di
`script.fn_applica_crea_utente_tecnico` (soggetto appena nato: niente da «trovare»).

#### DOC-STANTIA

**F-10 — Pagine e COMMENT fermi a uno stato passato** · verificato
* `fn_indirizzi_obbligatori_mancanti`: casi d'uso con ambiti `DDT`, `ORDINI`, `FATTURE` (gli ambiti sono `DDT_VENDITA`, `DDT_ACQUISTO`,
  `FATTURA`, `ORDINE_VENDITA`, `PREVENTIVO`, `OFFERTA_COMMERCIALE`, `CONTRATTO`); «domani potrà usarla il guard fatture»: la usano già
  `vendite.fn_snapshot_indirizzi_fattura` e `vendite.trgfn_fatture_guard_uscita_draft`.
* `fn_stato_id_da_iso2`: «Chi la chiama: `fn_crea_soggetto_pf` e `fn_crea_soggetto_pg`»: non la chiamano; la chiamano
  `fn_stato_proposto_id` e `fn_stato_id_dichiarato` (come dice il COMMENT).
* `fn_snapshot_indirizzo`: «Chi la usa» omette `script.fn_resolve_indirizzo_documento`, oggi il chiamante principale; corpo con
  «decisione D-5 del brief indirizzi-documenti».
* `fn_get_or_create_soggetto_ruolo`: esempio con `anagrafiche.fn_create_cliente_from_soggetto_ruolo` (non esiste).

**F-15 — COMMENT con brief, rev, changeSet** (§5d, debito pregresso) · verificato
`fn_cliente_dal_billing_account` («2026-10-10, brief-db-esecutivi-ba-coppia §10.2»), `fn_disdetta_cliente` («rev 2026-10-14», brief, C-5),
`fn_get_ba_id_da_coppia` («Rev 2026-10-21 (20261021-24, P-3 di brief-…)»), `fn_get_indirizzi_by_soggetto` («rev 20261010-31»),
`fn_indirizzi_obbligatori_mancanti` (il COMMENT è **solo** storia: «Rev 2026-10-20 (20261020-51, brief-…)», non dice che cosa fa →
anche DOC-MANCANTE), `fn_search_soggetti_universale` (rev, brief, D-2/D-3/D-4/D-6), `fn_snapshot_indirizzo` («fix 2026-07-31»),
`fn_snapshot_indirizzo_soggetto` («piano-db-satelliti-fattura D-O, Fase 2.0-a»). Nei corpi: `fn_get_indirizzo`/`_by_soggetto`
(«rev 20260923-49»), `fn_get_stradario` («fino a 20250817-24»), `fn_indirizzi_obbligatori_mancanti`.

**F-16 — Brief e id di changeSet nel corpo delle pagine** · verificato
`fn_get_ba_id_da_coppia` (brief nel «Vedi anche», «nata il 2026-10-21, `20261021-24`», ritiri «dal `20261021-27`»);
`trgfn_default_emittente_fiscale` (brief nello Scopo, tabella «Il ritiro delle copie» con id `20260915-37…40` fuori dalle Note di
migrazione). Vanno in «Note di migrazione», senza id.

#### DOC-MANCANTE

**F-18 — Oggetti senza pagina** (11)
* Famiglia CF (`fn_codice_fiscale_cognome`, `_nome`, `_data`, `_luogo`, `_controllo`, `_calcolato`, `fn_check_codice_fiscale_coerente`):
  concetto di dominio già raccontato bene da `soggetti-e-ruoli-anagrafici` §«Il codice fiscale corrisponde alla persona» e da COMMENT
  completi. Basta **una** pagina (per `fn_check_codice_fiscale_coerente`) che rimanda alla guida; le parti sono dettagli interni.
* `fn_id_fiscale_univoco_cf_piva`, `fn_identificativo_fiscale_forma`: concetto di dominio (chiave e forma dell'identificativo); la nota
  `_identificativo-fiscale` lo racconta: pagina con cornice e include della nota.
* `fn_ragione_sociale_completa`: dettaglio (colonna generata); COMMENT sufficiente.
* `fn_resolve_controparte_ba_id`: concetto del perimetro cliente (la «domanda di fatto» del lato controparte, gemella di
  `fn_resolve_emittente_fiscale_id`); la guida `architettura-multi-face-auth` la nomina: merita pagina.
* COMMENT vuoto: `fn_norm_via`. COMMENT solo storia: `fn_indirizzi_obbligatori_mancanti` (F-15).

### 3. Guide

| guida / nota | esito |
| --- | --- |
| `guide/gestione-degli-indirizzi.md` | **contraddetta dal codice** (F-7, F-12: due catene, i documenti non usano `fn_get_indirizzo`) e **indietro** (elenca `fn_get_indirizzi_by_soggetto`, morta) |
| `guide/soggetti-e-ruoli-anagrafici.md` | coerente sulla famiglia CF; **indietro** minore: r. 183 «distingue due aspetti» e ne elenca tre |
| `guide/gestione-dei-contatti.md` | coerente su `fn_get_contatti`/`_default`/`fn_tipo_contatto_proposto_id`; r. 254 «non con query dirette» smentita da tre copie interne del predefinito (F-19) |
| `guide/generazione-cliente.md` | coerente su disdetta e subentro (gli effetti descritti corrispondono); non dice che cosa fa il subentro con un cedente già in CH con chiusura futura (F-5) |
| `guide/catasto-delle-istanze.md` | coerente |
| `guide/emittenti-fiscali.md`, `gestione-ddt.md`, `gestione-ordini.md` | coerenti; `gestione-ordini` r. 27 «dal 2026-09-15» nel Vedi anche (marca di data, stile) |
| `guide/configurazione-e-gestione-parametri.md` | coerente (`fn_stato_id_da_iso2`) |
| `guide/architettura-multi-face-auth.md` | coerente |
| `guide/Messaggi-di-Errore-e-Generazione-Log.md` | coerente |
| `dbzero/anagrafiche/_contatto-predefinito.md` | coerente (descrive le tre letture dirette come scelta) |
| `dbzero/anagrafiche/_emittente-del-billing-account.md` | coerente |
| `dbzero/anagrafiche/_identificativo-fiscale.md`, `_iscrizione.md` | coerenti |
| `dbzero/anagrafiche/_guard-di-ruolo.md` | coerente |

### 4. Domande per Tid

1. **Una catena di indirizzi o due?** Il documento (`fn_resolve_indirizzo_documento`) non segue il fallback fra tipi delle matrici
   `tipi_ruolo_tipi_indirizzo`/`tipi_soggetto_dettaglio_tipi_indirizzo`; `fn_get_indirizzo` sì. Il fallback fra tipi vale anche per
   l'indirizzo che si congela su fatture e DDT? La risposta decide quale delle due diventa la sede unica (F-12, F-7).
2. **Subentro su un cedente che ha già disdetto con data futura** (stato CH, chiusura dopo la nuova attivazione) o in CM/CW/CF: la
   chiusura si anticipa, il subentro si rifiuta con un codice suo, o il cedente non è un candidato? Oggi muore sul grafo degli stati (F-5).
3. **Validità formale del codice fiscale**: deve comprendere la struttura per posizione (lettere 1-6, cifre o omocodia 7-8/10-11/13-15,
   lettera del mese, lettera 12), visto che data e comune di nascita sono facoltativi? (F-17)
4. **BB «proposto da parametro»** guidato da `config.parameter_fk_surrogate`, con i tre nomi parlanti come involucri: sì o no? (F-14)


## Rapporto G — infrastruttura (log, parametri, tempo, audit/storico, codici, trigger generici, pgTAP)

* Area: **G_infrastruttura** — 63 oggetti (`fn_log` ha due overload: 64 firme)
* Data: 2026-12-20, sola lettura (catalogo dbdev via `q.sh`, schede auto-generate, pagine `manual/`, guide)
* Legenda pagina: `ok` = nessun difetto di forma in `manual_check.tsv`; codici C1…C6 come da `manual_check.tsv`.
* «Altra area» = oggetto finito qui per esclusione: censito, ma il dominio è altrove.

### 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note |
| --- | --- | --- | --- | --- | --- |
| fn_ambiente_dichiarato | manca | — | ok | vivo | COMMENT con «Brief: … (R-1)» |
| fn_audit_summary | forma: C2,C4,C5,C6 (pagina tutta fuori cornice) | stantia | difetto (latente) | vivo (BE/FE) | G-2, G-35 |
| fn_canale_log_stringa | ok | falsa (eccezione `fn_audit_log_once` non c'è più) | ok | vivo | G-20 |
| fn_check_ba_cambio_emittente | forma: C5 | ok | ok | vivo | altra area (F, billing account) |
| fn_check_parameter_fk_surrogate | forma: C1,C2,C3,C6 | falsa (solo NULL, non `''`) | ok | vivo | G-19 |
| fn_chiave_lucchetto_job_run | ok | ok | ok | vivo | — |
| fn_codice_dominio | ok | ok | ok | vivo | COMMENT non nomina il lettore pgTAP `dbops.fn_pgtap_codice_errore` (minore) |
| fn_codice_normalizzato | ok | ok | ok | vivo | COMMENT «Richiesta BE brief-be-codice-maiuscolo §6» |
| fn_colonne_audit | manca | — | ok | vivo | G-36 |
| fn_colonne_fuori_confronto | manca | — | ok | vivo | G-36 |
| fn_colonne_tecniche | manca | — | ok | vivo | G-36 |
| fn_data_operativa | forma: C3,C6,data | stantia | ok | vivo | G-25, COMMENT con rev/brief/misura |
| fn_ensure_logconn | ok | ok | ok | vivo | — |
| fn_fine_mese_di | ok | ok | ok | vivo | — |
| fn_fuso_operativo | manca | — | ok | vivo | COMMENT: elenco lettori incompleto (G-31) |
| fn_generate_codice | forma: C1,C2,C3,C4,C5,C6,data | falsa | difetto | vivo | G-4, G-15 |
| fn_get_messaggio | forma: C5,data | ok | ok (ramo `p_valore` mai usato) | vivo | G-30 |
| fn_get_parameter_di_sessione | forma: C2,C3 | stantia (lettori) | ok | vivo | G-24 |
| fn_get_parameter_full | forma: C2,C3,C4,C5,C6 | falsa (codice errore) | difetto (valori invertiti) | vivo | G-5, G-16 |
| fn_get_record_id_as_of | forma: C5,data | ok | difetto | **morto** | G-1, G-27 |
| fn_get_search_detail | forma: C1,C4,C5,C6,data | ok | ok | vivo | altra area (B/F, ricerca universale) |
| fn_get_snapshot_as_of | forma: C2,C3,C6,data | ok (descrive il corpo) | **difetto** | solo pgTAP | G-1, G-28 |
| fn_get_vie_discendenti | forma: C2,C3,data | stantia | sospetto (ciclo) | **morto** | altra area (stradario); G-10, G-29; COMMENT vuoto |
| fn_giorno_operativo | manca | — | ok | vivo | copiato inline altrove (G-31) |
| fn_inizio_giorno_operativo | manca | — | ok | vivo | G-36 |
| fn_intero_positivo_da_testo | manca | — | ok | vivo | G-36 |
| fn_job_run_end | forma: C2,C3,C4,C6,data | stantia (esempio) | difetto | vivo (BE) | G-6 |
| fn_job_run_start | forma: C2,C3,C4,C6,data | ok | ok | vivo (BE) | — |
| fn_list_parameters_for_user | forma: C2,C3,C4,C5,C6 | stantia (manca `ammette_override`) | ok | vivo (BE/FE) | G-16 |
| fn_log (2 overload) | forma: C2,C3,C6,data | stantia («resta da verificare») | ok | **morto** | G-26 |
| fn_log_and_raise_error | forma: C1,C2,C5,C6 | **falsa** | ok | vivo (910 chiamanti) | G-11, G-30 |
| fn_log_error_only | forma: C2,C3,C6 | falsa | ok (ACL da decidere) | vivo | G-17 |
| fn_mese_di | ok | ok | ok | vivo | — |
| fn_mesi_del_tratto | ok | ok | ok | vivo | — |
| fn_mesi_dopo | ok | ok | ok | vivo | — |
| fn_norm_testo | forma: C2,C3,data | falsa (indice) | sospetto | vivo (1 lettore) | altra area (stradario); G-7; COMMENT vuoto |
| fn_parameter_fk_surrogate_regola | ok | ok | ok | vivo | — |
| fn_parametro_obbligatorio_di_sessione | forma: C5 | ok | ok | vivo | — |
| fn_pgtap_emittente_operatore | ok | ok | ok | solo pgTAP | i fratelli stanno in `dbops` (87 `fn_pgtap_*`) |
| fn_pgtap_emittente_sr_operatore | forma: C2,C3,data | ok | ok | solo pgTAP | COMMENT con brief |
| fn_pgtap_registro_fattura | manca | — | ok | solo pgTAP | COMMENT con «44 file pgTAP», id e brief |
| fn_pgtap_set_contesto_operatore | forma: C2,C3,data | ok | ok | solo pgTAP | COMMENT con brief/date |
| fn_prima_chiave_estranea | forma: C2,C3,data | ok | ok | vivo | altra area (verbi jsonb) |
| fn_raise_primo_motivo_se_presente | **manca** | — | ok | vivo (83 chiamanti) | G-36 |
| fn_sqlstate_di_ambiente | forma: C2,C3,C5,data | ok | ok | vivo | — |
| fn_stato_id_dichiarato | manca | — | ok | vivo | altra area (F) |
| fn_togli_chiavi_null | ok | ok | ok | vivo | altra area (verbi jsonb) |
| fn_valore_parametro_non_conforme | manca | — | ok | vivo | G-36 |
| log | forma: C2,C3,C6,data | stantia | ok | **morto** | G-26 (chiamanti.tsv «50/511» è un falso positivo) |
| trgfn_audit_data_user_generic | forma: C3,C5,C6,data | **falsa** | ok | vivo (361 montaggi) | G-13 |
| trgfn_canale_origine_immutable | forma: C2,C3,C5 | **falsa** | ok | vivo (3 montaggi) | G-14, G-32 |
| trgfn_codice_maiuscolo | ok | ok | ok | vivo (236 montaggi) | guida trigger indietro (G-22) |
| trgfn_config_sistema_codici_sync_gen_codice | forma: C6,data | falsa | **difetto** | vivo (1 montaggio) | G-3, G-15 |
| trgfn_delete_block_by_guc | ok | ok | ok | vivo | — |
| trgfn_lock_columns | ok | ok | sospetto (0 argomenti) | vivo (140) | G-9, G-32 |
| trgfn_note_validate_generic | ok | ok | ok | vivo | altra area (note/righe) |
| trgfn_padri_esistenti | manca | — | ok | vivo (275) | G-36 |
| trgfn_prevent_modification_generic | ok | ok | ok | vivo (11) | — |
| trgfn_seed_primo_impianto | ok | ok | sospetto (ACL) | vivo (9) | G-8 |
| trgfn_storico_generic | ok | ok | ok | vivo (157) | — |
| uuid_nil | forma: C5,C6,data | ok | ok | vivo | COMMENT generico |
| vw_audit_sources | forma: C2,C4,C5,C6,data | **falsa** | ok | vivo (BE/FE) | G-12 |
| vw_giornale_entita | ok | ok | ok | vivo | vocabolario `task_stato` coperto per intero (verificato sul CHECK) |

Conteggi: CODICE 10 (6 verificati, 4 sospetti) · DOC-FALSA 15 · MORTO 4 gruppi (5 firme) · DUPLICATO/BB 4 · DOC-STANTIA 2 gruppi · DOC-MANCANTE 2 gruppi (13 oggetti senza pagina, 2 senza COMMENT).

### 2. Scoperte

#### CODICE

**G-1 — `fn_get_snapshot_as_of` e `fn_get_record_id_as_of` mescolano le storie delle madri omonime.** *Verificato.*
Fatto: le due funzioni leggono `storico.<p_table>` con `WHERE <p_fk_col> = $1 AND valid_from <= $2 …` e non filtrano
`origine_schema`; `p_schema` serve solo al ripiego e ai messaggi. Le shadow condivise oggi sono quattro: `ddt`, `ddt_righe`,
`ordini`, `ordini_righe` (`acquisti.*` e `vendite.*`). Perché: il modello lo ammette ed è scritto nella guida
(storicizzazione-tabelle §scope: «`acquisti.ddt` e `vendite.ddt` scrivono nella stessa `storico.ddt` — senza lo schema le
due storie si mescolano»), e `trgfn_storico_generic` chiude infatti con `AND (origine_schema = $3 OR origine_schema IS NULL)`.
`fn_get_snapshot_as_of('vendite','ordini',…)` può restituire la versione dell'ordine d'acquisto con lo stesso id; il pgTAP
`storico/test-storico-dall-emissione-v1` la chiama proprio su `vendite.ordini`. Proposta: lo stesso filtro del trigger in
entrambe (oppure il ritiro, G-27/G-28).

**G-2 — `fn_audit_summary`: il `LAG` non separa le madri omonime.** *Verificato sul corpo, latente.*
Fatto: `target` prende `row_id` dalla versione, `ranked` fa `JOIN target ON s.<pk_col> = t.row_id` senza `origine_schema`,
poi `LAG(...) OVER (ORDER BY valid_from, id)`. Su una shadow condivisa la «versione precedente» può essere dell'altra madre.
Oggi `dbops.audit_sources` punta a otto shadow non condivise; nessun vincolo lo impone. Proposta: `AND s.origine_schema IS NOT
DISTINCT FROM t.origine_schema` nella `JOIN`.

**G-3 — `trgfn_config_sistema_codici_sync_gen_codice`: un residuo cablato e nomi che collidono.** *Verificato.*
(a) Nei tre rami di rimozione c'è `DROP TRIGGER IF EXISTS trg_attivita_fatturabili_lotti_a10_gen_codice_ins_upd ON
vendite.attivita_fatturabili_lotti`, a prescindere dalla riga toccata; la tabella non esiste più (`to_regclass` NULL) e
l'errore è assorbito da `WHEN undefined_table`. È codice morto con un nome ritirato dentro, e se la tabella rinascesse
qualunque riga cancellata le toglierebbe il generatore. (b) Funzione e trigger generati si chiamano
`<schema>.trgfn_<tabella>_gen_codice` / `trg_<tabella>_a10_gen_codice_ins_upd`, senza la colonna; `config.sistema_codici`
ha UNIQUE solo su `codice_interno` e `prefisso`. Due righe sulla stessa tabella (colonne diverse) si sovrascrivono la
funzione, e cancellarne una toglie il generatore dell'altra. Proposta: togliere le tre righe cablate; o la colonna nel nome,
o un UNIQUE `(schema_tabella, nome_tabella)` (decisione di modello, D-5).

**G-4 — `fn_generate_codice`: oltre `lunghezza_numero` cifre il codice si ripete senza errore.** *Verificato sul corpo.*
`lpad(seq_val::text, len, '0')` **tronca** quando il numero è più lungo di `len` (`lpad('12345678',7,'0') = '1234567'`): con
le 12 righe attuali (`lunghezza_numero = 7`) il codice 10.000.000 rigenera un codice già emesso, e il rifiuto arriva come 23505
grezzo dall'UNIQUE della colonna (o non arriva, dove l'UNIQUE manca). Il modello lo ammette: nessun `MAXVALUE` sulla sequenza,
nessun CHECK. Proposta: `E_…` dedicato quando `length(seq_val::text) > len`. Minore, stesso corpo e stesso trigger di G-3:
`format('%I.%I_%I_seq', …)` quota i tre pezzi separatamente e regge solo con nomi minuscoli (`nome_tabella` è testo libero).

**G-5 — `fn_get_parameter_full`: valori del messaggio invertiti.** *Verificato.*
Il catalogo dice `E_ERRORE_PARAMETRI_TABELLA` = «Parametro:%s non trovato nella tabella: %s»; la chiamata passa
`'config.parameters', p_code`. L'operatore legge «Parametro:config.parameters non trovato nella tabella: SYSTEM_…».
Proposta: scambiare i due valori (il pgTAP del catalogo controlla l'arità, non l'ordine).

**G-6 — `fn_job_run_end` su un id inesistente non fa niente, e non rilascia il lucchetto.** *Verificato sul corpo.*
Con `p_id` che non esiste: `v_saltata` NULL (nessun rifiuto), `UPDATE` di zero righe, `v_already_ended` NULL →
`COALESCE(NULL, TRUE)` → niente `pg_advisory_unlock`. Nessun errore: la corsia resta chiusa fino alla fine della connessione,
cioè proprio il guasto silenzioso contro cui è nata `fn_chiave_lucchetto_job_run`. Proposta: `NOT FOUND` → codice TECNICO
(come `E_JOB_RUN_SALTATA_NON_CHIUDIBILE`).

**G-7 — `fn_norm_testo` è IMMUTABLE ma chiama `unaccent` non qualificato.** *Sospetto, minore; altra area (stradario).*
`unaccent()` è STABLE, vive in `public`, e la funzione non fissa `search_path`. La pagina giustifica IMMUTABLE con gli indici di
espressione: **nessun indice** usa `fn_norm_testo`/`fn_norm_via` (verificato su `pg_index`); l'unico lettore è il trigger
`config.trgfn_stradario_generale_normalize`. Proposta: `public.unaccent(...)` e `SET search_path`, o STABLE.

**G-8 — `trgfn_seed_primo_impianto`: DEFINER eseguibile dall'app, senza il controllo del proprietario.** *Sospetto.*
ACL `zeroerp_app=X`; `trgfn_storico_generic`, per la stessa ragione (l'app può creare tabelle in `django`), controlla
`fn_is_proprietario_tabella` e ha l'EXECUTE revocato all'app. Qui l'app potrebbe montarla su una sua tabella e far scrivere
`dbops.seed_righe` col proprietario. Proposta: stessa difesa dello storico (revoca o guard).

**G-9 — `trgfn_lock_columns` montata senza argomenti dà un errore grezzo.** *Sospetto, minore.*
`array_length(TG_ARGV,1)` è NULL con zero argomenti: il controllo «dispari» non scatta e `FOR i IN 1..NULL` alza 22004 invece di
`E_ARGOMENTI_A_COPPIE`. Il montaggio lo fa l'automazione, sempre con argomenti.

**G-10 — `fn_get_vie_discendenti`: ricorsione senza difesa dai cicli.** *Sospetto; funzione morta (G-29).*
Una trasformazione A→B→A gira all'infinito. Rilevante solo se la funzione resta.

#### DOC-FALSA

**G-11 — pagina `fn_log_and_raise_error`.** *Verificato.*
(a) L'esempio 3 («p_valori VARIADIC omesso: il messaggio non ha %s», cinque argomenti) **non si risolve**:
`EXPLAIN SELECT script.fn_log_and_raise_error('a','b','c','{}'::jsonb,NULL::uuid)` → «la funzione … non esiste»; la guida
Messaggi lo vieta esplicitamente (regola `log-cinque-argomenti`). (b) Il «Flusso» mostra la `format()` senza il ripiego
`W_MESSAGGIO_ARITA` e il `RAISE` col solo `CONSTRAINT`: mancano `COLUMN` (08-08) e `DATATYPE`/bersaglio (23-08), che il COMMENT
descrive. (c) «Connessione permanente `logconn` … per evitare overhead di connessioni multiple»: `fn_log_error_only` prova
**prima** `dblink_exec(<stringa>)` (una connessione nuova a chiamata) e usa `logconn` solo se quella fallisce.

**G-12 — pagina `vw_audit_sources`: «Cosa NON espone (deliberatamente): `storico_table`».** *Verificato.*
La vista espone `storico_table`, e il COMMENT spiega che è entrata il 2026-09-02 proprio perché il backend non ricostruisca il nome
da `code`. Anche la «Definizione» riportata è quella vecchia a tre colonne.

**G-13 — pagina `trgfn_audit_data_user_generic`: il ripiego è `session_user`, non `CURRENT_USER`.** *Verificato.*
La pagina mostra `COALESCE(NULLIF(app.jwt_user,''), CURRENT_USER)`; il corpo chiama `script.fn_nome_utente_di_sessione()`, che
ripiega su `session_user` (e fa `btrim`). La differenza conta dentro un verbo DEFINER, dove `CURRENT_USER` è il proprietario. La
guida audit-e-tracciabilità dice giusto (`session_user`). La «Cronologia» riporta «rinominata da X a X».

**G-14 — pagina `trgfn_canale_origine_immutable`.** *Verificato.*
«Fase **_a10_**»: i tre trigger sono `trg_*_a03_canale_origine_immutable_upd` (ed `a03` è la fase giusta per la guida trigger).
«`vendite.ordini` (schema prefisso per evitare collisione con `acquisti.ordini`)»: il nome è `trg_ordini_a03_…`, senza prefisso.
«Il messaggio include schema/tabella/old/new»: il messaggio ha due segnaposto (schema, tabella); old/new stanno solo nel contesto.

**G-15 — `fn_generate_codice` e `trgfn_config_sistema_codici_sync_gen_codice`, pagine.** *Verificato.*
Pagina `fn_generate_codice`: il codice è `SEQUENZA_NON_CONFIGURATA` (vero: `E_SEQUENZA_NON_CONFIGURATA`); i tipi d'esempio
`ORDINE`, `CLIENTE`, `FATTURA` non esistono (i `codice_interno` sono `pratica`, `soggetto`, `billing_account`…); tace la
troncatura di G-4. Pagina del trigger: «`fn_generate_codice` … crea la sequenza automatica se assente» — falso: la funzione
solleva se manca, la sequenza la crea il trigger stesso (`CREATE SEQUENCE IF NOT EXISTS`).

**G-16 — pagine dei parametri.** *Verificato.*
`fn_get_parameter_full`: codice `ERRORE_PARAMETRI_TABELLA` (vero: `E_…`); la «Firma» mostra `%TYPE` che la firma vera non ha
(`varchar`, `bigint`…, ritorno `text`). `fn_list_parameters_for_user`: il `RETURNS TABLE` riportato non ha `ammette_override`,
che il COMMENT e la guida parametri descrivono.

**G-17 — pagina `fn_log_error_only`.** *Verificato.*
«Firma consigliata» con `p_context DEFAULT '{}'` e `p_tx_id DEFAULT NULL` (la firma vera non ha default); «SECURITY DEFINER
opzionale» (è obbligatorio, lo dice la stessa pagina più sotto e la guida); ripiego `'MESSAGGIO_NON_DEFINITO'` (vero:
`E_MESSAGGIO_NON_DEFINITO`, la guida lo segnala come nome vecchio); «Connessione separata tramite `logconn`» (è il secondo
tentativo). «Garantire `GRANT EXECUTE` solo ai ruoli necessari»: l'ACL è `=X/postgres`, cioè **PUBLIC** (D-3).

**G-18 — guida Messaggi-di-Errore: `fn_get_messaggio` «marcata IMMUTABLE»; «il progetto ne usa due» canali.** *Verificato.*
È STABLE (corretta il 23-04-2026, lo dice il suo COMMENT). I canali strutturati sono tre: manca `DATATYPE` (bersaglio), che
`linee-guida-sql`, `api.md` e `presidi-e-registri-del-debito` già descrivono.

**G-19 — pagina `fn_check_parameter_fk_surrogate`: «se `p_value IS NULL` ritorna true».** *Verificato.*
Il corpo e il COMMENT dicono `NULL` **o stringa vuota** (`default_value` e `overridden_value` sono NOT NULL: il ramo NULL da
solo era irraggiungibile). La tabella «Ritorno» non ha il caso `''`.

**G-20 — `fn_canale_log_stringa` (COMMENT e pagina): «l'eccezione, per ora: `dbops.fn_audit_log_once`».** *Verificato.*
`fn_audit_log_once` oggi scrive nella transazione del chiamante e non ha più nessun ramo dblink né lettura dell'interruttore.
Anche la descrizione del test 16 («tranne questa e `fn_audit_log_once`») va riletta.

**G-21 — pagina `fn_norm_testo`: IMMUTABLE «per l'indice di espressione».** Nessun indice esiste (vedi G-7).

**G-22 — `linee-guida-trigger.md` riga 103: «la normalizzazione sta in `a01`, il giudizio in `a10`».** *Verificato.*
I montaggi di `trgfn_codice_maiuscolo` sono 118 `a01` e 118 `a15`; COMMENT, guida automazione e la stessa linea guida alla
riga 405 dicono `a15`.

**G-23 — `storicizzazione-tabelle.md`.** *Verificato.*
`p_as_of` è `TIMESTAMP` nelle due tabelle dei parametri (è `timestamptz` dal 2026-09-20); «registri … letti da
`fn_get_vie_discendenti`»: nessuno la chiama (G-29).

**G-24 — `fn_get_parameter_di_sessione` (COMMENT e pagina): «primo lettore / chi la usa: `fn_stato_proposto_id`».** *Verificato.*
`fn_stato_proposto_id` non la chiama più (passa da `fn_parametro_obbligatorio_di_sessione`); i lettori sono
`fn_parametro_obbligatorio_di_sessione`, `anagrafiche.fn_scrivi_dati_societari`, `vendite.fn_listini_in_scadenza_senza_successore`.

**G-25 — pagina `fn_data_operativa`.** *Verificato.*
«cascata di override — utente, gruppo, **sessione**, emittente» (il livello sessione è uscito il 2026-11-09); «La usano solo
`fn_calcola_data_documento`, `fn_get_or_create_fattura_header` e il DEFAULT di `vendite.fatture.data`» (oggi 99 funzioni, 27
default, 8 viste); non nomina `fn_fuso_operativo`, a cui il corpo delega lettura e validazione del fuso.

#### MORTO

**G-26 — `script.fn_log` (due overload) e `script.log`.** *Verificato.*
Zero chiamanti nei corpi (`script.log(` e `script.fn_log(` non compaiono in nessun corpo), in `backend/`, `frontend/`,
`db/pgtap`; li nomina solo `scripts/guardrail_forme_changeset.py`. Il «50 funzioni / 511 file» di `chiamanti.tsv` per `log` è un
falso positivo della parola. Le pagine lasciano «resta da verificare il backend»: verificato, nessuno. Proposta: ritiro
(sono tre façade di `fn_log_error_only`; la coppia è anche in `simili_script.tsv`, 0.897).

**G-27 — `fn_get_record_id_as_of`.** *Verificato.* Nessun chiamante (corpi, BE, FE, pgTAP, `dbops.processi`). Gemella di
`fn_get_snapshot_as_of`, con lo stesso difetto G-1.

**G-28 — `fn_get_snapshot_as_of`.** *Verificato.* Solo pgTAP (`config/test-stradario-riclassificazione-unico`,
`storico/test-storico-dall-emissione-v1`); la guida dello storico la indica però come «il modo» per le query storiche (D-1).

**G-29 — `fn_get_vie_discendenti`.** *Verificato.* Nessun chiamante; COMMENT vuoto. Altra area (stradario).

#### DUPLICATO / BB

**G-30 — La riga del catalogo messaggi «nella lingua di sessione, con ripiego `it`» è scritta tre volte.** *Verificato.*
`coalesce(p_lingua?, current_setting('myapp.user_language', true), 'it')` e la query
`WHERE codice = … AND lingua IN (v_lang,'it') ORDER BY (lingua = v_lang) DESC LIMIT 1` stanno in `fn_get_messaggio`,
`fn_log_and_raise_error` e `fn_log_error_only` (che la ripete una seconda volta per `E_MESSAGGIO_NON_DEFINITO`).
`fn_log_and_raise_error` legge la stessa riga **due volte** (via `fn_get_messaggio` per il testo, poi da sé per causa e
soluzione). Candidato BB: una funzione che restituisce `(id, messaggio, causa, soluzione)` della riga; le tre la chiamano.

**G-31 — Copia inline di `fn_giorno_operativo`.** *Verificato.*
`vendite.fn_sync_contabili_fondo_fattura`: `(s.data_assegnazione AT TIME ZONE script.fn_fuso_operativo())::date` è
`script.fn_giorno_operativo(s.data_assegnazione)`. Il COMMENT di `fn_fuso_operativo` elenca come lettori solo le tre funzioni
del giorno e il backend: con la copia, un quarto lettore c'è.

**G-32 — `trgfn_canale_origine_immutable` è un lucchetto di colonna scritto a mano.** *Sospetto: è una scelta da confermare.*
Stessa regola di `trgfn_lock_columns` + `dbops.automation_lock_columns` (colonna immutabile dopo l'INSERT), su tre tabelle, con
un codice per colonna; il registro non ha righe `canale_origine`. Le differenze: il lucchetto ha la porta del migratore, il trigger
a mano no; i valori della frase (nome colonna contro schema/tabella). Se il «nessuna porta» non è voluto, sono tre righe di
registro e una funzione in meno (D-2).

**G-33 — `fn_get_record_id_as_of` / `fn_get_snapshot_as_of`.** Gemelle (stessa verifica di catalogo, stessa query): se ne resta
una, l'altra si ritira (G-27).

Scartati (simili ma voluti): `fn_colonne_tecniche` / `_audit` / `_fuori_confronto` (tre domande diverse, ciascuna dichiara
l'altra); `fn_mese_di` / `fn_fine_mese_di` / `fn_mesi_dopo` / `fn_mesi_del_tratto` (famiglia, si compongono);
`fn_get_parameter_di_sessione` → `fn_parametro_obbligatorio_di_sessione` → `fn_get_parameter_full` (strati);
`trgfn_delete_block_by_guc` vs `trgfn_prevent_modification_generic` (porta del migratore contro «senza porte», dichiarato nel
COMMENT); `fn_intero_positivo_da_testo` su `fn_valore_parametro_non_conforme` (già BB).

#### DOC-STANTIA

**G-34 — COMMENT vivi con brief, id di changeSet, date di revisione o fotografie.** *Verificato.*
`fn_ambiente_dichiarato` (brief, R-1), `fn_codice_normalizzato` (brief-be §6), `fn_data_operativa` («misurato 2026-08-25: 7
fatture su 18», «Rev 2026-10-09 (20261009-41, brief…)»), `fn_fuso_operativo` (brief, 20261009-40, «~8 ms»),
`fn_giorno_operativo` e `fn_inizio_giorno_operativo` (brief, id), `fn_get_messaggio` («Post 23-04-2026»),
`fn_get_record_id_as_of` (rev 20260920-06, documento di valutazione), `fn_log_and_raise_error` («225 punti su 111 funzioni»,
«973 chiamate», tre date, brief), `fn_pgtap_registro_fattura` («44 file pgTAP», id, due brief), `fn_pgtap_set_contesto_operatore`
e `fn_pgtap_emittente_sr_operatore` (brief), `fn_prima_chiave_estranea`, `fn_raise_primo_motivo_se_presente` («ventitre' punti»,
brief), `fn_sqlstate_di_ambiente`, `fn_valore_parametro_non_conforme` (brief), `fn_get_search_detail` (R-4, R-5, R-6, Q-2),
`vw_audit_sources` (storia del 2026-09), `fn_get_parameter_full` (2026-07-27). Da ricordare: ricreando una di queste funzioni
il cancello dei COMMENT boccia i marcatori ereditati.

**G-35 — Pagine con fotografie, cantieri o esempi superati.** *Verificato.*
`fn_audit_summary` («80+ tabelle storico», «Fase 5», id 406-408, link a `/manual/` invece che alle schede);
`fn_log_and_raise_error` («135 RAISE in 46 funzioni», «0 messaggi su 637», «~390 codici», «91%», «(last review 24-04-2026)»);
`fn_log`/`log` («5 chiamanti del motore», oggi 21); `fn_get_vie_discendenti` («vuoto, restituisce sempre zero righe»);
`fn_data_operativa` («25 tabelle e 67 funzioni»); `trgfn_canale_origine_immutable` («id 385»); `fn_job_run_end` (l'esempio
«chiusura su errore» passa `'P0001'` come `p_error_code`, che dal 16-10 è il codice del backend: lo SQLSTATE va in
`p_sqlstate`).

#### DOC-MANCANTE

**G-36 — Oggetti senza pagina `manual/`** (una riga su che cosa dovrebbe dire):

* `fn_raise_primo_motivo_se_presente` — **concetto**: il rubinetto unico «solleva il primo motivo di una `fn_check_*`», l'ordine
  di fusione del contesto, perché tace sul vuoto e non sul non-array. È il BB più chiamato dell'area dopo il log (83).
* `fn_colonne_tecniche`, `fn_colonne_audit`, `fn_colonne_fuori_confronto` — **concetto**: le tre domande («cambiata?», «chi la
  scrive?», «e con le generate in un BEFORE?») e chi le pone; oggi stanno solo nei COMMENT e in storicizzazione-tabelle.
* `fn_fuso_operativo`, `fn_giorno_operativo`, `fn_inizio_giorno_operativo` — **concetto**: il fuso aziendale, proiettare contro
  filtrare per giorno, fail-loud; c'è solo la pagina di `fn_data_operativa`, che non le nomina.
* `fn_valore_parametro_non_conforme`, `fn_intero_positivo_da_testo` — concetto: le forme di `tipo_valore` e la lettura che non
  ripiega (la guida parametri le copre; manca la scheda).
* `trgfn_padri_esistenti` — concetto (automazione PADRI_ESISTENTI, fase a09): la guida automazione la copre, manca la scheda.
* `fn_ambiente_dichiarato` — dettaglio: chi descrive contro chi decide (`fn_ambiente_installazione`).
* `fn_pgtap_registro_fattura` — dettaglio di fixture: basta l'include `_fixture-pgtap.md` come le sorelle.
* `fn_stato_id_dichiarato` — altra area (F).

**G-37 — COMMENT vuoti o generici.** Vuoti: `fn_get_vie_discendenti`, `fn_norm_testo`. Generici: `fn_generate_codice` (non
dice la troncatura né il codice d'errore), `uuid_nil` (non dice che è la sentinella del `tx_id` a canale spento), le façade `fn_log`.

### 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `guide/Messaggi-di-Errore-e-Generazione-Log.md` | **indietro**: `fn_get_messaggio` «IMMUTABLE» (è STABLE); «i canali sono due» (sono tre, manca `DATATYPE`); non dice che `fn_log`/`log` sono morte (G-18) |
| `guide/configurazione-e-gestione-parametri.md` | coerente (cascata a 6, niente sessione, `fn_fuso_operativo` legge un parametro con `ammette_override = false`) |
| `guide/automazione-db.md` | coerente per i trigger dell'area (lock, delete block, codice maiuscolo a01/a15, seed, padri, audit) |
| `guide/audit-e-tracciabilita.md` | coerente (`session_user`); è la scheda di `trgfn_audit_data_user_generic` a contraddirla (G-13) |
| `guide/storicizzazione-tabelle.md` | **indietro** su `p_as_of` e `fn_get_vie_discendenti` (G-23); sul modello è coerente, ed è il **codice** delle due funzioni `*_as_of` a non rispettarla (G-1) |
| `guide/tx_id_implementation_guide.md` | coerente (sentinella `uuid_nil`, canale da `fn_canale_log_stringa`) |
| `guide/pgtap-come-si-scrive-un-test.md` | coerente (helper `fn_pgtap_*`, ordine mondo → contesto) |
| `linee-guida-trigger.md` | **indietro** alla riga 103 (giudizio del codice in `a10`, è `a15`; la riga 405 dice giusto) (G-22) |

### 4. Domande per Tid

* **D-1** — `fn_get_snapshot_as_of` / `fn_get_record_id_as_of`: nessun lettore di produzione, una guida che le raccomanda e un
  difetto sulle shadow condivise. Si correggono (filtro `origine_schema`) o si ritirano insieme alla raccomandazione?
* **D-2** — `canale_origine`: resta un guard a mano **senza** porta del migratore, o diventa tre righe di
  `dbops.automation_lock_columns` (con la porta)? È il «nessuna strada» che decide.
* **D-3** — `fn_log_error_only` (DEFINER di `postgres`) ha l'EXECUTE a **PUBLIC**: voluto (ogni ruolo che solleva deve poter
  loggare, perché `fn_log_and_raise_error` è INVOKER) o va ristretto ai ruoli del progetto?
* **D-4** — Ritiro delle façade `fn_log` ×2 e `log` (G-26), e di `fn_get_vie_discendenti` (G-29, area stradario)?
* **D-5** — `config.sistema_codici`: un solo generatore per tabella (UNIQUE `(schema_tabella, nome_tabella)`) o la colonna nel
  nome di funzione e trigger generati (G-3)? E il tetto delle cifre: errore, o allargamento automatico (G-4)?

