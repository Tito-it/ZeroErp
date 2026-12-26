# Brief DB — Revisione dello schema `script`: la documentazione, il codice contro la doc, i duplicati e i building block

## ⏭️ Chi riparte — aggiornato al 2026-12-25, alla chiusura di Q-S-6

**Riparte: Tid**, con il via a Q-S-17 (il registro degli errori conserva i valori) e con le due decisioni nate da
Q-S-11, qui sotto. Il giro di Q-S-6 è **chiuso il 2026-12-25**: `20261224-55 … -63` e i due CSV verificati
(`/verifica-db`), applicati da Tid, scratch ricostruito da zero oltre `20261223-85`, pgTAP verdi, doc autogenerata
rigenerata, committato su richiesta di Tid (§5.7, «Chiusura»). Il giro di Q-S-11 è **chiuso il 2026-12-25**
(D-6, D-2, D-4): `20261224-47 … -54` verificati (`/verifica-db`), applicati da Tid, pgTAP verdi, doc autogenerata
rigenerata, committato su richiesta di Tid (§5.6, «Chiusura»). D-5 è decaduta senza codice (Tid, 2026-12-25): un kit si vende solo a
quantità fissa, come dice la I-D6. Il giro di Q-S-2 è **chiuso il 2026-12-25**:
`20261224-22 … -42` verificati (`/verifica-db`), applicati da Tid con `ci_apply`, pgTAP verdi, doc autogenerata
rigenerata, committato su richiesta di Tid (§5.5, «Esito», «Esito della verifica critica» e «Chiusura»). La
veste e l'identità di sessione hanno ciascuna la sua sede, `script.fn_ruolo_applicativo_di_sessione` e
`script.fn_identita_di_sessione`, e nessuna funzione, vista o policy le legge più da sé; una veste o
un'identità **fuori dominio** è `E_SCRIPT_CHIAMATA_NON_VALIDA` per tutti (§5.5, «Garanzie ritirate»). I
segnaposto `-43 … -45` sono tolti. La richiesta al team BE di Q-S-2 è **fatta il 2026-12-25** (`f149a66db`). Al team BE/FE resta una richiesta,
non bloccante: quella di Q-S-11. Lo smoke di Q-S-6 è fatto il 2026-12-26 (§7). Lo stesso giorno
**Q-S-13 è chiusa senza codice** (Tid, 2026-12-25; §7): nessun gesto imposta la password di un altro, quindi
l'obbligo di cambio resta spento e pronto; corrette le guide e le pagine che dicevano il contrario. **Decisioni
aperte di Tid:** due, nate da Q-S-11 (§5.6, «Trovato e non toccato»): la riga che cambia kit a parità di quantità, e la
copia di un kit con un legame chiuso.

Il 2026-12-24, su richiesta di Tid, i giri chiusi sono passati all'archivio: il racconto e le righe chiuse di
questa testata, le spunte, il §4.4, i §5.1 … §5.3 e le richieste al BE fatte stanno in [§«Spostato dal documento vivo il 2026-12-24»](../work-done/2026/brief-db-revisione-script-storia.md),
dopo quelli del 2026-12-22.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 5-quinquies | team BE/FE | ✅ `PermissionsResolver.get_ruolo_applicativo` legge la veste dalla sede, fatto il 2026-12-25 | §7 | — |
| 5-sexies | team BE/FE | Il codice nuovo dei componenti (policy generata e ripiego) e il censimento dei lettori | §7, Q-S-11 | — (il lato DB è applicato dal 2026-12-25) |
| 5-septies | team BE/FE | ✅ Lo smoke della fattura si adegua al ripiego sul domicilio fiscale, fatto il 2026-12-26 | §7, Q-S-6 | — |
| 6 | sessione DB | I giri nati dalle decisioni: righe e kit (Q-S-11, chiusa il 2026-12-25), indirizzi (Q-S-6, chiusa il 2026-12-25), registro errori (Q-S-17), trigger function DEFINER (Q-S-18, chiusa il 2026-12-23) | §4.5, fase 5 | per Q-S-17 il via |
| 7 | team BE/FE | Le richieste del §7, scritte col percorso intero al via del giro che le porta | §7 | il giro |
| 8 | sessione DB | Il giro dei metadati: COMMENT e il presidio `test-comment-al-presente` esteso a `script` | §3.5, fase 6 | 5 e 6: non si riscrive il COMMENT di un oggetto che si ritira |

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-20. **A chi:** Tid e team DB.
> **Origine:** richiesta di Tid, 2026-12-20: rivedere lo schema `script` come le revisioni di `maintenance`, `ui`,
> `anagrafiche`, `pagamenti` (in `work-done/2026/`): la doc fuori standard o mancante, la doc rimasta indietro rispetto
> al codice, le funzioni che non fanno ciò che la doc promette; per `script` in più i duplicati e i candidati building
> block (regola del 2, `.codex/AGENTS.md`).
> **Brief vicini verificati:**
> [brief-db-email-documenti-stampati](../work-done/2026/brief-db-email-documenti-stampati.md) ha creato in `script` il BB
> `fn_sorgente_documento_richiesto` e le funzioni della controparte e delle altre parti (EH-12, chiuso: storia §4.1); il
> suo lato DB è committato. [brief-db-reseller](../work-done/2026/brief-db-reseller.md) e
> [brief-db-acquisti-allineamento-tabelle](brief-db-acquisti-allineamento-tabelle.md) nominano funzioni di `script`
> senza cambiarle. Il [registro dei residui](registro-residui-aperti.md) aveva la voce «i COMMENT con la marca «rev» di
> sei `fn_scope_ef_whitelist_via_*`»: è entrata qui (B-15 la corregge: sono 32 adattatori più 7 oggetti) ed è uscita
> dal registro il 2026-12-24, col passo 3 di Q-S-1: degli adattatori resta `via_efba`, col COMMENT riscritto
> (`20261224-17`). Gli altri COMMENT di `script` restano alla fase 6.
> **Guide verificate:** `scripts/guide_coinvolte.py` su tutti i 480 oggetti dà 42 guide e 23 note di dominio. Le guide
> indietro sono aggiornate nel giro 0 (storia §3.6, §8); restano le parti **contraddette** dal codice, che aspettano
> una decisione (§3.6). Le guide verificate dei giri chiusi (1a, 1b, D-3 e ritiri, D-21, Q-S-23, il super admin fuori
> catalogo, il codice di invocazione dell'annullo) sono nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md),
> §«Spostato dal documento vivo il 2026-12-22»; quelle dei giri chiusi dopo, nel §4.4 e nei §5.2 e §5.3 di quello del
> 2026-12-24. Quelle del passo 3 di Q-S-1 stanno nel §5.4, quelle di Q-S-2 nel §5.5, quelle di Q-S-11 nel §5.6,
> quelle di Q-S-6 nel §5.7.

⚠️ Il DDL e il corpo di ogni oggetto si prendono dal catalogo o dalla doc auto-generata, non dagli YAML. Gli id delle
scoperte (`A1-n`, `B-n`…) rimandano all'allegato
[brief-db-revisione-script-censimento](brief-db-revisione-script-censimento.md), dove stanno fatto, citazione e
proposta. Le pagine `manual/` descrivono i difetti aperti in «⚠️ Che cosa oggi non copre»: il giro che ne corregge uno
toglie anche quella riga.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data. Le voci chiuse sono nell'archivio.

* [x] **Fasi 1-4, le parti chiuse della fase 5 e l'analisi critica** (2026-12-20 … 2026-12-22): censimento, decisioni,
  giro 0, giri 1a e 1b, ritiro dei morti senza dipendenze, D-21 con Q-S-14, Q-S-23, le tre proposte del §8.1. Il piano
  con le spunte com'era al 2026-12-22 è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §0;
  le spunte chiuse dopo, fino al 2026-12-24, in §«Spostato dal documento vivo il 2026-12-24».
* **Fase 5 — I giri con decisione** (§4.3, §4.4, §4.5), uno per tema, nell'ordine della sessione DB, prima tutto il DB
  e poi il BE (Tid, 2026-12-21)
  * [x] Le sedi uniche del §3.3: le check (C2-8, C2-9, C2-11), C2-10 coi due residui, sorgenti e anagrafiche
    (Q-S-5, Q-S-8, EH-2, Q-S-10, F-13, F-19), le righe senza giro (A1-11, A1-12, A2-9, C1-B4 con D-25): chiuse
    fra il 2026-12-22 e il 2026-12-23. Le spunte, passo per passo, sono nell'archivio, §«Spostato dal documento vivo il 2026-12-24»
  * [ ] Restano fuori, e nessuna è un giro da aprire adesso: A1-1 (la decide Tid), C1-1 (aspetta il modello di
    `target_table`), G-30 (dentro Q-S-17)
  * [x] Q-S-1: il BB del perimetro al posto degli adattatori `via_*`, il registro ritirato (2026-12-24)
    * [x] Passo 1 (DB), `20261223-77` … `-86`, e passo 2 (BE), `387e179b6`: chiusi il 2026-12-23 (archivio)
    * [x] Passo 3 (DB), 2026-12-24: il ritiro di `via_sr`, delle tre funzioni del registro, delle due tabelle e delle loro
      ombre, col ritiro di
      `fn_check_ba_visible_for_emittenti` (B-12)
      * [x] Censito e analizzato in sola lettura; piano e scelte D-P3-1 … D-P3-4 per Tid (§5.4, 2026-12-24)
      * [x] Le scelte di Tid: D-P3-1 … D-P3-4 accolte come proposte (2026-12-24)
      * [x] Il via e il range: da `-15`, l'altra sessione lavora fino a `-14` (Tid, 2026-12-24)
      * [x] Scritto e provato sullo scratch, `ci_apply` simulato e rollback comprese; pgTAP, pagine e guide:
        `20261224-15 … -21` (2026-12-24; §5.4, «Esito»)
      * [x] Verifica critica: nessun difetto nei changeSet e nei pgTAP (2026-12-24; §5.4)
      * [x] Apply con `ci_apply` e pgTAP verdi (Tid, 2026-12-24); doc autogenerata rigenerata (2026-12-24)
      * [x] Commit, su richiesta di Tid (2026-12-24)
  * [x] Q-S-18: l'esecuzione delle trigger function DEFINER tolta all'app, dal loop dei grant: chiusa il
    2026-12-23 (`20261223-76`; archivio)
  * [x] Q-S-2: la sede della veste e dell'identità di sessione (chiusa il 2026-12-25)
    * [x] Via di Tid al giro (2026-12-24)
    * [x] La misura del costo nelle policy e il censimento dei lettori alla ripresa, in sola lettura; scelte
      D-VS-1 … D-VS-5 per Tid (§5.5, 2026-12-24)
    * [x] Le scelte di Tid: D-VS-1 … D-VS-5 accolte come proposte; il via e il range da `20261224-22`
      (2026-12-24)
    * [x] Scritto e provato sullo scratch: sedi, lettori, policy, presidi, pagine e guide (`20261224-22 … -42`,
      §5.5 «Esito», 2026-12-24)
    * [x] `/verifica-db` (2026-12-24); apply con `ci_apply`, pgTAP verdi, doc autogenerata e commit, su
      richiesta di Tid (2026-12-25)
  * [x] Q-S-11, le righe e i kit, ognuno col pgTAP che costruisce il caso (§5.6; chiusa il 2026-12-25)
    * [x] Via di Tid e censimento alla ripresa, in sola lettura (2026-12-25)
    * [x] D-6, D-2 e D-4 scritte e provate su un clone dello scratch, ritorno compreso: `20261224-47 … -54`,
      pgTAP, codice d'errore, pagine e guide (2026-12-25)
    * [x] D-5 decaduta senza codice: un kit si vende solo a quantità fissa, vale la I-D6 (Tid, 2026-12-25)
    * [x] `/verifica-db` in una sessione nuova (2026-12-25)
    * [x] Apply e pgTAP verdi (Tid), doc autogenerata rigenerata, commit su richiesta di Tid (2026-12-25)
  * [x] Q-S-6, la catena unica dell'indirizzo; la guida `gestione-degli-indirizzi` nello stesso giro (§5.7)
    * [x] Storia riletta, censimento dei lettori e due controesempi provati sullo scratch, in sola lettura (2026-12-25)
    * [x] Le scelte di Tid: D-IN-1 … D-IN-4 accolte come proposte; il via (2026-12-25)
    * [x] `20261224-55 … -63` e i due CSV scritti e provati sullo scratch, andata e ritorno; pgTAP, pagine e guide (2026-12-25)
    * [x] `/verifica-db` (2026-12-25)
    * [x] Apply di Tid su dbdev e sullo scratch (2026-12-25)
    * [x] Ricostruzione da zero (§5.4, «Trovato dalla CI») e pgTAP verdi (Tid), doc autogenerata, commit su richiesta di Tid (2026-12-25)
  * [ ] Q-S-17, il registro degli errori conserva i valori
  * [x] Q-S-13, l'accensione del cambio password obbligato: chiusa senza codice, con la documentazione
    corretta (Tid, 2026-12-25; §7)
* **Fase 6 — Il giro dei metadati** (§3.5), dopo i ritiri della fase 5
  * [ ] COMMENT al presente (l'elenco raccolto nel giro 0 è nell'archivio, §9), tolti gli oggetti che i giri 1 … 5
    hanno ricreato o ritirato
  * [ ] `script` nel presidio `dbops/test-comment-al-presente-v1`, per ultimo: prima sarebbe rosso
  * [ ] Le guide con nomi di brief o fotografie datate segnalate dal giro 0 (§8.2)
* **Fase 7 — Chiusura**
  * [ ] Suite pgTAP intera, archiviazione in `work-done/`
  * [ ] Il debito che resta va in un brief nuovo «aperto, non iniziato» (Q-S-4, le capability di vendita, è già uno),
    con un rimando breve nel registro

## 1. Il perimetro

Lo schema `script` contiene, al 2026-12-20, 467 funzioni (416 funzioni, 52 trigger function, `fn_log` con due
overload; 328 in plpgsql, 140 in sql) e 13 viste. Non ha tabelle. È la sede dei building block del DB, insieme a `dbops`:
guard e permessi, perimetro RLS, modello del documento, check delle azioni, righe, sorgente polimorfa, anagrafiche,
infrastruttura (log, parametri, tempo, audit).

Per leggerlo è diviso in nove aree. Un oggetto sta in una sola area, anche quando ne tocca due:

| Area | Oggetti | Che cosa |
| --- | --- | --- |
| A1 | 42 | permessi: guard, permessi effettivi ed ereditati, livelli e tetto d'area, azioni, super admin, override |
| A2 | 58 | accessi: credenziali, vesti, porte, login, TOTP, password, utente tecnico, identità di sessione |
| B | 58 | perimetro RLS: `fn_scope_*`, adattatori `via_*`, scope emittenti, guard di scrittura sull'emittente |
| C1 | 48 | modello del documento: `fn_doc_*`, `trgfn_doc_*`, capability `fn_available_actions_*`, stati |
| C2 | 56 | le check delle azioni dei documenti |
| D | 65 | righe del documento: trigger di riga e di componente, check d'articolo, posizioni, note, IVA, UoM |
| EH | 42 | sorgente polimorfa e segment key; check di pagamenti, magazzino, titoli IVA, utility, catasto, conti |
| F | 48 | anagrafiche: CF e P.IVA, indirizzi, stradario, contatti, billing account, cliente, ricerca |
| G | 63 | infrastruttura: log ed errori, parametri, tempo, audit e storico, codici, lucchetti, helper pgTAP |

Ogni difetto si regge sul **modello** (che cosa ammettono colonne, vincoli e corpi). I conteggi che compaiono sono
fatti datati al 2026-12-20, non motivi.

## 2. La forma della documentazione

Chiusa nel giro 0 (2026-12-20): le pagine `manual/` delle nove aree passano i controlli di `standard-guide.md`, e gli
oggetti senza pagina sono dettagli interni elencati area per area. Il censimento della forma e il racconto sono
nella [storia](../work-done/2026/brief-db-revisione-script-storia.md), §2 e §8.

## 3. Che cosa ha trovato il censimento

Conteggi per area, come li riportano i rapporti (le voci sono raggruppate per scoperta, non per oggetto):

| Area | CODICE (verif. + sosp.) | DOC-FALSA | MORTO | DUPLICATO/BB | Senza pagina | Guide non coerenti |
| --- | --- | --- | --- | --- | --- | --- |
| A1 | 3 + 1 | 6 | 1 | 4 (+2 sosp.) | 2 | 5 |
| A2 | 3 + 1 | 4 | 0 | 3 | 12 | 3 |
| B | 1 + 3, 1 fragilità | 5 | 19 + 3 | 2 | 28 | 4 |
| C1 | 1 + 4 | 6 | 1 | 5 | 6 | 4 |
| C2 | 2 + 3 | 5 | 0 | 6 | 14 | 2 |
| D | 3 + 4 | 13 | 0 | 6 | 21 | 2 |
| EH | 2 | 5 | 1 | 4 | 17 | 3 |
| F | 3 + 3 | 3 | 4 | 4 | 11 | 2 |
| G | 6 + 4 | 15 | 4 | 4 | 13 | 3 |

### 3.1 Il codice contro la doc: i difetti più gravi

✅ Tutti corretti nei giri 1a, 1b, D-21 e nel codice di invocazione dell'annullo (2026-12-20 … 2026-12-22). La
tabella è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §3.1. I sospetti restano
nell'allegato: si verificano col pgTAP che li costruisce, nel giro che li tocca.

### 3.2 La doc che dice il falso

Corretta nel giro 0 (2026-12-20, [storia](../work-done/2026/brief-db-revisione-script-storia.md) §3.2 e §8).

### 3.3 Duplicati e candidati building block

Regola del 2, giudicata sul significato. Le coppie solo testualmente simili sono scartate nei rapporti, con il motivo.

**Copie della stessa regola** (si ritirano nel giro dell'estrazione). Le righe chiuse (D-21, A2-1, EH-12, il giorno
operativo) sono nell'archivio, §3.3; quelle chiuse fra il 2026-12-22 e il 2026-12-23 (A1, A2-9, C1 lo stato
della testata, C2-8 … C2-11, EH-13, F-13, F-14, F-19) in §«Spostato dal documento vivo il 2026-12-24»:

