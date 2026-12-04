# Brief DB — Il `tx_id` che un guard dà all'errore: la bonifica, schema per schema

## ⏭️ Chi riparte — aggiornato al 2026-12-04

**Riparte: nessuno. Chiuso e archiviato il 2026-12-04 (Tid).** Sul vivo nessuna funzione passa più un `tx_id` di
riga, né al log né a un involucro; il cancello ferma i changeSet nuovi. Nessun residuo (§5).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ apply su dbdev di `20261204-01 … -03`, pgTAP di §2.3 (2026-12-04) | dbdev | — |
| 2 | sessione DB | ✅ `/verifica-db` in una sessione nuova (2026-12-04, §2.5) | i tre YAML | 1 |
| 3 | sessione DB | ✅ doc rigenerata (Tid), commit (2026-12-04) | §2.4 | 2 |
| 4 | Tid | ✅ lo schema successivo (D-TG-1, 2026-12-04): i cinque schemi senza cantieri aperti | §4 | 3 |
| 5 | sessione DB | ✅ il giro dei cinque schemi, scritto e provato sullo scratch (2026-12-04) | §3.1 | 4 |
| 6 | Tid | ✅ apply di `20261204-07 … -11` su dbdev, pgTAP verdi (2026-12-04) | §3.1 | 5 |
| 7 | sessione DB | ✅ `/verifica-db` (2026-12-04, §3.3), conteggio, doc rigenerata | §3.1, §3.3 | 6 |
| 7-bis | Tid | ✅ D-TG-2 (a), via allo sviluppo (2026-12-04) | §4 | 7 |
| 7-ter | sessione DB | ✅ `20261204-12` e il cancello `involucro-tx-id-della-riga`, provati sullo scratch (2026-12-04) | §3.4 | 7-bis |
| 7-quater | Tid | ✅ apply di `20261204-12` su dbdev (2026-12-04, 11:38), pgTAP di §3.4 | §3.4 | 7-ter |
| 7-quinquies | sessione DB | ✅ `/verifica-db` (Tid, 2026-12-04), doc rigenerata, commit (2026-12-04) | §3.4 | 7-quater |
| 7-sexies | sessione DB | ✅ `script` e `pratiche`, scritti e provati sullo scratch (2026-12-04) | §3.5 | 7-quinquies |
| 7-septies | Tid | ✅ apply di `20261204-13`, `-14` su dbdev, pgTAP verdi (2026-12-04, 12:02) | §3.5 | 7-sexies |
| 7-octies | sessione DB | ✅ `/verifica-db` (Tid, 2026-12-04), conteggio, doc rigenerata, commit (2026-12-04) | §3.5 | 7-septies |
| 7-nonies | sessione DB | ✅ `anagrafiche` (24 guard e 6 chiamanti di un involucro), scritti e provati sullo scratch (via di Tid, 2026-12-04) | §3.6 | — |
| 7-decies | Tid | ✅ apply di `20261204-15`, `-16` su dbdev, pgTAP verdi (2026-12-04, 12:34) | §3.6 | 7-nonies |
| 7-undecies | sessione DB | ✅ conteggio sul vivo a zero, doc rigenerata (Tid), commit (2026-12-04) | §3.6 | 7-decies |
| 7-duodecies | sessione DB | ✅ `/verifica-db` (Tid, 2026-12-04), nessun difetto | §3.6 | 7-undecies |
| 8 | sessione DB | ✅ chiusura (2026-12-04, §5): le frasi «si correggono quando un lavoro le riapre» (`linee-guida-sql` §5, guida degli errori), il registro dei residui e PROJECT_CONTEXT, suite pgTAP intera, il brief in `work-done/` | §0 | 7-duodecies |

**Decisioni aperte di Tid:** nessuna. **Da committare:** la chiusura (§5).

**Brief vicini verificati:** nessuno aperto. La regola e il censimento nascono da
`work-done/2026/brief-db-tx-id-segue-ultima-modifica.md` (D-7, §8), archiviato il 2026-11-29: questo brief è la
bonifica d'insieme che il registro lasciava a una decisione di Tid. Nessun brief aperto riscrive queste funzioni
(cercate per nome il 2026-12-04): `brief-db-accessi-area-clienti` cita `trgfn_fatture_guard_stato`,
`brief-db-guard-confronto-riga-colonne-generate` `trgfn_doc_guard_annullo_con_legami`,
`brief-db-padre-inesistente-prima-della-fk` `trgfn_ddt_guard_cliente_sorgente` e `trgfn_resi_guard_cliente_ddt`,
tutti come riferimento, senza riscriverle.

**Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sulle 55 funzioni di `vendite`, 2026-12-04):
`gestione-ddt`, `gestione-listini`, `gestione-commesse`, `gestione-contratti`, `gestione-offerte-commerciali`,
`gestione-ordini`, `gestione-preventivi`, `modello-documento-di-vendita`: **coerenti**, perché nessuna parla del
`tx_id` di un errore e il giro non cambia ciò che descrivono (rifiuti, codici, frasi). La regola sta in
[Messaggi di Errore](../../../guide/Messaggi-di-Errore-e-Generazione-Log.md) e in `linee-guida-sql` §5: **coerenti**,
il giro le applica. I 40 nomi orfani sono guard e verbi interni, non concetti del dominio.

## 0. Il piano da percorrere

**Fase 1 — `vendite`** (55 funzioni, §2)

- [x] censimento sul vivo e corpi corretti (2026-12-04)
- [x] tre changeSet `20261204-01 … -03`, provati sullo scratch (2026-12-04)
- [x] apply su dbdev e pgTAP verdi (Tid, 2026-12-04)
- [x] `/verifica-db`, nessun difetto (§2.5) — 2026-12-04
- [x] conteggio riletto, doc rigenerata, commit (2026-12-04)

