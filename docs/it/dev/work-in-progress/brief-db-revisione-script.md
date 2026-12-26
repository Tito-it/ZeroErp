# Brief DB — Revisione dello schema `script`: la documentazione, il codice contro la doc, i duplicati e i building block

## ⏭️ Chi riparte — aggiornato al 2026-12-26, alla chiusura di Q-S-17

**Riparte: la sessione DB**, col giro dei metadati (fase 6), e il **team BE/FE** con la consultazione degli errori (§7), non
bloccante. Q-S-17 con G-30 è chiuso lato DB: `20261226-79 … -84` e un CSV, applicati il 2026-12-26 (§5.8). I giri di Q-S-1,
Q-S-2, Q-S-6, Q-S-11, Q-S-13 e Q-S-18 sono chiusi e nell'archivio.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Q-S-17 con G-30: scritto e provato, `20261226-79 … -84` (2026-12-26) | §5.8 | — |
| 2 | ✅ sessione DB, Tid | `/verifica-db`, apply, pgTAP verdi, doc rigenerata, commit (2026-12-26) | §5.8 | — |
| 3 | team BE/FE | La consultazione degli errori mostra la frase composta e i valori | §7 | —, non blocca |
| 4 | sessione DB | Il giro dei metadati: i COMMENT e il presidio `test-comment-al-presente` esteso a `script` | §3.5, fase 6 | — |
| 5 | Tid | Le due domande nate da Q-S-11 e le domande di dettaglio, che nessun giro rimasto tocca | §5.6, §4.5 | —, non bloccano |
| 6 | sessione DB, poi Tid | Chiusura: suite intera, brief nuovo per il debito, archiviazione | fase 7 | 4, 5 |

**Decisioni aperte di Tid:** le due di Q-S-11 (§5.6); le domande di dettaglio (§4.5).
**Da committare:** niente (2026-12-26).

I giri chiusi sono nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), in tre spostamenti:
2026-12-22, 2026-12-24 e 2026-12-26, con la numerazione di questo documento.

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
> indietro sono aggiornate nel giro 0 (storia §3.6, §8); le parti **contraddette** dal codice sono state
> riallineate nei giri che hanno costruito la loro decisione (§3.6). Le guide verificate dei giri chiusi (1a, 1b, D-3 e ritiri, D-21, Q-S-23, il super admin fuori
> catalogo, il codice di invocazione dell'annullo) sono nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md),
> §«Spostato dal documento vivo il 2026-12-22»; quelle dei giri chiusi dopo, nel §4.4 e nei §5.2 e §5.3 di quello del
> 2026-12-24. Quelle di Q-S-1 (passo 3), Q-S-2, Q-S-11 e Q-S-6 stanno nei §5.4 … §5.7 di quello del
> 2026-12-26; quelle di Q-S-17 nel §5.8 di questo documento.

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
    `target_table`)
  * [x] Q-S-1 con B-12, Q-S-18, Q-S-2, Q-S-11, Q-S-6 e Q-S-13: chiusi fra il 2026-12-23 e il 2026-12-25. Le spunte,
    passo per passo, sono nell'archivio, §0 degli spostamenti del 2026-12-24 e del 2026-12-26
  * [x] Q-S-17, il registro degli errori conserva i valori, con G-30 (§5.8)
    * [x] Riletto il codice di oggi, censiti scrittori e lettori, in sola lettura; scelte D-VR-1 … D-VR-3 per Tid
      (2026-12-26)
    * [x] Le scelte di Tid: D-VR-1 … D-VR-3 accolte come proposte (2026-12-26)
    * [x] Il via, dal `-79` (Tid, 2026-12-26)
    * [x] Scritto e provato, ritorno e canale vero compresi: `20261226-79 … -84`, pgTAP, pagine e guida (2026-12-26)
    * [x] `/verifica-db` in una sessione nuova (2026-12-26)
    * [x] Apply e pgTAP verdi (Tid), doc autogenerata, commit (2026-12-26)
    * [x] La richiesta al team BE/FE, scritta nel §7 (2026-12-26)
