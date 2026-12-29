# Brief DB — I pgTAP si costruiscono i dati: i test che restano

## ✅ Chiuso e archiviato — 2026-12-29

**Riparte: nessuno, da qui.** 25 file riscritti e `20261228-13` applicato. La suite pgTAP intera l'ha lanciata Tid
(2026-12-29): una regressione, `script/test-fn-veste-utilizzabile-v1`, che non viene da questo lavoro. Il suo elenco di chi
legge la veste non nominava `script.fn_get_identita_soggetti_perimetro`, nata il 27-12 con l'immagine del soggetto:
aggiunta, il file è verde (28 su 28).

Nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md), alla voce D7, i salti nascosti che la
ricerca del §5 può aver perso. I quattro rossi corretti sono usciti dal registro della CI con la corsa `52522021807`
(2026-12-29).

> **Origine:** voce D7 di
> [migliorie-generali-da-test-valutazione](migliorie-generali-da-test-valutazione.md); richiesta di Tid
> del 2026-12-29.
> **Brief vicini verificati:** nessuno sullo stesso tema. Il precedente è
> [brief-db-fixture-che-costruiscono-giro-2](brief-db-fixture-che-costruiscono-giro-2.md), chiuso: ha
> costruito i builder. Le altre voci di D7 (i 12 rossi noti della CI, i file `owner`, i due cancelli) restano nel
> [registro dei residui](../../work-in-progress/registro-residui-aperti.md).
> **Guide verificate:** [come si scrive un pgTAP](../../../guide/pgtap-come-si-scrive-un-test.md), **aggiornata** con la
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

## 4. I tre gruppi: 22 file, riscritti il 2026-12-29

`[x]` = verde sullo scratch vuoto senza salti, e rosso dove deve con le mutazioni. Verdi anche su dbdev (Tid, 2026-12-29).

