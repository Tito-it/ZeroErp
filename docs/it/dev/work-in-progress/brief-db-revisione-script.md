# Brief DB — Revisione dello schema `script`: la documentazione, il codice contro la doc, i duplicati e i building block

## ⏭️ Chi riparte — aggiornato al 2026-12-22

**Il giro delle check, C2-8, C2-9, C2-11, è chiuso (`20261222-09` … `-27`, §4.4): verificato, applicato da Tid, pgTAP
verdi col runner, doc rigenerata il 2026-12-22; resta il commit. Riparte la sessione DB col giro dopo, C2-10 (i motivi
rietichettati, con un BB nuovo), e coi due residui del giro delle check (§0). Il resto della riga 5 segue, prima tutto il DB e poi il BE (Tid, 2026-12-21). Il
team FE ha la richiesta delle cifre in aumento (§7), il team BE la rigenerazione delle policy d'errore per
`E_NUMERO_DOCUMENTO_CIFRE_ESAURITE`, per `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE` e per i due testi di D-21, con le righe
di fallback (§7).** Le righe chiuse della tabella e il racconto dei giri chiusi sono nell'archivio
([storia](../work-done/2026/brief-db-revisione-script-storia.md), §«Spostato dal documento vivo il 2026-12-22»).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 5 | sessione DB, poi Tid | Building block e sedi uniche, nell'ordine della sessione DB, prima tutto il DB e poi il BE (Tid, 2026-12-21). Il giro delle check, C2-8, C2-9, C2-11, è chiuso (2026-12-22, da committare); il prossimo è C2-10 | §4.4, fase 5 | il range di Tid per C2-10; per Q-S-1 la richiesta al BE (§7) |
| 5-quater | team BE/FE | Le cifre in aumento nel drawer del registro, la chiave i18n del blocco, le policy d'errore rigenerate | §7 | — |
| 5-septies | team BE | `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`: policy rigenerate e una riga di fallback | §7 | — |
| 5-octies | team BE | D-21: le policy rigenerate, i due testi di ripiego (`E_DOC_COMPONENTE_OBBLIGATORIO`, `E_COMPONENTE_PREZZO_PENDENTE`), il ritiro di `purge_componenti_riga`. Mancava nella tabella: al 2026-12-22 nel backend non è fatta | §7 | — |
| 6 | sessione DB | I giri nati dalle decisioni: righe e kit (Q-S-11), indirizzi (Q-S-6), registro errori (Q-S-17), trigger function DEFINER (Q-S-18) | §4.5, fase 5 | il via; per Q-S-6 la rilettura della storia degli indirizzi |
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
> senza cambiarle. Il [registro dei residui](registro-residui-aperti.md) ha la voce «i COMMENT con la marca «rev» di
> sei `fn_scope_ef_whitelist_via_*`»: entra qui (B-15 la corregge: sono 32 adattatori più 7 oggetti) e alla chiusura si
> toglie dal registro.
> **Guide verificate:** `scripts/guide_coinvolte.py` su tutti i 480 oggetti dà 42 guide e 23 note di dominio. Le guide
> indietro sono aggiornate nel giro 0 (storia §3.6, §8); restano le parti **contraddette** dal codice, che aspettano
> una decisione (§3.6). Le guide verificate dei giri chiusi (1a, 1b, D-3 e ritiri, D-21, Q-S-23, il super admin fuori
> catalogo, il codice di invocazione dell'annullo) sono nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md),
> §«Spostato dal documento vivo il 2026-12-22». Quelle del giro in corso stanno nella sua voce del §4.4.

⚠️ Il DDL e il corpo di ogni oggetto si prendono dal catalogo o dalla doc auto-generata, non dagli YAML. Gli id delle
scoperte (`A1-n`, `B-n`…) rimandano all'allegato
[brief-db-revisione-script-censimento](brief-db-revisione-script-censimento.md), dove stanno fatto, citazione e
proposta. Le pagine `manual/` descrivono i difetti aperti in «⚠️ Che cosa oggi non copre»: il giro che ne corregge uno
toglie anche quella riga.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data. Le voci chiuse sono nell'archivio.

* [x] **Fasi 1-4, le parti chiuse della fase 5 e l'analisi critica** (2026-12-20 … 2026-12-22): censimento, decisioni,
  giro 0, giri 1a e 1b, ritiro dei morti senza dipendenze, D-21 con Q-S-14, Q-S-23, le tre proposte del §8.1. Il piano
  con le spunte com'era al 2026-12-22 è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §0.
* **Fase 5 — I giri con decisione** (§4.3, §4.4, §4.5), uno per tema, nell'ordine della sessione DB, prima tutto il DB
  e poi il BE (Tid, 2026-12-21)
  * [ ] Le altre sedi uniche del §3.3
    * [x] Le copie nelle check dei documenti, C2-8, C2-9, C2-11 (§4.4): censito, piano, range, scritto, provato,
      pagine e guida, verifica critica, applicato da Tid, pgTAP verdi col runner, doc rigenerata (2026-12-22)
    * [ ] I due residui del giro delle check (§4.4, «Verifica critica»): i lettori del listino che chiamano il BB a un
      argomento dentro un filtro (`vendite.fn_versioni_listino_da_chiudere`, `catalogo.fn_articolo_righe_vive_non_ammesse`);
      il COMMENT di `script.fn_raise_primo_motivo_se_presente`, che dice che tace su un non-array mentre il corpo
      solleva 22023
    * [ ] C2-10, i motivi rietichettati, con un BB nuovo
  * [ ] Q-S-1: il BB del perimetro, i 13 adattatori vivi, il registro (dopo la richiesta al BE, §7)
  * [ ] Q-S-18: l'esecuzione delle trigger function DEFINER tolta all'app, nei nove schemi, dal loop dei grant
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
operativo) sono nell'archivio, §3.3:

| Id | La regola | Dove sta | Proposta |
| --- | --- | --- | --- |
| A1 | la catena d'area | `fn_resolve_livello_area` e ricopiata in `fn_get_user_permissions_map` | un BB `fn_get_permessi_effettivi_aree`, gemello di azioni e oggetti |
| A1 | «il livello arriva al minimo» | `fn_area_consente_azione` e inline nei due guard di livello | una sede |
| A2-9 | quale veste si guarda | tre ordinamenti diversi (`fn_veste_di_riferimento`, `fn_get_auth_user_id_for_risorsa_umana`, `fn_denominazione_della_credenziale`) | una regola |
| A2-7 | la veste e l'identità di sessione | 366 letture inline nelle policy, 7 funzioni con due significati della GUC assente; la sede dichiarata la usa una sola funzione | Q-S-2 |
| B-13 | `check(u, resolve(modo, id))` | 32 adattatori `via_*`, e inline in più di 17 verbi | Q-S-1 |
| C1-B1 | l'ossatura della capability | 8 `fn_available_actions_*` di vendita, già divergenti su `can_change_state`, `reason`/`reasons`, il motivo «senza righe» | Q-S-4 |
| C1 | lo stato della testata | `fn_get_stato_testata_documento` ricopia la mappa di `fn_doc_stato_modello` per 7 testate | leggerla dal modello |
| C2-8 | i motivi del lotto | `fn_check_lotto_annullabile` e `_riportabile_a_draft`: quattro motivi su cinque copiati | in `fn_check_lotto_fatture_pre_fiscali` |
| C2-9 | sollevare il primo motivo | a mano in 5 consumatori, accanto a `fn_raise_primo_motivo_se_presente` | il BB esistente |
| C2-10 | rietichettare i motivi di una check primitiva | 10 copie | un BB |
| C2-11 | «validità finita» | inline in 4 corpi, accanto a `fn_validita_finita` | il BB esistente |
| EH-13 | righe e FK delle sorgenti | `fn_get_testata_id_di_riga` scrive a mano ciò che `config.sorgenti` dichiara | Q-S-8 |
| F-12, F-7 | quale indirizzo di tipo X | `fn_get_indirizzo` (col fallback fra tipi) e `fn_resolve_indirizzo_documento` (senza) | Q-S-6 |
| F-13 | lo snapshot dell'indirizzo | due gemelle `fn_snapshot_indirizzo*` | una sede |
| F-14 | il «proposto da parametro» | tre copie fra `script` e `anagrafiche` | Q-S-10 |
| F-19 | il contatto predefinito | la stessa query in tre punti | una sede |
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
ritira quegli adattatori.