* **Fase 6 — Il giro dei metadati** (§3.5), dopo i ritiri della fase 5
  * [ ] COMMENT al presente (l'elenco raccolto nel giro 0 è nell'archivio, §9), tolti gli oggetti che i giri 1 … 5
    hanno ricreato o ritirato
  * [ ] `script` nel presidio `dbops/test-comment-al-presente-v1`, per ultimo: prima sarebbe rosso
  * [ ] Le guide con nomi di brief o fotografie datate segnalate dal giro 0 (§8.2)
* **Fase 7 — Chiusura**
  * [ ] Suite pgTAP intera, archiviazione in `work-done/`
  * [ ] Il debito che resta va in un brief nuovo «aperto, non iniziato», con un rimando breve nel registro: Q-S-4 (le
    capability di vendita, da scrivere) e ciò che Tid non decide prima fra le domande dei §4.5 e §5.6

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
della testata, C2-8 … C2-11, EH-13, F-13, F-14, F-19) in §«Spostato dal documento vivo il 2026-12-24»; A2-7, B-13 e
F-12 (Q-S-2, Q-S-1, Q-S-6) in quello del 2026-12-26:

| Id | La regola | Dove sta | Proposta |
| --- | --- | --- | --- |
| C1-B1 | l'ossatura della capability | 8 `fn_available_actions_*` di vendita, già divergenti su `can_change_state`, `reason`/`reasons`, il motivo «senza righe» | Q-S-4 |
| G-30 | il messaggio nella lingua di sessione | `fn_get_messaggio`, `fn_log_and_raise_error` (che lo legge due volte), `fn_log_error_only` | ✅ una sede, `script.fn_messaggio_errore_riga` (§5.8) |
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
censimento dava come usato era un falso positivo (G-26). Le tre funzioni del registro delle regole di scope,
vive solo nei pgTAP (B-11), sono ritirate col passo 3 di Q-S-1 (2026-12-24).

### 3.5 I metadati

COMMENT delle 468 firme al 2026-12-20: 107 con «rev» o «latest review», 174 che citano un brief, 89 con un id di
changeSet, 152 con una data, 3 vuoti. Diversi elencano chiamanti che non chiamano più o che non esistono (A2-5, C1,
EH). Lo schema `script` non è nell'elenco del presidio `dbops/test-comment-al-presente-v1`: entra lì nel giro dei
metadati, così il difetto non rientra.

### 3.6 Le guide

✅ Le guide indietro sono aggiornate nel giro 0 ([storia](../work-done/2026/brief-db-revisione-script-storia.md) §3.6 e
§8); le parti contraddette dal codice sono riallineate nei giri di Q-S-1, Q-S-2, Q-S-6 e Q-S-11. La tabella è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §«Spostato dal documento vivo il 2026-12-26», §3.6.

## 4. I lavori proposti

EH-12 è chiuso nel giro della mail ([storia](../work-done/2026/brief-db-revisione-script-storia.md) §4.1).

### 4.2 Giro 1: i difetti verificati

✅ Chiuso: 1a applicato il 2026-12-20, notte, 1b il 2026-12-21, D-3 il 2026-12-21. Il piano, l'esito voce per voce,
le scelte della sessione e le verifiche sono nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md),
§4.2, con la stessa numerazione: i changeSet e i pgTAP che citano «§4.2» la trovano lì.

### 4.3 Ritiri

✅ Chiusi: il primo elenco del §3.4 il 2026-12-21, gli adattatori, le funzioni e le due tabelle del registro col giro
di Q-S-1 (2026-12-23 e 2026-12-24). Il secondo elenco del §3.4 non si ritira. Il testo è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §«Spostato dal documento vivo il 2026-12-26», §4.3.

### 4.4 Building block e sedi uniche