| Id | La regola | Dove sta | Proposta |
| --- | --- | --- | --- |
| A2-7 | la veste e l'identità di sessione | 366 letture inline nelle policy, 7 funzioni con due significati della GUC assente; la sede dichiarata la usa una sola funzione | Q-S-2 |
| B-13 | `check(u, resolve(modo, id))` | 32 adattatori `via_*`, e inline in più di 17 verbi | Q-S-1 |
| C1-B1 | l'ossatura della capability | 8 `fn_available_actions_*` di vendita, già divergenti su `can_change_state`, `reason`/`reasons`, il motivo «senza righe» | Q-S-4 |
| F-12, F-7 | quale indirizzo di tipo X | `fn_get_indirizzo` (col fallback fra tipi) e `fn_resolve_indirizzo_documento` (senza) | Q-S-6 |
| G | il messaggio nella lingua di sessione | `fn_get_messaggio`, `fn_log_and_raise_error` (che lo legge due volte), `fn_log_error_only` | una sede |
| A1-1 | «il rapporto di lavoro è in corso alla data operativa» (`ru.attivo`, `valido_dal`, `valido_al` contro `fn_data_operativa`) | `fn_veste_utilizzabile` e, dal giro 1a (`20261220-05`), `fn_get_uo_id_for_user`, che la riscrive per la veste tecnica | un BB del rapporto in corso, che le due chiamano: lo decide Tid (verifica del 2026-12-20) |
| C1-1 | la sorgente di una tabella | `trgfn_doc_stato_iniziale`, `trgfn_doc_stato_solo_dal_verbo` e, dal giro 1a, `trgfn_doc_guard_emittente_ba` cercano in `config.sorgenti` la riga di `TG_RELID` | un BB, quando si decide il modello: `target_table` **non è unica** (unici sono solo `codice` e `codice_interno`), e i tre lettori trattano in modo diverso le due righe; il guard del giro 1a lo rifiuta come errore di montaggio |

**Famiglie che non sono copie** (scelte volute, dette nei rapporti): i nomi-porta `fn_stato_*_id` sopra
`fn_stato_per_colonna_id`; le tre capability di magazzino; i guard di riga `erogazione_obbligatoria`,
`periodicita_canone`, `quantita_per_fonte` (ognuno con regola, codice e CHECK suoi); la famiglia CF e P.IVA (nessuna
copia dell'algoritmo).

### 3.4 Gli oggetti morti

Ricalcolati dalla sessione che coordina ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)): nessuna dipendenza in `pg_depend`, nessun corpo che li nomini fuori dai
commenti, nessun trigger, nessun file del backend fuori dai test, nessun CSV del seed. Restano i pgTAP che li provano.

**Senza chiamanti, ritirati** (2026-12-21, §4.3): 19 adattatori, sette funzioni, `script.log` e due viste;
l'elenco è nell'archivio, §3.4.

**Senza chiamanti, ma restano** (⚠️ corretto il 2026-12-20: fino all'analisi critica stavano nell'elenco sopra, e il
§4.3 li avrebbe ritirati contro la decisione Q-S-9):

* `fn_get_record_id_as_of` e `fn_get_snapshot_as_of`: corrette nel giro 1b (G-1), la guida dello storico le raccomanda;
* `fn_subentro_cliente` e `fn_get_conto_bancario_predefinito` (che una guida prescrive): aspettano il consumatore;
* `fn_disdetta_cliente`: come il subentro (Q-S-16, accolta).

⚠️ `fn_subentro_cliente` e `fn_get_conto_bancario_predefinito` sono verbi di un dominio, non resti: «nessun chiamante»
può voler dire «il consumatore non è ancora costruito». Per loro la domanda era diversa (Q-S-9, decisa). Il nome `log` che il primo
censimento dava come usato era un falso positivo (G-26). Vivi solo nei pgTAP perché il registro che dovrebbe guidarli
non lo legge nessuno: `fn_scope_ef_whitelist`, `fn_scope_ba_ownership`, `fn_scope_fornitore_ownership` (B-11, Q-S-1).

### 3.5 I metadati

COMMENT delle 468 firme al 2026-12-20: 107 con «rev» o «latest review», 174 che citano un brief, 89 con un id di
changeSet, 152 con una data, 3 vuoti. Diversi elencano chiamanti che non chiamano più o che non esistono (A2-5, C1,
EH). Lo schema `script` non è nell'elenco del presidio `dbops/test-comment-al-presente-v1`: entra lì nel giro dei
metadati, così il difetto non rientra.

### 3.6 Le guide

Le guide indietro sono aggiornate nel giro 0 ([storia](../work-done/2026/brief-db-revisione-script-storia.md) §3.6 e §8). Restano le parti contraddette dal codice.
Le decisioni sono prese (2026-12-20): ogni guida si riallinea nel giro che costruisce la sua decisione. La riga di
`emittenti-fiscali` (Q-S-3, giro 1b) è nell'archivio, §3.6.

| Guida | Che cosa | Decisione |
| --- | --- | --- |
| `gestione-degli-indirizzi` r. 155–159, 196, 198, 806 (al 2026-12-20) | dicono che processi e documenti scelgono l'indirizzo con la catena fra tipi o con `fn_get_indirizzo`; il codice dei documenti non lo fa | Q-S-6 |
| `distinta-dei-kit` §5 | ✅ riallineata il 2026-12-25 (§5.6) | Q-S-11 |
| `contratto-guc-app` §6 | la sede della veste di sessione | Q-S-2 (la misura) |
| `contratto-guc-app` §5.1 | usa ancora `fn_scope_ef_whitelist` e `fn_scope_ba_ownership` come esempi | cadono con Q-S-1 |

## 4. I lavori proposti

EH-12 è chiuso nel giro della mail ([storia](../work-done/2026/brief-db-revisione-script-storia.md) §4.1).

### 4.2 Giro 1: i difetti verificati

✅ Chiuso: 1a applicato il 2026-12-20, notte, 1b il 2026-12-21, D-3 il 2026-12-21. Il piano, l'esito voce per voce,
le scelte della sessione e le verifiche sono nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md),
§4.2, con la stessa numerazione: i changeSet e i pgTAP che citano «§4.2» la trovano lì.

### 4.3 Ritiri

⚠️ Riscritto il 2026-12-20: prima diceva «i morti del §3.4, dopo Q-S-1 e Q-S-9», e teneva insieme oggetti che non
dipendono da niente e oggetti che aspettano un building block.

* ✅ **Subito, col via** (fatto il 2026-12-21): il primo elenco del §3.4. I 19 adattatori senza chiamanti non aspettano il BB di Q-S-1: nessuno
  li chiama, e ritirarli non cambia nessun lettore. `fn_get_vie_discendenti` è fra questi (Q-S-20, accolta).
* **Con il giro di Q-S-1** (§4.4): i 13 adattatori vivi, `fn_scope_ef_whitelist`, `fn_scope_ba_ownership`,
  `fn_scope_fornitore_ownership` e le due tabelle del registro.
* **Non si ritirano**: il secondo elenco del §3.4.

Ogni ritiro toglie anche i pgTAP che provano l'oggetto, la pagina `manual/` e le righe delle guide che lo prescrivono.

✅ **Il primo elenco è ritirato** (`20261221-30` … `-34`, 2026-12-21): esito, censimento e prova nell'archivio, §4.3.
**Resta**: altre undici policy hanno un COMMENT che nomina un adattatore ancora vivo. Vanno col giro di Q-S-1, che
ritira quegli adattatori. ⚠️ Riletto il 2026-12-23 (§5.3 «Esito del passo 1»): sei nominano un adattatore che il
passo 1 ritira e sono riscritti in `20261223-86`; quattro nominano `via_sr` e vanno col passo 3; uno nomina
`via_efba`, che resta.

### 4.4 Building block e sedi uniche

Le righe del §3.3, nell'ordine di Tid. Quelli che cambiano un contratto letto dal backend chiedono una richiesta al
team BE/FE (§7).

* **Q-S-1, il perimetro.** Un BB al posto dei 13 adattatori vivi e delle composizioni inline; il registro si ritira.
  È un cambio di modello: revoca il §4.4 di `work-done/2026/sviluppo-multi-face-auth.md` (2026-04-18), che ha creato
  `config.scope_policy` e `config.identita_scope_bindings` (`20260418-50`, `-51`) come sede generale degli scope. Il
  giro ha la sezione «Garanzie ritirate» per le due tabelle. Il BE ne ha due lettori (§7). ⚠️ Corretto dal §5.3
  (2026-12-23): gli adattatori che il BB sostituisce sono 12, `via_efba` è un'altra domanda; il piano è in tre passi.
* ✅ **D-21, il prezzo in attesa sui componenti**, con D-1, D-7 e Q-S-14: `20261221-35` … `-39`, chiuso il
  2026-12-21 (`d97340618`). Il giro, chi scrive sui componenti e la verifica sono nell'archivio, §4.4.
* ✅ **Quattro giri chiusi fra il 2026-12-22 e il 2026-12-23**: le copie nelle check dei documenti, C2-8, C2-9,
  C2-11 (`20261222-09` … `-27`); C2-10 coi due residui (`20261222-28` … `-36`); le sedi uniche del catalogo
  delle sorgenti e delle anagrafiche, Q-S-5, Q-S-8, EH-2, Q-S-10, F-13, F-19 (`20261223-01` … `-19`); le righe
  del §3.3 senza giro, A1-11, A1-12, A2-9, C1-B4 con D-25 (`20261223-41` … `-60`). Censimenti, scelte (D-C10,
  D-SU, V-1, D-SP), esiti, verifiche critiche e guide verificate sono nell'archivio, §4.4 di
  §«Spostato dal documento vivo il 2026-12-24», con la stessa numerazione: changeSet, pgTAP e pagine che citano «§4.4» li trovano lì.
