# Brief DB — Revisione dello schema `script`: la documentazione, il codice contro la doc, i duplicati e i building block

## ⏭️ Chi riparte — aggiornato al 2026-12-24, alla chiusura del passo 3

**Riparte: Tid**, col via al prossimo giro della fase 5 (righe 5-bis e 6 qui sotto). Il passo 3 di Q-S-1 col
ritiro di B-12 è **chiuso il 2026-12-24**: `20261224-15 … -21` verificati (`/verifica-db`), applicati da Tid con
`ci_apply`, pgTAP verdi, doc autogenerata rigenerata, committato su richiesta di Tid (§5.4, «Esito» e «Chiusura»).
Con questo Q-S-1 è chiusa: il registro delle regole di scope non c'è più, e la domanda di perimetro su una chiave
ha una sede sola, `script.fn_scope_ef_via`. Al team BE/FE non resta niente di aperto. **Decisioni aperte di Tid:**
Q-S-13 (§7: il censimento non trova chi accende l'interruttore). **Da committare:** niente.

Il 2026-12-24, su richiesta di Tid, i giri chiusi sono passati all'archivio: il racconto e le righe chiuse di
questa testata, le spunte, il §4.4, i §5.1 … §5.3 e le richieste al BE fatte stanno in [§«Spostato dal documento vivo il 2026-12-24»](../work-done/2026/brief-db-revisione-script-storia.md),
dopo quelli del 2026-12-22.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 5-bis | sessione DB | Il resto della fase 5 che non aspetta nessuno: la misura di Q-S-2 con le 7 funzioni delle GUC | §4.4, §0 | il via |
| 6 | sessione DB | I giri nati dalle decisioni: righe e kit (Q-S-11), indirizzi (Q-S-6), registro errori (Q-S-17), trigger function DEFINER (Q-S-18, chiusa il 2026-12-23) | §4.5, fase 5 | il via; per Q-S-6 la rilettura della storia degli indirizzi |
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
> 2026-12-24. Quelle del giro in corso stanno nel §5.4.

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
  * [ ] La misura di Q-S-2 (il costo della veste di sessione nelle policy) e l'allineamento delle 7 funzioni
  * [ ] Q-S-11, le righe e i kit: D-6, D-2, D-4, D-5, ognuno col pgTAP che costruisce il caso; la guida
    `distinta-dei-kit` §5 resta com'è, è il codice che la raggiunge
  * [ ] Q-S-6, la catena unica dell'indirizzo, dopo la rilettura della storia; la guida `gestione-degli-indirizzi`
    nello stesso giro
  * [ ] Q-S-17, il registro degli errori conserva i valori
  * [ ] Q-S-13, l'accensione del cambio password obbligato: richiesta al BE (§7)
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
| `distinta-dei-kit` §5 | il componente si giudica solo quando il legame nasce o cambia | Q-S-11 |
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
* **C1-B1 e C1-2, le capability di vendita**: cantiere a sé con il team BE/FE (Q-S-4), in un brief nuovo alla chiusura.

### 4.5 Difetti con decisione di modello

⚠️ Riscritto il 2026-12-20, notte: le decisioni del §5 sono tutte prese, e ognuna ha il suo giro nella fase 5.

| Decisione | Che cosa si costruisce | Scoperte |
| --- | --- | --- |
| Q-S-6 | una catena sola dell'indirizzo; sul documento il ripiego dello slot; il livello di provenienza | F-7, F-12; `gestione-degli-indirizzi` |
| Q-S-11 | le quattro regole delle righe e dei kit | D-2, D-4, D-5, D-6 |
| Q-S-13 | l'accensione del cambio password obbligato | richiesta al BE (§7) |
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
| Q-S-11 | (D-6) il componente si giudica contro la distinta solo quando il legame nasce o cambia; (D-2) al cambio d'articolo la riga rilegge unità e fattore; (D-4) niente componenti sotto ADESIONE ed ESCLUSIONE, regola di tabella con un codice suo; (D-5) il kit su una riga a quantità a valle è ammesso, i componenti senza quantità finché il padre non ce l'ha | §4.5 |
| Q-S-13 | il cambio password obbligato si accende quando la password la imposta un amministratore per l'utente: richiesta al BE | §4.5, §7 |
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

## 7. Ricadute su BE e FE

Le richieste fatte e i loro esiti sono nell'archivio: D-3, G-6, il giro 1b e le due segnalazioni dell'area C2
al §7 dello spostamento del 2026-12-22; il giro BE/FE del 2026-12-23 e del 2026-12-24 (il passo 2 di Q-S-1, il
nome nuovo del confronto fra livelli, la sede della catena d'area, le policy d'errore coi ripieghi, D-21, le
cifre in aumento, l'etichetta di ripiego, il codice di invocazione dell'annullo, la metà BE di B-12) al §7 di
[§«Spostato dal documento vivo il 2026-12-24»](../work-done/2026/brief-db-revisione-script-storia.md). È committato (`387e179b6`).

Restano:

* **Il passo 3 di Q-S-1 e il ritiro di B-12: nessuna richiesta al team BE/FE.** Il censimento dei lettori è
  fatto in lettura (§5.4): nessuna chiamata, nessun modello;
* **Q-S-4 e Q-S-2** cambiano contratti letti dal backend. Non hanno una richiesta scritta: se decise, si scrive
  col percorso intero;
* **I numeri di lunghezze diverse dopo un aumento delle cifre** hanno un brief loro,
  [brief-db-progressivo-numerico-sui-documenti](brief-db-progressivo-numerico-sui-documenti.md);
* **Q-S-13, il censimento non trova chi accende l'interruttore.** Nel backend nessuno sceglie la password di un
  altro: l'operatore nasce con un segnaposto non utilizzabile e la sceglie dall'invito
  (`amm_software_service.crea_operatore`), il reset passa da un link monouso, l'iscrizione e l'attivazione della
  veste la chiedono al titolare, il cambio è del titolare, e `crea_primo_amministratore` lo lancia chi diventerà
  amministratore. Resta `provision_utenti_sviluppo`, che genera le password degli utenti `dev.*`: il verbo lo
  rifiuta in PRODUZIONE, e quelle password finiscono nell'ambiente per gli accessi automatici, quindi accendere lì
  l'obbligo fermerebbe gli smoke. Niente è stato acceso.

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