✅ Chiusi tutti i giri, tranne due voci. Il testo è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §«Spostato dal documento vivo il 2026-12-26», §4.4; changeSet, pgTAP e pagine che citano «§4.4»
trovano i quattro giri del 2026-12-22 e 2026-12-23 in quello del 2026-12-24.

* **G-30**, il messaggio nella lingua di sessione: ✅ chiuso con Q-S-17 (D-SP-4; §5.8, 2026-12-26).
* **C1-B1 e C1-2, le capability di vendita** (Q-S-4): cantiere a sé con il team BE/FE. Cambia un contratto letto dal
  backend: va in un brief nuovo alla chiusura, col percorso intero.

### 4.5 Difetti con decisione di modello

Delle decisioni del §5 resta da costruire Q-S-4 (§4.4), in un brief suo.

**Le domande di dettaglio dei rapporti.** Si dovevano decidere quando un giro toccava il loro oggetto. I giri rimasti
(Q-S-17 e i metadati) non ne toccano nessuno: o Tid le decide, o vanno nel brief del debito alla chiusura. Il
2026-12-26 è riletta, sulla doc autogenerata, la sola funzione o tabella che ogni riga nomina: è ancora come descritta. Il
resto viene dai rapporti del 2026-12-20 e si riverifica prima di decidere.

| Id | La domanda | Stato |
| --- | --- | --- |
| B-3 | un super admin con un'azienda assegnata: il drawer dice «SINGLE», il perimetro resta «tutte» | aperta |
| C1-3 | la capability del lotto sceglie i motivi dal nome dell'azione, e offre la ristampa solo in `DEFINITIVA`, benché anche `INVIATA` e `REGISTRATA` congelino il fiscale | aperta |
| C1-4 | la capability della commessa riconosce la chiusura dal letterale `'CHIUSA'`: il vocabolario non ha una colonna per dirlo | aperta |
| F-4 | il controllo dei duplicati d'indirizzo, senza CAP, guarda una via sola della coppia via e comune | aperta |
| area D, 6 | sui resi il guard dell'articolo ammesso non è montato: voluto (il reso eredita dalla bolla) o un buco? | aperta |
| A1-1 | il building block del rapporto di lavoro in corso (§3.3) | aperta |
| B-2 | la convenzione del perimetro vuoto in `fn_check_ba_visible_for_emittenti` | ✅ decaduta: la funzione è ritirata (B-12) |

C1-1 (§3.3) aspetta il modello di `target_table`.

### 4.6 La mappa: ogni scoperta verificata ha un giro

✅ Ogni scoperta verificata è chiusa, tranne le domande del §4.5. La mappa è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §«Spostato dal documento vivo il 2026-12-26», §4.6.

## 5. Le decisioni per Tid

✅ Le domande Q-S-1 … Q-S-23 sono tutte decise (2026-12-20 … 2026-12-22): domanda, proposta ed esito di ciascuna sono
nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §5. Restano da costruire:

| # | Che cosa si costruisce | Giro |
| --- | --- | --- |
| Q-S-17 | il registro degli errori conserva i **valori**, non la frase: la frase si ricompone alla lettura, nella lingua di chi legge e col testo di catalogo del momento | ✅ §5.8, 2026-12-26 |
| Q-S-4 | le 8 capability di vendita su un BB comune: cantiere a sé con il team BE/FE, in un brief nuovo alla chiusura | §4.4 |

Restano senza giro, per decisione: Q-S-9 e Q-S-16 (i verbi senza consumatore restano, §3.4).

### 5.1 … 5.3 Q-S-18 e il passo 1 di Q-S-1: chiusi

✅ Il censimento per Q-S-18 (§5.1), il giro di Q-S-18 (§5.2: D-TF-1, D-TF-2, `20261223-76`) e, di Q-S-1, il
censimento alla ripresa, le scelte D-PE-1 … D-PE-5 e il passo 1 con la verifica critica e l'apply (§5.3:
`20261223-77` … `-86`) sono nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §«Spostato dal documento vivo il 2026-12-24», con la stessa numerazione: changeSet, pgTAP e
pagine che citano «§5.2» e «§5.3» li trovano lì.