### 4.4 Building block e sedi uniche

Le righe del §3.3, nell'ordine di Tid. Quelli che cambiano un contratto letto dal backend chiedono una richiesta al
team BE/FE (§7).

* **Q-S-1, il perimetro.** Un BB al posto dei 13 adattatori vivi e delle composizioni inline; il registro si ritira.
  È un cambio di modello: revoca il §4.4 di `work-done/2026/sviluppo-multi-face-auth.md` (2026-04-18), che ha creato
  `config.scope_policy` e `config.identita_scope_bindings` (`20260418-50`, `-51`) come sede generale degli scope. Il
  giro ha la sezione «Garanzie ritirate» per le due tabelle. Il BE ne ha due lettori (§7).
* ✅ **D-21, il prezzo in attesa sui componenti**, con D-1, D-7 e Q-S-14: `20261221-35` … `-39`, chiuso il
  2026-12-21 (`d97340618`). Il giro, chi scrive sui componenti e la verifica sono nell'archivio, §4.4.
* ✅ **Le copie nelle check dei documenti: C2-8, C2-9, C2-11** (analisi del 2026-12-22, in sola lettura sul catalogo di
  dbdev; scritto, provato, verificato, applicato da Tid, pgTAP verdi col runner e doc rigenerata lo stesso giorno). Il primo giro delle sedi uniche che scelgo: è
  tutto DB, non cambia nessun contratto letto dal BE, e i BB ci sono già quasi tutti. C2-10 (i motivi rietichettati di
  bolla, reso e documenti interni, BB nuovo) va nel giro dopo: tocca altre check e un'altra famiglia di codici.

  **Che cosa esiste già**:

  | Oggetto | Che cosa garantisce | Chi lo prova |
  | --- | --- | --- |
  | `script.fn_raise_primo_motivo_se_presente` | solleva il primo motivo coi suoi `valori`, e l'elenco intero nel contesto | `script/test-rubinetto-primo-motivo-v1.sql` |
  | `dbops.vw_punti_primo_motivo` | i siti che sollevano il primo motivo a mano; quelli la cui check non emette `valori` sono il debito | stesso test, caso 4: soglia 6, «può solo calare» |
  | `script.fn_validita_finita` | la fine c'è ed è passata alla data operativa | i pgTAP del listino; il COMMENT la limita alle versioni di listino |
  | `script.fn_check_fatture_con_rettifiche`, `_con_plafond_consumato` | i motivi delegati delle tre porte di reset | i pgTAP dei reset |

  **Il fatto** (catalogo di dbdev, 2026-12-22). Il debito della vista sono quattro verbi, tutti su check senza `valori`:
  `vendite.fn_annulla_lotto_da_draft`, `fn_riporta_lotto_a_draft`, `fn_elimina_fattura_da_lotto`,
  `fn_riporta_attivita_da_emettere`. Compongono la frase dal `dettaglio` del primo motivo. Il quinto sito di C2-9, il
  guard dell'annullo del preventivo, è passato all'helper nel giro 1a (`20261220-09`). Un sesto fa lo stesso gesto con
  il codice scritto a mano: `vendite.fn_cleanup_fatture_by_ids`, sui motivi di rettifiche e plafond. Le due check del
  lotto ripetono i motivi 3-5 (numerate, rettifiche, plafond) e differiscono solo nel motivo 1; la sede che si dichiara
  «i motivi sul versante fatture», `fn_check_lotto_fatture_pre_fiscali`, ne ha uno solo. Il «validità finita» è
  scritto a mano in `fn_check_preventivo_accettabile`, `fn_check_preventivo_emettibile`,
  `vendite.fn_chiudi_preventivi_scaduti` e `vendite.fn_cessa_contratti_scaduti`.

  **Che cosa si fa**:

  1. **C2-9.** Le check emettono `valori` (il `dettaglio` come testo, che è ciò che la frase riceve oggi):
     `fn_check_lotto_annullabile`, `fn_check_lotto_riportabile_a_draft`, la sede del punto 2,
     `fn_check_fattura_eliminabile_da_lotto`, `fn_check_attivita_riportabile_da_emettere`,
     `fn_check_fatture_con_rettifiche` e `fn_check_fatture_con_plafond_consumato` (le due delegate: senza i loro
     `valori` il motivo delegato uscirebbe col `%s`). I quattro verbi passano a `fn_raise_primo_motivo_se_presente`;
     il bersaglio di `fn_riporta_attivita_da_emettere` passa in `p_context_extra`. Il caso 4 del presidio scende da
     «≤ 6» a «= 0», e la guida degli errori non parla più di sei siti in debito.
  2. **C2-8.** Nasce `script.fn_check_lotto_fatture_demolibili(p_lotto_id)`: i motivi 2-5 di oggi, nello stesso
     ordine. Le due check del lotto tengono il loro motivo 1 e chiamano la sede. `fn_check_lotto_fatture_pre_fiscali`
     non ha altri chiamanti e si ritira nello stesso giro.
  3. **C2-11.** Le quattro sedi chiamano `fn_validita_finita`; il COMMENT del BB perde «per le versioni di listino».
     Nei due job si guarda il piano prima e dopo: il BB è SQL `BEGIN ATOMIC` STABLE, e il filtro deve restare quello
     di oggi.

  **Scelte della sessione** (entrate con l'apply di Tid, 2026-12-22):

  * `fn_cleanup_fatture_by_ids` passa anche lei all'helper. La guida dice che il codice letterale vuole
    `fn_log_and_raise_error`, ma qui il letterale è la copia del codice che il motivo porta già: è lo stesso gesto del
    primo motivo. Il contesto (`detail`, `fatture_ids`) resta uguale;
  * il nome nuovo al posto di `fn_check_lotto_fatture_pre_fiscali`: dopo il giro la sede guarda anche numerate,
    rettifiche e plafond, e il nome di oggi direbbe il falso.

  **Comportamento**: stessi codici, stesse frasi, stesso ordine dei motivi. Nel contesto i motivi hanno una chiave in
  più, `valori`. **Garanzie ritirate**: nessuna. **Nessuna richiesta al BE**: i motivi del lotto li legge
  `fn_available_actions_lotto`, la chiave in più non cambia `reason`, `reason_key` e `dettaglio`. Da censire prima di
  scrivere: un lettore applicativo che confronti l'oggetto del motivo per intero.

  **Guide verificate** (`scripts/guide_coinvolte.py` sui 16 oggetti): `fatturazione` (le porte del reset, coi loro
  codici) **coerente**; `gestione-preventivi` (la scadenza è l'ultimo giorno valido, senza data non scade) **coerente**;
  `processi-pgagent-funzionali` (i due job sotto la porta) **coerente**; `Messaggi-di-Errore-e-Generazione-Log`
  §«Due funzioni per sollevare» **indietro** dopo il giro (i sei siti in debito): si aggiorna nello stesso giro.
  Orfani: le check del lotto e delle attività, `fn_validita_finita`, `fn_riporta_attivita_da_emettere`. Sono dettagli
  interni delle porte che la guida della fatturazione descrive; nessuna guida da scrivere.

  **ChangeSet stimati**: 18. Il range lo dà Tid.

  **Scritto** (2026-12-22): `20261222-09` … `-27`, diciannove changeSet. Il diciannovesimo è la forma a due
  argomenti del BB, qui sotto. Il segnaposto vuoto `20261222-28` è tolto a giro chiuso: il numero torna libero.

  | ChangeSet | Che cosa |
  | --- | --- |
  | `-09`, `-10` | nasce `script.fn_validita_finita(date, date)`; la forma a un argomento la chiama con la data operativa, e il COMMENT perde «per le versioni di listino» |
  | `-11` | nasce `script.fn_check_lotto_fatture_demolibili`: non pre-fiscali, numerate, rettifiche, plafond, con `valori` |
  | `-12`, `-13` | le due delegate, rettifiche e plafond, portano `valori` |
  | `-14`, `-15` | le due check del lotto tengono il motivo 1, con `valori`, e chiamano la sede |
  | `-16` | si ritira `script.fn_check_lotto_fatture_pre_fiscali` |
  | `-17`, `-18` | `fn_check_fattura_eliminabile_da_lotto` e `fn_check_attivita_riportabile_da_emettere` portano `valori` |
  | `-19` … `-22` | i quattro verbi sollevano con l'helper; il bersaglio delle attività va in `p_context_extra` |
  | `-23` | `vendite.fn_cleanup_fatture_by_ids` solleva con l'helper, con `detail` e `fatture_ids` nel contesto |
  | `-24`, `-25` | le check d'accettazione e d'emissione del preventivo chiamano il BB |
  | `-26`, `-27` | i due job chiamano la forma a due argomenti con `(SELECT script.fn_data_operativa())` |

  **Una scelta in più, nata scrivendo** (entrata con l'apply di Tid, 2026-12-22): la forma a due argomenti. Il BB a un argomento
  chiama `fn_data_operativa`, che è plpgsql STABLE; incorporato nel filtro di un job, la chiamata passerebbe a ogni
  riga, dove oggi la sottoselezione la calcola una volta (InitPlan, §13.2 delle linee guida). Il piano di dbdev
  (2026-12-22, `fn_chiudi_preventivi_scaduti`) lo conferma: costo stimato da 78 a 490 col BB a un argomento. La forma
  a due riceve il giorno; la regola resta in un punto solo, perché la forma a uno chiama l'altra. Il piano dei due
  job, dopo l'estratto, è quello di oggi.

  **Censimento dei lettori** (2026-12-22, in lettura): nel DB, i chiamanti di ogni check toccata da `pg_depend` e dai
  corpi; nel backend, `vendite_repository.py` legge il primo motivo con `sql_lateral_primo_motivo` (`reason`,
  `reason_key`) e la lista delle attività riportabili passa `motivi` come lista di dizionari; il frontend legge
  `reason`. Nessuno confronta il motivo per intero: **nessuna richiesta al BE**. Nessuna menzione di
  `fn_check_lotto_fatture_pre_fiscali` nei CSV né nel backend.

  **Provato** (scratch, `prova_changeset.py` coi 51 pgTAP dei nomi toccati, 2026-12-22): l'estratto passa per intero.
  Verdi tutti, salvo i rossi che c'erano già e restano identici con e senza l'estratto:
  `test-soglia-congelamento-sede-unica` (2), `test-capability-annulla-aspetto-e-stato-leggibile` (4),
  `test-fn-raise-primo-motivo-se-presente` (1), `test-annullamento-chiude-la-vita` (1), `test-contratto-al-modello` (1),
  `test-note-riga-fattura-dalla-generazione` (1), `test-porta-reset-lotto-e-fondo` (3),
  `test-reset-fattura-plafond-consumato` (1). Sono rossi dello scratch, da rileggere col runner. Dopo l'estratto: una
  firma per nome, due per `fn_validita_finita`, la sede nuova con l'ACL delle sorelle, `SECURITY`, `search_path`, `ROWS`
  e ACL dei corpi ricreati identici al vivo.

  **pgTAP**: nuovo `script/test-check-lotto-motivi-valori-v1.sql` (15: i motivi del lotto e della fattura coi
  `valori` accanto al `dettaglio`, la frase resa dal verbo dell'annullo senza `%s`, la tavola della forma a due
  argomenti, la forma dei due job). `script/test-rubinetto-primo-motivo-v1.sql`: il caso 4 a zero, il 5 da 84 a 89, il
  6 su un testimone costruito in `pg_temp`, perché `fn_cleanup_fatture_by_ids` non è più l'esempio del codice
  letterale. `vendite/test-stato-fiscale-dal-vocabolario-v1.sql` e `vendite/test-available-actions-lotto-v1.sql`
  prendono il nome nuovo.

  **Pagine e guide** (2026-12-22): le pagine `manual/` delle undici check e BB e delle sette funzioni di `vendite`;
  la pagina della sede è rinominata (`fn_check_lotto_fatture_demolibili.md`); la pagina autogen di
  `fn_check_lotto_fatture_pre_fiscali` cade alla rigenerazione. `Messaggi-di-Errore-e-Generazione-Log` §«Due funzioni
  per sollevare» e `linee-guida-sql` §5: **indietro**, allineate (niente più siti in debito: l'helper presuppone i
  `valori`, e la check che non li emette li impara). `fatturazione`, `gestione-preventivi`,
  `processi-pgagent-funzionali`, `pgtap-come-si-scrive-un-test`: **coerenti**.

  **Verifica critica** (`/verifica-db`, sessione nuova, 2026-12-22). Nessun changeSet del giro è applicato (né dbdev
  né scratch). I diciannove corpi confrontati col vivo di dbdev (`pg_get_functiondef`): cambiano solo `valori`, la
  chiamata alla sede, l'helper e il BB; testate, `SECURITY`, `search_path` e il contesto dell'errore restano quelli di
  oggi (`lotto_id`, `fattura_id`, `attivita_fatturabili_ids`, `bersaglio`, `detail`, `fatture_ids`, poi `motivi`).
  Ogni codice sollevato ha un solo `%s` nel catalogo e ogni motivo un solo valore. Nessun difetto nei changeSet.
  Un pgTAP mancante, aggiunto: nessun test leggeva la frase e il bersaglio del rifiuto di
  `fn_riporta_attivita_da_emettere`, e il bersaglio ora passa da `p_context_extra`.
  `vendite/test-riporta-attivita-da-emettere-v1.sql` ha il test 16 (frase riempita, nessun `%s`, canale `DATATYPE`
  `COMMESSA:<id>,FATTURA:<id>`): verde con e senza l'estratto, cioè il comportamento è quello di oggi. Prova: estratto
  `-09` … `-27` per intero con questo test, con `script/test-check-lotto-motivi-valori-v1` (15/15) e con
  `script/test-rubinetto-primo-motivo-v1` (7/7). Resta senza un caso costruito il valore dei motivi numerate,
  rettifiche e plafond nella frase: lo garantisce il corpo, e i test del plafond leggono solo un frammento della frase.
  Fuori dal giro, da guardare in un giro suo: due lettori del listino chiamano il BB a un argomento dentro un filtro
  (`vendite.fn_versioni_listino_da_chiudere`, `catalogo.fn_articolo_righe_vive_non_ammesse`), su poche righe; il
  COMMENT di `script.fn_raise_primo_motivo_se_presente` dice che tace su un non-array, mentre il corpo lo lascia
  sollevare 22023. Sono una voce del piano (§0).

  **Chiuso** (2026-12-22): Tid applica `-09` … `-27`, i pgTAP sono verdi col runner, la doc auto-generata è
  rigenerata (la pagina di `fn_check_lotto_fatture_pre_fiscali` è caduta). Da committare.

* **Q-S-5, Q-S-8, Q-S-10** (accolte): `emittente_selector` nel catalogo, `fn_get_testata_id_di_riga` dal catalogo, il
  BB del «proposto da parametro».
* **EH-2**: `:A:<articolo>` della segment key entra in `fn_segment_key` come parametro; oggi lo compone un chiamante.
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
| Q-S-18 | l'esecuzione delle trigger function DEFINER tolta all'app, nei nove schemi | G-8, §5.1 |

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
| C2 | C2-8 … C2-11 | — |
| D | — | — |
| EH | EH-2 | — |
| F | F-13, F-14, F-19 | F-4 |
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
| Q-S-5 | la colonna dell'emittente si dichiara nel catalogo (`emittente_selector`) | §4.4 |
| Q-S-6 | una catena sola per trovare l'indirizzo, usata da tutti i lettori; sul documento il ripiego resta quello dello slot (`tipi_indirizzi_allowed.ripiego_tipo_indirizzo_id`); la catena dice da quale livello viene la riga. ⚠️ Prima si rilegge la storia di `work-done/2026/brief-db-indirizzi-documento-seguono-il-cliente.md` | §4.5 |
| Q-S-8 | `fn_get_testata_id_di_riga` legge righe e FK da `config.sorgenti` | §4.4 |
| Q-S-10 | il BB «proposto da parametro», guidato da `config.parameter_fk_surrogate`, coi nomi parlanti come involucri | §4.4 |
| Q-S-11 | (D-6) il componente si giudica contro la distinta solo quando il legame nasce o cambia; (D-2) al cambio d'articolo la riga rilegge unità e fattore; (D-4) niente componenti sotto ADESIONE ed ESCLUSIONE, regola di tabella con un codice suo; (D-5) il kit su una riga a quantità a valle è ammesso, i componenti senza quantità finché il padre non ce l'ha | §4.5 |
| Q-S-13 | il cambio password obbligato si accende quando la password la imposta un amministratore per l'utente: richiesta al BE | §4.5, §7 |
| Q-S-17 | il registro degli errori conserva i **valori**, non la frase | §4.5 |
| Q-S-18 | l'esecuzione delle trigger function DEFINER tolta all'app, dal loop dei grant (linee guida SQL §11.8), in un giro suo; `fn_log_error_only` passa a `zeroerp_owner` e perde `PUBLIC` | §4.5, §5.1 |

Restano senza giro, per decisione: Q-S-9 e Q-S-16 (i verbi senza consumatore restano, §3.4).

### 5.1 Il censimento per Q-S-18

Fatto il 2026-12-20 sul catalogo di dbdev, in sola lettura; quello di Q-S-15, costruita nel giro 1b, è
nell'archivio, §5.1. Sono letture di struttura (vincoli, ACL, `prosecdef`); i
conteggi sono fatti datati.

**Q-S-18, le trigger function DEFINER eseguibili dall'app.**

* Le trigger function `SECURITY DEFINER` sono 26, in nove schemi: `anagrafiche` 11, `script` 4, `pagamenti` 3,
  `magazzino` 2, `vendite` 2, `catalogo`, `config`, `documenti` e `pratiche` 1 ciascuno.
* `zeroerp_app` ne può eseguire 25, e nessuna di queste controlla il proprietario della tabella. La sola fuori è
  `script.trgfn_storico_generic`, che ha l'esecuzione tolta e il controllo `fn_is_proprietario_tabella`.
* In `script` le tre esposte sono `trgfn_seed_primo_impianto`, `trgfn_sorgente_in_uscita` e
  `trgfn_righe_rinumera_dopo_cancellazione`.
* L'app può creare tabelle in un solo schema, `django`: è lì che potrebbe montarne una. Il privilegio di esecuzione
  si controlla quando il trigger si crea, non quando scatta: toglierlo all'app non ferma i trigger montati.
* `fn_log_error_only`: fra le 57 funzioni DEFINER di `script` è la sola di proprietà di `postgres` e la sola
  eseguibile da `PUBLIC`. ⚠️ Il testo di Q-S-18 dice «che è la regola dello schema»: per le funzioni DEFINER non lo è.

## 7. Ricadute su BE e FE

Nessuna nel giro 0. Qui restano le richieste aperte; quelle fatte (D-3, G-6, il giro 1b col ritiro della
scorciatoia del super admin, le due segnalazioni dell'area C2) sono nell'archivio, §7.

* D-21 e Q-S-14 (2026-12-21): nessun percorso del BE si rompe. **Dopo l'apply**, due file da allineare al catalogo:
  `backend/apps/core/services/error_policies_generated.py` (generato: si rigenera) e
  `backend/apps/core/services/error_messages_fallback.py`, riga 529 (`E_DOC_COMPONENTE_OBBLIGATORIO`, il testo nuovo) e
  riga 277 (`E_COMPONENTE_PREZZO_PENDENTE` parla ancora di emissione). `purge_componenti_riga` in
  `backend/apps/vendite/db/_componenti_repo_mixin.py` non ha chiamanti e ora sarebbe rifiutata sugli obbligatori: si
  ritira;
* Le cifre in aumento (§8.1, `20261221-41`, `-42`), **al team FE**, applicate il 2026-12-22: in
  `frontend/src/amministrazione/components/RegistroNumerazioneDrawer.vue` il campo delle cifre è disabilitato quando la
  forma è bloccata (`formaBloccata`), e il payload non le manda. Va abilitato anche a forma bloccata, col minimo alle
  cifre di adesso più una, e mandato nel payload. Il DB rifiuta ogni altro cambio. Il motivo del blocco, con la sua
  `reason_key`, resta quello di oggi; il testo di `E_REGISTRO_FORMA_NUMERO_IMMUTABILE` cambia nel catalogo. Cambia
  anche il testo della chiave `amministrazione.registri_fatturazione.forma_blocco.ha_numerato` in
  `frontend/src/locales/it.json` e `en.json`: dice che la forma «non si può più cambiare», e accanto al campo delle
  cifre abilitato va detto che si possono solo aumentare. ⚠️ Dopo un aumento lo stesso registro ha numeri di
  lunghezze diverse: una lista che li ordina come stringa li mette fuori progressione. Il BE non cambia: la chiamata
  a un argomento della check resta valida;
* Il numero del documento che finisce le cifre (§8.1, `20261221-40`): codice nuovo `E_NUMERO_DOCUMENTO_CIFRE_ESAURITE`,
  TECNICO, applicato il 2026-12-22. Si rigenera `backend/apps/core/services/error_policies_generated.py`, e il testo di ripiego
  va in `backend/apps/core/services/error_messages_fallback.py`, come per `E_CODICE_CIFRE_ESAURITE`. Nessun percorso
  cambia: il documento che prima riceveva un numero tagliato ora riceve l'errore;
* Q-S-4 e Q-S-2 cambiano contratti letti dal backend: se decisi, la richiesta al team BE/FE si scrive col percorso intero;
* Q-S-1 (aggiunta il 2026-12-20, mancava): il BE chiama un adattatore vivo, `fn_scope_ef_whitelist_via_sr`, in
  `pagamenti_repository.py` (riga 1969 al 2026-12-20), e ha i modelli Django delle due tabelle del registro in
  `apps/config/models.py`. La richiesta è «censisci i lettori degli adattatori `via_*` e delle due tabelle», con questi
  due file come elenco di partenza. **Cambia per primo il DB** per il BB (che nasce accanto agli adattatori), **poi il
  BE** passa al BB e toglie i modelli, **poi il DB** ritira adattatori e tabelle;
* **Il codice di invocazione dell'annullo (2026-12-22): richiesta al BE, cambia per primo il DB.** Q-S-21 è rivista
  (§8.1): `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`, `TECNICO`, nasce coi changeSet `20261222-07` e `-08`. Lo sollevano il
  guard di parametro di `script.fn_check_annullo_movimento_titolo_iva`, che prima sollevava `E_PARAMETRO_INVALIDO`, e i
  due di `anagrafiche.fn_annulla_movimento_titolo_iva`, che prima sollevavano `E_TITOLO_IVA_ANNULLO_INCOERENTE`. La
  nota di catalogo di quest'ultimo ora dice solo la coerenza della riga. **Censito dal DB il 2026-12-22, in lettura**:
  nel backend e nel frontend i due codici compaiono solo nei due file qui sotto, e nessun test li nomina.
  Il chiamante (`titoli_iva_service.annulla_movimento`) chiede già il motivo e verifica il movimento prima di chiamare,
  quindi non cambia. Il DB è applicato (2026-12-22): il BE può partire. Elenco chiuso dei file:
  `backend/apps/core/services/error_policies_generated.py`, che si rigenera con `manage.py genera_error_policies`;
  `backend/apps/core/services/error_messages_fallback.py`, una riga a mano senza segnaposto: «L'annullo è stato
  chiamato senza il movimento o senza il motivo.»;
* Q-S-13 (aggiunta il 2026-12-20, notte): il cambio password obbligato si accende quando la password la imposta un
  amministratore per l'utente. Oggi il BE lo mette solo a falso (`auth_repository.set_deve_cambiare_password`). La
  richiesta chiede il censimento dei punti in cui una password è scelta da qualcuno che non è il titolare, e
  l'accensione lì. Se il censimento non ne trova, lo dice: allora l'interruttore non ha chi lo accende e torna a Tid;
* B-12, nell'allegato: il filtro del backend sopra la RLS dei billing account ha il NULL capovolto rispetto al DB. È una
  segnalazione per il team BE/FE, da girare con la richiesta del giro che tocca il perimetro.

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