* **Le 7 funzioni che leggono le GUC della veste con due significati**: si allineano comunque (Q-S-2). La scelta
  della sede aspetta la misura del costo nelle policy, che è una voce del piano (fase 5) e la fa la sessione DB.
  ⚠️ Corretto dal §5.5 (2026-12-24): la misura è fatta, i lettori di oggi non sono più quei sette, e i due
  significati sono due domande che restano.
* **C1-B1 e C1-2, le capability di vendita**: cantiere a sé con il team BE/FE (Q-S-4), in un brief nuovo alla chiusura.

### 4.5 Difetti con decisione di modello

⚠️ Riscritto il 2026-12-20, notte: le decisioni del §5 sono tutte prese, e ognuna ha il suo giro nella fase 5.

| Decisione | Che cosa si costruisce | Scoperte |
| --- | --- | --- |
| Q-S-6 | una catena sola dell'indirizzo; sul documento il ripiego dello slot; il livello di provenienza | F-7, F-12; `gestione-degli-indirizzi` |
| Q-S-11 | le quattro regole delle righe e dei kit; scritte D-6, D-2, D-4, decaduta D-5 (§5.6) | D-2, D-4, D-5, D-6 |
| Q-S-13 | ✅ niente: chiusa senza codice il 2026-12-25 | §7 |
| Q-S-17 | i valori nel registro degli errori | G |

**Restano da decidere** le domande di dettaglio dei rapporti, quando il giro tocca il loro oggetto: B-2 (con B-12,
richiesta al BE), B-3, C1-3, C1-4, F-4, e i resi senza guard d'ammissione (area D, domanda 6).

### 4.6 La mappa: ogni scoperta verificata ha un giro

Scritta il 2026-12-20 dall'analisi critica (§9). Le colonne dei giri 1a e 1b sono chiuse: la mappa intera è
nell'archivio, §4.6. Restano:

| Area | BB e sedi uniche (§4.4) | Aspetta una decisione (§4.5) |
| --- | --- | --- |
| A1 | — | — |
| A2 | le 7 funzioni delle GUC (A2-4, A2-7) | — |
| B | B-13 (Q-S-1) | B-2, B-3 |
| C1 | C1-2 (cantiere a sé, Q-S-4) | C1-3, C1-4 |
| C2 | — | — |
| D | — | — |
| EH | — | — |
| F | — | F-4 |
| G | — | — |

## 5. Le decisioni per Tid

✅ Tutte prese (2026-12-20 … 2026-12-22). Le quattro tabelle, con domanda, proposta ed esito di ciascuna, sono
nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §5. Qui restano le decisioni che **un giro
deve ancora costruire**, con ciò che decidono; la domanda intera si legge lì. Le decisioni non sono il via ai giri:
lo dà Tid giro per giro.

| # | Che cosa si costruisce | Giro |
| --- | --- | --- |
| Q-S-1 | un BB unico al posto dei 32 adattatori `via_*` e delle composizioni inline; il registro `config.scope_policy` / `identita_scope_bindings` si ritira. Revoca il §4.4 di `sviluppo-multi-face-auth` (2026-04-18) | §4.4, §7 |
| Q-S-2 | la sede della veste di sessione si sceglie dopo la misura del costo nelle policy; le 7 funzioni che leggono le GUC con due significati si allineano comunque | §4.4, fase 5 |
| Q-S-4 | le 8 capability di vendita su un BB comune: cantiere a sé con il team BE/FE, in un brief nuovo alla chiusura | §4.4 |
| Q-S-6 | una catena sola per trovare l'indirizzo, usata da tutti i lettori; sul documento il ripiego resta quello dello slot (`tipi_indirizzi_allowed.ripiego_tipo_indirizzo_id`); la catena dice da quale livello viene la riga. ⚠️ Prima si rilegge la storia di `work-done/2026/brief-db-indirizzi-documento-seguono-il-cliente.md` | §4.5 |
| Q-S-11 | (D-6) il componente si giudica contro la distinta solo quando il legame nasce o cambia; (D-2) al cambio d'articolo la riga rilegge unità e fattore; (D-4) niente componenti sotto ADESIONE ed ESCLUSIONE, regola di tabella con un codice suo; (D-5) il kit su una riga a quantità a valle è ammesso, i componenti senza quantità finché il padre non ce l'ha. ⚠️ D-5 è decaduta il 2026-12-25: vale la I-D6 del 2026-10-21, kit solo a quantità fissa (§5.6) | §5.6 |
| Q-S-13 | ✅ chiusa senza codice (2026-12-25): il gesto «un amministratore imposta la password per l'utente» non esiste; la regola resta per chi lo costruirà | §7 |
| Q-S-17 | il registro degli errori conserva i **valori**, non la frase | §4.5 |

Restano senza giro, per decisione: Q-S-9 e Q-S-16 (i verbi senza consumatore restano, §3.4).

### 5.1 … 5.3 Q-S-18 e il passo 1 di Q-S-1: chiusi

✅ Il censimento per Q-S-18 (§5.1), il giro di Q-S-18 (§5.2: D-TF-1, D-TF-2, `20261223-76`) e, di Q-S-1, il
censimento alla ripresa, le scelte D-PE-1 … D-PE-5 e il passo 1 con la verifica critica e l'apply (§5.3:
`20261223-77` … `-86`) sono nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §«Spostato dal documento vivo il 2026-12-24», con la stessa numerazione: changeSet, pgTAP e
pagine che citano «§5.2» e «§5.3» li trovano lì.

Del §5.3 servono al passo 3: la storia della decisione (Q-S-1 revoca il §4.4 di `sviluppo-multi-face-auth`,
2026-04-18, e per gli adattatori la decisione del 2026-10-18; completa quella del 2026-11-07), il fatto che
`via_efba` è un'altra domanda e resta (D-PE-2), e il «debito residuo, dichiarato», che il §5.4 riprende voce
per voce.

### 5.4 Q-S-1, passo 3, e B-12: il censimento alla ripresa e l'analisi (2026-12-24)

Sola lettura sul catalogo di dbdev e sul repository (`backend/`, `frontend/`, `db/pgtap/`, `docs/`). Niente YAML
scritto. Il giro BE/FE che il passo 3 aspettava è committato (`387e179b6`) ed è nel branch. Sono letture di struttura;
i conteggi sono fatti datati.

**Che cosa si ritira.**

| Oggetto | Che cos'è oggi | Chi lo legge |
| --- | --- | --- |
| `script.fn_scope_ef_whitelist_via_sr` | la composizione del BB col modo `soggetto_ruolo`, scritta una seconda volta | nessun corpo, nessuna policy, nessuna vista; il backend è passato al BB. Lo nomina un commento nel corpo di `script.fn_pgtap_emittente_sr_operatore` e lo chiama un pgTAP |
| `script.fn_scope_ef_whitelist` | un involucro di `fn_check_user_emittente_scope` | solo il suo pgTAP e la riga `EF_WHITELIST` del registro |
| `script.fn_scope_ba_ownership` | la composizione dei due BB delle policy (`fn_scope_ba_perimetro` su `fn_get_identita_ba_perimetro`) | due pgTAP e la riga `BA_OWNERSHIP`. Nessuna policy: leggono i due BB |
| `script.fn_scope_fornitore_ownership` | la composizione di `fn_scope_sr_perimetro` su `fn_get_identita_sr_perimetro` | il suo pgTAP e la riga `FORNITORE_OWNERSHIP` |
| `script.fn_check_ba_visible_for_emittenti` (B-12) | «il conto è fra questi emittenti», in plpgsql | un pgTAP (cinque casi). Il backend usa la composizione della policy dal 2026-12-24 |
| `config.scope_policy`, `config.identita_scope_bindings` | il registro delle regole di scope | nessun corpo, nessuna vista. Scrive i legami il solo backfill `80_data/20260418-71` |
| `storico.scope_policy`, `storico.identita_scope_bindings` | le due ombre, create da changeSet in `00_schema` | la policy della seconda |

**Che cosa hanno intorno le due tabelle**, e cade con loro: la FK dei legami verso le regole e verso
`anagrafiche.identita_digitali`; la policy `rls_identita_scope_bindings_via_veste`; i trigger d'automazione (audit,
`tx_id`, storico, i due «il padre dev'essere acceso»); il seed `scope_policy.csv`. Restano fuori dalle tabelle e
vanno tolti a parte: le righe 36 e 50 di `dbops.storico_scope_policy`, le due di `config.storico_set_storicizza`
(nei CSV e sul database, come nel ritiro del registro dei canali, `80_data/20261106-62`), la riga di
`dbops.fk_index_policy`, e **il trigger `trg_identita_digitali_a10_identita_scope_bindings_block_…` su
`anagrafiche.identita_digitali`**: è montato sul padre e porta il nome della figlia negli argomenti, quindi il
`DROP TABLE` non lo toglie, e da quel momento spegnere una veste fallirebbe. Si toglie nello stesso changeSet con
`DROP TRIGGER IF EXISTS` (lecito, linee guida SQL §11.5); va provato che `ci_apply` non lo ricrea
(`dbops.fn_ritira_attivo_orfani`).

**Dove sta il ritiro (linee guida SQL §11.14).** `80_data/20260418-70` pretende con `HALT` la tabella delle regole
e le tre funzioni del registro; `-71` pretende le due tabelle e la riga `EF_WHITELIST`. Tutti e due sono
`runOnChange`. Quindi il `DROP` delle quattro tabelle e delle tre funzioni sta in `80_data`, con un nome che viene
dopo. Da zero il registro nasce, si riempie e si ritira. `-70`, `-71` e `scope_policy.csv` non si toccano: un
ritocco al CSV li farebbe rigirare su un database dove la tabella non c'è più. `via_sr` e
`fn_check_ba_visible_for_emittenti` non li pretende nessuna fase successiva: si ritirano in `20_code`.

**I COMMENT che nominano un nome ritirato**, riletti dal catalogo: dodici policy (quattro nominano `via_sr`, otto
la funzione del registro; dieci di `vendite`, una di `documenti`, una di `pratiche`),
`script.fn_check_user_emittente_scope`, `script.fn_scope_ef_whitelist_via_efba` (dice che riusa
`fn_check_ba_visible_for_emittenti`, ma il corpo non la chiama) e il risolutore, il cui COMMENT lo scrive
`dbops.fn_genera_risolutori_emittente`.

**I pgTAP.** Si tolgono `script/test-fn-scope-ef-whitelist`, `script/test-fn-scope-ba-ownership`,
`script/test-fn-scope-fornitore-ownership`, `rls/test-fn-scope-ba-ownership-ruolo-aware`. Si adeguano
`script/test-emittente-attivo-impersonazione-scope` (chiama `via_sr`: passa al BB),
`script/test-ba-emittente-risoluzione-v1` (i cinque casi su `fn_check_ba_visible_for_emittenti`: prima di toglierli
si guarda se la composizione della policy ha già gli stessi casi), `script/test-fn-scope-ef-via-v1` (l'elenco degli
adattatori rimasti), `rls/test-rls-legami-della-veste-v1` (resta `config.profili_accesso_bindings`). Nasce il test
del ritiro, sul modello di `vendite/test-registro-canali-ritirato-v1`: gira dopo `ci_apply` e vede se un'ombra o un
trigger rinasce.

**Garanzie ritirate** (regola di `.codex/AGENTS.md`).

| Garanzia | Chi la dava | Lettori lato DB | Esito |
| --- | --- | --- | --- |
| Una veste con un legame di scope acceso non si spegne | il trigger su `anagrafiche.identita_digitali` | nessuna funzione legge i legami | cade senza sostituto: il legame non governava niente |
| Una regola di scope con legami accesi non si spegne; un legame nasce solo su una regola e una veste accese | i trigger delle due tabelle | nessuno | cadono con le tabelle |
| I legami si vedono e si scrivono solo per le vesti che la sessione vede | `rls_identita_scope_bindings_via_veste` | il pgTAP dei legami della veste | cade con la tabella; la stessa regola resta su `config.profili_accesso_bindings` |
| «Il conto è fra questi emittenti» non risponde mai NULL | `fn_check_ba_visible_for_emittenti` | nessuno | la composizione della policy ha la sua convenzione, già provata dal BE sui quattro perimetri |

Lato BE/FE il censimento è fatto in lettura: nessuna chiamata e nessun modello; restano commenti di storia e il
presidio `test_scope_ba_delega_alla_fn`, che tiene il nome ritirato a zero chiamanti. **Nessuna richiesta al team
BE/FE.** Due pagine della doc `backend/` nominano un nome che si ritira (`catalogo-building-block-backend`,
`api_pratica_detail`): si correggono nel giro.

**Brief vicini.** `analisi-modello-area-clienti` §5.1 nomina `fn_scope_ba_ownership` come oggetto toccato dalla
veste unica: il suo giro l'ha riscritta (`20261203-33`), ma la regola sta nei due BB che le policy leggono, e
quelli restano. `sviluppo-multi-face-da-completare` elenca le due tabelle fra quelle create: si aggiorna la riga.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 6 guide e 2 note):