Misura del 2026-12-29 sullo scratch senza dati (all'inizio erano 37 file e 128 controlli). «Salta» = controlli saltati
sul totale del file. 🔴 = già fra i rossi noti della CI (`db/pgtap/baseline-rossi-ci.tsv`).

### Gruppo A — listini, kit e contratti

- [x] 🔴 `vendite/test-fn-contratto-righe-preview-nuovi-campi-v1` — 6/8: righe da listino e in eccezione, tre articoli
- [x] `vendite/test-guard-esclusione-figlio-bundle-v1` — 3/5: un kit a listino coi suoi componenti, un articolo singolo
- [x] `vendite/test-fn-init-componenti-jsonb-override-v1` — 2/5: una riga con un kit, con e senza componenti
- [x] `script/test-componenti-helpers-v1` — 3/12: righe con e senza kit, distinta esposta (e un salto nascosto, §5)
- [x] `vendite/offerte_commerciali/test_offerte_eccezioni_qta_from_operativa` — 1/13: un'unità operativa con fattore diverso da 1

### Gruppo B — commesse, documenti e legami

- [x] 🔴 `vendite/test-af-emit-batch-marchio-v1` — 6/8: una commessa con lavoro approvato e non emesso
- [x] `vendite/test-registro-documento-previsto-v1` — 3/11: due utility, un gruppo con più sezionali
- [x] `vendite/test-documento-lineage-v1` — 3/48: ⚠️ cerca il preventivo `PRV0000185` e la commessa 186 di dbdev; una nota di credito
- [x] `vendite/test-documento-lineage-seminata-v1` — 1/22: gli archi della lineage (oggi letti dai dati vivi)
- [x] `vendite/test-colonne-lineage-liste-v1` — 1/47: un preventivo con pratica, frontiera e fase
- [x] `vendite/test-ponte-riconsegna-copre-riga-v1` — 1/2: una ri-consegna (`fn_pgtap_crea_ddt_riconsegna`)
- [x] `vendite/test-indirizzi-documenti-simmetria-v1` — 2/14: un indirizzo risolvibile
- [x] `vendite/test-offerta-righe-espanse` — 1/10: un'offerta

### Gruppo C — anagrafiche, accessi e pratiche

- [x] 🔴 `anagrafiche/test-sync-auth-user-is-active-multi-role` — 7/11: due clienti e un fornitore senza veste
- [x] `anagrafiche/test-emittenti-fiscali` — 5/15: un billing account
- [x] `anagrafiche/test-emittente-denominazione-da-soggetto-v1` — 1/14: un operatore che soddisfi i guard del profilo
- [x] `script/test-fn-get-uo-id-for-user` — 2/7: un utente con la sola veste cliente, un operatore con la sua unità
- [x] `script/test-guard-emittente-senza-utente` — 1/10: una seconda azienda
- [x] `script/test-fn-audit-summary` — 1/7: una riga di storico
- [x] `pratiche/test-coda-esclude-pratiche-terminali` — 2/5: una risorsa umana
- [x] `pratiche/test-lista-pratiche-contesto` — 1/8: un'istanza utility
- [x] `config/test-fn-get-parameter-full-categoria-cliente-v1` — 2/10: un gruppo Django (⚠️ da valutare se è ambiente)

Che cosa è emerso riscrivendoli:

- `test-componenti-helpers-v1` dichiarava provata una regola ritirata il 2026-05-13 (il componente nascosto rifiutato):
  ora prova quella di oggi, il componente nascosto è ammesso.
- `test-sync-auth-user-is-active-multi-role` era rosso in CI anche per un confronto sbagliato (`t` contro `true`).
- `test-emittenti-fiscali` costruiva soggetti e collegamenti che un `COMMIT` avrebbe rifiutato, e per questo rinunciava ai
  vincoli differiti: ora li esercita. Un controllo in meno (14), quello sul catalogo della vecchia fixture.
- `test-documento-lineage-v1` ha un controllo in più (49): gli invarianti hanno davvero archi da guardare.
- `test-fn-get-uo-id-for-user`: tolto il filtro sulla veste, il caso 2 resterebbe verde. Un ruolo cliente non ha un
  rapporto di lavoro, quindi il modello non dà un caso che distingua il filtro.
- La catena bolla → fattura → reso → nota di credito è scritta in due file della lineage. Alla terza volta conviene un builder.

## 5. I salti nascosti

`pass('SKIP …')` e `CASE … THEN true` non passano da `skip()`: contano come provati, e la misura del §4 non li vede.

- [x] `script/test-capability-motivi-e-nessuna-azione-v1` — 12/13, riscritto (2026-12-29)
- [x] 🔴 `script/test-capability-annulla-aspetto-e-stato-leggibile-v1` — 4/10: otto domini costruiti; il 9 resta rosso (§7)
- [x] `config/test-stradario-riclassificazione-unico` — 1/13
- [x] `anagrafiche/test-simula-subentro` — due `THEN true` tolti (24 controlli): la chiusura vera era già provata più giù
- [x] `script/test-componenti-helpers-v1` — riscritto col gruppo A: aveva anche tre `pass()` e un `OR TRUE`

⚠️ La ricerca era per testo, quindi negli altri file può averne persi.

## 6. Fuori da qui

I salti con un motivo valido (23 file: `dblink`, pgAgent, ruoli, casi che il modello non ammette più) restano come sono.

## 7. ⚠️ Il seed rimette `severity` sull'offerta

`script/test-capability-annulla-aspetto-e-stato-leggibile-v1`, test 9: nessuna transizione deve portare `icon` o
`severity`, perché il colore lo sceglie il frontend (Tid, 2026-09-28). Su un database costruito da zero la riga 1 di
`config.stati_doc_offerte_transizioni` («Emetti» dell'offerta) ha ancora `severity: info`.

- **Causa.** Il CSV è pulito. Ma `20260528-03-update-stati-doc-offerte-transizioni-severity-emetti` gira dopo il suo
  caricamento e la riscrive. Il file è già pushato, quindi non si modifica.
- **Danno: classe C.** `fn_available_actions_offerta` non deve emettere `severity`, e il test 4 lo conferma: resta un
  dato che nessuno usa. In CI però è un rosso fisso.
- **Rimedio** (via di Tid, 2026-12-29): `20261228-13-riancora-mirror-stati-doc-offerte-transizioni` ricarica lo stesso CSV
  dopo quel file. È la forma della §11.2 per un SQL storico che sovrascrive un CSV. La prima proposta, un `UPDATE` che
  toglie la chiave, è scartata: sarebbe stata una terza sorgente sulla stessa riga.
- **Prova.** Le sette righe del CSV riscritte in transazione sullo scratch, poi il file di test: 10 su 10. Poi applicato: sullo
  scratch la chiave non c'è più.