### 5.4, 5.5, 5.7 Q-S-1 passo 3 con B-12, Q-S-2 e Q-S-6: chiusi

✅ Il passo 3 di Q-S-1 col ritiro di B-12 (§5.4: D-P3-1 … D-P3-4, `20261224-15` … `-21`), la sede della veste e
dell'identità di sessione (§5.5: D-VS-1 … D-VS-5, `20261224-22` … `-42`) e la catena unica dell'indirizzo (§5.7: D-IN-1
… D-IN-4, `20261224-55` … `-63`) sono nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §«Spostato dal documento vivo il 2026-12-26», con la stessa numerazione: changeSet, pgTAP e pagine che citano
quei paragrafi li trovano lì.

### 5.6 Q-S-11: chiusa, con due domande aperte

✅ Il giro (D-6, D-2, D-4: `20261224-47` … `-54`; D-5 decaduta) è nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §«Spostato dal documento vivo il 2026-12-26», §5.6. Le due domande nate lì, in
«Trovato e non toccato», restano a Tid. Non bloccano.

* **La riga che passa a un altro kit a parità di quantità base** non propaga niente: i componenti del kit di prima
  restano dove sono fino alla prima scrittura. Il BE non cambia l'articolo di una riga già creata, quindi serve una
  scrittura diretta. Si rifiuta il cambio di kit finché ci sono componenti, o si rifanno i componenti?
* **La copia di un kit con un legame chiuso.** La revisione di un'offerta (`fn_crea_revisione_offerta`) e il passaggio a
  contratto (`fn_push_offerta_a_contratto`) ricopiano i componenti con un inserimento, e lì il legame **nasce**: se la
  voce di distinta è finita prima della data del documento nuovo, la copia si ferma con
  `E_DOC_COMPONENTE_BOM_NON_VALIDA`. Letto sui corpi, non provato. Il documento derivato tiene la distinta di quello a
  monte, o si giudica alla sua data?

### 5.8 Q-S-17 con G-30: l'analisi alla ripresa (2026-12-26)

L'analisi è in sola lettura; che cosa è stato scritto dopo il via sta in «Esito», in fondo.

**La decisione** (Tid, 2026-12-20, notte): il registro conserva i valori, non la frase. G-30 si fa nello stesso giro,
perché riscrive le stesse funzioni (D-SP-4, 2026-12-23).

**Che cosa succede oggi.**

* `script.fn_log_error_only` riceve i valori, compone la frase e poi la scarta: nella riga entrano area, funzione, id del
  messaggio, contesto e `tx_id`. Legge anche causa e soluzione, e non le usa.
* Chi consulta (Strumenti, Diagnostica, Errori tecnici) riceve dal BE il **modello** della frase: dove il messaggio ha un
  segnaposto, a video esce `%s`. Il lettore è solo il super admin (`AdminAPIView`).
* Il BE prende la frase dalla riga di catalogo registrata, quindi nella lingua di chi ha **sollevato** l'errore, non di
  chi legge.
* Il valore si ritrova solo se chi solleva l'ha messo anche nel contesto. `dbops.trgfn_prevent_deactivate_if_children`,
  per `E_ATTIVO_BLOCK_REF_NULL`, passa come valore una frase intera, che oggi si perde.
* La riga del catalogo «nella lingua di sessione, con ripiego `it`» si legge in quattro query fra tre funzioni (G-30).

**Chi scrive.** Tutti passano da `fn_log_error_only`, la cui firma ha già i valori: i chiamanti non cambiano. Il BE
(`error_manager._scrivi_diario`) passa sempre un elenco vuoto: i suoi dati stanno nel contesto, e resta così.

**Chi legge.** Un solo lettore applicativo: `DbopsRepository.list_error_logs`, con lo store, la lista, il drawer e
l'export che ne dipendono.

**Il giro proposto.**