**Fase 2 — gli altri schemi** (§3)

- [x] `anagrafiche` (25, più i sei chiamanti di un involucro: 30 funzioni): `20261204-15`, `-16` (§3.6), applicati,
  a zero sul vivo, `/verifica-db` senza difetti, committati (2026-12-04)
- [x] `script` (14) e `pratiche` (10): `20261204-13`, `-14` (§3.5), applicati, a zero sul vivo, verificati e
  committati (2026-12-04)
- [x] `catalogo` (9), `pagamenti` (8), `config` (7), `magazzino` (5), `documenti` (2): `20261204-07 … -11` (§3.1),
  applicati, a zero sul vivo, `/verifica-db` senza difetti (§3.3), committati (2026-12-04)

**Fase 3 — chiusura**

- [x] il conteggio sul vivo a zero (2026-12-04, dopo il giro di `anagrafiche`)
- [x] la voce esce dal registro dei residui e da PROJECT_CONTEXT; le frasi «si correggono quando un lavoro le riapre»
  di `linee-guida-sql` §5 e della guida degli errori (2026-12-04)
- [x] D-TG-2 (a), i chiamanti degli involucri: `vendite` in `20261204-12` e il cancello (§3.4), applicati,
  verificati e committati il 2026-12-04; gli altri sei col giro di `anagrafiche` (§3.6), applicato il 2026-12-04
- [x] archiviazione (Tid, 2026-12-04). La suite pgTAP intera non l'ha lanciata la sessione, che non lancia pgTAP: la
  corre la CI sulla PR, e un rosso torna come regressione

## 1. Il caso

Il `tx_id` di un errore è la transazione in cui l'errore succede: chi chiama una funzione di log passa
`NULL::uuid`, e il log prende la transazione in corso (Tid, 2026-11-29; `linee-guida-sql` §5, guida degli
errori). Le funzioni che passano `NEW.tx_id`, `OLD.tx_id` o il `tx_id` letto da una riga registrano l'errore con
la scrittura **precedente** della riga: un guard che scatta prima del trigger del `tx_id` vede ancora il valore
vecchio, e da «Errori tecnici» il passaggio «Giornale di questa transazione» porta all'operazione sbagliata.

Il 2026-11-29 la regola si è decisa insieme al presidio: il cancello `scripts/guardrail_forme_changeset.py`
(regola `log-tx-id-della-riga`) ferma dal `20261128-34` chi ricrea una di queste funzioni senza correggerla.
Il debito vivo si correggeva **per famiglia, quando un cantiere le riapre**. Tid ha deciso il 2026-12-04 di
correggerlo per schema, partendo da `vendite`.

**La misura, come fatto datato.** Si legge applicando la regola del cancello (`CHIAMATA_LOG_TX_RE`,
`_argomenti`, `TX_AMMESSO_RE`) al `prosrc` vivo di ogni funzione che chiama una funzione di log, fuori dagli
schemi di sistema, esclusi gli involucri `script.fn_log` e `script.log` (metodo del §8 del brief d'origine).
151 funzioni il 2026-11-29; **137** il 2026-12-03: le 14 uscite le hanno corrette i cantieri che le hanno riaperte,
e non ne è nata nessuna nuova.

**La correzione.** Il quinto argomento diventa `NULL::uuid`. Se la funzione leggeva `tx_id` solo per passarlo al
log, quella lettura si toglie insieme. Nessun pgTAP asserisce il `tx_id` di un errore (cercato il 2026-11-29),
quindi i test esistenti non cambiano.

## 2. Il giro di `vendite` (2026-12-04)

### 2.1 I tre changeSet

| changeSet | Funzioni | Che cosa |
| --- | --- | --- |
| `20261204-01-update-trgfn-guard-ddt-resi-log-tx-id-null` | 20 guard di ddt e resi | `NEW.tx_id` → `NULL::uuid`; in `trgfn_ddt_riga_legame_guard` al posto di `(v_vecchia ->> 'tx_id')::uuid` |
| `20261204-02-update-trgfn-guard-documenti-listini-log-tx-id-null` | 28 guard di fatture, ordini, preventivi, offerte, commesse, contratti, listini, promo, attività | `NEW.tx_id` → `NULL::uuid`; in `trgfn_doc_guard_annullo_con_legami` al posto di `(to_jsonb(NEW) ->> 'tx_id')::uuid` |
| `20261204-03-update-fn-verbi-listino-log-tx-id-null` | 7 verbi: `fn_attiva/clona/elimina/programma_chiusura/varia_prezzi_versione_listino`, `fn_rettifica_riga_listino`, `fn_snapshot_indirizzi_fattura` | `v_tx_id` → `NULL::uuid`, e `v_tx_id` esce dal `DECLARE` e dalla `SELECT … INTO` |

Tre file e non uno: il precedente di una correzione meccanica su uno schema intero (`20261123-24`, 29 funzioni)
è già di 5.918 righe, e 55 funzioni col loro rollback ne farebbero più di 10.000. La divisione segue il tipo di
correzione: il terzo è l'unico che tocca più della chiamata al log.

**Come sono fatti.** Il corpo è il `prosrc` vivo di dbdev del 2026-12-04, con la sola sostituzione, fatta da uno
script e non a mano, che conserva il resto byte per byte. Le dichiarazioni:

- i 48 guard: `RETURNS trigger`, `LANGUAGE plpgsql`, `SECURITY INVOKER`, come sul vivo (nessun `SET`, volatili);
- i 7 verbi: firma e `RETURNS` dall'ultimo changeSet che li ha ancorati con `%TYPE` (`20261123-24`, `20261106-01`,
  `20261031-36`, `20261020-59`). A `fn_snapshot_indirizzi_fattura` mancava `SECURITY INVOKER` esplicito: aggiunto,
  è il default che il vivo ha già.

