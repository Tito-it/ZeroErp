# Brief DB — Revisione dello schema `script`: la documentazione, il codice contro la doc, i duplicati e i building block

## ⏭️ Chi riparte — aggiornato al 2026-12-20

**Riparte Tid**: le decisioni aperte del §5 (Q-S-6, Q-S-11 e le otto nate dal giro 0, Q-S-13 … Q-S-20), poi il via al
giro 1. Il giro 0, la documentazione, è chiuso su tutte e nove le aree e committato, con la doc auto-generata rigenerata
(2026-12-20): il suo racconto, area per area, sta nell'archivio
[brief-db-revisione-script-storia](../work-done/2026/brief-db-revisione-script-storia.md).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Q-S-6 e Q-S-11 | §5 | — |
| 2 | Tid | Le decisioni nate dal giro 0, Q-S-13 … Q-S-20 | §5 | — |
| 3 | sessione DB | Giro 1: i difetti verificati che non chiedono decisioni | §4.2, fase 4 | il via |
| 4 | sessione DB / Tid | Giri 2 …: ritiri, building block, difetti con decisione (l'ordine lo dà Tid) | §4.3 … §4.5, fase 5 | 1, 2 |
| 5 | sessione DB | Il giro dei metadati: COMMENT e il presidio `test-comment-al-presente` esteso a `script` | §3.5, fase 6 | — |

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-20. **A chi:** Tid e team DB.
> **Origine:** richiesta di Tid, 2026-12-20: rivedere lo schema `script` come le revisioni di `maintenance`, `ui`,
> `anagrafiche`, `pagamenti` (in `work-done/2026/`): la doc fuori standard o mancante, la doc rimasta indietro rispetto
> al codice, le funzioni che non fanno ciò che la doc promette; per `script` in più i duplicati e i candidati building
> block (regola del 2, `.codex/AGENTS.md`).
> **Brief vicini verificati:**
> [brief-db-email-documenti-stampati](brief-db-email-documenti-stampati.md) ha creato in `script` il BB
> `fn_sorgente_documento_richiesto` e le funzioni della controparte e delle altre parti (EH-12, chiuso: storia §4.1); il
> suo lato DB è committato. [brief-db-reseller](brief-db-reseller.md) e
> [brief-db-acquisti-allineamento-tabelle](brief-db-acquisti-allineamento-tabelle.md) nominano funzioni di `script`
> senza cambiarle. Il [registro dei residui](registro-residui-aperti.md) ha la voce «i COMMENT con la marca «rev» di
> sei `fn_scope_ef_whitelist_via_*`»: entra qui (B-15 la corregge: sono 32 adattatori più 7 oggetti) e alla chiusura si
> toglie dal registro.
> **Guide verificate:** `scripts/guide_coinvolte.py` su tutti i 480 oggetti dà 42 guide e 23 note di dominio. Le guide
> indietro sono aggiornate nel giro 0 (storia §3.6, §8); restano le parti **contraddette** dal codice, che aspettano
> una decisione (§3.6).

⚠️ Il DDL e il corpo di ogni oggetto si prendono dal catalogo o dalla doc auto-generata, non dagli YAML. Gli id delle
scoperte (`A1-n`, `B-n`…) rimandano all'allegato
[brief-db-revisione-script-censimento](brief-db-revisione-script-censimento.md), dove stanno fatto, citazione e
proposta. Le pagine `manual/` descrivono i difetti aperti in «⚠️ Che cosa oggi non copre»: il giro che ne corregge uno
toglie anche quella riga.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data. Le fasi 1-3 chiuse sono nell'archivio.

* [x] **Fasi 1-3** — censimento, decisioni Q-S-1 … Q-S-5, Q-S-7 … Q-S-10, Q-S-12 ed EH-12, giro 0 della
  documentazione su tutte le aree, doc auto-generata rigenerata (2026-12-20, [storia](../work-done/2026/brief-db-revisione-script-storia.md))
* **Fase 2-bis — Le decisioni aperte** (§5)
  * [ ] Q-S-6 e Q-S-11
  * [ ] Q-S-13 … Q-S-20, nate dal giro 0
* **Fase 4 — Giro 1, i difetti verificati senza decisione** (§4.2)
  * [ ] Scritti, provati sullo scratch, applicati da Tid, doc rigenerata
* **Fase 5 — I giri con decisione** (§4.3, §4.4, §4.5), uno per tema, l'ordine di Tid
  * [ ] Ritiro degli oggetti morti
  * [ ] Building block e sedi uniche
  * [ ] Difetti con decisione di modello
* **Fase 6 — Il giro dei metadati** (§3.5)
  * [ ] COMMENT al presente (l'elenco raccolto nel giro 0 è nella storia, §9); `script` nel presidio
    `dbops/test-comment-al-presente-v1`
  * [ ] Le guide con nomi di brief o fotografie datate segnalate dal giro 0 (§8.2)
* **Fase 7 — Chiusura**
  * [ ] Suite pgTAP intera, archiviazione in `work-done/`, residui nel registro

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

Tutti nell'allegato, con la citazione. Qui quelli che cambiano un comportamento visibile o una garanzia.

| Id | Oggetto | Il fatto | Stato |
| --- | --- | --- | --- |
| F-1 | `fn_search_stradario`, `fn_search_stradario_generale` | il termine si confronta grezzo con `indirizzo_normalizzato`: una via con apostrofo o accento non si trova | verificato ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)) |
| A1-1 | `fn_get_uo_id_for_user` | la veste si giudica da `attivo`, non da `fn_veste_utilizzabile`: una veste scaduta dà ancora il reparto, che entra nelle policy di `email_outbox` ed `email_log` | verificato ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)) |
| A1-2 | `fn_check_azione_processo` | per il super admin, `true` anche su un codename fuori catalogo; la doc dice «negata» | verificato dall'agente |
| A2-1 | `fn_get_setup_status` | conta i super admin globali fra gli operatori «non assegnati»; il presidio gemello li esclude | verificato dall'agente |
| A2-2 | `fn_riattiva_utente_tecnico` | non ricontrolla che il processo sia eleggibile; senza veste o legame risponde successo senza fare niente | verificato dall'agente |
| B-1 | `trgfn_guard_emittente_scope` | con una colonna sbagliata in `TG_ARGV[1]` lascia passare tutto in silenzio; il gemello rifiuta il montaggio | verificato ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)): i 36 montaggi di oggi sono giusti, è una **fragilità** |
| C1-1 | `trgfn_doc_guard_emittente_ba` | sulla bolla il messaggio dice «DDT_VENDITA 123», codice al posto dell'etichetta | verificato dall'agente |
| C2-1 | `fn_check_preventivo_annullabile` | motivi senza `valori`: il messaggio esce con `%s` letterale | verificato sui corpi |
| C2-2 | `fn_check_ddt_emittibile` | il punto 5 non filtra `dr.attivo`: un componente senza prezzo di una riga spenta blocca la bolla | verificato ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)) |
| D-1, D-21 | `script.trgfn_componenti_guard_pending` | a denylist; mancano `listino_versione_id`, `listino_riga_id`, `prezzo_resolver_context`: in attesa di prezzo la provenienza si cambia | verificato dall'agente; le copie in §3.3 |
| D-3 | `fn_check_riga_erogazione` | motivi senza `reason_key`, che `fn_check_articolo_riga` e `fn_check_righe_documento` promettono | verificato dall'agente |
| G-1 | `fn_get_snapshot_as_of`, `fn_get_record_id_as_of` | non filtrano `origine_schema`: sulle shadow condivise fra `acquisti` e `vendite` danno la versione dell'altra madre (oggi senza lettori di produzione) | verificato dall'agente |
| G-3, G-4 | `trgfn_config_sistema_codici_sync_gen_codice`, `fn_generate_codice` | `DROP TRIGGER` a mano su una tabella che non esiste più; due generatori sulla stessa tabella si sovrascrivono; `lpad` tronca oltre le cifre previste e i codici si ripetono | verificato dall'agente |
| G-5 | `fn_get_parameter_full` | i due valori di `E_ERRORE_PARAMETRI_TABELLA` in ordine invertito | verificato dall'agente |
| G-6 | `fn_job_run_end` | con un id inesistente non dà errore e non rilascia il lucchetto | verificato ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)) |
| EH-1 | `fn_check_annullo_movimento_titolo_iva` | `E_TITOLO_IVA_ANNULLO_INCOERENTE` usato come guard sui parametri: un codice, due cause | verificato dall'agente |