1. `00_schema`: `dbops.error_log.valori text[]`, con COMMENT.
2. `20_code`: il building block della riga di catalogo (codice e lingua danno id, messaggio, causa e soluzione); le tre
   funzioni lo leggono, e G-30 si chiude.
3. `20_code`: il building block che compone la frase da modello e valori, con un ripiego unico quando non combaciano: il
   modello com'è, mai un'eccezione. Oggi quel ripiego è scritto due volte.
4. `20_code`: `fn_log_error_only` scrive i valori e non compone più la frase. È una funzione di `postgres`: la proprietà
   si prende in prestito nel changeSet, sul modello di `20261104-49`.
5. `20_code`: la lettura della frase composta, per il BE.
6. pgTAP, le pagine `manual/` delle funzioni e della tabella, la guida.

**Le scelte per Tid.** ✅ Accolte tutte e tre come proposte (Tid, 2026-12-26).

| # | Domanda | Proposta |
| --- | --- | --- |
| D-VR-1 | I valori in una colonna loro o in una chiave del contesto? | **Una colonna**, `valori text[]`. Il contesto è di chi solleva, e una chiave messa dalla funzione può scontrarsi con una sua. `NULL` = riga nata prima della colonna; elenco vuoto = nessun valore. Le righe vecchie non si ricostruiscono |
| D-VR-2 | Chi ricompone la frase alla lettura? | **Il DB**, con lo stesso building block che la compone quando solleva. Nel BE sarebbe una seconda copia della regola, col ripiego da riscrivere in Python |
| D-VR-3 | E se il testo di catalogo è cambiato dopo l'errore? | Si usa quello del momento, come dice la decisione: se i segnaposto non tornano, esce il modello com'è e i valori si leggono accanto. **I valori si mostrano sempre** nel dettaglio, così una frase cambiata non inganna |

**I rischi da provare.**

* `fn_log_and_raise_error` è la strada di ogni errore di dominio: codice, campo, bersaglio, causa e soluzione devono uscire
  identici. Lo presidiano già `test-fn-log-and-raise-error-constraint-codice`, `-fallback-lingua` e
  `test-bersaglio-canale-strutturato`.
* `fn_log_error_only` non solleva mai: anche un valore nullo o con apici deve arrivare intatto oltre `dblink`.
* Colonna e funzione arrivano con lo stesso apply, la colonna prima. Il ruolo del canale ha `INSERT` sulla tabella
  intera: nessun privilegio nuovo (letto nella guida, da confermare sul catalogo).
* I valori sono dati che l'operatore ha letto a video, e possono contenere dati personali. Restano 90 giorni, come il
  contesto, e li legge solo il super admin.

**Garanzie ritirate.** Nessuna: la colonna si aggiunge, firme e codici restano.

**Ricadute su BE e FE**: la richiesta è nel §7.

**Brief vicini.** `brief-db-be-fe-messaggi-cross-azienda` (aperto, tocca al BE/FE): decide che cosa la frase dice a un
operatore, non che cosa conserva il registro. Il super admin può leggere il motivo completo: nessun contrasto.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 16 guide con `config.messaggi_errore`, nessuna nota). `Messaggi-di-Errore-e-Generazione-Log`
(§2, §3, il flusso, i valori del messaggio, i diagrammi): **indietro col giro**, aggiornata. Diceva anche che con meno
valori dei segnaposto l'errore di dominio sparisce: falso dal 2026-08-18, corretto. `configurazione-e-gestione-parametri`:
una riga, chi legge la lingua di sessione. `messaggi-audit`: il diagramma non aveva `valori`, aggiornata alla verifica. Le
altre tredici, rilette nei punti che nominano il registro, il catalogo o le funzioni: **coerenti**.

**Esito (2026-12-26): scritto, provato, verificato e applicato da Tid; pgTAP verdi, doc rigenerata.**

