# Brief DB — Il `tx_id` che un guard dà all'errore: la bonifica, schema per schema

## ⏭️ Chi riparte — aggiornato al 2026-12-04

**Riparte: Tid**, con la PR del giro `vendite` (committato il 2026-12-04, doc rigenerata) e la decisione D-TG-1:
lo schema successivo (§4).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ apply su dbdev di `20261204-01 … -03`, pgTAP di §2.3 (2026-12-04) | dbdev | — |
| 2 | sessione DB | ✅ `/verifica-db` in una sessione nuova (2026-12-04, §2.5) | i tre YAML | 1 |
| 3 | sessione DB | ✅ doc rigenerata (Tid), commit (2026-12-04) | §2.4 | 2 |
| 4 | Tid | lo schema successivo (§3, D-TG-1) | — | 3 |
| 5 | sessione DB | gli altri schemi, un giro ciascuno | §3 | 4 |
| 6 | sessione DB | chiusura: la voce esce dal registro dei residui e da PROJECT_CONTEXT, il brief va in `work-done/` | — | 5 |

**Decisioni aperte di Tid:** D-TG-1 (§4). **Da committare:** niente; il push e la PR li fa Tid.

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
[Messaggi di Errore](../../guide/Messaggi-di-Errore-e-Generazione-Log.md) e in `linee-guida-sql` §5: **coerenti**,
il giro le applica. I 40 nomi orfani sono guard e verbi interni, non concetti del dominio.

## 0. Il piano da percorrere

**Fase 1 — `vendite`** (55 funzioni, §2)

- [x] censimento sul vivo e corpi corretti (2026-12-04)
- [x] tre changeSet `20261204-01 … -03`, provati sullo scratch (2026-12-04)
- [x] apply su dbdev e pgTAP verdi (Tid, 2026-12-04)
- [x] `/verifica-db`, nessun difetto (§2.5) — 2026-12-04
- [x] conteggio riletto, doc rigenerata, commit (2026-12-04)

**Fase 2 — gli altri schemi** (§3)

- [ ] `anagrafiche` (25)
- [ ] `script` (14)
- [ ] `pratiche` (10)
- [ ] `catalogo` (9)
- [ ] `pagamenti` (8)
- [ ] `config` (7)
- [ ] `magazzino` (5)
- [ ] `documenti` (2)

**Fase 3 — chiusura**

- [ ] il conteggio sul vivo a zero, la voce esce dal registro dei residui e da PROJECT_CONTEXT
- [ ] suite pgTAP intera, archiviazione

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

Al 2026-12-04, sul vivo, dopo il giro di `vendite`: `anagrafiche` 25, `script` 14, `pratiche` 10, `catalogo` 9, `pagamenti` 8, `config` 7,
`magazzino` 5, `documenti` 2. L'elenco per nome è al §8 del brief d'origine, meno le corrette (le 14 del registro dei
residui e le due di §2.4). Ogni giro rilegge prima il suo schema sul vivo: l'elenco cala anche per conto suo, quando un cantiere
riapre una funzione.

## 4. Decisioni aperte

**D-TG-1 — Lo schema dopo `vendite`.** Proposta: prima quelli che nessun cantiere aperto tocca (`catalogo`,
`pagamenti`, `config`, `magazzino`, `documenti`: 31 funzioni, forse due giri), poi `script` e `pratiche`, per
ultimo `anagrafiche`, dove lavora `brief-db-accessi-area-clienti` e dove una funzione riaperta da lui esce da
sola.