I sospetti (D-2 cambio d'articolo, D-4/D-5 componenti, F-5 subentro, C2-15…17, A2-4, gli altri) sono nell'allegato:
si verificano col pgTAP che li costruisce, nel giro che li tocca.

### 3.2 La doc che dice il falso

Corretta nel giro 0 (2026-12-20, [storia](../work-done/2026/brief-db-revisione-script-storia.md) §3.2 e §8).

### 3.3 Duplicati e candidati building block

Regola del 2, giudicata sul significato. Le coppie solo testualmente simili sono scartate nei rapporti, con il motivo.

**Copie della stessa regola** (si ritirano nel giro dell'estrazione):

| Id | La regola | Dove sta | Proposta |
| --- | --- | --- | --- |
| D-21 | il prezzo in attesa blocca il componente | `script.trgfn_componenti_guard_pending` (contratti, eccezioni d'offerta) e tre copie in `vendite` (preventivi, ordini, DDT) | una sede, sul modello a allowlist di `trgfn_righe_guard_pending` |
| A1 | la catena d'area | `fn_resolve_livello_area` e ricopiata in `fn_get_user_permissions_map` | un BB `fn_get_permessi_effettivi_aree`, gemello di azioni e oggetti |
| A1 | «il livello arriva al minimo» | `fn_area_consente_azione` e inline nei due guard di livello | una sede |
| A2-9 | quale veste si guarda | tre ordinamenti diversi (`fn_veste_di_riferimento`, `fn_get_auth_user_id_for_risorsa_umana`, `fn_denominazione_della_credenziale`) | una regola |
| A2-7 | la veste e l'identità di sessione | 366 letture inline nelle policy, 7 funzioni con due significati della GUC assente; la sede dichiarata la usa una sola funzione | Q-S-2 |
| A2-1 | gli operatori senza azienda | `fn_get_setup_status` e `dbops.vw_operatori_senza_emittente` | Q-S-3 |
| B-13 | `check(u, resolve(modo, id))` | 32 adattatori `via_*`, e inline in più di 17 verbi | Q-S-1 |
| C1-B1 | l'ossatura della capability | 8 `fn_available_actions_*` di vendita, già divergenti su `can_change_state`, `reason`/`reasons`, il motivo «senza righe» | Q-S-4 |
| C1 | lo stato della testata | `fn_get_stato_testata_documento` ricopia la mappa di `fn_doc_stato_modello` per 7 testate | leggerla dal modello |
| C2-8 | i motivi del lotto | `fn_check_lotto_annullabile` e `_riportabile_a_draft`: quattro motivi su cinque copiati | in `fn_check_lotto_fatture_pre_fiscali` |
| C2-9 | sollevare il primo motivo | a mano in 5 consumatori, accanto a `fn_raise_primo_motivo_se_presente` | il BB esistente |
| C2-10 | rietichettare i motivi di una check primitiva | 10 copie | un BB |
| C2-11 | «validità finita» | inline in 4 corpi, accanto a `fn_validita_finita` | il BB esistente |
| EH-12 | il preambolo della «parte del documento» | `fn_get_sorgente_emittente_sr_id` e le due funzioni nuove del giro della mail | chiuso nel giro della mail (storia §4.1) |
| EH-13 | righe e FK delle sorgenti | `fn_get_testata_id_di_riga` scrive a mano ciò che `config.sorgenti` dichiara | Q-S-8 |
| F-12, F-7 | quale indirizzo di tipo X | `fn_get_indirizzo` (col fallback fra tipi) e `fn_resolve_indirizzo_documento` (senza) | Q-S-6 |
| F-13 | lo snapshot dell'indirizzo | due gemelle `fn_snapshot_indirizzo*` | una sede |
| F-14 | il «proposto da parametro» | tre copie fra `script` e `anagrafiche` | Q-S-10 |
| F-19 | il contatto predefinito | la stessa query in tre punti | una sede |
| G | il messaggio nella lingua di sessione | `fn_get_messaggio`, `fn_log_and_raise_error` (che lo legge due volte), `fn_log_error_only` | una sede |
| G | il giorno operativo | `vendite.fn_sync_contabili_fondo_fattura` ricopia `fn_giorno_operativo` | il BB esistente |

**Famiglie che non sono copie** (scelte volute, dette nei rapporti): i nomi-porta `fn_stato_*_id` sopra
`fn_stato_per_colonna_id`; le tre capability di magazzino; i guard di riga `erogazione_obbligatoria`,
`periodicita_canone`, `quantita_per_fonte` (ognuno con regola, codice e CHECK suoi); la famiglia CF e P.IVA (nessuna
copia dell'algoritmo).

### 3.4 Gli oggetti morti

Ricalcolati dalla sessione che coordina ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)): nessuna dipendenza in `pg_depend`, nessun corpo che li nomini fuori dai
commenti, nessun trigger, nessun file del backend fuori dai test, nessun CSV del seed. Restano i pgTAP che li provano.

* 19 adattatori `fn_scope_ef_whitelist_via_*`: `asset`, `attivita_fatturabile`, `commessa_attivita`, `contratto_riga`,
  `ddt_riga`, `documento_generato`, `evento_asset`, `fattura_sdi`, `flusso`, `inventario`, `listino`, `movimento`,
  `offerta_eccezione`, `ordine_riga`, `pratica`, `preventivo_riga`, `reso_riga`, `rettifica`, `trasferimento`;
* `fn_log` (due overload), `fn_get_record_id_as_of`, `fn_get_snapshot_as_of` (G-1), `fn_get_vie_discendenti`,
  `fn_get_stradario`, `fn_resolve_codice_postale`, `fn_get_indirizzi_by_soggetto`, `fn_get_override_scaduti`,
  `fn_get_conto_bancario_predefinito` (che una guida prescrive), `fn_subentro_cliente`;
* le viste `vw_ita_province_regioni` e `vw_stati_estesi`.

⚠️ `fn_subentro_cliente` e `fn_get_conto_bancario_predefinito` sono verbi di un dominio, non resti: «nessun chiamante»
può voler dire «il consumatore non è ancora costruito». Per loro la domanda è diversa (Q-S-9). Il nome `log` che il primo
censimento dava come usato era un falso positivo (G-26). Vivi solo nei pgTAP perché il registro che dovrebbe guidarli
non lo legge nessuno: `fn_scope_ef_whitelist`, `fn_scope_ba_ownership`, `fn_scope_fornitore_ownership` (B-11, Q-S-1).

### 3.5 I metadati

COMMENT delle 468 firme al 2026-12-20: 107 con «rev» o «latest review», 174 che citano un brief, 89 con un id di
changeSet, 152 con una data, 3 vuoti. Diversi elencano chiamanti che non chiamano più o che non esistono (A2-5, C1,
EH). Lo schema `script` non è nell'elenco del presidio `dbops/test-comment-al-presente-v1`: entra lì nel giro dei
metadati, così il difetto non rientra.

### 3.6 Le guide

Le guide indietro sono aggiornate nel giro 0 ([storia](../work-done/2026/brief-db-revisione-script-storia.md) §3.6 e §8). Restano le parti contraddette dal codice,
che aspettano la decisione:

| Guida | Che cosa | Decisione |
| --- | --- | --- |
| `gestione-degli-indirizzi` r. 155–159, 196, 198, 806 (al 2026-12-20) | dicono che processi e documenti scelgono l'indirizzo con la catena fra tipi o con `fn_get_indirizzo`; il codice dei documenti non lo fa | Q-S-6 |
| `distinta-dei-kit` §5 | il componente si giudica solo quando il legame nasce o cambia | Q-S-11 |
| `contratto-guc-app` §6 | la sede della veste di sessione | Q-S-2 (la misura) |
| `emittenti-fiscali` | il banner di setup; che cosa fa la riga di un super admin (B-3) | Q-S-3 |
| `contratto-guc-app` §5.1 | usa ancora `fn_scope_ef_whitelist` e `fn_scope_ba_ownership` come esempi | cadono con Q-S-1 |

## 4. I lavori proposti

EH-12 è chiuso nel giro della mail ([storia](../work-done/2026/brief-db-revisione-script-storia.md) §4.1).

### 4.2 Giro 1: difetti verificati che non chiedono decisioni

F-1, A1-1, C1-1, C2-1, C2-2, D-3 (con la richiesta i18n al FE, se servono chiavi nuove), G-5, G-6, EH-1, G-3/G-4
(la parte del `DROP TRIGGER` ritirato e del troncamento; la forma dei nomi è Q-S-12), B-1 (il controllo del montaggio,
come il gemello). Ognuno col pgTAP che costruisce il caso.

### 4.3 Ritiri

I morti del §3.4, dopo Q-S-1 (gli adattatori) e Q-S-9 (i verbi di dominio senza consumatore). Ogni ritiro toglie
anche i pgTAP che li provano, la pagina `manual/` e le righe delle guide che li prescrivono.

### 4.4 Building block e sedi uniche

Le righe del §3.3, nell'ordine di Tid. Quelli che cambiano un contratto letto dal backend (C1-B1, la capability;
A2-7, la veste di sessione) chiedono una richiesta al team BE/FE e sono di fatto cantieri a sé.

### 4.5 Difetti con decisione di modello

Le domande del §5 e quelle di dettaglio nei rapporti (sezione «Domande per Tid» di ogni area).

## 5. Le decisioni per Tid

Le domande di modello, raccolte dai nove rapporti. Quelle di dettaglio stanno nei rapporti e si decidono quando il giro
tocca il loro oggetto.

**Decise da Tid il 2026-12-20:** accolte le proposte di tutte, tranne Q-S-6 e Q-S-11, che restano aperte («le decido
dopo»). Per Q-S-2 la decisione è la proposta stessa: la sede della veste di sessione non si sceglie senza la misura del
costo nelle policy; le 7 funzioni che leggono le GUC con due significati opposti si allineano comunque. Le decisioni
non sono il via ai giri: lo dà Tid giro per giro.

| # | Domanda | Da | Proposta della sessione DB | Esito |
| --- | --- | --- | --- | --- |
| Q-S-1 | Adattatori `via_*`: composizione inline, un BB unico `fn_scope_ef_via(u, modo, id)` o i nomi parlanti? E il registro `config.scope_policy` / `identita_scope_bindings`, che nessuno legge: si ritira con le sue tre funzioni? | B-11, B-13 | un BB unico al posto dei 32 adattatori e dei 17 inline; il registro si ritira | ✅ accolta (2026-12-20) |
| Q-S-2 | La veste di sessione ha una sede unica, come `fn_utente_di_sessione` per l'utente, o la lettura inline resta lecita nelle policy? | A2-7 | da analizzare col costo delle policy (il brief del test di ruolo mostra che la forma nelle policy conta): non si decide senza quella misura | ✅ accolta (2026-12-20) |
| Q-S-3 | Banner di setup e presidio degli operatori senza azienda: una regola sola? Con o senza super admin e tecnici? | A2-1 | una regola, senza super admin e tecnici, con `fn_veste_utilizzabile` | ✅ accolta (2026-12-20) |
| Q-S-4 | Le 8 capability di vendita su un BB comune, con un contratto unico per `can_change_state`, `reason`/`reasons`, motivo «senza righe»? | C1-B1 | sì, come cantiere a sé con il team BE/FE; qui solo la doc che descrive le divergenze | ✅ accolta (2026-12-20) |
| Q-S-5 | La colonna dell'emittente si dichiara nel catalogo come quella della controparte? (Il preambolo comune è fatto: storia §4.1) | EH-12 | sì, un `emittente_selector` nel catalogo | ✅ accolta (2026-12-20) |
| Q-S-6 | Una catena di indirizzi o due: il fallback fra tipi vale anche per l'indirizzo congelato su fatture e DDT? Dal giro 0: le catene fra tipi sono tre (le due matrici di `fn_get_indirizzo` e il ripiego dello slot dei documenti, `tipi_indirizzi_allowed.ripiego_tipo_indirizzo_id`), e `fn_get_indirizzo` non dice da quale livello viene la riga (al livello del soggetto l'id è di `indirizzi_soggetti`; oggi latente) | F-7, F-12 | da decidere sul modello del documento: la sessione non ha una proposta | ⏳ aperta |
| Q-S-7 | Super admin e azione fuori catalogo: il bypass vale anche per un codename che non esiste? | A1-2 | no: un codename fuori catalogo è un errore anche per il super admin | ✅ accolta (2026-12-20) |
| Q-S-8 | `fn_get_testata_id_di_riga` legge righe e FK da `config.sorgenti` o resta un elenco a mano? | EH-13 | dal catalogo | ✅ accolta (2026-12-20) |
| Q-S-9 | I verbi senza consumatore (`fn_subentro_cliente`, `fn_get_conto_bancario_predefinito`) e le due `*_as_of`: restano in attesa del loro cantiere, o si ritirano con le guide che li prescrivono? | EH-11, G-1 | `*_as_of`: si correggono (filtro `origine_schema`), la guida dello storico le raccomanda; gli altri due restano, e la guida dice che aspettano il consumatore | ✅ accolta (2026-12-20) |
| Q-S-10 | Il BB «proposto da parametro», guidato da `config.parameter_fk_surrogate`? | F-14 | sì, coi nomi parlanti come involucri | ✅ accolta (2026-12-20) |
| Q-S-11 | Componente di documento e distinta: si giudica solo quando il legame nasce o cambia (come dice la guida dei kit) o a ogni modifica? E le altre domande delle righe (cambio d'articolo, componenti sotto ADESIONE/ESCLUSIONE, kit a quantità a valle, resi senza guard d'ammissione) | D-2, D-4, D-5, D-6 | da decidere insieme, è un tema delle righe | ⏳ aperta |
| Q-S-12 | `config.sistema_codici`: un generatore per tabella o la colonna nei nomi generati? E quando le cifre non bastano: errore o allargamento? | G-3, G-4 | un generatore per tabella (UNIQUE); errore quando le cifre non bastano | ✅ accolta (2026-12-20) |