| ChangeSet | Che cosa |
| --- | --- |
| `20261226-79` (`00_schema`) | `dbops.error_log.valori text[]`, ammette `NULL`, senza default |
| `-80` | `script.fn_messaggio_errore_riga`: la riga di catalogo nella lingua giusta; la sola funzione che legge il catalogo (G-30) |
| `-81` | `script.fn_messaggio_errore_composto`: la frase coi valori, causa e soluzione; mai un'eccezione, il perché in `errore_composizione` |
| `-82` | `script.fn_get_messaggio` sopra `-81` |
| `-83` | `script.fn_log_and_raise_error` sopra `-81`: ciò che solleva non cambia |
| `-84` | `script.fn_log_error_only` registra i valori e non compone più; funzione di `postgres`, proprietà in prestito |

**Scostamenti dall'analisi.**

* I punti 3 e 5 del giro sono **una funzione sola**: la lettura per il BE è la stessa che compone quando si solleva.
* **Un caso che l'analisi non vedeva.** Per un codice fuori catalogo la riga punta a `E_MESSAGGIO_NON_DEFINITO`, il cui
  testo ha un segnaposto suo, il codice. Coi soli valori ricevuti la frase riletta avrebbe messo il primo al posto del
  codice. Il codice originale entra quindi in testa ai valori, oltre che nel contesto.
* `fn_get_messaggio` con meno valori dei segnaposto sollevava `22023`; ora rende il modello. Nessuno le passa un valore.

**Prove.**

* Scratch, in `ROLLBACK`: il lotto passa. Confronto del catalogo di `script` e `dbops`: cambiano solo corpo e COMMENT
  delle tre funzioni e nascono le due nuove; proprietario, permessi, `SECURITY`, volatilità, costo e firme restano. Dopo
  il ritorno è tutto identico a prima.
* ⚠️ Lo scratch ha il canale di log spento, quindi lì le scritture nel registro si saltano. La prova è su un **clone
  dello scratch in un cluster PG19 temporaneo**, col lotto applicato, il canale acceso e il login `zeroerp_app`: il pgTAP
  nuovo `script/test-registro-errori-conserva-i-valori-v1` 22 su 22, nessuno saltato. I valori arrivano intatti:
  apostrofo, virgola, virgolette, barra rovescia, graffe, stringa vuota, `NULL`.
* Prima e dopo sul clone, ogni file col suo runner: 450 pgTAP, tutti quelli di `script` e `dbops` più quelli che
  nominano le funzioni, il registro o i cataloghi degli errori. Nessun rosso dovuto al lotto. Uno compariva solo dopo,
  la stima di costo di `dbops.vw_punti_canale_campo`: era il clone senza `ANALYZE` su `pg_proc`, e dopo l'`ANALYZE` è
  verde. ⚠️ Cinque file sono rossi o interrotti anche senza il lotto, per ciò che il clone non ha, e lì non provano
  niente: `anagrafiche/test-soggetti-id-fiscale-immutabile-v1`, `dbops/test-presidio-processi-testo-per-causa-v1`,
  `script/test-capability-annulla-aspetto-e-stato-leggibile-v1`, `script/test-fn-get-profili-accesso-applicabili`,
  `script/test-search-soggetti-universale`. Li conferma il runner su dbdev.
* `plpgsql_check` sulle quattro funzioni plpgsql e `guardrail_codice_errore_strutturato.sql`: puliti. Guardrail statici
  verdi.

**Dopo l'apply (2026-12-26):** su dbdev il canale vero registra i valori intatti (righe `pgtap.registro_valori…` del
registro). **Non coperto:** l'ordine da zero è letto, non eseguito: lo vede la CI.

**Verifica critica (2026-12-26, sessione nuova).** Nessun difetto nei corpi. Corretto:

* il test 18 non vedeva un secondo lettore del catalogo scritto `BEGIN ATOMIC` (il corpo non sta in `prosrc`): ora legge
  anche quelle funzioni ed esclude la sede per firma. Provato col controesempio;
* chi decide quale testo si mostra era ancora `fn_get_messaggio` nel motivo di `config.messaggi_errore.lingua`
  (`80_data/sql/dbops/automazione_attivo_eccezioni.csv` e la sua pagina) e nei commenti di due pgTAP;