* `architettura-multi-face-auth` (§«Il registro delle regole», il diagramma, l'header),
  `architettura-permessi-e-autorizzazioni` (header e la riga «Ambito cliente e fornitore»), `contratto-guc-app`,
  `risorse-umane-e-accessi`, `storicizzazione-tabelle`: **contraddette, per decisione già presa** (Q-S-1,
  2026-12-20). Si aggiornano in questo giro;
* `gestione-magazzino`, le note `_identificativo-fiscale` e `_veste-esterna`: nominano il BB, **coerenti**;
* `emittenti-fiscali` (nomina `script.fn_check_user_emittente_scope` nell'header, come «l'utente può lavorare su
  quest'azienda?») e `pgtap-come-si-scrive-un-test` (l'uso di `script.fn_pgtap_emittente_sr_operatore`):
  **coerenti**. Le trova lo script sugli oggetti che il giro riscrive senza ritirarli; aggiunte dalla verifica
  critica del 2026-12-24;
* fuori dall'elenco dello script, perché nominano gli oggetti senza schema: linee guida SQL (§10, due punti),
  `postgresql/row-level-security`, le pagine `manual/` di `anagrafiche.identita_digitali`,
  `config.storico_set_storicizza` e una decina di pagine di `vendite`, `magazzino`, `shop`, `dbops`. Si rileggono
  una per una scrivendo;
* si tolgono dieci pagine `manual/`: sei funzioni di `script` (le cinque ritirate; quella di `via_efba` resta e si
  corregge), due tabelle di `config`, due di `storico`.

**Il piano.** Un giro solo, in quest'ordine:

1. `20_code`: `fn_pgtap_emittente_sr_operatore` senza il nome ritirato; il ritiro di `via_sr` e di
   `fn_check_ba_visible_for_emittenti`, con la preCondition «nessun corpo e nessuna policy li nomina»;
2. `20_code`: i COMMENT delle dodici policy, di `fn_check_user_emittente_scope` e di `via_efba`; il generatore dei
   risolutori col testo nuovo, e il COMMENT rigenerato;
3. `80_data`: il ritiro delle quattro tabelle, delle tre funzioni del registro e del trigger sul padre; le righe
   dei tre registri, coi due CSV;
4. pgTAP, pagine, guide; la prova sullo scratch con `ci_apply` simulato e la rollback.

**Le scelte per Tid.**

| # | Domanda | Proposta |
| --- | --- | --- |
| D-P3-1 | Il passo 3 e il ritiro di B-12 in un giro solo? | Sì: stessa materia, e il COMMENT di `via_efba` li tocca tutti e due |
| D-P3-2 | Le garanzie della tabella qui sopra cadono senza sostituto | Sì: nessun lettore, e la regola della veste resta su `profili_accesso_bindings` |
| D-P3-3 | `-70`, `-71` e `scope_policy.csv` restano nel repository, e il ritiro sta in `80_data` | Sì: è la regola di §11.14. Il changeSet del ritiro lo dichiara in intestazione, col divieto di ritoccare il CSV |
| D-P3-4 | `via_efba` resta l'unica `fn_scope_ef_whitelist_via_*` | Resta col suo nome (D-PE-2); si corregge solo il COMMENT |

**Le scelte di Tid (2026-12-24).** D-P3-1, D-P3-2, D-P3-3 e D-P3-4 accolte come proposte. Il via e il range lo
stesso giorno: da `-15`.

**Esito (2026-12-24): scritto e provato sullo scratch, non applicato.** Sette changeSet sui dodici numeri previsti.

| ChangeSet | Fase | Che cosa fa |
| --- | --- | --- |
| `20261224-15` | `20_code/script` | `fn_pgtap_emittente_sr_operatore`: il commento del corpo nomina il modo `soggetto_ruolo` del risolutore al posto di `via_sr` |
| `20261224-16` | `20_code/script` | ritira `fn_scope_ef_whitelist_via_sr` e `fn_check_ba_visible_for_emittenti`; preCondition «nessun corpo, policy o vista li nomina» |
| `20261224-17` | `20_code/script` | quattordici COMMENT al presente: le dodici policy, `fn_check_user_emittente_scope`, `fn_scope_ef_whitelist_via_efba` |
| `20261224-18` | `20_code/dbops` | `fn_genera_risolutori_emittente`: il COMMENT che scrive sui risolutori nomina `fn_scope_ef_via`. Il COMMENT vivo converge in `90_end/20261107-39`, senza un changeSet a parte |
| `20261224-19` | `80_data` | ritira le tre funzioni del registro; stessa preCondition |
| `20261224-20` | `80_data` | toglie il trigger sul padre, poi `DROP TABLE` delle due tabelle e delle due ombre, senza `CASCADE`; forward-only |
| `20261224-21` | `80_data` | toglie le righe 36 e 50 di `dbops.storico_scope_policy`, le due di `config.storico_set_storicizza`, quella di `dbops.fk_index_policy`; i due CSV nello stesso giro |

**Scostamenti dall'analisi, dichiarati.**

* **Il trigger sul padre si toglie per funzione e argomenti, non per nome.** Il nome porta un hash
  (`trg_identita_digitali_a10_identita_scope_bindings_block_ef3f5e`): `-20` cerca i trigger di
  `dbops.trgfn_prevent_deactivate_if_children` che hanno come primi due argomenti `config` e una delle due
  tabelle, fuori dalle due tabelle, e li toglie con `DROP TRIGGER IF EXISTS` (linee guida SQL §11.5).
* **`rls/test-fn-scope-ba-ownership-ruolo-aware` non si toglie, si porta.** Era l'unico a provare che una veste
  `API_CLIENT` non vede i conti: i suoi casi stanno ora in `rls/test-perimetro-conti-veste-ruolo-aware-v1`, sulla
  composizione delle policy (`fn_scope_ba_perimetro` su `fn_get_identita_ba_perimetro`).
* **Una policy in più cade con le tabelle**: `rls_sto_identita_scope_bindings_ef_whitelist`, sull'ombra dei legami.
* **Le pagine `manual/` tolte sono nove**, non dieci: cinque funzioni di `script`, due tabelle di `config`, due di
  `storico`.
* **I cinque casi di `fn_check_ba_visible_for_emittenti`** in `script/test-ba-emittente-risoluzione-v1` passano alla
  composizione `fn_scope_ef_perimetro(perimetro, fn_get_ba_emittente_sr_id(conto))`. Il caso del perimetro `NULL`
  cambia risposta attesa, da «nessuno» a «tutti»: è la convenzione della policy, quella che il BE usa dal
  2026-12-24 (la quarta garanzia della tabella qui sopra).

**pgTAP.** Nati `script/test-registro-regole-di-scope-ritirato-v1` (dieci asserzioni: tabelle, ombre, funzioni,
la famiglia `fn_scope_ef_whitelist*` ridotta a `via_efba`, il trigger cercato per argomenti, corpi, policy e
viste, COMMENT, i tre registri) e `rls/test-perimetro-conti-veste-ruolo-aware-v1`. Tolti i tre test delle funzioni
del registro e quello portato. Adeguati `script/test-fn-scope-ef-via-v1`,
`script/test-emittente-attivo-impersonazione-scope`, `script/test-ba-emittente-risoluzione-v1`,
`rls/test-rls-legami-della-veste-v1` (resta `config.profili_accesso_bindings`, tre asserzioni).

**La prova** (`scripts/prova_changeset.py`, scratch, 2026-12-24), con le preCondition di `-16`, `-19` e `-20`
simulate nel punto in cui girano, la convergenza `90_end/20261107-39` e le due automazioni di `ci_apply`:

* estratto eseguito per intero; dopo `ci_apply` il trigger sul padre e le ombre **non rinascono**;
* il test del ritiro: 0 su 10 senza l'estratto, 10 su 10 con; `test-fn-scope-ef-via-v1` da 14 su 16 a 16 su 16;
  gli altri quattro adeguati e il test nuovo del perimetro dei conti verdi;
* regressione su 113 presidi che toccano perimetro, veste, storico, automazioni e registri: nessun rosso nuovo
  (i rossi già presenti senza l'estratto sono gli stessi con l'estratto: lo scratch corre da proprietario);
* **il ritorno**: i blocchi di `-21 … -15` eseguiti in ordine inverso dopo l'andata. Definizione, COMMENT e
  proprietario delle cinque funzioni ricreate, di tutte le altre di `script` e `dbops` e dei COMMENT delle
  policy tornano identici a prima; i permessi sono gli stessi (cambia solo l'ordine delle voci). Le quattro
  tabelle non tornano: `-20` è forward-only;
* i guardrail statici sui sette YAML e sui pgTAP toccati: verdi.

**Limiti della prova.** Lo scratch non ha i dati dell'applicazione e la prova non passa dal loader di Liquibase:
i due `loadUpdateData` dei CSV ritoccati (righe tolte, campi ricontati) li vede il primo apply. La prova non vede
il `tagDatabase` di `ci_apply`. I pgTAP sono corsi da proprietario: quelli di perimetro li conferma la suite col
runner.

**Esito della verifica critica (2026-12-24, `/verifica-db`, sessione di revisione).** Nessuno dei sette changeSet è
applicato (letto dal `databasechangelog` di dbdev e dello scratch). **Nessun difetto nei changeSet e nei pgTAP.**

* Il censimento dei nomi ritirati rifatto sul catalogo di dbdev e dello scratch (corpi con `pg_get_functiondef`,
  policy, viste, COMMENT, argomenti dei trigger, default, CHECK, `dbops.fk_index_policy`): i due database danno lo
  stesso elenco, e ogni voce è toccata dal lotto. Nessun CSV di seed nomina una funzione o una tabella ritirata,
  tranne `scope_policy.csv`, che non si tocca.
* Da zero (linee guida SQL §11.14), letto sui changelog: nessuna fase tardiva riscrive i COMMENT di `-17`; le dodici
  policy nascono in `00_schema`; `90_end/20261129-14` nomina le due tabelle solo nel blocco di ritorno; i changeSet
  di `80_data` che leggono i due registri dello storico non pretendono le righe tolte dai CSV. Le quattro tabelle
  sullo scratch sono nate `EXECUTED`, non sotto `MARK_RAN`: il `DROP` senza `IF EXISTS` regge.
* Il blocco di ritorno di `-15`, `-17`, `-18`, eseguito da solo, non cambia niente (il «prima» nei file è il vivo);
  andata e ritorno di `-15 … -19`: definizione, COMMENT, proprietario e permessi identici.
* Prova rifatta sullo scratch con la convergenza `90_end/20261107-39` e i tre changeSet **veri** di `ci_apply` in
  coda (automazioni, scope dello storico, grant): il test del ritiro da 0 a 10 su 10; i quattro adeguati e il test
  nuovo del perimetro dei conti verdi; `test-comment-al-presente-v1` 8 su 8. Guardrail statici verdi.
* Corretto: le due guide in più qui sopra fra le «Guide verificate». Restano i limiti dichiarati in «Limiti della
  prova», più uno: l'ordine **da zero** è letto sui file, non eseguito (lo dà la CI).

**Chiusura (2026-12-24).** Tid ha applicato il lotto con `ci_apply`: sul `databasechangelog` di dbdev i sette
changeSet sono `EXECUTED`. I pgTAP sono verdi (esito riferito da Tid). La doc autogenerata è rigenerata da dbdev
dopo l'apply: escono nove schede (cinque funzioni di `script`, due tabelle di `config`, due di `storico`) e le
voci degli indici; cambiano le schede di `anagrafiche.identita_digitali` (senza il trigger sul padre), di
`fn_check_user_emittente_scope`, `fn_scope_ef_whitelist_via_efba`, `fn_pgtap_emittente_sr_operatore`,
`fn_resolve_emittente_fiscale_id` (il COMMENT converso in `90_end`) e `dbops.fn_genera_risolutori_emittente`.
Committato su richiesta di Tid, coi soli file di questo giro: il lotto `20261224-03 … -12` dell'altra
sessione, applicato insieme, ha il suo commit (`f3d6cf6b5`).

**Trovato dalla CI (2026-12-25).** Da zero il migrate si fermava su `20261223-85`, del passo 1: la sua `preCondition`
trovava viva `vendite.fn_chiudi_versioni_listino_scadute`, che nomina un adattatore e che `90_end/20261216-57` ritira
**dopo** `20_code`. Sui database già migrati era sparita prima, quindi lì non si vedeva. Con l'ok di Tid la `preCondition`
la lascia fuori dal conteggio; `changes` e rollback non cambiano. Provato sullo scratch in `ROLLBACK`: con la funzione
viva la domanda vecchia dà 1 e la nuova 0, e un altro lettore costruito la ferma ancora. ⚠️ La CI non era mai andata
oltre `-85`. **Esito:** lo scratch ricostruito da zero lo stesso giorno arriva in fondo, con `-85` e i nove changeSet di
Q-S-6 `EXECUTED` (letto nel suo `databasechangelog`). La CI su GitHub parte col push.

**Guide e pagine, esito.** Aggiornate nello stesso giro, con la data: `architettura-multi-face-auth` (via il
paragrafo del registro e il diagramma §10.3), `architettura-permessi-e-autorizzazioni`, `contratto-guc-app`,
`risorse-umane-e-accessi`, `storicizzazione-tabelle`, linee guida SQL §10 (gli esempi passano a
`fn_check_user_emittente_scope`; la regola del `num_nulls` resta senza esempio vivo: l'unica policy che lo era è
caduta con la tabella), `postgresql/row-level-security`. Pagine `manual/` corrette: `fn_scope_ef_via`,
`fn_scope_ef_whitelist_via_efba`, `fn_scope_ef_perimetro`, `fn_get_ba_emittente_sr_id`, `identita_digitali`,
`ddt`, `ordini`, `fatturazione_lotti`, `fatture_fondi_fattura_source`, `shop.ricevute`; della doc `backend/`,
`api_pratica_detail` (il catalogo dei building block era già allineato dal giro BE). Aggiornata la riga di
`sviluppo-multi-face-da-completare`. Gli indici `index.md` degli schemi e le schede sono generati: li rigenera
Tid. Restano commenti di storia che nominano i nomi ritirati in una ventina di pgTAP e nei changeSet già
applicati: non si toccano.

### 5.5 Q-S-2: il censimento alla ripresa, la misura e l'analisi (2026-12-24)

Via di Tid al giro 5-bis il 2026-12-24. Tutto in sola lettura: nessun changeSet scritto, niente applicato. La
misura usa solo oggetti temporanei, in transazioni annullate sullo scratch.

**Che cosa esiste già sulla lettura delle GUC d'identità.**

| Oggetto | Che cosa garantisce | Presidio |
| --- | --- | --- |
| `script.fn_utente_di_sessione(p_chi)` | la sede di `app.current_user_id` per funzioni, viste e policy: vuota dà `NULL`, un valore che non è un id dà `E_SCRIPT_CHIAMATA_NON_VALIDA` col nome di chi legge (Q60 (a), Tid 2026-11-22; giri 8 e 8b di `brief-db-revisione-ui`, 2026-11-23) | `script/test-fn-utente-di-sessione-v1`, test 14 … 17: nessuno legge la GUC da sé |
| la grafia del cancello nelle policy | `(SELECT current_setting('app.ruolo_applicativo', true) = '<VESTE>')`, una sola (Q-TR-1, Tid 2026-12-09) | `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`, test 7 (testo), 4 (piano), 8 (stima) |
| `script.fn_current_identita_context()` | la tripla, campo per campo; la legge solo `fn_get_user_profile` | — |
| `ui.fn_veste_corrente()` | la veste per le schermate (`20260923-11`): vuota o fuori dominio dà `NULL`, «tutte le vesti», mai un'eccezione | la leggono cinque funzioni di `ui` |
| `script.fn_veste_della_sessione(identità, utente)` | **un'altra domanda**: la veste letta dalle tabelle, prima che le GUC siano scritte | il nome della sede nuova non le deve somigliare |

**I lettori di oggi non sono più i sette del 2026-12-20** (catalogo di dbdev, `prosrc` e corpi SQL, 2026-12-24).
Dal giro `20261223-41 … -57` `fn_resolve_livello_area` e `fn_get_user_permissions_map` non leggono più la GUC: la
legge la sede della catena d'area, `fn_get_permessi_effettivi_aree`. `dbops.fn_storico_arma_scope` non è un
lettore: scrive il testo delle policy dello storico. Nessuna vista legge le GUC.

Che cosa risponde ciascuno, provato sullo scratch il 2026-12-24 cambiando la sola `app.ruolo_applicativo`:

| Lettore | `CLIENTE` | vuota | fuori dominio |
| --- | --- | --- | --- |
| il cancello di una policy (342 letture in 215 policy su 221; con lui `dbops.fn_accoda_lavoro`) | chiuso | chiuso | chiuso, in silenzio |
| `script.fn_is_super_admin` | falso | risponde per la credenziale | falso, in silenzio |
| `fn_get_permessi_effettivi_aree`, `_azioni`, `_oggetti` | niente identità, niente super admin | rispondono per la credenziale | `22P02` grezzo |
| `script.fn_current_identita_context` (e `fn_get_user_profile`) | `CLIENTE` | `NULL` | `22P02` grezzo |
| `ui.fn_veste_corrente` | `CLIENTE` | `NULL` | `NULL`: tutte le vesti |

`app.current_identita_id` la leggono 26 policy (`NULLIF(…)::bigint` dentro la sottoquery del perimetro) e
`fn_current_identita_context`: un valore che non è un numero dà il `22P02` grezzo, come faceva l'utente prima di
Q60. `app.soggetto_ruolo_id` la legge solo `fn_current_identita_context`.

**I «due significati» della GUC vuota non sono un difetto: sono due domande.** Il cancello chiede «la sessione è di
questa veste?», e senza veste la risposta è no. Le quattro funzioni dei permessi chiedono «la sessione è di
un'**altra** veste?», perché ricevono l'utente come parametro e servono anche fuori da una richiesta (processi,
pgTAP): senza veste la risposta è no, e rispondono per la credenziale. Le due risposte non si contraddicono.
A2-4 si chiude così: nessuna delle due va cambiata. Ciò che manca è che la domanda abbia un nome e una sede.

**Il difetto è il valore fuori dominio: ha quattro risposte.** Il backend scrive la GUC dalla colonna
`identita_digitali.ruolo_applicativo`, quindi un valore fuori dall'enum è un chiamante rotto. Oggi a un chiamante
rotto le policy rispondono «nessuna riga», il super admin «no», le catene dei permessi con un errore fuori
catalogo, le schermate con «tutte le vesti». Per l'utente la stessa domanda ha una risposta sola dal 2026-11-23.

In più le tre catene portano la stessa premessa copiata tre volte (la lettura della veste, il ramo «altra veste»,
`fn_has_identita_attiva`, `fn_is_super_admin`), e `fn_is_super_admin` rifà al suo interno la stessa lettura.

**La misura** (fatti datati: scratch `zeroerp_ruoli`, 2026-12-24, da owner con `FORCE ROW LEVEL SECURITY` su
tabelle temporanee, la sede come funzione `pg_temp`; `row_security_active` vero).

* **La stima non cambia.** Su 6000 righe: il cancello nudo di prima del 2026-12-09 ne stima 30; la forma di oggi
  3000; la sede in sottoquery 3000, sia plpgsql sia SQL. Il piano è lo stesso `InitPlan`.
* **Una lettura**: il confronto nudo 0,06 µs; una sede plpgsql fra 0,7 e 2,4 µs secondo come controlla il
  dominio; `fn_utente_di_sessione`, che le policy chiamano già, 0,8 µs.
* **Un'istruzione** (una riga per chiave, pianificata ogni volta): 23,7 µs con la forma di oggi, 33-35 µs con la
  sede, plpgsql o SQL. Sono circa 10 µs in più per ogni tabella sotto policy che l'istruzione tocca. Per confronto,
  il perimetro dell'operatore, che ogni policy calcola già una volta per istruzione, costa 79 µs.

La misura poteva portare un controesempio contro la sede nelle policy, e non lo porta. Non è lei il motivo della
proposta: i motivi sono qui sotto, sul modello.

**La storia delle decisioni che la proposta tocca.**

* Q60 (a) (2026-11-22): l'utente di sessione da una sede, anche nelle policy. La proposta la **completa** per le
  altre due GUC che decidono un accesso.
* Q-TR-1 (2026-12-09): il cancello in una sottoquery non correlata. La regola **resta**; cambia la grafia che il
  test 7 del presidio fissa.
* `20260923-11`: `ui.fn_veste_corrente` non solleva mai. D-VS-5 (b) la **revoca** per il solo valore fuori dominio.

**Le scelte per Tid.**

* **D-VS-1 — la sede.** `script.fn_ruolo_applicativo_di_sessione(p_chi)`, gemella di `fn_utente_di_sessione`:
  rende `config.ruolo_applicativo`; GUC assente o vuota `NULL`, e decide chi legge; un valore fuori dall'enum
  `E_SCRIPT_CHIAMATA_NON_VALIDA` col nome di chi legge. Proposta: sì.
* **D-VS-2 — le policy.** (a) Passano alla sede: `(SELECT script.fn_ruolo_applicativo_di_sessione('<schema>.<tabella>.<policy>') = '<VESTE>')`.
  Il confronto diventa fra valori dell'enum, quindi una veste scritta male in una policy è rifiutata alla
  creazione, dove oggi dà zero righe in silenzio; il chiamante rotto si ferma con un codice a catalogo; il presidio
  «nessuno legge la GUC da sé» vale senza eccezioni, come per l'utente. Costa il giro: 215 policy riscritte per
  schema come Q-TR-2, il generatore dello storico, i due presidi. (b) Restano come sono: la grafia è una sola ed è
  presidiata, e la sede vale per le sole funzioni. Proposta: (a).
* **D-VS-3 — l'identità.** `script.fn_identita_di_sessione(p_chi)` con lo stesso contratto, per le 26 policy e per
  `fn_current_identita_context`. Proposta: sì insieme a D-VS-2 (a), perché quelle policy si riscrivono comunque;
  con D-VS-2 (b) resta fuori.
* **D-VS-4 — la premessa copiata nelle tre catene.** Un building block che rende i due flag dell'operatore nel
  contesto della sessione (ha la veste di operatore, è super admin), letto dalle tre catene; `fn_is_super_admin`
  legge la veste dalla sede. Le risposte non cambiano. Proposta: sì, nello stesso giro, perché le tre funzioni si
  ricreano comunque.
* **D-VS-5 — `ui.fn_veste_corrente`.** (a) Resta com'è, esenzione dichiarata nel presidio col suo motivo.
  (b) Legge dalla sede: vuota resta «tutte le vesti», fuori dominio diventa errore. Proposta: (b) con D-VS-2 (a),
  perché a quel punto ogni lettura di una tabella sotto policy si ferma comunque e il ripiego non protegge niente;
  (a) con D-VS-2 (b).

Senza scelta: `dbops.fn_accoda_lavoro` e `fn_current_identita_context` leggono dalla sede, con le risposte di oggi.

**Le scelte di Tid (2026-12-24).** ✅ D-VS-1 … D-VS-5 accolte tutte come proposte: le due sedi, le policy sulla
sede (D-VS-2 (a)), il building block della premessa, `ui.fn_veste_corrente` dalla sede (D-VS-5 (b)). Via al giro e
range: da `20261224-22`. Occupati subito `-22 … -45`; i numeri che avanzano si tolgono a giro chiuso.

**Il giro, se accolto con D-VS-2 (a).** Le sedi e il building block con i loro pgTAP; i sei lettori ricreati dal
catalogo; le `ALTER POLICY` generate dal testo vivo, un changeSet per schema in `00_schema` (dieci schemi) e lo
storico in `90_end`, come Q-TR-2; `dbops.fn_storico_arma_scope`; i presidi (`test-fn-utente-di-sessione-v1` esteso
alle due GUC o un gemello, il test 7 della grafia, la riga della sede fra le funzioni economiche di
`test-policy-funzioni-cost-v1`). Una ventina di changeSet: servono il via e il range.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sui dieci oggetti, 2026-12-24: otto guide, una nota).

* `contratto-guc-app`: **indietro già oggi** al §6, che nominava ancora `fn_resolve_livello_area` e
  `fn_get_user_permissions_map` fra i lettori: corretto in questo giro. §4.1, §4.2, §6, §7.2, §7.3 e l'area
  tecnica vanno **indietro col giro** e si riscrivono lì.
* Linee guida SQL §10.3 (gli esempi) e §10.4 (la regola delle «altre GUC» e l'helper): **indietro col giro**.
* `architettura-permessi-e-autorizzazioni` §6.4 (la tabella «Usato da») e `architettura-multi-face-auth` §6.2:
  **indietro col giro**, una riga ciascuna.
* `risorse-umane-e-accessi`, `emittenti-fiscali`, `gestione-code-di-lavoro`,
  `processi-automatici-classe-e-identita`, `storicizzazione-tabelle` e la nota
  `anagrafiche/_emittente-del-billing-account`: **coerenti**, descrivono il cancello e non come si legge.
* `script.fn_get_user_permissions_map` non è citata da nessuna guida: è un dettaglio del profilo, non un concetto.

**Ricadute sul team BE/FE** (censite in lettura; la richiesta è scritta nel §7).
`core/services/permissions_resolver.py` legge `app.ruolo_applicativo` con un `current_setting` suo: passa alla
sede. `E_SCRIPT_CHIAMATA_NON_VALIDA` è già nelle policy d'errore generate. Nessun altro file dell'applicazione
legge le due GUC: le scrive `jwt_audit_authentication.py`.

**Esito (2026-12-24): scritto e provato sullo scratch, non applicato né committato.**

| ChangeSet | Che cosa |
| --- | --- |
| `20261224-22`, `-23` | le due sedi: `script.fn_ruolo_applicativo_di_sessione(p_chi)`, `script.fn_identita_di_sessione(p_chi)`. GUC assente o vuota `NULL`; fuori dominio `E_SCRIPT_CHIAMATA_NON_VALIDA` col nome di chi legge |
| `-24`, `-25` | le due domande: `script.fn_sessione_di_altra_veste(p_veste, p_chi)` (senza veste: `false`) e `script.fn_operatore_nel_contesto(p_auth_user_id, p_chi)` (`ha_identita`, `e_super_admin`), la premessa di D-VS-4 |
| `-26 … -30` | i lettori: `fn_is_super_admin`, le tre catene (`-27`), `fn_current_identita_context`, `dbops.fn_accoda_lavoro`, `ui.fn_veste_corrente` (D-VS-5 (b)) |
| `-31` | `dbops.fn_storico_arma_scope`: il generatore scrive il cancello con la sede |
| `-32 … -41` (`00_schema`) | le policy, un changeSet per schema: 158 policy, 285 cancelli e 26 letture dell'identità. `ALTER POLICY` generate dal testo vivo; preCondition `HALT` sul numero di policy ancora nella forma di prima più le due sedi |
| `-42` (`90_end`) | le policy dello storico, dal modello del generatore: riscrive quelle uguali al modello di prima, salta quelle già nuove, si ferma su un testo che non viene dal generatore. Idempotente, senza preCondition |

Il corpo dei sette lettori viene dal vivo: il generatore di lavoro asserisce che il corpo nello YAML ancorato sia
uguale a `prosrc` prima di applicare le sostituzioni, e la testata si ri-ancora con `%TYPE`. Il nome
`fn_ruolo_applicativo_di_sessione`, e non «veste di sessione», perché `script.fn_veste_della_sessione` esiste già
e risponde a un'altra domanda (la veste è della credenziale ed è utilizzabile).

**Le prove** (`scripts/prova_changeset.py`, scratch, 2026-12-24):

* l'estratto dei ventuno changeSet eseguito per intero, in `ROLLBACK`; catalogo identico prima e dopo. Le
  preCondition di `-24 … -41` risultano «non girerebbe» lette prima dell'estratto, perché contano le sedi che il
  lotto stesso crea: è atteso;
* **andata**: 201 policy cambiate (158 più le 43 dello storico armate sullo scratch; su dbdev sono 57), nessuna
  legge più le due GUC, comando, ruoli e `PERMISSIVE` invariati; il testo che PostgreSQL ricostruisce è uguale a
  quello generato, per tutte (328 cancelli, tutti col nome della propria policy). Degli otto oggetti ricreati
  cambiano solo corpo e, dove riscritto, COMMENT: proprietario, permessi, `SECURITY`, volatilità, `COST`, `SET` e
  firme sono gli stessi; una firma per nome;
* **ritorno**: i blocchi di rollback dei ventuno, in ordine inverso, riportano funzioni e policy identiche a
  prima (definizione, COMMENT, permessi);
* **misura per l'elenco delle economiche**: 20.000 chiamate in 11,7 ms la veste e 15,7 ms l'identità (ciclo vuoto
  0,9 ms; la lettura a mano 3,4 e 3,7 ms; `fn_utente_di_sessione` 7,7 ms). Entra come fatto datato in
  `test-policy-funzioni-cost-v1`;
* **pgTAP, senza e con l'estratto**: il nuovo `script/test-sedi-veste-e-identita-di-sessione-v1` 39 su 39 dopo la verifica critica (38 alla scrittura; forma,
  risposte, valori rifiutati, le due domande, i sette lettori col valore rotto, il cancello di una policy
  costruita, la veste scritta male rifiutata alla creazione della policy, il presidio su funzioni, viste e
  policy con quattro esenzioni chiuse); adeguati e verdi `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`
  (test 4, 7, 8), `script/test-policy-funzioni-cost-v1`, `ui/test-fn-lista-colonne-ricerca-full-v1` (test 16),
  `rls/test-rls-policies-structure`, `rls/test-rls-policies-20260420-structure`. Ripetuti col `search_path`
  dell'applicazione. In più i 57 pgTAP che nominano una delle funzioni ricreate o ne leggono il corpo: nessun
  rosso nuovo, gli stessi rossi senza e con l'estratto;
* i guardrail statici (forme, COMMENT al presente, letterali SQL, testo di catalogo e preambolo dei pgTAP): verdi.

**Limiti della prova.** I pgTAP sono corsi da proprietario: quelli di perimetro li conferma la suite col runner.
La prova non vede l'ordine da zero né `ci_apply`: che nessuna policy fuori dallo storico nasca in una fase
tardiva è letto sui changelog; il generatore dello storico in `ci_apply` gira dopo `-31` e scrive la forma nuova.
Su dbdev le policy fuori dallo storico sono uguali allo scratch (confronto del 2026-12-24), quelle dello storico
sono tutte nel modello di prima: se nel frattempo ne nasce una, `-32 … -41` si fermano sulla preCondition e si
rigenerano.

**Garanzie ritirate** (regola di `.codex/AGENTS.md`). Tutte per lo stesso caso: una GUC con un valore **fuori
dominio**. Il backend scrive solo il valore della colonna della veste o la stringa vuota
(`jwt_audit_authentication.py`), quindi il caso è un difetto di chi apre la sessione.

| Garanzia | Chi la dava | Lettori | Esito |
| --- | --- | --- | --- |
| `ui.fn_veste_corrente` non solleva mai: una veste che non esiste vale «tutte le vesti» | la funzione (blocco `EXCEPTION`) | le liste, le dashboard, la ricerca libera | cade per scelta (D-VS-5 (b)): errore dalla sede. Senza veste resta `NULL` |
| una veste che non esiste nasconde le righe senza errore | il confronto come testo nelle policy | ogni lettura sotto RLS | cade per scelta (D-VS-2 (a)): la lettura si ferma col codice e il nome della policy |
| `fn_is_super_admin` risponde `false` a una veste che non esiste | il confronto come testo | policy delle email, permessi, profilo | cade: errore dalla sede |
| le tre catene, `fn_current_identita_context` e le policy del cliente danno `22P02` | il cast scritto sul posto | il resolver del backend, il profilo | cambia il codice: `E_SCRIPT_CHIAMATA_NON_VALIDA`, già nelle policy d'errore del BE |
| `dbops.fn_accoda_lavoro` risponde `E_CODA_SCOPE_ALTRUI` a una veste che non esiste | il confronto come testo | chi accoda | cambia il codice: `E_SCRIPT_CHIAMATA_NON_VALIDA`. Senza veste resta `E_CODA_SCOPE_ALTRUI` |

**Guide e pagine, esito.** Aggiornate nello stesso giro, con la data: `contratto-guc-app` (§1, §2, §4.1, §4.2,
§4.4 «Una sede per ogni valore», §5.2, §6, §7.2, §7.3, §7.5, area tecnica, «Vedi anche»), linee guida SQL (§10.3
gli esempi e la regola della veste, §10.4 la regola delle tre sedi, §10.6-bis l'esempio del `num_nulls`),
`architettura-permessi-e-autorizzazioni` §6.4, `postgresql/row-level-security`. `architettura-multi-face-auth`
§6.2 riletta: descrive il cancello e non come si legge, resta com'è. Pagine `manual/` nuove:
`fn_ruolo_applicativo_di_sessione`, `fn_identita_di_sessione`, `fn_sessione_di_altra_veste`,
`fn_operatore_nel_contesto`. Corrette: `fn_is_super_admin`, le tre catene (la riga di «⚠️ Che cosa oggi non
copre» sul cast grezzo è tolta: il difetto è chiuso), `fn_current_identita_context`, `fn_utente_di_sessione`,
`dbops/fn_accoda_lavoro`, `dbops/fn_storico_arma_scope`, `ui/fn_veste_corrente`, `ui/fn_resolve_lista_config`,
`ui/fn_resolve_dashboard_config`. I COMMENT di `fn_check_azione_processo`, `fn_resolve_livello_oggetto` e
`fn_get_user_profile` nominano la GUC per descrivere il cancello: riletti, restano veri. Gli indici e le schede
sono generati: li rigenera Tid dopo l'apply.

**Esito della verifica critica (2026-12-24, `/verifica-db` in una sessione nuova).** Nessun difetto nei ventuno
changeSet. Rifatto in lettura e in prova:

* nessuno dei ventuno è nel `databasechangelog` di dbdev né dello scratch; nessun numero doppio; nessun changelog
  pushato modificato (i soli `M` sono i quattro CSV `ui/lista_*` dell'altro cantiere);
* le 158 espressioni di ritorno di `-32 … -41` confrontate col vivo, in sola lettura, su dbdev e sullo scratch:
  uguali (tre differiscono per i soli rientri di un'espressione su più righe). Ogni cancello è nella forma
  `= '<VESTE>'` (285) e ogni `p_chi` è il nome della propria policy: nessuna forma negata, per cui la GUC vuota
  letta come `NULL` cambierebbe la risposta;
* chi **scrive** le due GUC, censito sul catalogo di dbdev e nei pgTAP: quattro helper di test, con `OPERATORE` o
  col valore salvato; nei pgTAP i valori fuori dominio stanno solo in questo giro
  (`test-sedi-veste-e-identita-di-sessione-v1`, `ui/test-fn-lista-colonne-ricerca-full-v1`). Nessuna
  impostazione di ruolo o di database le valorizza;
* l'estratto dei ventuno più `20261224-46`, in `ROLLBACK`, catalogo identico; verdi gli otto pgTAP del giro e, senza
  rossi nuovi, `dbops/test-storico-scope-policy-v1`, `dbops/test-storico-scope-madre-costruita-v1`,
  `storico/test-storico-scope-congelato-v1`, `storico/test-storico-dal-registro-v1`,
  `rls/test-rls-write-policies-structure`, `rls/test-rls-vesti-scope-emittente-v1`,
  `dbops/test-fn-accoda-lavoro-porta-v1`, `script/test-permessi-effettivi-aree-v1`,
  `script/test-permessi-tetto-area-v1`, i due `script/test-fn-is-super-admin*`, `config/test-totp-obbligo-v1`,
  `dbops/test-comment-al-presente-v1`.

Corretto: nel pgTAP nuovo l'operatore del contesto non è super admin, quindi `e_super_admin` di
`fn_operatore_nel_contesto` era provato solo dal lato falso (i casi 27 e 29 erano veri comunque). Aggiunto il caso
**29-bis**, con un super admin costruito: vero in veste `OPERATORE` e senza veste, falso in veste `CLIENTE`. Il
piano passa da 38 a 39. Restano da decidere i segnaposto `-43 … -45`: non sono serviti, e vanno tolti prima
dell'apply (il master autogenerato li includerebbe come changelog vuoti).

**Chiusura (2026-12-25).** I tre segnaposto `-43 … -45` sono tolti. Tid ha applicato il lotto con `ci_apply`:
sul `databasechangelog` di dbdev i ventuno changeSet sono `EXECUTED` (letto il 2026-12-25). Sul catalogo di
dbdev nessuna policy legge più `app.ruolo_applicativo` o `app.current_identita_id` da sé; 215 chiamano la sede
della veste, 57 delle quali nello storico. I pgTAP sono verdi (esito riferito da Tid). La doc autogenerata è
rigenerata dopo l'apply: nascono le quattro schede delle funzioni nuove e le voci negli indici di `script`;
cambiano le schede di `fn_is_super_admin`, delle tre catene, di `fn_current_identita_context`,
`dbops.fn_accoda_lavoro`, `dbops.fn_storico_arma_scope` e `ui.fn_veste_corrente`. Committato su richiesta di
Tid, coi soli file di questo giro: `20261224-46` dell'altra sessione, applicato insieme, ha il suo commit. La
richiesta al team BE (§7) resta aperta e non blocca.

### 5.6 Q-S-11: le righe e i kit (2026-12-25)

Via di Tid il 2026-12-25, coi numeri dal primo libero. Chiuso lo stesso giorno («Chiusura», in fondo).

**D-6, il componente e la distinta** (`20261224-48`). Il controllo 4 di
`script.trgfn_componenti_guard_coerenza_bom` (il legame sta nella distinta alla data) si fa in inserimento e quando
cambiano la voce di distinta, il componente o la riga padre. La proposta del censimento era un `UPDATE OF` sul
montaggio: avrebbe tolto anche i controlli 1, 2 e 3, che fermano i componenti del kit di prima quando la riga
cambia kit e la quantità si propaga. La condizione sta quindi nel corpo, e i cinque montaggi non cambiano.

**D-2, il cambio d'articolo** (`20261224-49`, `-50`). In `script.trgfn_qta_from_operativa` l'articolo e la fonte
entrano fra gli ingressi. Articolo cambiato e unità no: unità base del nuovo e suo fattore, come diceva la domanda
accolta. Unità cambiata nella stessa istruzione: resta. Una riga che passa dalla quantità a valle a quella fissa
senza scriverla riceve `E_QTA_MISSING`, come in inserimento. Un'unità riscritta uguale a prima non si distingue da
una non scritta: la riga prende l'unità base.
Trovato scrivendo: il guard del reso oltre il consegnato era montato su `UPDATE OF quantita, qta_operativa,
ddt_riga_id`, e la quantità base la ricalcola un altro trigger. Già prima, cambiare la sola unità di un reso (da
pezzi a cartoni) superava il consegnato in silenzio; il cambio d'articolo sarebbe stato un secondo varco. Il
montaggio prende tutti gli ingressi.

**D-4, niente componenti senza prezzo proprio** (`20261224-47`, `-51 … -54`). Il guard nuovo
`vendite.trgfn_componenti_guard_riga_con_prezzo`, su contratto e offerta, rifiuta con
`E_DOC_COMPONENTE_RIGA_SENZA_PREZZO` (`DATO_ERRATO`; righe nuove nei due CSV degli errori, messaggio con id 1762). Il
criterio era ricopiato in tre funzioni: ora lo dice `vendite.fn_tipo_eccezione_porta_prezzo`, e le tre copie (i due
init, `script.fn_check_offerta_kit_con_componenti`) sono ritirate a pari esito. I due CHECK del prezzo per tipo
restano la rete, e il pgTAP li valuta tipo per tipo contro la funzione.

**D-5 è decaduta, senza codice (Tid, 2026-12-25): un kit si vende solo a quantità fissa.** «Un kit su una riga a
quantità a valle è ammesso» (2026-12-20) contraddiceva la I-D6 di Tid (2026-10-21,
[brief-db-offerta-emissione-ed-erogazione](../work-done/2026/brief-db-offerta-emissione-ed-erogazione.md)), che la
domanda di quel giorno non citava. Riletta la contraddizione, Tid conferma la I-D6. È già costruita:
`vendite.fn_articolo_erogazioni` tiene su un kit la sola fonte fissa, il guard del perimetro la fa valere sulla riga
anche in modifica, e la fonte fissa pretende la quantità (`20261224-49`). Un kit senza quantità quindi non si
scrive, e il «coefficiente per uno» di `trgfn_componenti_calcola_quantita` resta un ripiego che nessuna riga
raggiunge. Corretta la pagina `manual/` che lo dava per possibile.

**Garanzie ritirate.** Una, voluta dalla D-6: la modifica di un componente non chiede più se il legame è ancora in
vigore. La fotografia dell'unità e del fattore resta, tranne quando cambia l'articolo a cui apparteneva.
Lettori lato DB della proprietà «il legame del componente è in vigore»: nessuno. Fra le funzioni che leggono i
componenti dei documenti, la sola che apre anche la distinta è `vendite.fn_documento_righe_preview`. E la proprietà
valeva solo nell'istante della scrittura: chiudere un legame nel catalogo non ha mai rigiudicato i componenti già
scritti, quindi un lettore non ci poteva contare neanche prima. Il censimento applicativo è nella richiesta del §7.

**Guide verificate.** `unita-di-misura` §5: indietro, aggiornata (cambio d'articolo). `distinta-dei-kit` §5:
coerente, il codice la raggiunge; aggiunti quando si confronta un componente e la regola di adesione ed esclusione.
`gestione-offerte-commerciali`: coerente: è la I-D6, confermata. `gestione-contratti` §2: coerente (i componenti solo
per OVERRIDE e AGGIUNTA). `gestione-listini`: coerente. Le pagine dei due init tacevano l'ADESIONE: corrette.

**Prova.** Lo scratch era occupato da un'altra corsa, quindi la prova sta su un clone PG19 usa-e-getta dello
scratch, col runner dell'applicazione. Estratto eseguito per intero; ritorno eseguito, e funzioni, commenti, grant
e trigger di `script` e `vendite` tornano identici. pgTAP nuovo
`vendite/test-righe-e-kit-articolo-e-legame-v1`: 21 su 21; senza i changeSet sette asserzioni sono rosse e il file
si ferma alla 17. Prima e dopo su 596 pgTAP (quelli che nominano le tabelle, le funzioni o i registri toccati, più
tutti quelli di `dbops` e `script`): un solo rosso nuovo, il conteggio dei trigger di
`vendite/test-contratti-righe-componenti-v1`, portato da 17 a 18. Cinque file sono rossi anche senza i changeSet,
per ciò che il clone non ha (documenti, canale di log, `pgagent` intero). L'upsert completo dei due CSV degli errori
passa. `plpgsql_check` non dà errori sulle funzioni cambiate. **Non coperto:** `ci_apply` e i dati di dbdev: li vede l'apply.

**Trovato e non toccato.**

* Una riga che passa a un altro kit a **parità di quantità base** non propaga niente, e i componenti del kit di
  prima restano dove sono fino alla prima scrittura. È così anche oggi. Il BE non cambia l'articolo di una riga
  dopo averla creata, quindi serve una scrittura diretta. È scritto in «Che cosa oggi non copre» della pagina del
  guard; il rimedio (rifiutare il cambio di kit con componenti, o rifarli) è una regola nuova e la decide Tid.
* **La copia di un kit con un legame chiuso.** La revisione di un'offerta (`fn_crea_revisione_offerta`) e il passaggio
  a contratto (`fn_push_offerta_a_contratto`) ricopiano i componenti con un inserimento, e lì il legame **nasce**: se
  la voce è finita prima della data del documento nuovo, la copia si ferma con `E_DOC_COMPONENTE_BOM_NON_VALIDA`. È
  così anche prima di questo giro, letto sui corpi e non provato. Se il documento derivato deve tenere la distinta
  di quello a monte è una regola di modello, e la decide Tid.
* I resi senza guard d'ammissione dell'articolo restano la domanda 6 dell'area D (§4.5).

**Esito della verifica critica (2026-12-25).** Nessun difetto nella logica dei changeSet: i corpi di ritorno coincidono
col vivo, le differenze sono solo quelle dichiarate, e il guard nuovo scatta prima della coerenza su tutte e due le
tabelle. Corretto:

* i `COMMENT` dei due init (`-52`, `-53`) erano una cronaca di revisioni: riscritti al presente, col caso in cui
  non creano niente; il ritorno rimette quelli di prima;
* il pgTAP nuovo non provava il legame che cambia perché cambia la **riga padre**: aggiunto il caso 17 su preventivo,
  ordine e DDT (contratto e offerta ammettono una sola aggiunta per articolo), rosso togliendo il ramo. Ora 22 casi;
* pagine `manual/` saltate dal censimento: i due elenchi di trigger dei componenti di contratto e offerta, la riga del
  reso, il conteggio dei controlli su preventivi, ordini e DDT; nelle pagine dei due init i codici d'errore erano
  quelli di prima del 2026-08-07;
* l'header di `distinta-dei-kit` non elencava i tre oggetti che il §5 ora descrive.

**Chiusura (2026-12-25).** Tid ha applicato il lotto: gli otto changeSet sono `EXECUTED` nel `databasechangelog` di
dbdev e dello scratch (letto il 2026-12-25). I pgTAP sono verdi (esito riferito da Tid). La doc autogenerata è
rigenerata da dbdev dopo l'apply: nascono le schede di `vendite.fn_tipo_eccezione_porta_prezzo` e di
`vendite.trgfn_componenti_guard_riga_con_prezzo`, con le voci negli indici di `vendite`; cambiano le schede delle cinque
funzioni riscritte e delle tre tabelle coi trigger toccati. Committato su richiesta di Tid insieme ai documenti di
Q-S-13. Restano aperte le due domande di «Trovato e non toccato» e la richiesta al team BE (§7), che non bloccano.


### 5.7 Q-S-6: la storia riletta, il censimento, l'analisi e la scrittura (2026-12-25)

Ripreso su richiesta di Tid. L'analisi è in sola lettura; che cosa è stato scritto dopo il via sta in «Esito».

**Le due catene, com'erano al censimento.** Tutte e due guardano istanza, ruolo generico, soggetto. Divergono in tre
punti; il primo era nel censimento (F-12), gli altri due no:

| | `script.fn_get_indirizzo` | `script.fn_resolve_indirizzo_documento` |
| --- | --- | --- |
| Tipi di ripiego | le due matrici (ruolo, natura), a catena | nessuno: lo slot ne dichiara uno, e lo prova chi chiama |
| Ordine | prima il **livello**: esaurisce i ripieghi sul ruolo, poi guarda il soggetto | prima il **tipo**: lo cerca su tutti i livelli, poi passa al ripiego |
| Lettori | uno, `script.fn_get_search_detail` | `vendite.fn_doc_indirizzo_default`, `vendite.fn_snapshot_indirizzi_fattura`, `vendite.fn_snapshot_intestazione_fattura` |

I lettori vengono dal catalogo (`prosrc` e `pg_depend`). Il backend non chiama nessuna delle due: le nomina in
commenti, e uno smoke interroga la seconda (`backend/scripts/tests/smoke-indirizzi-documento-catena.py`).

**I controesempi**, costruiti sullo scratch in una transazione annullata, su un cliente società:

1. **Un cliente valido che non si fattura.** Col solo domicilio fiscale sul ruolo, i guard degli obbligatori passano:
   la riga `CL` × `FATT` ammette il ripiego `DOMFISC` (R9 della guida). La catena dei documenti per `FATT` dà zero
   righe, e in quel caso `fn_snapshot_indirizzi_fattura` solleva `E_INDIRIZZO_FATTURA_MANCANTE` (letto sul corpo, non
   eseguito). L'anagrafica dice che il domicilio fiscale basta, la fattura dice di no.
2. **Due indirizzi diversi per la stessa domanda.** Domicilio fiscale sul ruolo e fatturazione sul soggetto: per
   `FATT` la catena dei documenti dà la fatturazione, quella delle matrici il domicilio fiscale.

**Trovato nel lettore delle matrici.** Il dettaglio della ricerca chiede `RES` per il cliente (se la fornitura non ha
un indirizzo) e per gli altri ruoli, `SEDEOP` per il fornitore. Nel seed `RES` non ha ripiego e una società non può
averlo; `SEDEOP` non è fra i tipi del fornitore, e sulla natura non ha ripiego. Una società con la sola sede legale
esce quindi senza indirizzo, come cliente e come fornitore. Letto sui corpi e sul seed.

**La storia.** La catena fra tipi delle matrici nasce fra il 2025-11-30 e il 2026-02-15. Quella dei documenti nasce il
2026-07-30 (C-14b di `piano-db-satelliti-fattura`) come estrazione della catena **Python** dei documenti: la prima non
è citata. Il ripiego dello slot è del 2026-10-11 (§7.2 a di `brief-db-indirizzi-documento-seguono-il-cliente`), e
lascia fuori la fattura «perché ha la sua funzione»; il `CHECK` `chk_tipi_indirizzi_allowed_ripiego_solo_slot` lo
impone. Il 2026-11-16 `brief-db-fornitore-privato-indirizzi` (§8.2, punto 5) nota che il ripiego delle matrici ha due
mestieri, requisito e risoluzione.

**La forma proposta.** Un building block in `script` riceve ruolo, istanza e un **elenco ordinato di tipi**, e dice
quale indirizzo ha trovato: il livello (istanza, ruolo, soggetto), il tipo, e l'id in **due colonne distinte**, una per
tabella, così un id del soggetto non si scambia più con uno del ruolo. Quali tipi provare lo dichiara chi chiama.
`fn_resolve_indirizzo_documento` tiene firma e risposta e ci sta sopra.

**Le scelte per Tid.** ✅ Accolte tutte e quattro come proposte, col via e i numeri dal primo libero (Tid, 2026-12-25).

| # | Domanda | Proposta | Rapporto con le decisioni prese |
| --- | --- | --- | --- |
| D-IN-1 | Prima il tipo o prima il livello? | **Prima il tipo**: un ripiego sostituisce un indirizzo che non c'è, non uno scritto sul soggetto | completa Q-S-6; contraddice la «Policy di risoluzione» della guida |
| D-IN-2 | La fattura accetta il domicilio fiscale quando manca la fatturazione? | **Sì**, come ripiego dichiarato sulla riga `FATTURA` × `FATT`, togliendo il `CHECK`; se mancano tutti e due la fattura si ferma come oggi | completa la decisione del 2026-10-11, che lasciava fuori la fattura |
| D-IN-3 | Che indirizzo mostra il dettaglio della ricerca? | Un elenco: residenza, sede legale, domicilio fiscale; per il fornitore la sede operativa davanti | nuova |
| D-IN-4 | `fn_get_indirizzo` e `fn_get_indirizzo_by_soggetto` si ritirano? | **Sì**: con D-IN-3 non hanno più lettori. Il ripiego delle matrici resta per il requisito degli obbligatori | **revoca** la risoluzione per matrici (2025-11-30 … 2026-02-15) |

**Il costo di D-IN-4, dichiarato.** Il ripiego su una riga **non obbligatoria** delle matrici (per esempio `CL` ×
`SPED` → `RES`) non lo leggerebbe più nessuno, e la maschera di configurazione continuerebbe a offrirlo. L'alternativa
è tenere `fn_get_indirizzo` sopra il building block, con la catena delle matrici scritta una volta sola.

**Resta fuori.** Lo slot `CON` degli altri documenti ha il solo ripiego `FATT`: per il cliente del controesempio 1 resta
vuoto, e l'operatore sceglie l'indirizzo a mano. Sulla fattura l'operatore non c'è.

**Guide verificate.** `gestione-degli-indirizzi`: contraddetta («Policy di risoluzione», «Chi risolve e chi copia»,
«Best practice»), e non nomina la catena dei documenti: si riscrive nel giro. `gestione-ddt`, riga 564: indietro, dice
«best-effort» e dal 2026-10-12 un errore sale. `_indirizzi-obbligatori` e `_tipo-indirizzo-ammesso`: citano le matrici per
il requisito e i tipi ammessi, che non cambiano; da rileggere per intero alla scrittura.

**Prova da scrivere.** I due controesempi come pgTAP. L'asserzione 11 di `test-indirizzi-istanza-cascata` (`count >= 0`)
è vera sempre: si sostituisce. `dbops/test-character-n-v1` elenca `fn_get_indirizzo`: si adegua se si ritira.

**Esito (2026-12-25).** Scritto e provato sullo scratch, non applicato né committato:

| changeSet | Che cosa |
| --- | --- |
| `-55` | `config.tipi_indirizzi_allowed`: via il `CHECK` «ripiego solo sullo slot di default» (D-IN-2) |
| `-56` | `script.fn_trova_indirizzo`: ruolo, istanza ed elenco ordinato di tipi; prima il tipo, poi il livello (D-IN-1) |
| `-57` | `script.fn_resolve_indirizzo_documento` sopra la catena; firma e risposta restano, dichiara `ROWS 1` |
| `-58` | `script.fn_resolve_indirizzo_slot`: il tipo dello slot, poi il suo ripiego. Con la fattura la regola avrebbe avuto due copie |
| `-59` | `vendite.fn_doc_indirizzo_default` legge da `-58`; comportamento invariato |
| `-60` | `vendite.fn_snapshot_indirizzi_fattura` legge da `-58`, ripiego compreso (D-IN-2) |
| `-61` | `script.fn_get_search_detail`: l'elenco dei tipi, una ricerca per chiamata; forma del JSON invariata (D-IN-3) |
| `-62` | DROP di `script.fn_get_indirizzo` e `script.fn_get_indirizzo_by_soggetto` (D-IN-4) |
| `-63` | DROP di `script.fn_get_indirizzi_by_ruolo`, rimasta senza lettori |

I CSV: `tipi_indirizzi_allowed` (`FATTURA` × `FATT` → ripiego `DOMFISC`) e `messaggi_errore` (la spiegazione e la
soluzione di `E_INDIRIZZO_FATTURA_MANCANTE` non nominavano il domicilio fiscale).

*Prove.* Il lotto passa in `ROLLBACK`. Dopo l'andata firme, volatilità, `SECURITY` e permessi delle quattro funzioni
ricreate sono quelli vivi; dopo il ritorno il catalogo confrontato è identico a prima. pgTAP col lotto: nuovo
`script/test-catena-indirizzo-unica-v1` 20 su 20, rosso senza; `vendite/test-snapshot-indirizzi-fattura-v1` 18 su 18;
verdi gli altri quattro file adeguati. Gli altri lettori provati danno gli stessi conteggi con e senza il lotto.
⚠️ Il valore del CSV è simulato con un `UPDATE` nella prova: il caricamento vero lo fa l'apply. La suite intera non è
stata corsa.

*Trovato nel fare.* `test-snapshot-indirizzi-fattura-v1` sullo scratch non trovava la sua fixture e saltava quasi tutte
le asserzioni: ora la costruisce con `dbops.fn_pgtap_crea_fattura`, e prova anche `E_INDIRIZZO_FATTURA_MANCANTE`, che
nell'analisi era solo letto sul corpo.

*Che cosa cambia per chi usa il sistema.* Un cliente col solo domicilio fiscale si fattura; una società compare nel
dettaglio della ricerca col suo indirizzo.

*Garanzie ritirate.* Il `CHECK` che teneva il ripiego sullo slot di default: ora un ripiego è lecito su ogni slot, e lo
legge `-58`. Nel diario degli errori un parametro non valido porta il nome `fn_trova_indirizzo` al posto di
`fn_resolve_indirizzo_documento`; i codici sono gli stessi.

*Aggiunto dopo, su richiesta di Tid (2026-12-25).* `-63` ritira `script.fn_get_indirizzi_by_ruolo`: aveva un solo
lettore, la funzione tolta da `-62`. Il layer ruolo si legge da `anagrafiche.vw_indirizzi_resolved_ruolo`. Escono i suoi
quattro casi pgTAP e la pagina.

*Guide e note.* `gestione-degli-indirizzi` riscritta («Policy di risoluzione», «Chi risolve e chi copia», «La fattura
risolve per istanza», «Lettura e risoluzione», «Best practice», pgTAP) e `gestione-ddt` corretta. `_indirizzi-obbligatori`
e `_tipo-indirizzo-ammesso` rilette: coerenti. Pagine nuove: `fn_trova_indirizzo`, `fn_resolve_indirizzo_slot`,
`fn_doc_indirizzo_default`; riscritta `tipi_indirizzi_allowed`; ritirate le tre delle funzioni tolte. Le schede
autogenerate sono rigenerate dopo l'apply (vedi «Chiusura»).

**Esito della verifica critica (`/verifica-db`, 2026-12-25).** Nessun difetto nei nove changeSet; niente applicato né committato.

* Corretto: la richiesta al BE del §7, che diceva «nessuna richiesta di codice» (lo smoke della fattura va adeguato); la
  pagina `vw_indirizzi_resolved_soggetto`, che taceva il backend fra i lettori; la pagina `api_tipi_ruolo_tipi_indirizzo`,
  che dava il ripiego della matrice per un sostituto automatico dell'indirizzo mancante.
* Provato di nuovo sullo scratch, in `ROLLBACK`: il lotto; il ritorno, col ripiego della fattura già scritto, che lascia
  identiche le funzioni di `script` e `vendite` (corpo, commento, permessi) e i vincoli e commenti di
  `config.tipi_indirizzi_allowed`; quattordici pgTAP, tredici verdi. `script/test-search-soggetti-universale` si
  interrompe allo stesso punto con e senza il lotto: sullo scratch non prova niente.
* Non provato in quella sede: il caricamento vero dei due CSV. L'ha provato l'apply (vedi «Chiusura»).

**Chiusura (2026-12-25).** Tid ha applicato il lotto. Sullo scratch, ricostruito da zero, i nove changeSet sono
`EXECUTED` e la coppia `FATTURA` × `FATT` ha il ripiego scritto dal CSV (letto il 2026-12-25). I pgTAP sono verdi (esito
riferito da Tid). La doc autogenerata è rigenerata: nascono le schede di `script.fn_trova_indirizzo` e
`script.fn_resolve_indirizzo_slot`, cadono quelle delle tre funzioni ritirate, cambiano quelle delle funzioni riscritte e
di `config.tipi_indirizzi_allowed`. Committato su richiesta di Tid. Resta al team BE lo smoke della fattura (§7), che non
blocca.

## 7. Ricadute su BE e FE

Le richieste fatte e i loro esiti sono nell'archivio: D-3, G-6, il giro 1b e le due segnalazioni dell'area C2
al §7 dello spostamento del 2026-12-22; il giro BE/FE del 2026-12-23 e del 2026-12-24 (il passo 2 di Q-S-1, il
nome nuovo del confronto fra livelli, la sede della catena d'area, le policy d'errore coi ripieghi, D-21, le
cifre in aumento, l'etichetta di ripiego, il codice di invocazione dell'annullo, la metà BE di B-12) al §7 di
[§«Spostato dal documento vivo il 2026-12-24»](../work-done/2026/brief-db-revisione-script-storia.md). È committato (`387e179b6`).

Restano:

* **Il passo 3 di Q-S-1 e il ritiro di B-12: nessuna richiesta al team BE/FE.** Il censimento dei lettori è
  fatto in lettura (§5.4): nessuna chiamata, nessun modello;
* **Q-S-4** cambia un contratto letto dal backend. Non ha una richiesta scritta: se decisa, si scrive col
  percorso intero;
* **Q-S-2, una richiesta al team BE, non bloccante.** Il lato DB cambia per primo e il backend di oggi continua
  a funzionare: scrive le GUC come prima e riceve le stesse risposte. Il lato DB è applicato dal 2026-12-25:
  1. `backend/apps/core/services/permissions_resolver.py`, `get_ruolo_applicativo`: la query
     `SELECT NULLIF(current_setting('app.ruolo_applicativo', true), '')` diventa
     `SELECT script.fn_ruolo_applicativo_di_sessione('core.PermissionsResolver.get_ruolo_applicativo')::text`.
     Stesse risposte: la veste, o `None` senza veste. È l'unico lettore applicativo delle due GUC (censimento
     del 2026-12-24 su `backend/`, esclusi i test e i commenti);
  2. `backend/apps/core/tests/services/test_permissions_resolver.py`: i casi che fingono la query leggono la
     funzione; e la pagina `docs/it/backend/core/manual/permissions_resolver.md`, riga di
     `get_ruolo_applicativo`;
  3. niente da fare su `jwt_audit_authentication.py` (scrive il valore della colonna o la stringa vuota: sempre
     in dominio), sul file generato degli errori (`E_SCRIPT_CHIAMATA_NON_VALIDA` c'è già) e sul frontend.

  Da sapere: un test o uno script che scrive in `app.ruolo_applicativo` un valore che non è una veste ora riceve
  `E_SCRIPT_CHIAMATA_NON_VALIDA` alla prima lettura sotto RLS, dove prima vedeva zero righe. Il censimento dei
  valori scritti in `backend/` trova solo vesti vere e la stringa vuota.

  ✅ **Fatta dal team BE il 2026-12-25** (`f149a66db`): i punti 1 e 2. Provata con una
  chiamata vera su dbdev, in una transazione annullata: `OPERATORE` e `CLIENTE` tornano come sono, la GUC vuota
  dà `None`, un valore fuori dominio solleva `E_SCRIPT_CHIAMATA_NON_VALIDA` col nome del chiamante. Il test del
  modulo finge il cursore e guarda solo che la domanda vada alla sede: il binding lo dice la chiamata vera;
* **Q-S-6, una richiesta al team BE, non bloccante: lo smoke della fattura.** Nel codice applicativo non cambia
  niente: il backend non chiama le funzioni ritirate, e quelle che chiama tengono firma, risposta e codici. Dopo l'apply `backend/scripts/tests/smoke-fattura-indirizzi-snapshot.py` diventa rosso ai
  controlli 1 e 2, e il 2b non prova più gli indirizzi mancanti. Per avere un cliente senza `FATT` sposta quelle righe
  sul primo tipo fuori dall'ambito `FATTURA`, che è `DOMFISC`, ora il ripiego; e se il cliente ha già un `DOMFISC` la
  fattura si risolve comunque. Da cambiare nella «FASE ERRORE»: escludere `DOMFISC` dai tipi di parcheggio, e togliere
  `DOMFISC` oltre a `FATT` su tutti e due i layer, ruolo e soggetto. Se le righe del ruolo da spostare sono due, servono
  due tipi di parcheggio diversi: l'unicità è per ruolo e tipo. Poi rilanciare anche `smoke-indirizzi-documento-catena.py`.
  La pagina `api_search_universale` è già corretta.

  ✅ **Fatta dal team BE il 2026-12-26**: la fase d'errore toglie `FATT` e il suo ripiego sui due layer, un parcheggio
  per tipo. Il ripiego lo legge da `config.tipi_indirizzi_allowed`, non è scritto nello smoke. Rilanciati su dbdev,
  verdi tutti e due: `smoke-fattura-indirizzi-snapshot.py` e `smoke-indirizzi-documento-catena.py`;
* **Q-S-11, una richiesta al team BE, non bloccante.** Il lato DB cambia per primo, e il backend di oggi continua a
  funzionare: gli init rendono 0 come prima, e il BE non cambia l'articolo di una riga già creata. Il lato DB è applicato dal 2026-12-25:
  1. rigenerare `backend/apps/core/services/error_policies_generated.py` e aggiungere il ripiego di
     `E_DOC_COMPONENTE_RIGA_SENZA_PREZZO` in `backend/apps/core/services/error_messages_fallback.py`: «Su una riga di
     adesione o di esclusione non si aggiungono componenti del kit.»;
  2. niente sul frontend: il messaggio arriva dal catalogo, e nessun campo del form va evidenziato;
  3. censire i lettori dei componenti dei documenti (`*_righe_componenti`, `offerte_commerciali_eccezioni_componenti`)
     che contano su «il legame con la distinta è ancora in vigore»: una modifica del componente non lo garantisce più.

  Da sapere, per chi un giorno farà cambiare l'articolo di una riga: l'unità si manda solo se l'operatore l'ha
  scelta diversa; se non cambia, la riga prende quella base dell'articolo nuovo;
* **I numeri di lunghezze diverse dopo un aumento delle cifre** hanno un brief loro,
  [brief-db-progressivo-numerico-sui-documenti](../work-done/2026/brief-db-progressivo-numerico-sui-documenti.md);
* **Q-S-13, il censimento non trova chi accende l'interruttore.** Nel backend nessuno sceglie la password di un
  altro: l'operatore nasce con un segnaposto non utilizzabile e la sceglie dall'invito
  (`amm_software_service.crea_operatore`), il reset passa da un link monouso, l'iscrizione e l'attivazione della
  veste la chiedono al titolare, il cambio è del titolare, e `crea_primo_amministratore` lo lancia chi diventerà
  amministratore. Resta `provision_utenti_sviluppo`, che genera le password degli utenti `dev.*`: il verbo lo
  rifiuta in PRODUZIONE, e quelle password finiscono nell'ambiente per gli accessi automatici, quindi accendere lì
  l'obbligo fermerebbe gli smoke. Niente è stato acceso.

  **Chiusa senza codice (Tid, 2026-12-25).** La decisione del 2026-12-20 resta com'è, l'obbligo si accende
  quando la password di una persona la imposta qualcun altro: quel gesto non esiste, quindi non c'è dove
  accenderlo. Riletto sul codice anche il reset (`password_reset_views.py`): la password la sceglie la persona
  dal link monouso, e la conferma spegne l'obbligo. Il meccanismo (flag, login, cancello degli obblighi, pagina
  del cambio) resta pronto: chi costruirà un gesto che imposta la password di un altro lo accende lì, con
  `script.fn_imposta_deve_cambiare_password`. Nessuna richiesta al team BE/FE.

  Su richiesta di Tid è corretta, nello stesso giro, la documentazione che diceva il contrario o non lo diceva:
  * `guide/risorse-umane-e-accessi`, «Cambio password obbligatorio»: la tabella dava l'accensione all'admin
    «quando vuole forzare un cambio»; ora dice che nessun gesto lo accende, perché, e chi sceglie la password
    caso per caso (utente nuovo, password dimenticata, iscrizione da sé, primo amministratore);
  * `guide/architettura-multi-face-auth` §3 e `guide/sicurezza`, che prometteva il cambio «quando un
    amministratore lo chiede»;
  * `dbzero/config/manual/credenziali`, «Cosa azzera cosa»: il reset riuscito **spegne** l'obbligo (la cella
    diceva «a cura del cambio password»); `dbzero/script/manual/fn_imposta_deve_cambiare_password`, il perché;
  * `backend/core/manual/api_token_cambio_password`: diceva «lo accende l'invito operatore» e «al primo
    accesso», falsi (doc del BE indietro, corretta da qui in sola documentazione).

## 8. Ciò che il giro 0 ha lasciato aperto

Il racconto delle aree è nella [storia](../work-done/2026/brief-db-revisione-script-storia.md), §8. Qui solo ciò che chiede ancora lavoro.

### 8.1 Difetti nuovi, trovati scrivendo

✅ Tutti chiusi al 2026-12-22: l'area spenta, l'oggetto fuori catalogo, il numero del documento che finisce le cifre
e le cifre in aumento, i jolly della ricerca, D-21, il codice di invocazione dell'annullo; i contatori in
[brief-db-contatori-non-arretrano](../work-done/2026/brief-db-contatori-non-arretrano.md). Il testo, con le domande,
le decisioni e le prove, è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §8.1, con la
stessa numerazione: i changeSet e le pagine che citano «§8.1» la trovano lì.

### 8.2 Guide: residui di forma, per il giro dei metadati

* `gestione-commesse`: due nomi di brief (righe 85 e 847 al 2026-12-20).
* `modello-documento-di-vendita`: §10 (una fotografia datata), §12 (link ai brief).
* `processi-automatici-classe-e-identita`: riga 229, un brief citato per percorso.
* Nessuna guida descrive la grammatica della segment key: oggi sta solo nella pagina di `fn_segment_key`. Si scrive
  nella guida delle commesse o in `sorgente-polimorfa` quando serve a un lettore.

### 8.3 Presidi deboli

* Il caso 25 del pgTAP del prezzo in attesa sui contratti si salta quando manca un componente in attesa: può essere
  verde senza provare niente.
* Senza un pgTAP proprio: `fn_sorgente_provenienza`, `fn_segment_key`, `fn_get_catasto_source_by_istanza` e diverse
  funzioni dell'area F (elenco nella storia, §8.8).
* Il seed di `config.scope_policy`, riga `EF_WHITELIST`, dice «whitelist vuota = accesso globale», falso (si ritira col
  registro, Q-S-1).

## 9. L'analisi critica del piano (2026-12-20)

Fatta e corretta lo stesso giorno: i cinque difetti del piano e ciò che non ha fatto sono
nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §9-bis (nell'archivio il §9 è già dei COMMENT).
