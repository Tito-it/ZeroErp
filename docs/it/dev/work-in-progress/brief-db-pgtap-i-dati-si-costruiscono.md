# Brief DB — I pgTAP si costruiscono i dati: i test che restano

## ⏭️ Chi riparte — aggiornato al 2026-12-29

**Riparte: Tid, quando vuole riaprirlo.** Il lavoro è a gruppi, ognuno si chiude da solo. Sedici test sono già
riscritti (2026-12-29, §3); restano i 22 file del §4 e i salti nascosti del §5.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Il via a un gruppo del §4 | §4 | — |
| 2 | sessione DB | Riscrive il gruppo e lo prova: scratch vuoto, mutazione | §2 | 1 |
| 3 | Tid | La corsa su dbdev del gruppo | §2 | 2 |
| 4 | sessione DB | Toglie i file dal §4, aggiorna i conteggi in `qualita-db-indicatori.md` | §4 | 3 |
| 5 | Tid | Archiviazione, a elenco vuoto | — | 4 |

Decisioni aperte di Tid: nessuna. La regola è decisa (2026-12-29): un test si costruisce sempre i suoi dati.

> **Origine:** voce D7 di
> [migliorie-generali-da-test-valutazione](../work-done/2026/migliorie-generali-da-test-valutazione.md); richiesta di Tid
> del 2026-12-29.
> **Brief vicini verificati:** nessuno sullo stesso tema. Il precedente è
> [brief-db-fixture-che-costruiscono-giro-2](../work-done/2026/brief-db-fixture-che-costruiscono-giro-2.md), chiuso: ha
> costruito i builder. Le altre voci di D7 (i 12 rossi noti della CI, i file `owner`, i due cancelli) restano nel
> [registro dei residui](registro-residui-aperti.md).
> **Guide verificate:** [come si scrive un pgTAP](../../guide/pgtap-come-si-scrive-un-test.md), **aggiornata** con la
> regola. Le guide di dominio si leggono al gruppo che le tocca (`scripts/guide_coinvolte.py` sui file del gruppo).

---

## 1. Il problema