`CREATE OR REPLACE`: proprietario, GRANT e COMMENT non cambiano. Un `- sql:` per funzione, nei changes e nel
rollback; il rollback riporta i corpi di prima. La preCondition conta le 20/28/7 funzioni.

**Un caso non meccanico: `fn_varia_prezzi_versione_listino`.** Le due `SELECT lv.tx_id INTO v_tx_id` (simulazione
e gesto vero) leggevano solo il `tx_id`, e servivano anche come prova d'esistenza nel perimetro (`IF NOT FOUND`)
e, nel gesto vero, come lucchetto (`FOR UPDATE OF lv`). Diventano `PERFORM 1` con lo stesso `FROM`, lo stesso
`WHERE` e lo stesso `FOR UPDATE OF lv`: `PERFORM` imposta `FOUND` come la `SELECT … INTO`.

### 2.2 Le prove fatte (scratch `zeroerp_ruoli`, 2026-12-04)

- corpi dello scratch identici a dbdev per tutte le 55 (md5 di `prosrc`) prima della prova;
- `guardrail_forme_changeset.py` sui tre file: verde (la regola guarda i changes, non il rollback, che riporta i
  corpi di prima); verdi anche `guardrail_run_on_change`, `guardrail_precondition_seed`,
  `guardrail_ddl_su_trigger_automazione`;
- `prova_changeset.py` sui tre file insieme: estratto eseguito per intero, preCondition 20/28/7, catalogo
  identico prima e dopo;
- un pgTAP di verifica scritto per la prova (nello scratchpad, non nel repo), 220 asserzioni: per ognuna delle
  55 funzioni una sola funzione con quel nome, il corpo nuovo (md5), firma, `RETURNS`, sicurezza, `SET` e
  volatilità uguali al vivo; poi il rollback degli YAML e il corpo di prima. **Con l'estratto 220 ok**; senza,
  i 55 «corpo nuovo» sono rossi, com'è giusto;
- i pgTAP dei verbi toccati, senza e con l'estratto, stessi esiti: `test-fn-chiudi-clona-versione-listino-v1`
  17/17, `test-fn-elimina-versione-listino-v1` 15/15, `test-listino-rettifica-riga-v1` 12/12,
  `test-listino-variazione-percentuale-v1` 13/13, `test-listino-versione-al-modello-v1` 21/21,
  `test-listino-kit-e-periodicita-v1` 21/21, `test-articolo-ritirato-v1` 17/17,
  `test-snapshot-indirizzi-fattura-v1` 15 ok e 1 rosso, **lo stesso senza l'estratto** (la prova gira da owner).