**Nate dal giro 0** (2026-12-20; il fatto, verificato sul catalogo, è nella [storia, §8](../work-done/2026/brief-db-revisione-script-storia.md)):

| # | Domanda | Da | Proposta della sessione DB | Esito |
| --- | --- | --- | --- | --- |
| Q-S-13 | Il cambio password obbligato non lo accende nessuno: il BE lo mette solo a falso, `anagrafiche.fn_conferma_reset_password` lo spegne. Il modello lo vuole acceso all'invito, o a una password data dall'amministratore? | A2 | da decidere sul modello degli accessi | ⏳ aperta |
| Q-S-14 | Un componente obbligatorio non si spegne ma, in bozza, si cancella: `trgfn_componenti_guard_obbligatorio` è montato solo per `UPDATE`. Ammesso dal modello o buco? | D | il guard anche sulla cancellazione: un componente obbligatorio non si toglie in nessun modo | ⏳ aperta |
| Q-S-15 | `trgfn_sync_stato_iso2`: la copia di `stato_iso2` in `forme_giuridiche` e `tipi_soggetto_dettaglio` non segue un cambio di `config.stati.codice_iso2`. Si propaga, o la copia si ritira? | F | prima capire chi legge la copia (un vincolo?); senza un lettore che la richieda, si ritira | ⏳ aperta |
| Q-S-16 | Q-S-9 vale anche per `fn_disdetta_cliente`, verbo del modello senza chiamante? | F | sì, come il subentro: resta e aspetta il consumatore (le pagine oggi dicono così) | ⏳ aperta |
| Q-S-17 | `fn_log_error_only` compone la frase coi valori e la scarta: nel registro restano codice e contesto. Il registro deve conservare la frase o i valori? | G | da decidere col modello del registro errori | ⏳ aperta |
| Q-S-18 | L'esecuzione delle trigger function DEFINER concessa all'app (`trgfn_seed_primo_impianto`, G-8, e gli altri, non censiti; `trgfn_padri_esistenti` è INVOKER ma eseguibile dall'app): si toglie, col controllo del proprietario come nello storico? E `fn_log_error_only`, DEFINER di `postgres` eseguibile da PUBLIC (che è la regola dello schema)? | G | prima il censimento delle trigger function DEFINER eseguibili dall'app; poi si toglie | ⏳ aperta |
| Q-S-19 | G-31: la copia del giorno operativo in `vendite.fn_sync_contabili_fondo_fattura` si allinea nel giro 1, o aspetta un presidio che cerchi le copie? | G | nel giro 1, sul BB `fn_giorno_operativo` (regola del 2) | ⏳ aperta |
| Q-S-20 | G-10: `fn_get_vie_discendenti` non resiste a un ciclo nelle trasformazioni, ed è morta: si ritira invece di correggerla? | G | sì, coi ritiri del §4.3 | ⏳ aperta |

## 7. Ricadute su BE e FE

Nessuna nel giro 0. Le note per i giri dopo:

* D-3: i motivi di `fn_check_riga_erogazione` con `reason_key`: chiavi i18n nuove, se non ci sono già (C2 ha verificato
  che le 104 `reason_key` emesse oggi ci sono tutte);
* Q-S-4 e Q-S-2 cambiano contratti letti dal backend: se decisi, la richiesta al team BE/FE si scrive col percorso intero;
* B-12, nell'allegato: il filtro del backend sopra la RLS dei billing account ha il NULL capovolto rispetto al DB. È una
  segnalazione per il team BE/FE, da girare con la richiesta del giro che tocca il perimetro.
* dal giro 0, area C2 (da girare con la prossima richiesta al team BE/FE): in `it.json` la frase di
  `righe_rettificate` sembra rovesciata; un commento stantio in `resi_service.py` (riga 786 al 2026-12-20).

## 8. Ciò che il giro 0 ha lasciato aperto

Il racconto delle aree è nella [storia](../work-done/2026/brief-db-revisione-script-storia.md), §8. Qui solo ciò che chiede ancora lavoro.

### 8.1 Difetti nuovi, trovati scrivendo (si verificano col pgTAP nel giro che li tocca)

* `fn_resolve_livello_area` dà `TUTTO` al super admin anche su un'area che il catalogo non ha: stesso tema di Q-S-7,
  stesso giro.
* `fn_check_azione_processo` risponde anche per un'azione spenta: `fn_get_permessi_effettivi_azioni` non guarda
  `attivo`.
* `fn_guard_soggetto_ruolo`: oltre a `E_COD_INT_RUOLO`, anche `E_SOGGETTI_RUOLI` riceve un segnaposto sbagliato.
* `fn_check_listino_cambiabile`: motivi senza `reason_key`, come D-3; va nello stesso giro.
* La ricerca (`fn_search_soggetti_universale`, `fn_search_stradario`): `%` e `_` del termine fanno da jolly; va con F-1.
* D-21, più largo del censimento: **nessuna** delle quattro copie del guard del prezzo in attesa blocca
  `listino_versione_id`, `listino_riga_id` e `prezzo_resolver_context`.

### 8.2 Guide: residui di forma, per il giro dei metadati

* `gestione-commesse`: due nomi di brief (righe 85 e 847 al 2026-12-20).
* `modello-documento-di-vendita`: §10 (una fotografia datata), §12 (link ai brief).
* `processi-automatici-classe-e-identita`: riga 229, un brief citato per percorso.
* Nessuna guida descrive la grammatica della segment key: oggi sta solo nella pagina di `fn_segment_key`. Si scrive
  nella guida delle commesse o in `sorgente-polimorfa` quando serve a un lettore.

### 8.3 Presidi deboli

* Il caso 25 del pgTAP del prezzo in attesa sui contratti si salta quando manca un componente in attesa: può essere
  verde senza provare niente.
* Il test di F-3 fissa il testo grezzo del RAISE.
* Senza un pgTAP proprio: `fn_sorgente_provenienza`, `fn_segment_key`, `fn_get_catasto_source_by_istanza` e diverse
  funzioni dell'area F (elenco nella storia, §8.8).
* Il seed di `config.scope_policy`, riga `EF_WHITELIST`, dice «whitelist vuota = accesso globale», falso (si ritira col
  registro, Q-S-1).
