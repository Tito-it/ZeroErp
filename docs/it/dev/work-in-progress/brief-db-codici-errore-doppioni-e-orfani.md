# Brief DB — Codici errore: i doppioni da unificare e i codici che nessuno solleva

## ⏭️ Chi riparte — aggiornato al 2026-12-14

**Riparte: la sessione DB**, col giro B (§6.2: i cinque codici BE lasciati, ora che nessuno li solleva più) e col
giro C (§6.3, da disegnare), e con la richiesta R-D del BE (§4.5: `E_DATABASE` ed `E_PIPELINE` a classe `TECNICO`, e
due `note` da riscrivere). Il team BE/FE ha fatto R-A, R-B e R-C (2026-12-14, esito in §4.4), e la `/verifica` del suo
lavoro (2026-12-14); il passaggio del BE alla regola per classe **aspetta** l'apply di R-D. Resta di Tid il
`/verifica-db` del giro A, in una sessione nuova.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Il censimento: coppie simili, sedi, `note`, storia git; elenco chiuso (2026-12-14) | §2, §3 | — |
| 2 | ✅ Tid | Il via al giro A; D-1 … D-4 come raccomandato (2026-12-14) | §5 | 1 |
| 3 | ✅ sessione DB | Giro A: 15 codici ritirati, la frase di D-2 (a), la guida `gestione-preventivi`; provato sullo scratch (2026-12-14) | §6.1 | 2 |
| 4 | ✅ Tid | Apply del giro A, pgTAP verdi, doc rigenerata (2026-12-14); resta `/verifica-db` | §6.1 | 3 |
| 5 | ✅ team BE/FE | R-A: policy rigenerate, ripiego, override e pagine dei 15 codici (2026-12-14) | §4.1, §4.4 | 4 |
| 6 | ✅ team BE/FE | R-B: i quattro doppioni sul codice DB, `push_a_commessa` sul codice dello smistamento (2026-12-14) | §4.2, §4.4 | 4 |
| 6-bis | ✅ team BE/FE | R-C: `E_UI_EXPORT_FAILED` sollevato dove la pagina lo promette (2026-12-14) | §4.3, §4.4 | 2 |
| 7 | sessione DB ⏭️ | Giro B: ritiro dei cinque codici BE lasciati | §6.2 | 6 |
| 8 | sessione DB ⏭️ | Giro C: D-4 (b), il guard che dice `E_FONDO_MOTIVO_OBBLIGATORIO` prima del CHECK | §6.3 | 2 |
| 8-bis | sessione DB ⏭️ | R-D: `E_DATABASE` ed `E_PIPELINE` a `TECNICO`, le due `note` che promettono il dettaglio visibile | §4.5 | — |
| 8-ter | team BE/FE | R-D lato BE: il dettaglio si maschera per classe `TECNICO`, non per tre codici scritti a mano | §4.5 | 8-bis |
| 9 | sessione DB | Verifica dei ritorni, archiviazione | — | 5, 6-bis, 7, 8, 8-ter |