⚠️ Limiti: la prova gira da owner, e lo scratch non ha dati, quindi i pgTAP dicono che nessun comportamento
coperto è cambiato, non che lo siano tutti i rami. La garanzia sui 48 guard sta nella forma della sostituzione
(un solo argomento, un'espressione senza effetti), che il pgTAP di verifica conferma corpo per corpo.

### 2.3 Dopo l'apply (Tid)

I pgTAP dei guard di `vendite` girano già nella suite; dopo l'apply bastano quelli dei verbi di §2.2, col runner
(`scripts/testpgtap.sh`), e un giro su ddt e resi (`db/pgtap/vendite/*ddt*`, `*resi*`).

### 2.4 Chiusura del giro

- [x] il conteggio riletto sul vivo (2026-12-04, dopo l'apply): `databasechangelog` dà i tre changeSet `EXECUTED`
  alle 01:42; i 55 corpi vivi sono uguali, md5 per md5, a quelli previsti; `vendite` **a zero**, il totale da
  137 a **80**. Non 82: due di `anagrafiche` (`trgfn_billing_account_guard_normalize`,
  `trgfn_soggetti_titoli_iva_guard_tipo_soggetto`) le ha corrette il cantiere dell'area clienti
  (`20261203-17`, `-14`). Nessuna nuova;
- [x] la doc auto-generata rigenerata (Tid, 2026-12-04);
- [x] il registro dei residui e PROJECT_CONTEXT col conteggio nuovo (2026-12-04).

### 2.5 La `/verifica-db` (2026-12-04)

Sessione nuova, sui tre YAML applicati. Per ognuna delle 55 funzioni: il corpo del rollback è uguale, carattere per
carattere, a quello della doc auto-generata di prima del giro (che non si è ancora rigenerata), quindi il rollback
riporta il corpo vivo di prima e non una revisione vecchia; fra il corpo nuovo e quello del rollback cambiano solo il
quinto argomento del log (`NEW.tx_id`, `(v_vecchia ->> 'tx_id')::uuid`, `(to_jsonb(NEW) ->> 'tx_id')::uuid`,
`v_tx_id` → `NULL::uuid`), le dichiarazioni e le letture di `v_tx_id` nei sette verbi e le due `PERFORM 1` di
`fn_varia_prezzi_versione_listino`; sul catalogo i 48 guard restano `SECURITY INVOKER`, volatili e senza `SET`, i
quattro verbi `DEFINER` col `search_path` fissato ripetuto nello YAML. Nessun difetto, niente da correggere.

## 3. Gli altri schemi

### 3.1 Il giro dei cinque schemi (2026-12-04)

Deciso da Tid con D-TG-1 (§4): `catalogo`, `pagamenti`, `config`, `magazzino`, `documenti`, 31 funzioni, tutte
funzioni trigger. Numeri dal `-07` (il `-05` e il `-06` lasciati all'altra sessione, su indicazione di Tid), un
changeSet per schema, ciascuno nella cartella del suo schema:

| changeSet | Funzioni | Casi non meccanici |
| --- | --- | --- |
| `20261204-07-update-trgfn-guard-catalogo-log-tx-id-null` | 9 | `trgfn_articoli_uom_operativa_guard_base` passava `v_riga.tx_id`; `trgfn_uom_guard_listini_attivi` e `trgfn_uom_guard_storia` `(v_old ->> 'tx_id')::uuid` e `(v_new ->> 'tx_id')::uuid`. Le variabili restano: servono ai controlli |
| `20261204-08-update-trgfn-guard-pagamenti-log-tx-id-null` | 8 | nessuno (`NEW.tx_id`, `OLD.tx_id`) |
| `20261204-09-update-trgfn-guard-config-log-tx-id-null` | 7 | `trgfn_tipi_titolo_iva_tipi_soggetto_dettaglio_guard_ritiro` passava `CASE WHEN TG_OP = 'UPDATE' THEN NEW.tx_id ELSE OLD.tx_id END` |
| `20261204-10-update-trgfn-guard-magazzino-log-tx-id-null` | 5 | `trgfn_documento_interno_righe_guard_testata`: `v_tx_id` serviva solo al log, esce dal `DECLARE` e dai tre rami che lo valorizzavano |
| `20261204-11-update-trgfn-guard-documenti-log-tx-id-null` | 2 | `trgfn_documenti_generati_guard_file_principale` è `SECURITY DEFINER` con `search_path` fissato: la dichiarazione lo ripete com'è scritta in `20261115-88` |

Stesso metodo di §2.1: corpo dal `prosrc` vivo di dbdev con la sola sostituzione, fatta da uno script; le
dichiarazioni dal catalogo (nessun argomento, quindi niente `%TYPE` da ancorare); `SECURITY INVOKER` esplicito
sugli altri 30. Guide: `configurazione-e-gestione-parametri`, `gestione-dei-pagamenti` e la nota
`dbzero/anagrafiche/_titolo-iva-per-natura` **coerenti** (citano il `tx_id` solo come colonna d'audit); i 18 nomi
orfani sono guard interni. Documenti aperti che citano queste funzioni (`analisi-db-magazzino-carico-e-scarico`,
`brief-db-guard-confronto-riga-colonne-generate`, `brief-incassi-riconciliazione-rate-promemoria`,
`piano-be-fe-distinta-ricerca-rate`, il registro dei residui): solo come riferimento, nessuno le riscrive.

**Prove (scratch `zeroerp_ruoli`, 2026-12-04):** corpi dello scratch identici a dbdev per tutte le 31; cancelli
dei changeSet verdi sui cinque file; `prova_changeset.py` sui cinque insieme: estratto per intero, preCondition
9/8/7/5/2, catalogo identico prima e dopo. Il pgTAP di verifica (scratchpad, 124 asserzioni, come §2.2): **124 ok**
con l'estratto. I 37 pgTAP che nominano queste funzioni, senza e con l'estratto, stessi esiti; i rossi presenti
in entrambe le corse sono da owner (`test-articolo-usato-struttura-v1` 1, `test-documenti-vocabolari-forma-v1` 1,
`test-porta-registrazione-tardiva-v1` 1, `test-righe-guard-distinta-vista-dalla-fattura-v1` 2,
`test-fn-is-proprietario-tabella-v1` 2).

- [x] censimento, corpi, cinque changeSet, prove sullo scratch (2026-12-04)
- [x] apply su dbdev e pgTAP verdi (Tid, 2026-12-04)
- [x] `/verifica-db` (2026-12-04, §3.3)
- [x] conteggio riletto (2026-12-04, dopo l'apply): `databasechangelog` dà i cinque changeSet `EXECUTED` alle 11:05;
  i 31 corpi vivi uguali, md5 per md5, ai previsti; sul vivo **49** (`anagrafiche` 25, `script` 14, `pratiche` 10),
  i cinque schemi a zero, nessuna nuova
- [x] doc rigenerata (Tid, 2026-12-04)
- [x] commit (2026-12-04)

### 3.2 Gli schemi che restano

Al 2026-12-04, sul vivo, dopo il giro di `vendite`: `anagrafiche` 25, `script` 14, `pratiche` 10, `catalogo` 9, `pagamenti` 8, `config` 7,
`magazzino` 5, `documenti` 2. L'elenco per nome è al §8 del brief d'origine, meno le corrette (le 14 del registro dei
residui e le due di §2.4). Ogni giro rilegge prima il suo schema sul vivo: l'elenco cala anche per conto suo, quando un cantiere
riapre una funzione.

### 3.3 La `/verifica-db` del giro dei cinque schemi (2026-12-04)

Sessione nuova, sui cinque YAML applicati. Per ognuna delle 31 funzioni: il corpo vivo è uguale, md5 per md5, a quello
dei `changes`; il corpo del rollback è uguale, carattere per carattere, a quello della doc auto-generata di prima del
giro (`HEAD`), quindi il rollback riporta il corpo vivo di prima e non una revisione vecchia; fra i due cambiano solo il
quinto argomento del log e, in `trgfn_documento_interno_righe_guard_testata`, la dichiarazione e le tre assegnazioni
di `v_tx_id`. Le dichiarazioni sono uguali fra `changes` e rollback e coincidono col catalogo (30 `SECURITY INVOKER`
volatili senza `SET`, `trgfn_documenti_generati_guard_file_principale` `DEFINER` col `search_path` fissato). Nessuna
delle 31 nomina più un `tx_id` nel corpo. Cancelli dei changeSet verdi. **Nei changeSet nessun difetto.**

Trovato fuori dagli YAML, e corretto (doc `manual/`, data in testa):

- `dbzero/script/manual/fn_log_and_raise_error.md` insegnava ancora «nei trigger passare `NEW.tx_id`» (nota 2, la nota
  sul cambio di firma del 23-04 e due dei tre esempi): ora dice `NULL::uuid` col perché, e rimanda alle linee guida e
  alla guida degli errori;
- `dbzero/vendite/manual/trgfn_preventivi_guard_transizione.md` e `trgfn_preventivi_guard_annullamento.md` dicevano
  «con `NEW.tx_id` propagato»: dal `20261204-02` è falso. Il censimento delle pagine `manual/` mancava al giro `vendite`.

⚠️ **Il conteggio non vede gli involucri** (D-TG-2, §4). Il metodo di §1 (la regola del cancello) guarda solo le
chiamate dirette alle funzioni di log. Un involucro che riceve un `p_tx_id` e lo inoltra al log è ammesso (`linee-guida-sql`
§5), ma chi lo chiama con `NEW.tx_id` registra l'errore con la scrittura precedente della riga, come un guard. Sul vivo
il 2026-12-04, come fatto datato: `script.fn_cliente_dal_billing_account` la ricevono così `vendite.trgfn_ddt_normalize`,
`vendite.trgfn_ordini_normalize` e `anagrafiche.trgfn_clienti_sync_utility_from_ba`;
`anagrafiche.fn_guard_indirizzi_obbligatori_ruolo` e `_soggetto` la ricevono da `trgfn_soggetti_guard_obbligatori_ruoli`,
`trgfn_soggetti_ruoli_guard_indirizzi_required`, `trgfn_soggetti_guard_indirizzi_required` (`NEW.tx_id`),
`trgfn_indirizzi_guard_obbligatori_ruolo` e `trgfn_indirizzi_soggetti_guard_obbligatori_soggetto` (`OLD.tx_id`).
Nessun chiamante nei cinque schemi di §3.1, che restano chiusi. `anagrafiche.fn_consuma_plafond_titolo_iva_righe` e
`fn_restituisci_plafond_nota_credito` usano `p_tx_id` anche per scrivere il movimento: sono un'altra domanda, e non
entrano qui. La pagina `dbzero/script/manual/fn_cliente_dal_billing_account.md` ha nell'esempio `NEW.tx_id`, come i
chiamanti vivi: si corregge con loro.

### 3.4 I chiamanti degli involucri: `vendite` e il cancello (D-TG-2 a, 2026-12-04)

| Dove | Che cosa |
| --- | --- |
| `20261204-12-update-trgfn-normalize-ddt-ordini-involucro-tx-id-null` | `vendite.trgfn_ddt_normalize` e `trgfn_ordini_normalize`: all'ultimo argomento di `script.fn_cliente_dal_billing_account` `NULL::uuid` al posto di `NEW.tx_id`. Stesso metodo di §2.1: corpo dal `prosrc` vivo (uguale alla doc auto-generata), una sola riga cambiata per funzione, fatta da uno script; `SECURITY INVOKER` esplicito come sul vivo; preCondition 2; il rollback riporta i corpi di prima |
| `scripts/guardrail_forme_changeset.py`, regola `involucro-tx-id-della-riga` | dal `20261204-12`. Gli involucri non sono un elenco: li riconosce dalla storia dei changelog, in ordine di applicazione (una funzione con un argomento `p_tx_id` che lo passa come quinto argomento a una funzione di log; le funzioni di log restano a `log-tx-id-della-riga`). Una chiamata all'involucro passa la regola con `NULL`, `p_tx_id` o la transazione chiesta per nome, per posizione o per nome (`=>`, `:=`). Non vede un involucro che inoltra a un altro involucro invece che al log (scritto in testa allo script) |
| `linee-guida-sql` §5, guida degli errori | la regola dice anche chi chiama un involucro, e il presidio nomina la regola nuova |
| `dbzero/script/manual/fn_cliente_dal_billing_account.md` | l'esempio passa `NULL::uuid`, e il parametro `p_tx_id` dice perché |
| registro dei residui, PROJECT_CONTEXT | il conteggio con gli 8 chiamanti |

**Le guide** (`scripts/guide_coinvolte.py --oggetti` sui due trigger e sull'involucro): `generazione-cliente`,
`gestione-ddt` e la nota `anagrafiche/_guard-di-ruolo` **coerenti** (non parlano del `tx_id` di un errore);
`vendite.trgfn_ordini_normalize` è orfano, un trigger interno. La guida degli errori e le linee guida **indietro**
(non dicevano gli involucri): corrette.

**Prove (2026-12-04):**

- scratch `zeroerp_ruoli` e dbdev con gli stessi corpi (md5) prima della prova;
- cancelli dei changeSet verdi sul `-12`; il cancello nel suo giro di sempre (senza argomenti): verde, 8.886 file;
- il cancello con `--tutto` trova la regola nuova solo negli otto changelog d'origine dei chiamanti noti, tutti prima
  del `20261204-12` (`20261010-03`, `-04`, `-05`, `20261106-32`, `20261116-33`, `-34`, `-37`, `20261123-85`); un primo
  falso positivo, la firma di un `DROP FUNCTION IF EXISTS` letta come chiamata, corretto;
- un changeSet di prova (scratchpad, non nel repo) con tre chiamate sbagliate (per posizione, per nome, `OLD.tx_id`) e
  due giuste (`NULL::uuid`, `p_tx_id := NULL`): tre violazioni, uscita 1;
- `prova_changeset.py` sul `-12`: estratto per intero, preCondition 2, catalogo identico prima e dopo; un pgTAP di
  verifica (scratchpad): i due corpi nuovi, md5 per md5, rossi senza l'estratto e verdi con; i pgTAP dei due trigger
  senza e con l'estratto, stessi esiti: `vendite/test-ordini-lock-cliente` 8/8, `test-sorgente-testate-due-grammatiche-v1`
  15/15, `test-fn-genera-ddt-da-ordine-v1` 26/26, `test-guard-emittente-ba-unico-v1` 10/10;
- pre-commit verde sui file toccati.

⚠️ Limiti: la prova gira da owner, e lo scratch non ha dati. Nessun pgTAP asserisce il `tx_id` di un errore: la
garanzia è nella forma della sostituzione (un argomento, un'espressione senza effetti).

**Dopo l'apply (Tid):** i quattro pgTAP qui sopra col runner (`scripts/testpgtap.sh`).

### 3.5 Il giro di `script` e `pratiche` (2026-12-04)

`anagrafiche` aspetta (Tid, 2026-12-04): ci lavora `brief-db-accessi-area-clienti` su molte funzioni. Questo giro fa
`script` e `pratiche`, 24 funzioni, tutte funzioni trigger. Numeri dal primo libero: il `-06` resta all'altra sessione.

| changeSet | Funzioni | Casi non meccanici |
| --- | --- | --- |
| `20261204-13-update-trgfn-guard-script-log-tx-id-null` | 14 | `trgfn_doc_guard_emittente_ba` e `trgfn_guard_riferimento_stesso_emittente` passavano il `tx_id` letto dal `jsonb` della riga (`(v_new ->> 'tx_id')::uuid`, `NULLIF(v_new ->> 'tx_id', '')::uuid`): `v_new` resta, serve ai controlli. `trgfn_default_emittente_fiscale` e `trgfn_prevent_modification_generic` passavano `v_tx_id`, che serviva solo al log: esce dal `DECLARE` e dalla lettura dalla riga; nel primo il commento sulle colonne facoltative non nomina più `tx_id` |
| `20261204-14-update-trgfn-guard-pratiche-log-tx-id-null` | 10 | `trgfn_template_flussi_figli_guard_immutabile` passava `v_tx`, che serviva solo al log: esce dal `DECLARE` e dalla lettura dalla riga |

Stesso metodo di §3.1: corpo dal `prosrc` vivo di dbdev con la sola sostituzione, fatta da uno script; nessun argomento,
quindi niente `%TYPE`; `SECURITY INVOKER` esplicito, come sul vivo. Nessuna delle 24 è un involucro né ne chiama uno.

**Guide** (`scripts/guide_coinvolte.py --oggetti` sulle 24): `emittenti-fiscali`, `gestione-ddt`, `gestione-ordini`,
`fatturazione`, `generazione-cliente`, `gestione-commesse`, `gestione-delle-istanze-utility`, `gestione-listini`,
`gestione-pratiche` e la nota `anagrafiche/_emittente-del-billing-account` **coerenti**: il `tx_id` vi compare come
colonna d'audit o filo di correlazione, mai come il `tx_id` di un errore. I 19 nomi orfani sono guard interni.
**Pagine `manual/` indietro, corrette** (il censimento che §3.3 ha aggiunto): `script/trgfn_prevent_modification_generic`
(«il `tx_id` viene dalla riga»), `pratiche/trgfn_flussi_guard_esito_completato` e
`trgfn_pratiche_sorgenti_guard_coerenza_flusso` («l'errore porta il `tx_id` della riga»), con la data in testa.
**Documenti aperti** che citano queste funzioni (`brief-db-accessi-area-clienti`, `brief-db-guard-confronto-riga-colonne-generate`,
`brief-db-padre-inesistente-prima-della-fk`, `analisi-db-magazzino-carico-e-scarico`, `gestione-pratiche-come-procedere`):
solo come riferimento; nessun YAML non committato dell'altra sessione le nomina (cercato il 2026-12-04).

**Prove (scratch `zeroerp_ruoli`, 2026-12-04):** corpi dello scratch identici a dbdev per tutte le 24; cancelli dei
changeSet verdi (compresa `involucro-tx-id-della-riga`); `prova_changeset.py` sui due insieme: estratto per intero,
preCondition 14/10, catalogo identico prima e dopo. Il pgTAP di verifica (scratchpad, 96 asserzioni, come §2.2):
**96 ok** con l'estratto. I 33 pgTAP che nominano queste funzioni, senza e con l'estratto, stessi esiti; rossi in
entrambe le corse, da owner: `test-lotto-dell-azienda-v1` 2, `test-porta-ddt-riconsegna-v1` 1.

- [x] censimento, corpi, due changeSet, pagine `manual/`, prove sullo scratch (2026-12-04)
- [x] apply su dbdev e pgTAP verdi (Tid, 2026-12-04)
- [x] `/verifica-db`, nessun difetto (Tid, 2026-12-04)
- [x] conteggio riletto (2026-12-04, dopo l'apply): `databasechangelog` dà `-13` e `-14` `EXECUTED` alle 12:02; i 24
  corpi vivi uguali, md5 per md5, ai previsti; sul vivo **25**, tutte in `anagrafiche`, e 6 chiamanti di un
  involucro, anche loro in `anagrafiche`; nessuna nuova
- [x] doc rigenerata (Tid), commit (2026-12-04)

### 3.6 Il giro di `anagrafiche` (2026-12-04)

Il via di Tid il 2026-12-04: il giro DB «la veste cliente per azienda» di `brief-db-accessi-area-clienti` è chiuso e
committato, e il giro dopo (l'iscrizione) aspetta il via. Numeri dal primo libero (`prossimo_changeset.py`: `-15`).

**Il censimento sul vivo** (dbdev, 2026-12-04, metodo di §1 più gli involucri di §3.3): 25 funzioni passano al log un
`tx_id` di riga, 6 lo passano a un involucro, tutte in `anagrafiche`; `trgfn_clienti_sync_utility_from_ba` è in tutti e
due gli elenchi, quindi **30 funzioni**, tutte funzioni trigger senza argomenti. Fuori da `anagrafiche` zero.

| changeSet | Funzioni | Casi non meccanici |
| --- | --- | --- |
| `20261204-15-update-trgfn-guard-anagrafiche-log-tx-id-null` | 24 guard | `trgfn_stiva_movimenti_guard_annullo` è `SECURITY DEFINER` col `search_path` fissato (dal `20261103-04`), ripetuto nella dichiarazione; un suo commento difendeva `NEW.tx_id` («giusto perché `gen_tx_id` scatta prima, per l'ordine dei nomi dei trigger»): ora dice perché `NULL`, che non dipende da quell'ordine |
| `20261204-16-update-trgfn-anagrafiche-involucro-tx-id-null` | 6 chiamanti di un involucro | `trgfn_indirizzi_guard_obbligatori_ruolo` e `trgfn_indirizzi_soggetti_guard_obbligatori_soggetto` passavano `OLD.tx_id` (constraint trigger della cancellazione: la riga cancellata non rinnova mai il suo `tx_id`); `trgfn_clienti_sync_utility_from_ba` corregge insieme l'involucro (`script.fn_cliente_dal_billing_account`) e tre chiamate dirette al log |

Stesso metodo di §3.1: corpo dal `prosrc` vivo di dbdev, con la sola sostituzione fatta da uno script (ogni `NEW.tx_id`,
`OLD.tx_id`, `new.tx_id` fuori dai commenti è un argomento del log o di un involucro: lo script lo controlla, e
controlla che sul corpo nuovo la regola del cancello non trovi niente); niente argomenti, quindi niente `%TYPE`;
`SECURITY INVOKER` esplicito sulle altre 29, come sul vivo. Gli involucri non cambiano: `p_tx_id` serve loro solo per
il log (riletto sul vivo). Due file per tipo di correzione, come `vendite` (§2.1, §3.4). La preCondition conta le
24/6 funzioni senza argomenti.

**Guide** (`scripts/guide_coinvolte.py --oggetti` sulle 30 e sui due involucri di `anagrafiche`):
`gestione-degli-indirizzi`, `gestione-conti-bancari`, `generazione-cliente`, `gestione-dei-contatti`,
`soggetti-e-ruoli-anagrafici`, `emittenti-fiscali`, `gestione-delle-istanze-utility` e le note `_cambio-di-natura`,
`_indirizzi-obbligatori`, `_dati-societari`, `_tipo-indirizzo-ammesso`, `_contatto-predefinito`,
`_emittente-del-billing-account`, `_identificativo-fiscale` **coerenti**: il `tx_id` vi compare come colonna d'audit,
mai come il `tx_id` di un errore. La guida degli errori **coerente** (il suo esempio con
`trgfn_soggetti_guard_cf_piva_obbligatori` passa già `NULL::uuid`); la sua frase «le funzioni che lo passano ancora si
correggono quando un lavoro le riapre», come quella di `linee-guida-sql` §5, diventa **indietro** quando il conteggio
sul vivo è a zero: si corregge alla chiusura (§0, fase 3), non prima dell'apply. Orfani:
`trgfn_categorie_clienti_listini_guard_listino` e `trgfn_stiva_movimenti_guard_annullo`, guard interni.
**Pagine `manual/` indietro, corrette** (data in testa e nota di migrazione): `trgfn_indirizzi_guard_obbligatori_ruolo`,
`trgfn_indirizzi_soggetti_guard_obbligatori_soggetto` («il `tx_id` della riga, che va al log del rifiuto»),
`trgfn_soggetti_guard_indirizzi_required`, `trgfn_soggetti_ruoli_guard_indirizzi_required` («passa … il suo
`tx_id`»), `fn_guard_indirizzi_obbligatori_ruolo` e `_soggetto` (ora dicono che chi le chiama passa `NULL`). La nota
di migrazione del 2026-11-24 («il log del rifiuto non diceva la transazione») resta: è storia, e il 2026-11-29 ha
dato a `NULL` il significato di «la transazione in corso».

**Prove (scratch `zeroerp_ruoli`, 2026-12-04):** corpi dello scratch identici a dbdev per le 30 e per i tre involucri
(md5); cancelli dei changeSet verdi sui due file (`guardrail_forme_changeset` con le due regole del `tx_id`,
`run_on_change`, `precondition_seed`, `ddl_su_trigger_automazione`), e il cancello nel suo giro di sempre: 8.890 file,
verde; `prova_changeset.py` sui due insieme: estratto per intero, preCondition 24/6, catalogo identico prima e dopo.
Il pgTAP di verifica (scratchpad, 120 asserzioni: una sola funzione per nome, corpo nuovo md5, dichiarazione uguale al
vivo; poi il rollback degli YAML e il corpo di prima): **senza l'estratto 90 ok e i 30 «corpo nuovo» rossi, con
l'estratto 120 ok**. I 37 pgTAP che nominano queste funzioni, senza e con l'estratto, stessi esiti: 35 verdi, e
`test-billing-account-guard-cf-confrontabile-v1` 6 ok e 1 rosso in entrambe le corse (da owner).
`anagrafiche/test-soggetti-indirizzi-required`, che prova i chiamanti degli involucri, ha quattro transazioni e
`prova_changeset.py` non lo lancia: spezzato nello scratchpad in quattro copie (il preambolo più una transazione
ciascuna), senza e con l'estratto 5/5, 5/5, 5/5, 6/6.

**Dopo l'apply (Tid):** col runner (`scripts/testpgtap.sh`) i pgTAP di `db/pgtap/anagrafiche/` che nominano queste
funzioni, a partire da `test-soggetti-indirizzi-required` e `test-billing-account-guard-cf-confrontabile-v1`.

⚠️ Limiti: la prova gira da owner e lo scratch non ha dati. Nessun pgTAP asserisce il `tx_id` di un errore: la
garanzia sta nella forma della sostituzione (un argomento, un'espressione senza effetti), confermata corpo per corpo.

- [x] censimento, corpi, due changeSet, pagine `manual/`, prove sullo scratch (2026-12-04)
- [x] apply su dbdev e pgTAP verdi (Tid, 2026-12-04)
- [x] conteggio riletto (2026-12-04, dopo l'apply): `databasechangelog` dà `-15` e `-16` `EXECUTED` alle 12:34; i 30
  corpi vivi uguali, md5 per md5, ai previsti; sul vivo **zero**, sia le chiamate dirette al log sia i chiamanti di un
  involucro, in tutti gli schemi. ⚠️ Lo script di censimento dello scratchpad ne dava due chiamanti in più
  (`trgfn_indirizzi_guard_obbligatori_ruolo`, `trgfn_indirizzi_soggetti_guard_obbligatori_soggetto`): falso
  positivo suo, che senza `p_tx_id =>` leggeva l'ultimo argomento (lì `p_tipo_uscito`) invece del secondo; il secondo
  è `NULL::uuid`. Il cancello non ha il difetto: legge la posizione dalla firma
- [x] doc rigenerata (Tid, 2026-12-04): nelle 30 pagine solo le sostituzioni del giro
- [x] commit (2026-12-04)
- [x] `/verifica-db` (Tid, 2026-12-04), nessun difetto

## 4. Decisioni aperte

**D-TG-2 — I chiamanti degli involucri (2026-12-04, §3.3).** ✅ **Decisa da Tid il 2026-12-04: (a)**, col via allo
sviluppo; costruita al §3.4. `vendite` non è a zero nel significato della
regola: due suoi trigger passano `NEW.tx_id` a un involucro. Proposta: (a) i due di `vendite` in un changeSet nuovo
(il giro di `vendite` è applicato e committato), gli altri sei nel giro di `anagrafiche`; il conteggio e il cancello
`guardrail_forme_changeset` (`log-tx-id-della-riga`) imparano gli involucri, cioè le funzioni con un argomento
`p_tx_id` che lo inoltrano a una funzione di log, perché oggi un chiamante nuovo con `NEW.tx_id` passa il cancello.
(b) Togliere `p_tx_id` agli involucri che lo usano solo per il log (cambio di firma: `DROP` e `CREATE`, chiamanti
riscritti nello stesso giro): la domanda sparisce invece di essere presidiata. Decide Tid.

**D-TG-1 — Lo schema dopo `vendite`.** ✅ **Decisa da Tid il 2026-12-04, come proposta**: i cinque schemi senza
cantieri aperti in un giro (§3.1), poi gli altri. Proposta: prima quelli che nessun cantiere aperto tocca (`catalogo`,
`pagamenti`, `config`, `magazzino`, `documenti`: 31 funzioni, forse due giri), poi `script` e `pratiche`, per
ultimo `anagrafiche`, dove lavora `brief-db-accessi-area-clienti` e dove una funzione riaperta da lui esce da
sola.

## 5. Chiusura (2026-12-04)

La `/verifica-db` del giro di `anagrafiche` (Tid) non ha trovato difetti. Sul vivo, dopo `20261204-15` e `-16`, il
conteggio è a zero in tutti gli schemi, sia per le chiamate dirette al log sia per i chiamanti di un involucro: da 151
funzioni il 2026-11-29 e 137 il 2026-12-03, con dieci changeSet (`20261204-01 … -03`, `-07 … -16`, senza i `-04`,
`-05`, `-06` dell'altra sessione).

Nello stesso giro:

- `linee-guida-sql` §5 e la guida degli errori non dicono più «le funzioni vive si correggono quando un lavoro le
  riapre»: nessuna lo fa, e il presidio nomina tutte e due le regole del cancello;
- i commenti delle due regole in `scripts/guardrail_forme_changeset.py`, che rimandavano ai giri da fare;
- la voce esce dal registro dei residui e da PROJECT_CONTEXT.

**Nessun residuo.** `anagrafiche.fn_consuma_plafond_titolo_iva_righe` e `fn_restituisci_plafond_nota_credito` (§3.3)
usano `p_tx_id` anche per scrivere il movimento, e nessuna funzione del database le chiama (riletto sul vivo il
2026-12-04): le chiama l'applicazione. Se il movimento debba portare il `tx_id` passato o la transazione in
corso è una domanda del modello dei titoli IVA, non di questa regola, e lato DB non lascia chiamanti da correggere.