Questi test cercano clienti, commesse o righe nel database invece di costruirli. Su un database vuoto (la CI,
un'installazione nuova) non trovano niente e saltano il controllo: il file risulta verde senza averlo provato.

## 2. Come si riscrive un test

1. **Si costruisce** coi builder `dbops.fn_pgtap_*` (tabella nella guida, §«Il mondo si costruisce»). Fin qui sono
   bastati quelli esistenti: nessun changeSet.
2. **Si toglie ogni salto.** `skip()` resta solo se manca un pezzo dell'ambiente o se il modello non ammette più il
   caso, col motivo scritto. Mai `pass('SKIP …')` o `CASE … THEN true`.
3. **Un rifiuto asserisce il codice** (`dbops.fn_pgtap_codice_errore`). Un `P0001` generico è verde anche per un
   permesso negato.
4. **Un permesso si concede prima** (`fn_pgtap_concedi_azione`): i verbi lo chiedono prima dei motivi.
5. **Una scrittura ammessa si rilegge**, e un conteggio di violazioni dice anche che i soggetti ci sono: zero su zero
   non prova niente.
6. **Si prova** sullo scratch senza dati, come applicazione (`PGTAP_ENV_FILE=db/internal.ruoli.env
   scripts/testpgtap.sh <file>`), poi con una mutazione: si altera la regola in un changeSet di prova
   (`scripts/prova_changeset.py <yaml> --pgtap <file>`) e il test deve diventare rosso. La corsa su dbdev è di Tid.

⚠️ `testpgtap.sh` riassume gli `skip` in un numero. Per leggerne i motivi serve `pg_prove -v`.

⚠️ **Un articolo creato e cercato nella stessa istruzione non si vede**: il builder scrive, e la `JOIN` legge la
fotografia di prima. Zero righe, senza errori. Il builder va in un'istruzione a parte.

## 3. Già riscritti (2026-12-29)

Verdi sullo scratch vuoto e su dbdev.

| Gruppo | File |
| --- | --- |
| giornale eventi | `vendite/test-event-log-append-only`, `-deriva-scope`, `-function-v1` |
| lotti e fatture | `vendite/test-available-actions-lotto-v1`, `-elimina-fattura-da-lotto-v1`, `-fn-prepare-sdi-payload-v1` |
| code | `dbops/test-coda-archiviazione`, `dbops/test-vw-fatture-stampa-coda-da-guardare` |
| componenti delle righe | `vendite/test-contratti-righe-componenti-v1`, `-ddt-`, `-ordini-`, `-preventivi-` |
| contratti | `vendite/test-bozza-non-operativa-e-preview-contratto-v1`, `-contratti-righe-guard-pending-v1` |
| altri | `shop/test-canale-origine-immutable`, `script/test-capability-motivi-e-nessuna-azione-v1` |

## 4. Quelli che restano: 22 file, 55 controlli

Misura del 2026-12-29 sullo scratch senza dati (all'inizio erano 37 file e 128 controlli). «Salta» = controlli saltati
sul totale del file. 🔴 = già fra i rossi noti della CI (`db/pgtap/baseline-rossi-ci.tsv`).

### Gruppo A — listini, kit e contratti

- [ ] 🔴 `vendite/test-fn-contratto-righe-preview-nuovi-campi-v1` — 6/8: righe da listino e in eccezione, tre articoli
- [ ] `vendite/test-guard-esclusione-figlio-bundle-v1` — 3/5: un kit a listino coi suoi componenti, un articolo singolo
- [ ] `vendite/test-fn-init-componenti-jsonb-override-v1` — 2/5: una riga con un kit, con e senza componenti
- [ ] `script/test-componenti-helpers-v1` — 3/12: righe con e senza kit, distinta esposta (e un salto nascosto, §5)
- [ ] `vendite/offerte_commerciali/test_offerte_eccezioni_qta_from_operativa` — 1/13: un'unità operativa con fattore diverso da 1

### Gruppo B — commesse, documenti e legami

- [ ] 🔴 `vendite/test-af-emit-batch-marchio-v1` — 6/8: una commessa con lavoro approvato e non emesso
- [ ] `vendite/test-registro-documento-previsto-v1` — 3/11: due utility, un gruppo con più sezionali
- [ ] `vendite/test-documento-lineage-v1` — 3/48: ⚠️ cerca il preventivo `PRV0000185` e la commessa 186 di dbdev; una nota di credito
- [ ] `vendite/test-documento-lineage-seminata-v1` — 1/22: gli archi della lineage (oggi letti dai dati vivi)
- [ ] `vendite/test-colonne-lineage-liste-v1` — 1/47: un preventivo con pratica, frontiera e fase
- [ ] `vendite/test-ponte-riconsegna-copre-riga-v1` — 1/2: una ri-consegna (`fn_pgtap_crea_ddt_riconsegna`)
- [ ] `vendite/test-indirizzi-documenti-simmetria-v1` — 2/14: un indirizzo risolvibile
- [ ] `vendite/test-offerta-righe-espanse` — 1/10: un'offerta

### Gruppo C — anagrafiche, accessi e pratiche

- [ ] 🔴 `anagrafiche/test-sync-auth-user-is-active-multi-role` — 7/11: due clienti e un fornitore senza veste
- [ ] `anagrafiche/test-emittenti-fiscali` — 5/15: un billing account
- [ ] `anagrafiche/test-emittente-denominazione-da-soggetto-v1` — 1/14: un operatore che soddisfi i guard del profilo
- [ ] `script/test-fn-get-uo-id-for-user` — 2/7: un utente con la sola veste cliente, un operatore con la sua unità
- [ ] `script/test-guard-emittente-senza-utente` — 1/10: una seconda azienda
- [ ] `script/test-fn-audit-summary` — 1/7: una riga di storico
- [ ] `pratiche/test-coda-esclude-pratiche-terminali` — 2/5: una risorsa umana
- [ ] `pratiche/test-lista-pratiche-contesto` — 1/8: un'istanza utility
- [ ] `config/test-fn-get-parameter-full-categoria-cliente-v1` — 2/10: un gruppo Django (⚠️ da valutare se è ambiente)

Da dove partire: i tre 🔴, che oltre a saltare falliscono in CI, e chi salta metà file o più.

## 5. I salti nascosti

`pass('SKIP …')` e `CASE … THEN true` non passano da `skip()`: contano come provati, e la misura del §4 non li vede.

- [x] `script/test-capability-motivi-e-nessuna-azione-v1` — 12/13, riscritto (2026-12-29)
- [ ] 🔴 `script/test-capability-annulla-aspetto-e-stato-leggibile-v1` — 4/10
- [ ] `anagrafiche/test-stradario-riclassificazione-unico` — 1/13
- [ ] `anagrafiche/test-simula-subentro` — due `THEN true` se il subentro non ha chiuso nessun cliente, da leggere
- [ ] `script/test-componenti-helpers-v1` — un `THEN TRUE`, da leggere col gruppo A

La ricerca è per testo, quindi può averne persi: a ogni gruppo si rilegge il file intero.

## 6. Fuori da qui

I salti con un motivo valido (23 file: `dblink`, pgAgent, ruoli, casi che il modello non ammette più) restano come sono.