* la pagina di `config.messaggi_errore` chiamava `fn_get_messaggio` con argomenti che non accetta;
* una differenza che nessuno aveva dichiarato, e che migliora il registro: `fn_log_error_only` con codice `NULL` prima perdeva la riga con un `WARNING`, ora
  la registra come fuori catalogo. Sta nell'intestazione di `-84`; letta sui due corpi, non provata sul canale.

Riscontrato: i corpi del `rollback` di `-82`, `-83` e `-84` sono uguali al vivo di dbdev; le due funzioni nuove nascono coi
permessi di `fn_get_messaggio`; su dbdev `zeroerp_log` ha `INSERT` su tutta la tabella.

## 7. Ricadute su BE e FE

Una richiesta aperta, non bloccante: Q-S-17. Le richieste fatte e i loro esiti sono nell'archivio, §7 dei tre spostamenti; quelle di
Q-S-2, Q-S-6 e Q-S-11 e la chiusura di Q-S-13 in quello del 2026-12-26.

* **Q-S-11, chiusa il 2026-12-26.** Policy e ripiego di `E_DOC_COMPONENTE_RIGA_SENZA_PREZZO` sono nel backend
  (`a15880643`). Il censimento dei lettori dei componenti l'ha fatto la sessione DB, in lettura: chi legge
  `obbligatorio` ed `esposizione_in_fattura` aggancia la distinta per id, senza guardare la validità
  (`_componenti_repo_mixin.py`), e le anteprime passano dalle funzioni del DB. Nessuno conta su «il legame è ancora in
  vigore».
* **Q-S-17, al team BE/FE, non bloccante.** Il lato DB cambia per primo: senza queste modifiche la consultazione resta
  com'è, coi `%s` a video. L'apply è fatto (2026-12-26), si può partire:
  1. `backend/apps/core/db/dbops_repository.py`, `list_error_logs`: `messaggio`, `causa` e `soluzione` vengono da
     `script.fn_messaggio_errore_composto(m.codice, e.valori)`, in `CROSS JOIN LATERAL`, e si aggiunge `e.valori`. La
     lingua è quella di sessione, che il middleware imposta già. ⚠️ La funzione si aggancia **dopo** la paginazione (la
     pagina in una sottoquery con `ORDER BY` e `LIMIT`, poi il `LATERAL`, poi lo stesso `ORDER BY`): agganciata prima, il
     conteggio la eseguirebbe su tutto il registro. Filtri, conteggio di ripiego e `codice` restano com'erano;
  2. `backend/apps/core/types.py`, `ErrorLogRow`: `valori`, un elenco di testi o `None`;
  3. i test `test_dbops_error_log_repository.py` e `test_error_log_api.py`; la pagina
     `docs/it/backend/amm-software/manual/api_error_log.md`;
  4. `frontend/src/amministrazione/components/ErrorLogDettaglioDrawer.vue`: i valori **sempre** accanto alla frase
     (D-VR-3), con `None` («non registrati») distinto dall'elenco vuoto («nessuno»); le chiavi in `it.json` e `en.json`;
  5. l'export passa da `list_error_logs` e segue da sé; decidere se il file porta anche i valori;
  6. niente su `error_manager.py`: continua a passare un elenco vuoto;
  7. solo commenti: `apps/core/db/presidi_repository.py` e `apps/core/middleware/user_language_middleware.py` citano
     `fn_get_messaggio` come sede della lingua. La sede è `script.fn_messaggio_errore_riga`.
* **Q-S-4** cambia un contratto letto dal backend: la richiesta si scrive nel suo brief.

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

## 9. L'analisi critica del piano (2026-12-20)

Fatta e corretta lo stesso giorno: i cinque difetti del piano e ciò che non ha fatto sono
nell'[archivio](../work-done/2026/brief-db-revisione-script-storia.md), §9-bis (nell'archivio il §9 è già dei COMMENT).