**Decisioni aperte di Tid:** nessuna. D-1 … D-4 decise il 2026-12-14 («come raccomandato», §5); D-5 (§4.5) decisa
lo stesso giorno, col DB che cambia per primo. Su D-3 la
raccomandazione era per codice: ritiro per due, costruzione per `E_UI_EXPORT_FAILED`. Così è registrata.
**Da committare:** il lavoro BE/FE di R-A, R-B e R-C (§4.4) e questo brief, su `dev/backend-tid` (2026-12-14). Il giro
A è già nel merge #460.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-14. **A chi:** Tid, team DB, team BE/FE.
> **Origine:** domanda di Tid, 2026-12-14: *«nei messaggi ce ne sono di duplicati / simili che potrebbero avere lo
> stesso significato e di conseguenza si possono unificare? escludendo quelli ritirati»*. Dopo il primo esito, il via
> a richiesta BE, verifica degli orfani e brief.
> **Brief vicini verificati:** nessuno aperto in `work-in-progress/` tocca il catalogo dei codici. Fra gli
> archiviati,
> [brief-db-padre-inesistente-prima-della-fk](../work-done/2026/brief-db-padre-inesistente-prima-della-fk.md)
> (2026-12-04) ha già deciso su `E_ANAG_FK` ed `E_VENDITE_FK`: restano, e qui non si riaprono (§3.1).
> [brief-db-ritiro-handler-monolitico-push-preventivo](../work-done/2026/brief-db-ritiro-handler-monolitico-push-preventivo.md)
> ha tolto la sede di tre codici che sono rimasti vivi a catalogo (§2.2).
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti config.codici_errore config.messaggi_errore`):
> [Messaggi-di-Errore-e-Generazione-Log](../../guide/Messaggi-di-Errore-e-Generazione-Log.md) **coerente**: il
> ritiro sta su `codici_errore.obsoleto_dal`, la riga non si cancella; un codice per condizione, gli accumulatori si
> spezzano e non si fondono. [presidi-e-registri-del-debito](../../guide/presidi-e-registri-del-debito.md)
> **coerente** (il ritiro di un codice è `obsoleto_dal`). [gestione-preventivi](../../guide/gestione-preventivi.md)
> **indietro**: la tabella dei codici di `CONFERMA_VENDITA` elenca tre codici che nessuno solleva più dal 2026-07-02,
> e un quarto (`E_VENDITA_PREVENTIVO_NON_ACCETTATO`) che a catalogo non c'è, e il §8 descrive ancora l'orchestratore
> ritirato: riallineata nel giro A (2026-12-14, §6.1).
> `emittenti-fiscali`, `gestione-contratti`, `gestione-offerte-commerciali`, `gestione-ordini`, `messaggi-audit`
> **coerenti**: non nominano nessuno dei codici toccati, salvo `gestione-ordini`, che cita
> `E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO` per lo smistamento a ordine, e resta vero con D-2 (a).

## 0. Il piano da percorrere

**Fase 1: censimento**
- [x] Coppie simili sui 1256 codici vivi, verifica di sede e `note` (2026-12-14) → §2, §3
- [x] I codici che nessuno solleva, verificati uno per uno con la storia git (2026-12-14) → §2.2

**Fase 2: giro A (i codici che nessuno solleva)**
- [x] Il via di Tid; D-1 … D-4 (2026-12-14)
- [x] I 13 codici di §2.2 (a) e i due di D-3 (a) ritirati nel CSV, con la nota del ritiro (2026-12-14) → §6.1
- [x] La frase neutra di `E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO` (D-2 (a)) (2026-12-14) → §6.1
- [x] La guida `gestione-preventivi` riallineata (2026-12-14)
- [x] Prova sullo scratch: cancello dei codici errore, pgTAP del ritiro e dello smistamento a ordine (2026-12-14) → §6.1
- [x] Apply su dbdev, pgTAP verdi, doc rigenerata (Tid, 2026-12-14)
- [ ] `/verifica-db` del giro A
- [x] R-A del team BE/FE (2026-12-14) → §4.4

**Fase 3: giro B (i doppioni)**
- [x] D-1 (a), D-2 (a) (2026-12-14)
- [x] R-B del team BE/FE (2026-12-14) → §4.4
- [ ] I cinque codici BE lasciati, ritirati → §6.2

**Fase 4: giro C (la richiesta mai evasa, il codice promesso da costruire)**
- [x] D-3, D-4 (2026-12-14)
- [ ] D-4 (b): il guard del motivo del fondo, disegno e costruzione → §6.3
- [x] R-C del team BE/FE (2026-12-14) → §4.4

**Fase 4-bis: R-D (la classe `TECNICO` decide il dettaglio)**
- [x] D-5: il via di Tid, il DB per primo (2026-12-14) → §4.5
- [ ] Lato DB: `E_DATABASE` ed `E_PIPELINE` a `TECNICO`, le due `note` riscritte → §4.5
- [ ] Lato BE, dopo l'apply: regola per classe, presidi, pagine → §4.5

**Fase 5: chiusura**
- [ ] Verifica dei ritorni BE/FE, archiviazione

## 1. Come si è misurato

Catalogo di dbdev, 2026-12-14: 1397 codici, 141 ritirati, **1256 vivi**. Su questi si sono confrontati il testo
italiano (parole normalizzate, segnaposto tolti) e il nome. Ne sono uscite **313 coppie** simili, lette una per una.

Per ciascun codice sospetto si è cercato chi lo solleva:
- i corpi delle funzioni: `prosrc` **e**, per le funzioni `BEGIN ATOMIC`, `pg_get_functiondef`. Il primo giro
  guardava solo `prosrc`, e perdeva `script.fn_check_offerta_kit_con_componenti`;
- gli argomenti dei trigger (`pg_trigger.tgargs`). I codici lì sono separati da `\000`, e una ricerca a confine di
  parola sul testo grezzo li manca. Il primo giro ne ha persi sette così, fra cui `E_DOC_EMITTENTE_FUORI_BOZZA`;
- le viste, i vincoli e i registri con una colonna di codici (`dbops.automation_lock_columns.error_code` e simili);
- il backend e il frontend, esclusi i quattro moduli di `core/services` che elencano tutti i codici
  (`error_policies_generated`, `error_policies`, `error_messages_fallback`, `error_ui_overrides`);
- le `note` di `config.codici_errore` e i commenti nel codice, per le scelte già dichiarate.

## 2. Che cosa si unifica o si ritira

### 2.1 Quattro doppioni: lo stesso «non trovato», detto dal BE e dal DB

Stessa entità, stessa condizione, stessa classe (`NON_TROVATO`). Il DB solleva il suo codice nei verbi, e il BE ne
ha coniato un secondo per i propri controlli preliminari e per le letture per id.

| Codice BE (si ritira) | Codice DB (resta) | Verifica |
| --- | --- | --- |
| `E_COMMESSA_NOT_FOUND` | `E_COMMESSA_NON_TROVATA` | `commesse_service.py:615` e `:704` citano già il codice DB come quello che risponde |
| `E_PREV_RIGA_NOT_FOUND` | `E_PREVENTIVO_RIGA_NON_TROVATA` | La riga di `vendite.preventivi_righe`, sollevata da `fn_documento_riga_scambia` e `fn_preventivo_riga_componenti_init` |
| `E_CATALOGO_ARTICOLO_NOT_FOUND` | `E_ARTICOLO_NOT_FOUND` | Lo stesso articolo, nello stesso `catalogo_service` |
| `E_PIPELINE_LOTTO_NOT_FOUND` | `E_LOTTO_NON_TROVATO` | `get_lotto_context` legge `vendite.fatturazione_lotti`: è il lotto di fatturazione dei 17 lettori DB |

⚠️ **Non è un doppione** `E_MAG_LOTTO_NON_TROVATO`: è il lotto di **magazzino**, un'altra entità con lo stesso nome.

### 2.2 I 17 codici vivi che nessuno solleva

**(a) Si ritirano: 13.** Nessun punto li solleva, e la storia dice quando è sparita la sede.

| Codice | Che cosa è successo |
| --- | --- |
| `E_ADMIN_ULTIMO` | Sostituito da `E_PROFILO_ULTIMO_SUPER_ADMIN` (`cece364968`, 2026-04-29, multi-face fase 1) |
| `E_ATTIVAZIONE_SHOP_CROSS` | Il BE l'ha ritirato col gesto cross-veste il 2026-12-04 (`api_invito_portale_shop.md`), ma a catalogo è rimasto vivo; il percorso risponde `E_ATTIVAZIONE_SHOP` |
| `E_ATTIVITA_LOTTO_NOT_FOUND` | Pipeline sulle attività da fatturare, tolta dal BE il 2026-02-27 (`bf4921705d`) |
| `E_ATTIVITA_PIPELINE` | Stessa pipeline, 2026-02-26 |
| `E_COMMESSA_ROOT_CONFLITTO` | Uscito da `fn_link_commessa_sorgente` col modello multi-sorgente (2026-07-27); il pgTAP lo nomina solo in un commento («no …») |
| `E_PREZZO_LISTINO_AMBIGUO` | Uscito da `fn_resolve_prezzo_listino` quando le versioni hanno smesso di sovrapporsi (2026-04-12) |
| `E_SORG_KEYSEL` | Uscito da `fn_link_commessa_sorgente` col lotto R della sorgente di documento e riga (2026-11-07) |
| `E_VENDITA_COMPETENZA_RICHIESTA` | Handler monolitico `push_preventivo` ritirato il 2026-07-02 |
| `E_VENDITA_PARAM_MODALITA_FATTURAZIONE_INVALIDA` | Stesso handler, 2026-07-02 |
| `E_VENDITA_PREVENTIVO_GIA_PUSHATO` | Stesso handler, 2026-07-02 |
| `E_VENDITE_LISTINO_ASSOCIAZIONE_NOT_FOUND` | Uscito dal BE dei listini il 2026-04-15 |
| `E_NOTA_DUPLICATO` | Mai sollevato: è entrato col seed del catalogo (2026-08-03) da un elenco di codici dichiarati |
| `E_VENDITE_RIALLINEAMENTO_VERSIONE_CAMBIATA` | Mai sollevato, come sopra; ha ancora una voce in `error_ui_overrides` |

⚠️ **I tre `E_VENDITA_*` erano già stati esaminati ad agosto, e quella decisione qui si revoca.** Il piano del
cantiere sulle classi
([piano-db-classe-codici-errore](../work-done/2026/piano-db-classe-codici-errore.md), D-2) li aveva **classificati e
non ritirati**, giudicandoli «progettati, mai cablati»: `push_preventivo_handler.md` sembrava un documento di
disegno, e ritirarli avrebbe rotto il lavoro di qualcun altro. La premessa era falsa. Quel censimento cercava la sede
solo nei changeSet, ma l'handler era Python: `vendite/handlers/push_preventivo_handler.py` li sollevava dal
2026-06-09 (`a95d624427`) al 2026-07-02, quando è stato tolto (`2a0fffb224`). Erano superati già ad agosto, non da
costruire. La nota del CSV («Progettato mai cablato… Classificato, non ritirato.») è sostituita da quella del ritiro.

**(b) Promessi dalla documentazione, mai sollevati: 3.** Ritirarli smentisce una pagina, per questo decide Tid (D-3).
Deciso il 2026-12-14: `E_PREV_REVISIONE_ATTIVA` ed `E_DOCUMENTI_DENIED` si ritirano (nel giro A), e
`E_UI_EXPORT_FAILED` lo costruisce il BE (R-C).

| Codice | Chi lo promette |
| --- | --- |
| `E_UI_EXPORT_FAILED` | `api.md` §Export liste: il 500 quando la generazione del file fallisce. Nessun punto lo solleva |
| `E_PREV_REVISIONE_ATTIVA` | `backend/vendite/manual/api_preventivi.md` (righe 274 e 893) |
| `E_DOCUMENTI_DENIED` | Catalogo BB backend, riga 1422: «(futuro: comandi versione su stato non ammesso)» |

**(c) Una richiesta mai evasa: 1.** `E_FONDO_MOTIVO_OBBLIGATORIO` è nato il 2026-08-15 per la violazione di
`chk_fondi_source_motivo_obbligatorio`. Il changeSet `20260815-14` chiedeva al BE di tradurre la violazione su
questo codice, col campo `motivo`. Il BE non l'ha fatto: oggi un fondo manuale senza motivo non esce con questo
codice. Deciso il 2026-12-14, D-4 (b): lo dice il DB, con un guard prima del CHECK (giro C, §6.3).

### 2.3 Un codice con la frase sbagliata, e il suo gemello esiste già

`E_PREV_STATO_TRANSIZIONE` ha una sola sede, `preventivi_service.push_a_commessa` (riga 1975): il preventivo non è
`ACCETTATO`, quindi non si manda in commessa. Lì non c'è nessuna transizione di stato, eppure il catalogo dice
*«Transizione di stato preventivo non ammessa»*. Per la stessa condizione verso l'ordine esiste già
`E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO` (`fn_push_preventivo_a_ordine`), con la frase *«…impossibile generare
un ordine»*. Deciso il 2026-12-14, D-2 (a): `push_a_commessa` passa a quel codice, la cui frase nel giro A smette di
nominare solo l'ordine.

## 3. Che cosa resta com'è, e perché

Questi casi sembrano doppioni, ma la separazione è voluta e scritta. Non si riaprono.

### 3.1 Già deciso altrove

- **`E_ANAG_FK`, `E_VENDITE_FK`**: il 2026-12-04 il brief del padre inesistente li ha tenuti apposta. Coprono le FK
  a più colonne (le coppie del BA), la cancellazione del padre e gli autoriferimenti, e ogni sede passa una frase
  propria. Il loro posto non lo può prendere `E_PADRE_INESISTENTE`.
- **I sei `*_CHIAMATA_NON_VALIDA`, uno per schema**: gemelli voluti. `E_PARAMETRO_INVALIDO` è uno split rimandato e
  non si riusa (D11 del cantiere della classe dei codici). Lo dicono le `note` di ognuno.
- **I `*_VALIDATION` / `*_VALIDAZIONE`, uno per dominio**: la nota di `E_PAGAMENTI_VALIDATION` dice perché, il codice
  deve dire di chi è il form che ha respinto.
- **`E_DB_ROLE_UNSAFE` / `E_GUC_RESET_FAILED`**: la frase è volutamente uguale e generica, il dettaglio va nel log.
- **`E_PRICING_SCONTO_ECCESSIVO` / `E_PRICING_MAGGIORAZIONE_ECCESSIVA`**: stessa frase per scelta (2026-05-20), la
  direzione sta nel codice e nel dettaglio.
- **`E_DOCUMENTO_` / `E_FATTURA_DATA_ANTERIORE_ULTIMO_NUMERO`**: lo split è spiegato in `fn_get_next_progressivo`, i
  lettori di un messaggio si trovano dal nome di chi lo solleva.
- **`E_ALLEGATO_NOT_FOUND` / `E_EMAIL_ALLEGATO_NOT_FOUND`**: l'allegato di una pratica e quello di una mail; la nota
  del secondo vieta il riuso.
- **`E_COMMESSA_EMITTENTE_BA_INCOERENTE`** (`TECNICO`) contro **`E_DOC_EMITTENTE_BA_INCOERENTE`** (`DATO_ERRATO`):
  la classe diversa è deliberata, la commessa nasce dal push e non da un form.

### 3.2 Visti in questo giro e scartati

- **`E_FLUSSO_OWNERSHIP` / `E_SOSPENSIONI_FLUSSO_NON_COERENTE`**: il primo controlla che il flusso dell'URL sia della
  pratica dell'URL (`verifica_flusso_pratica`), il secondo è il guard della riga di sospensione. Sono due condizioni.
- **`E_GROUP_ATTIVITA_VALIDATION` / `E_GROUP_ATTIVITA_INVALID_DATA`**: il primo dice che manca il parametro, il
  secondo che i dati dell'attività sono incoerenti (sede unica `_richiedi_dati_attivita`).
- **`E_APPROVAZIONE_PREZZO_NON_AMMESSA` / `E_VENDITE_VARIAZIONE_PREZZO_NON_AMMESSA`**: condizioni diverse.
- **Le famiglie `*_IMMUTABILE`, `*_FUORI_BOZZA`, `*_RIGA_NON_TROVATA`, `*_TRANSIZIONE_NON_AMMESSA`**: la frase segue
  lo stesso schema, ma la tabella o il campo cambiano. Un codice per condizione è la regola: fonderli creerebbe gli
  accumulatori che il rubinetto B-7 respinge.

## 4. Richiesta al team BE/FE

Elenco chiuso. Nessuna voce chiede al DB qualcosa di nuovo: il DB ritira dopo che il BE ha cambiato (giro B), o
prima, quando nessuno solleva il codice (giro A).

### 4.1 R-A — dopo l'apply del giro A

Dopo l'apply, 15 codici hanno `obsoleto_dal` = 2026-12-14: i 13 di §2.2 (a), più `E_PREV_REVISIONE_ATTIVA` ed
`E_DOCUMENTI_DENIED` (D-3 (a)). E `E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO` ha una frase nuova: *«Il preventivo %s
non e' ACCETTATO: le sue righe non vanno ne' a un ordine ne' in commessa.»*

- **R-A-1.** `./manage-env.sh genera_error_policies`: i 15 passano in `CODICI_RITIRATI`.
- **R-A-2.** Togliere le loro voci da `error_messages_fallback.py` e da `error_ui_overrides.py`
  (`E_VENDITE_RIALLINEAMENTO_VERSIONE_CAMBIATA`), come per `E_NOTA_FK` ed `E_CONFIG_MATRICE_FK` il 2026-12-04. Nel
  ripiego, allineare anche la frase di `E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO` (riga 1763), che nomina solo
  l'ordine.
- **R-A-3.** Le pagine che li descrivono come vivi:
  - `docs/it/dev/api.md:2569`: `E_ATTIVAZIONE_SHOP_CROSS` nella tabella dei codici;
  - `docs/it/dev/backend/catalogo-building-block-backend.md:858` (`E_ATTIVAZIONE_SHOP_CROSS`) e `:1422`
    (`E_DOCUMENTI_DENIED`); poi l'indice si rigenera (`scripts/gen_indice_bb.py`);
  - `docs/it/backend/vendite/manual/push_preventivo_handler.md`: la pagina descrive l'handler ritirato il
    2026-07-02. Si archivia o si marca come storica;
  - `docs/it/backend/pratiche/manual/api_flusso_stato.md:66`: `E_VENDITA_COMPETENZA_RICHIESTA`;
  - `docs/it/backend/vendite/manual/api_preventivi.md:274` e `:893`: `E_PREV_REVISIONE_ATTIVA`. La nuova revisione
    rifiuta con `E_PREV_REVISIONE_STATO_NON_AMMESSO` (`vendite.fn_crea_revisione_preventivo`).

### 4.2 R-B — i doppioni (il BE cambia per primo)

- **R-B-1.** `E_COMMESSA_NOT_FOUND` → `E_COMMESSA_NON_TROVATA`. Sedi: `commesse_service.py:463`, `:569`. Test:
  `test_commesse_api.py:202`, `:209`; `test_commesse_service.py:681`, `:855`, `:1704`, `:2131`. Pagine `manual`:
  `api_commessa_stato.md` (135, 170, 211, 255), `api_commessa_oneri.md:102`.
- **R-B-2.** `E_PREV_RIGA_NOT_FOUND` → `E_PREVENTIVO_RIGA_NON_TROVATA`. Sedi: `approvazioni_prezzo_service.py:138`;
  `preventivi_service.py:1237`, `:1372`, `:1710`, `:1717`, `:1829`, `:2246`. Test: `test_preventivi_api.py:242`,
  `test_riga_posizione_db.py:144`, `test_preventivi_service.py` (1200, 1221, 1554, 1561, 1573). Pagine:
  `api_preventivi.md` (485, 534, 544, 890), `api_approvazioni_prezzo.md:90`, `api_righe_documento.md:197`.
- **R-B-3.** `E_CATALOGO_ARTICOLO_NOT_FOUND` → `E_ARTICOLO_NOT_FOUND`. Sedi: `catalogo_service.py:1024`, `:1120`,
  `:1140`. Test: `test_catalogo_api.py` (171, 178, 372, 383), `test_catalogo_service.py` (153, 166, 532). Pagina:
  `api_catalogo.md` (275, 549, 876, 1056).
- **R-B-4.** `E_PIPELINE_LOTTO_NOT_FOUND` → `E_LOTTO_NON_TROVATO`. Sedi: `pipeline_repository.py:1131`,
  `pipeline_runner.py:792`, `pipeline_step_executor.py:306`, l'esempio di `core/api/views.py:56`. Test:
  `test_pipeline_api.py` (83, 95), `test_diagnostics_api.py:53`, `test_api_exception_middleware.py` (27, 78). Pagina:
  `api_diagnostics_error_envelope.md:25`.
- **R-B-5.** D-2 (a): `push_a_commessa` passa a `E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO`. Sede
  `preventivi_service.py:1975`, test `test_preventivi_service.py:1909`, pagina `api_preventivi.md` (201, 261, 618,
  888). La frase a catalogo, dopo il giro A, vale già per la commessa.

⚠️ Tre dei codici DB hanno un segnaposto (`Commessa %s non trovata.`, `Riga preventivo %s non trovata.`,
`Lotto non trovato (id %s)`), quelli BE no. Il BE passa l'id come valore, oppure una frase propria come fa oggi;
`error_messages_fallback` copre solo i messaggi senza segnaposto.

Fatto il passaggio, il BE lo dice nel brief, e la sessione DB ritira i codici lasciati (giro B).

### 4.3 R-C — `E_UI_EXPORT_FAILED` (D-3, costruzione)

`api.md` §Export liste promette `E_UI_EXPORT_FAILED` (500) quando la generazione del file fallisce, ma nessun punto lo
solleva. Il codice è vivo, la classe `TECNICO` c'è già: serve solo il punto che lo solleva, attorno al render di
`build_export_response` (`apps/ui/api/export_helpers.py`), e un test. Nessuna richiesta al DB.

### 4.4 Esito del team BE/FE — 2026-12-14

Fatto su `dev/backend-tid`, dopo il merge #460 (giro A).

> **Guide verificate (BE):** nessuna guida nomina i codici di R-B e R-C;
> [gestione-preventivi](../../guide/gestione-preventivi.md) è già riallineata dal giro A, e
> [Messaggi-di-Errore-e-Generazione-Log](../../guide/Messaggi-di-Errore-e-Generazione-Log.md) resta **coerente** (un
> codice per condizione; il BE adotta il codice del DB). `guide_coinvolte.py` sui file dei service dà un elenco largo,
> estratto dai nomi di funzione dentro i moduli: nessuna delle guide che restituisce descrive un codice toccato.

**R-A.**
- `genera_error_policies`: i 15 sono in `CODICI_RITIRATI`, nessuna classe esistente cambia (`--check` pulito). Col
  rigenero sono entrati anche i sei `E_CONTABILE_*` del giro 2a della revisione `pagamenti` (in git dal merge #460):
  è la R-G2a-5 di [brief-db-revisione-pagamenti](brief-db-revisione-pagamenti.md), fatta qui perché il rigenero è uno
  solo. I loro sei ripieghi sono scritti, o il cancello «ogni codice vivo ha un ripiego» sarebbe rosso.
- Ripiego: tolte le 15 voci, col commento dei tre «progettati mai cablati» che la revoca di §2.2 smentisce; la frase
  di `E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO` è quella nuova del catalogo, senza segnaposto. Override: tolta la
  voce di `E_VENDITE_RIALLINEAMENTO_VERSIONE_CAMBIATA`. ⚠️ Nel ripiego restano 94 codici ritirati da giri precedenti:
  non erano in questa richiesta, e il test li esclude già per costruzione.
- Pagine: `api.md` (riga barrata, come in `api_invito_portale_shop.md`), catalogo BB (`E_ATTIVAZIONE_SHOP_CROSS` detto
  ritirato, la riga di `E_DOCUMENTI_DENIED` tolta) con l'indice rigenerato, `api_preventivi.md` §6 e tabella (i due
  codici veri della revisione, `E_PREV_REVISIONE_STATO_NON_AMMESSO` ed `E_PREV_REVISIONE_BOZZA_ESISTENTE`; e la
  regola «disattiva precedente», smentita dal COMMENT della funzione: lo stato della revisione N non cambia).
- `api_flusso_stato.md`: il paragrafo descriveva l'handler `vendita.accetta_preventivo`, ritirato (GUIDA D4). Ora dice
  che l'accettazione passa da `cambia_stato_da_pratica`, e che senza competenza risponde `E_PREV_VALIDAZIONE`.
- `push_preventivo_handler.md`: **marcata storica**, non archiviata (spostare o cancellare chiede l'ok di Tid). Lo dice
  in testa allo Scopo, e quindi anche l'indice generato di `backend/vendite`; `handler_registry.md` dice il ritiro.

**R-B.**
- I quattro doppioni sul codice DB in tutte le sedi, i test e le pagine dell'elenco di §4.2. La frase resta quella del
  BE, senza id (il BB `testata_o_not_found` passa la sua): nessun segnaposto a video. In
  `pipeline_step_executor.py:306` la condizione unisce lotto assente e `competenza_mese` nulla: verificato che
  `fatturazione_lotti.competenza_mese` è NOT NULL, quindi il «non trovato» resta vero.
- R-B-5: `push_a_commessa` solleva `E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO` (stessa classe CONFLITTO_STATO, lo
  status resta 409), con la frase del catalogo e l'id; test e smoke allineati.
- ⚠️ In più dell'elenco: `api_preventivi.md` §5 (cambio stato) e §5b (emetti) promettevano `E_PREV_STATO_TRANSIZIONE` e
  `E_PREV_NESSUNA_RIGA`, che solleva solo `push_a_commessa`. Oggi rifiuta il guard della tabella:
  `E_PREV_TRANSIZIONE_NON_AMMESSA` e, verso l'emissione, `E_PREV_NESSUNA_RIGA_ATTIVA` (409). Corrette le due sezioni e
  la tabella dei codici.
- Censimento finale: fuori dai moduli generati (`error_policies_generated`, `error_messages_fallback`) nessun file di
  `backend/`, `frontend/` o `docs/` (salvo `work-done`/`work-in-progress`) nomina più i cinque codici. Il giro B può
  partire; i loro ripieghi si tolgono col rigenero che segue il giro B.

**R-C.** `build_export_response` avvolge il solo render: un'eccezione qualunque esce con `E_UI_EXPORT_FAILED` (500,
la causa nel `detail` e in `__cause__`, una riga di log ERROR **col traceback**), un `ServiceError` del renderer
passa col suo codice. ⚠️ Il traceback è stato aggiunto da `/verifica` (2026-12-14): il middleware tratta da tecnici
solo `E_DATABASE`/`E_PIPELINE`/`E_GENERICO` (`ErrorTranslator.is_technical_code`), e per `E_UI_EXPORT_FAILED` scrive
un warning senza stack, mentre prima di R-C il render rotto arrivava come `E_GENERICO` e lo stack c'era. Presidio:
`test_render_che_fallisce_lascia_il_traceback_nel_log`. È la
forma del render documentale (`E_DOCUMENTI_RENDER_FAILED`). I cruscotti ci passano già (`build_dash_export_response`
delega). Costante `E_EXPORT_FAILED` accanto alle sorelle in `lista_export_service.py`; catalogo BB e tabella dei
codici UI aggiornati, indice rigenerato. Test: `apps/ui/tests/api/test_export_render_fallito.py` (2) e il caso
HTTP in `test_clienti_export_api.py`.

**Prove (2026-12-14).** I moduli di test dei file toccati, 476 verdi; con `ZEROERP_TEST_DB_E2E=1`
`test_riga_posizione_db`, `test_ui_action_e_canale_campi`, `test_error_policies_classi`, `test_error_policies`
dell'assistente, 37 verdi (uno skip «solo misurato» preesistente). `ruff` verde sui file toccati, mypy a cricchetto
senza rilievi nuovi. La suite intera non è stata lanciata: si lancia alla chiusura del brief.

### 4.5 R-D — la classe `TECNICO` decide che cosa il client vede (il DB cambia per primo)

> **Chi scrive:** team BE/FE (`/verifica` di R-C), 2026-12-14. **A chi:** sessione DB, poi team BE/FE.
> **Origine:** il traceback perso dell'export (§4.4, R-C). Deciso da Tid il 2026-12-14 (D-5): *«`is_technical_code`
> dalla classe TECNICO del catalogo»*, col DB per primo.

**Il difetto.** `ErrorTranslator.is_technical_code` (`apps/core/services/error_translator.py`) è un insieme scritto a
mano di tre codici: `E_DATABASE`, `E_PIPELINE`, `E_GENERICO`. Decide quattro cose: il `detail` mascherato dietro il
`request_id`, il `message` preso dal ripiego, il log ERROR con lo stack (`error_responses.py`) e l'`hint` tolto. Un
codice di classe `TECNICO` che non sta fra i tre (oggi ne sono vivi 181, fra cui `E_UI_EXPORT_FAILED` ed
`E_DOCUMENTI_RENDER_FAILED`) esce col `detail` grezzo al client (per l'export, il testo dell'eccezione Python) ed è
registrato come warning senza stack. La classe ha già la sua sede, `config.codici_errore.classe`: la regola va letta
da lì.

**Perché il DB per primo.** Due dei tre codici a catalogo **non** sono `TECNICO`:

| Codice | Classe oggi | Che cosa porta | Classe chiesta |
| --- | --- | --- | --- |
| `E_DATABASE` | `DATO_ERRATO` (400) | Il testo grezzo di PostgreSQL, quando un errore DB arriva al BE senza codice di dominio (`ErrorTranslator._from_database_error`) | `TECNICO` (500) |
| `E_PIPELINE` | `DATO_ERRATO` (400) | `str(exc)` di un guasto non di dominio della pipeline di fatturazione (`pipeline_runner.py:1176`, `:1185`, `:1281`) | `TECNICO` (500) |
| `E_GENERICO` | `TECNICO` | — | resta |

Se il BE passasse alla classe prima dell'apply, il testo SQL di `E_DATABASE` arriverebbe al client. Un'unione «classe
o i tre codici» nell'attesa sarebbe il ripiego che le regole escludono: si aspetta.

**R-D-1 (DB).** In `80_data/sql/config/codici_errore.csv`: `E_DATABASE` ed `E_PIPELINE` passano a `TECNICO`, con una
`note` che dice perché (nessuno dei due nasce da un dato sbagliato di chi compila: sono il guasto non riconosciuto).
Lo status di entrambi va da 400 a 500.

**R-D-2 (DB).** Due `note` promettono il comportamento di oggi e diventano false:
- `E_RUOLO_APPLICATIVO_NON_GESTITO` (riga 520 del CSV): *«⚠️ Il 500 NON nasconde il messaggio del DB:
  `is_technical_code` e' una lista chiusa di tre codici»*;
- `E_SNAPSHOT_ID_NOT_FOUND` (riga 538, la nota di lotto del terzo lato `script`): *«⚠️ Il 500 non nasconde il
  messaggio del DB (`is_technical_code` e' una lista chiusa di tre codici), quindi il dettaglio arriva lo stesso»*.

Dopo R-D il dettaglio di un codice `TECNICO` va **nel log** (ERROR, con lo stack, legato al `request_id`), non a
video. Se uno di questi codici deve dire qualcosa all'operatore, lo dice il `message` del catalogo (che diventa la
frase senza segnaposto del ripiego, come oggi per i tre).

**Visto, non chiesto.** `E_DATABASE_RETRYABLE` è `CONFLITTO_STATO` (409, ritentabile) e porta lo stesso testo grezzo
di PostgreSQL di `E_DATABASE`: la classe è giusta (si riprova), quindi la regola per classe non lo maschera. Si decide
nel giro BE, sul canale e non sulla classe; non chiede niente al DB.

**R-D-3 (BE, dopo l'apply e il rigenero delle policy).** Si separano le due regole che oggi stanno in un insieme solo:
- **per classe `TECNICO`**: `detail` mascherato, `message` dal ripiego, log ERROR con lo stack in
  `exception_to_error_response`. Il giorno dopo, la riga ERROR scritta a mano in `build_export_response` (R-C) diventa
  ridondante e si toglie;
- **per i soli codici generici** (`E_DATABASE`, `E_GENERICO`, il cui `HINT` è quello inglese di PostgreSQL): l'`hint`
  non esce. I codici `TECNICO` di catalogo **tengono** la loro `soluzione`, come argomenta il commento di
  `_apply_policy` («segnalare al supporto citando il request_id» è scritta per loro);
- presidi: un test per ramo, la prova del rosso; `test_error_translator_soluzione` resta il presidio dell'`hint`;
- pagine, oggi vere e da riscrivere col cambio: il commento di `_apply_policy` sui «tre codici»; `api.md`, il
  paragrafo «Su un codice tecnico il suggerimento NON esce» (dice che `message` e `detail` si sostituiscono sugli
  stessi tre) e quello sotto la tabella dei 5xx lato FE («un 500 non nasconde il messaggio del database … lista
  chiusa di tre codici»).

## 5. Decisioni di Tid

**Decise il 2026-12-14:** tutte come raccomandato. D-1 (a), D-2 (a), D-4 (b). D-3 per codice: (a) per
`E_PREV_REVISIONE_ATTIVA` ed `E_DOCUMENTI_DENIED`, (b) per `E_UI_EXPORT_FAILED`.
**D-5, decisa il 2026-12-14** (dalla `/verifica` di R-C, §4.5): il dettaglio si maschera per classe `TECNICO` del
catalogo, non per i tre codici scritti a mano in `is_technical_code`; il DB cambia per primo (`E_DATABASE` ed
`E_PIPELINE` a `TECNICO`), il BE dopo l'apply, senza unioni nell'attesa.

- **D-1. Quale codice resta nei quattro doppioni.** (a) **Quello del DB** (raccomandato): lo sollevano i verbi e i
  guard, e il BE si adegua a ciò che il DB decide (la regola presa il 2026-12-13 sulla revisione dei pagamenti). (b)
  Quello del BE: bisognerebbe cambiare corpi DB, pgTAP e baseline B-7 per un nome.
- **D-2. `push_a_commessa` su un preventivo non accettato.** (a) **Riuso di
  `E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO`** (raccomandato), con la frase e la causa riscritte in modo che non
  nominino solo l'ordine (per esempio *«Il preventivo %s non è ACCETTATO: non si manda a valle»*). La condizione è
  la stessa, cambia solo la destinazione. Il B-7 non scatta: la sede nuova è nel BE. `E_PREV_STATO_TRANSIZIONE` si
  ritira. (b) Un codice nuovo per la commessa, e `E_PREV_STATO_TRANSIZIONE` si ritira lo stesso.
- **D-3. I tre codici promessi ma mai sollevati** (§2.2 (b)). (a) **Si ritirano e si correggono le pagine**
  (raccomandato per `E_PREV_REVISIONE_ATTIVA` ed `E_DOCUMENTI_DENIED`, che descrivono un comportamento che non c'è). (b)
  Il BE costruisce ciò che la pagina promette. Per `E_UI_EXPORT_FAILED` la (b) ha un senso: un render che fallisce
  oggi esce col 500 generico del middleware, e la pagina promette il codice dell'export. Scelta per codice.
- **D-4. `E_FONDO_MOTIVO_OBBLIGATORIO`.** (a) Il BE traduce la violazione del CHECK, come chiedeva il changeSet di
  agosto. (b) **Un guard DB che parla prima del CHECK** (raccomandato): è la forma di
  `pagamenti.trgfn_sistemazioni_guard_dati`, dove il CHECK resta come rete, ed è la direzione presa col padre
  inesistente, cioè il DB dice il codice col campo invece di affidarlo a una traduzione nel BE. La (b) è un giro DB
  vero, con pgTAP.

## 6. I giri

### 6.1 Giro A — applicato il 2026-12-14

Nessun changeSet nuovo: i due CSV li carica il mirror `loadUpdateData` di `20260614-08` (`runOnChange`).

- **`80_data/sql/config/codici_errore.csv`**: `obsoleto_dal` = 2026-12-14 e la nota «RITIRATO il 2026-12-14
  (questo brief, giro A): nessuno lo solleva; …», con la storia di ciascuno, sui 15 codici (13 di §2.2 (a) e i due
  di D-3 (a)). È la forma di `E_NOTA_FK`. Sui tre `E_VENDITA_*` la nota dice anche la revoca della classificazione
  di agosto (§2.2).
- **`80_data/sql/config/messaggi_errore.csv`**, id 480, `E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO`
  (D-2 (a)): la frase, la causa e la soluzione non nominano più solo l'ordine. Lo stesso segnaposto (l'id del
  preventivo), quindi `fn_push_preventivo_a_ordine` non cambia.
- **La guida [gestione-preventivi](../../guide/gestione-preventivi.md)**, §8 e §10. Il riquadro «Percorso pratica»
  descriveva ancora l'orchestratore `CONFERMA_VENDITA` ritirato il 2026-07-02: ora dice che anche dentro una pratica
  si smista dal pannello. La tabella dei codici dello smistamento perde i tre codici dell'orchestratore, detti
  ritirati, ed `E_VENDITA_PREVENTIVO_NON_ACCETTATO`, che a catalogo non c'è.
- **Il commento del pgTAP** `test-fn-link-commessa-sorgente-multi-sorgente-v1.sql` («no `E_COMMESSA_ROOT_CONFLITTO`»)
  resta: dice ciò che non succede, e il codice ritirato resta a catalogo.

Le righe sono state sostituite una per una: nel diff le mie sono 15 in `codici_errore.csv` e 1 in
`messaggi_errore.csv`. Il conteggio dei campi fatto dopo l'ultima scrittura dà zero righe storte, e non ci sono CR.

**Prova sullo scratch** (`zeroerp_ruoli`, ROLLBACK). Il mirror è **simulato** con uno YAML dello scratchpad, generato
dal CSV dopo l'ultima modifica: prova chi viene dopo, non il caricatore. In coda gira il cancello
`scripts/sql/guardrail_codice_errore_strutturato.sql` per intero.

- cancello verde, controlli (A) … (H): nessuna funzione viva e nessuna regola di lucchetto solleva uno dei 15;
- **la prova del rosso**: lo stesso cancello, con un mutante che ritira `E_SORG_FORMATO`, si ferma su (D) e nomina
  `script.fn_sorgente_chiave` e `script.trgfn_guard_sorgente`;
- `config/test-codici-errore-obsoleto-dal.sql` 4/4; `vendite/test-fn-push-preventivo-a-ordine-v1.sql` 11/11 con la
  frase nuova (nessun caso asserisce la frase).

**Applicato su dbdev il 2026-12-14** (Tid): pgTAP verdi, doc auto-generata rigenerata. Il catalogo di dbdev, letto
subito dopo, ha i 15 codici con `obsoleto_dal` = 2026-12-14 e la frase nuova sull'id 480: il loader vero ha
caricato quello che la simulazione supponeva.

### 6.2 Giro B — dopo R-B

`obsoleto_dal` sui quattro codici BE di §2.1 e su `E_PREV_STATO_TRANSIZIONE`, con la nota del ritiro che nomina il
codice che li sostituisce. Prima, il censimento: nessun punto BE li nomina più fuori dai moduli generati (fatto dal
team BE/FE il 2026-12-14, §4.4: lo si ripete all'inizio del giro). Dopo l'apply, il BE rigenera le policy e toglie i
cinque ripieghi, come in R-A.

### 6.3 Giro C — D-4 (b), da disegnare

Un guard su `vendite.fondi_source` che solleva `E_FONDO_MOTIVO_OBBLIGATORIO`, col campo `motivo`, nei due casi del
CHECK (`origine = MANUALE`, `stato = ANNULLATO`, motivo assente o di soli spazi), prima che il CHECK scatti. Il CHECK
resta come rete. È la forma di `pagamenti.trgfn_sistemazioni_guard_dati`. Il disegno, con `guide_coinvolte` sulla
tabella, gli scrittori automatici (i due che annullano) e i pgTAP, va fatto all'inizio del giro.
