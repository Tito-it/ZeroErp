# Registro dei residui aperti — archivio delle voci chiuse

> **Ultima revisione: 2026-12-29.** Archivio del
> [registro dei residui aperti](../../work-in-progress/registro-residui-aperti.md): le voci che si sono chiuse, o che
> sono passate a un brief, col testo che avevano nel registro il giorno in cui ne sono uscite. Il registro tiene solo
> ciò che è aperto; il suo indice, una riga per voce, sta in `.codex/PROJECT_CONTEXT.md`.
>
> **Come si tiene.** Quando un residuo si chiude, la voce esce dal registro e da PROJECT_CONTEXT ed entra **qui, in
> testa a § «Le voci chiuse»**, con la data, chi l'ha chiusa e dove (commit, changeSet, brief), e sotto il testo
> com'era, senza riscriverlo: i numeri dentro sono fatti datati. Una voce chiusa solo in parte resta nel registro;
> qui entra il pezzo chiuso. I percorsi `work-done/…` e `work-in-progress/…` dentro le voci sono relativi a
> `docs/it/dev/`.
>
> Nato il 2026-12-13: vi sono entrate le voci chiuse dal 2026-12-09 (il loro testo è stato ripreso dai commit che le
> hanno tolte) e la testata delle revisioni del registro fino al 2026-12-13 (§ in fondo). Le voci chiuse prima del
> 2026-12-09 sono uscite dal registro senza archivio: il loro testo è nella storia git del file e, per i cantieri
> chiusi, nel brief d'origine.

## Le voci chiuse

- **2026-12-29, i test verdi che su un database vuoto saltano** (dai residui di
  `work-done/2026/migliorie-generali-da-test-valutazione.md`): la voce passa al brief `work-in-progress/brief-db-pgtap-i-dati-si-costruiscono.md`, che ha
  l'elenco e il metodo. Il testo com'era:
  - **D7, i test verdi che su un database vuoto saltano**: 22 file, 55 asserzioni, misurati il 2026-12-29 sullo
    scratch senza dati (erano 37 e 128: quindici riscritti lo stesso giorno). Cercano clienti, commesse, fatture o
    righe invece di costruirli: 19 risultano verdi senza aver provato quei casi, 3 sono già fra i rossi noti della
    CI. Si riscrivono coi builder (regola di Tid del 2026-12-29, guida
    `docs/it/guide/pgtap-come-si-scrive-un-test.md`), a partire da chi salta tutto o quasi. ⚠️ Riscrivendoli si
    asserisce il codice: un «P0001» è verde anche per un permesso negato, non solo per la regola del test. Team DB.
    Fra parentesi, le asserzioni saltate sul totale:
    `anagrafiche/test-emittente-denominazione-da-soggetto-v1` (1/14), `anagrafiche/test-emittenti-fiscali` (5/15),
    `anagrafiche/test-sync-auth-user-is-active-multi-role` (7/11),
    `config/test-fn-get-parameter-full-categoria-cliente-v1` (2/10), `pratiche/test-coda-esclude-pratiche-terminali`
    (2/5), `pratiche/test-lista-pratiche-contesto` (1/8), `script/test-componenti-helpers-v1` (3/12),
    `script/test-fn-audit-summary` (1/7), `script/test-fn-get-uo-id-for-user` (2/7),
    `script/test-guard-emittente-senza-utente` (1/10),
    `vendite/offerte_commerciali/test_offerte_eccezioni_qta_from_operativa` (1/13),
    `vendite/test-af-emit-batch-marchio-v1` (6/8), `vendite/test-colonne-lineage-liste-v1` (1/47),
    `vendite/test-documento-lineage-seminata-v1` (1/22), `vendite/test-documento-lineage-v1` (3/48),
    `vendite/test-fn-contratto-righe-preview-nuovi-campi-v1` (6/8),
    `vendite/test-fn-init-componenti-jsonb-override-v1` (2/5), `vendite/test-guard-esclusione-figlio-bundle-v1`
    (3/5), `vendite/test-indirizzi-documenti-simmetria-v1` (2/14), `vendite/test-offerta-righe-espanse` (1/10),
    `vendite/test-ponte-riconsegna-copre-riga-v1` (1/2), `vendite/test-registro-documento-previsto-v1` (3/11).
    ⚠️ In più, i **salti nascosti**: un `pass('SKIP …')` o un `CASE … THEN true` non passa da `skip()` e `pg_prove`
    lo conta come provato. Misurati lo stesso giorno (il più
    grave, `script/test-capability-motivi-e-nessuna-azione-v1`, 12/13, è riscritto): `script/test-capability-annulla-aspetto-e-stato-leggibile-v1` (4/10, già fra i rossi noti),
    `anagrafiche/test-stradario-riclassificazione-unico` (1/13). Letti nel codice, da guardare:
    `anagrafiche/test-simula-subentro` e `script/test-componenti-helpers-v1`. La ricerca è per testo: può non averli
    trovati tutti;

- **2026-12-29, i test legati a dati di macchina** (dai residui di
  `work-done/2026/migliorie-generali-da-test-valutazione.md`). Decisa da Tid: un test si costruisce sempre i suoi dati, e
  la regola è nella guida dei pgTAP. I file che ancora saltano su un database vuoto hanno la loro voce nel registro. Il
  testo com'era:
  - **D7, i test legati a dati di macchina** (gestore, CF, PIVA, PDP GAS): si riscrivono o si dichiarano test di
    macchina? Decisione di Tid;

- **2026-12-29, due voci dei residui di `work-done/2026/migliorie-generali-da-test-valutazione.md`.**
  L'apply di `20261228-12`: fatto da Tid; riletto su dbdev e sullo scratch, la vista degli indici ridondanti è a zero e
  la FK resta coperta. Il ramo «ultimo SUPER_ADMIN»: è raggiungibile dal 2026-09-25, quando porta e profili si sono
  sganciati (`work-done/2026/brief-db-blocco-login-per-credenziale.md` §12.3), e lo provano
  `config/test-profili-accesso-guard-ultimo-super-admin` (3) e `anagrafiche/test-super-admin-senza-scadenza-v1` (10): la
  domanda era rimasta aperta per errore. Il testo com'era:
  - **l'apply di `20261228-12`**: toglie da `vendite.preventivi_righe` l'indice coperto da `uq_preventivi_righe_riga_nr`,
    nei suoi due nomi (dbdev e database da zero). Scritto e provato. Dopo l'apply si rigenera la doc. Di Tid;
  - **D7, il ramo «ultimo SUPER_ADMIN»** sull'identità: è raggiungibile o è codice morto? Oggi rifiuta sempre prima il
    guard generico delle figlie. Decisione di Tid;

- **2026-12-25, la postura di `dbops.presidi`** (dai residui del brief dei testi per chi agisce; la voce resta aperta per
  D-4). Decisa da Tid con D-VS-9 e scritta nei changeSet `20261225-11 … -13`: tutto `dbops` è in sola lettura per
  l'app, tranne le tabelle che scrive (`work-done/2026/brief-be-fe-db-verifica-sicurezza-2026-12.md` §6.12). Il testo
  com'era:
  - la **postura in sola lettura** di `dbops.presidi` e `dbops.presidi_testi` per l'app (§8.1): oggi il loop
    dei grant di `ci_apply` dà anche la scrittura. Non chiesta, da decidere.

### I COMMENT con la marca «rev» degli adattatori `script.fn_scope_ef_whitelist_via_*` — uscita il 2026-12-24

Chiusa dalla sessione DB il 2026-12-24, col passo 3 di Q-S-1 di `work-done/2026/brief-db-revisione-script.md`
(§5.4). Dei sei adattatori della voce, cinque erano ritirati dal 2026-12-21 (`20261221-30`) e `lotto` dal passo 1
(`20261223-85`); dell'intera famiglia resta `script.fn_scope_ef_whitelist_via_efba`, e il suo COMMENT è riscritto al
presente da `20261224-17`. Era un residuo di `work-done/2026/brief-db-revisione-magazzino.md`. Il testo com'era:

  - **i COMMENT con la marca «rev» di sei `script.fn_scope_ef_whitelist_via_*`** (`asset`, `evento_asset`,
    `inventario`, `lotto`, `rettifica`, `trasferimento`): cominciano con «⭐ rev 2026-10-18 (20261018-…)», contro
    linee-guida-sql §5d; lo schema `script` non è nell'elenco del presidio `dbops/test-comment-al-presente-v1` (§18).
    Dal 2026-12-21 cinque sono ritirati (`20261221-30`) e resta `lotto`; la voce è entrata in
    `work-done/2026/brief-db-revisione-script.md` e si toglie alla sua chiusura.
    Team DB.

### Le pagine `manual/` e le copie della fixture della stampa, residui della mail del documento stampato — uscite il 2026-12-22

Chiuse dalla sessione DB il 2026-12-22, su richiesta di Tid, lo stesso giorno in cui la voce era nata dalla chiusura
di `work-done/2026/brief-db-email-documenti-stampati.md`. Le pagine: ventisette pagine `manual/` nuove, una per ogni
funzione e vista nata nel giro che non l'aveva (diciassette in `config`, otto in `script`, una in `documenti` e una in
`dbops`), scritte dai COMMENT e dai pgTAP. Le copie: a guardarle, le copie vere erano **quattro** e non cinque, cioè i
file in cui la stampa è la premessa e non l'oggetto del test: `documenti/test-documenti-generati-file`,
`documenti/test-documenti-generati-eventi`, la coda di `documenti/test-documenti-vocabolari-forma-v1` e
`rls/test-rls-documenti-satelliti`, portati su `dbops.fn_pgtap_crea_stampa` (esiti uguali prima e dopo sullo
scratch). Restano a mano, perché la stampa è ciò che provano, `test-documenti-generati`,
`test-documenti-stampa-e-storia-v1`, `test-sorgente-documenti-generati-v1`, `test-documenti-template-standard-v1` e
`test-documenti-risoluzione-scarto-asset-v1`.

- **le pagine `manual/` delle funzioni minori del giro** (§5-bis.1, «Debito dichiarato»): i verbi minori della bozza,
    i guard del lotto E, le funzioni di visibilità del lotto D, `script.fn_get_sorgente_altre_parti`,
    `script.fn_sorgente_colonna_parte`. Oggi le descrive il loro COMMENT. Quelle di `script` le copre anche la
    revisione dello schema `script`;
- **le copie a mano della fixture della stampa** (§5-bis.3): `dbops.fn_pgtap_crea_stampa` è nata nel giro, e cinque
    pgTAP esistenti costruiscono ancora la stampa da sé. Regola del 2: vanno portati sulla fixture;

### La distinta del fondo fattura fuori lotto — uscita il 2026-12-21

Chiusa dalla revisione di `pagamenti` (`work-done/2026/brief-db-revisione-pagamenti-storia.md`, S-B8, giro 2) con
`20261213-13`, applicato su dbdev il 2026-12-14: `vendite.fn_sync_contabili_fondo_fattura` diventa DEFINER, prende
l'emittente dalla fattura figlia (`script.fn_resolve_emittente_fiscale_id('fattura', …)`) e lo passa alla distinta
come `p_emittente_fiscale_id`; la distinta del fondo non cade più sull'azienda di chi ricalcola. Il brief diceva «la
si chiude, se Tid lo conferma»; la voce era rimasta nel registro. Trovata chiusa verificando le voci sulla doc
auto-generata.

- **La distinta del fondo fattura fuori lotto** (DB, ereditata il 2026-09-17
  dalla chiusura di `work-done/2026/brief-db-distinta-numerata-sul-registro.md`,
  §4-bis.19): `fn_sync_contabili_fondo_fattura` passa `p_lotto_id = NULL` se la
  fattura non è in nessun lotto, e la distinta del fondo cade al **livello 3**
  di `fn_get_emittente_distinta` (l'emittente di chi agisce) invece che a
  quello della fattura — per l'admin globale in «tutti» è un
  `E_CONTABILE_EMITTENTE_OBBLIGATORIO` in mezzo alla pipeline. La strada è che
  la madre dei fondi passi `p_emittente_fiscale_id` dall'emittente della
  **fattura**. Da decidere con Tid, un changeSet

### Il prefisso accorciato, cinque tabelle su otto — uscite il 2026-12-21

Dai residui di `work-done/2026/brief-db-immutabilita-parla-per-prima.md`. `20261221-39` (revisione dello schema
`script`, D-7, `work-done/2026/brief-db-revisione-script.md` §4.4, committato in `d97340618`) rinomina col nome
intero della tabella i trigger di `offerte_eccezioni`, `prevrighe_comp`, `ordrighe_comp`, `ddtrighe_comp` e
`contrighe_comp`. Nel registro restano `tfhe`, `listrighe_comp` e `stiva_movimenti`.

- **il prefisso accorciato su otto tabelle** (§9.3, decisione di Tid del 2026-12-06): `offerte_eccezioni`,
  `prevrighe_comp`, `ordrighe_comp`, `ddtrighe_comp`, `contrighe_comp`, `tfhe`, `listrighe_comp`,
  `stiva_movimenti`. Il prefisso ordina dopo il nome intero, quindi non cambia chi parla sull'immutabilità.
  Prendono il nome intero quando un cantiere riapre i loro trigger (`uom_conversioni` chiuso dal `20261207-47`);

### `SGT-0000121` con `cliente_pa = 'S'` — uscita il 2026-12-18

Tolta dal registro con `418f08b8e` (il drawer del soggetto mostra i flag fiscali anche quando il valore d'apertura è
«S», così l'operatore lo riporta a «N»), senza passare dall'archivio; la sua riga nell'indice di PROJECT_CONTEXT è
rimasta fino al 2026-12-21. Il testo com'era:

- **`SGT-0000121` con `cliente_pa = 'S'`** (§8.1): un privato, il caso della segnalazione. Il guard lo rifiuterà
  alla prossima modifica dei flag o della natura. Da riportare a `N` a mano (Tid).

### La scala di `vendite_contabili_righe.importo` — uscita il 2026-12-21

Chiusa dalla revisione di `pagamenti` (`work-done/2026/brief-db-revisione-pagamenti-storia.md` §15.3, S-C8) con
`20261214-71`, applicato su dbdev il 2026-12-15: il `CHECK` `chk_vendite_contabili_righe_importo_centesimi` rifiuta un
importo con più di due decimali. La voce era rimasta nel registro.

- **La scala di `vendite_contabili_righe.importo`** (DB, **P-8**, ereditata il
  2026-09-18 dalla chiusura di `work-done/2026/brief-db-distinta-ricerca-rate.md`,
  §4-bis.10): la colonna è `numeric` **senza scala** (`20260213-10`), quindi una
  riga con quattordici decimali — la sottrazione in virgola mobile di un client —
  entra com'è, e il guard di capienza la rifiuta su un importo che *era* lo
  spazio. Il FE arrotonda ai centesimi dal 17-09, ma la regola vale per
  **qualunque** client. Raccomandazione scritta nel brief: un
  `CHECK (importo = round(importo, 2))` che **rifiuta** (AGENTS.md: «non
  normalizzare silenziosamente»), non un typmod `numeric(18,2)` che arrotonda
  in silenzio; `fatture_scadenze.importo` resta `numeric(18,6)` come i totali di
  documento. Un changeSet `00_schema` con `expectedResult: 0` sulle righe che
  non passerebbero. ✅ **DECISA da Tid il 2026-09-18 sera: strada A, il
  `CHECK` che rifiuta.** Da domanda a lavoro del team DB (`pagamenti`,
  un changeSet); nessun impatto BE/FE — il FE arrotonda già ai centesimi

### I debiti di `brief-db-accessi-area-clienti`, col loro brief — chiusi il 2026-12-14

Chiusi da `work-done/2026/brief-db-accessi-area-clienti-residui.md`: il lato DB (`20261212-06` … `-11`, applicato e
committato da Tid il 2026-12-13), il lato BE/FE (la lista degli operatori con la categoria per insieme, il trasporto del
bersaglio provato, D-RS-4: il gesto verso il soggetto già aperto non compare), il collaudo a video e la verifica di Tid
il 2026-12-14. Chiusa in parte: D-M6 e il collaudo dell'area clienti restano nel registro, nella stessa voce.

- **Residui di `work-done/2026/brief-db-accessi-area-clienti.md`** [DB, poi BE/FE] (dalla chiusura, 2026-12-12,
  §0 «La chiusura»): i debiti hanno un brief loro,
  `work-in-progress/brief-db-accessi-area-clienti-residui.md`, con le decisioni D-RS-1 … D-RS-3 prese (Tid,
  2026-12-12): i builder pgTAP del soggetto estero e il test 8; «Altri accessi» sui clienti della veste per azienda
  (il quinto parametro di `dbops.fn_pgtap_crea_cliente`); la categoria per insieme in `vw_accessi_sistema` e nella
  lista degli operatori; il bersaglio di `E_SOGGETTO_NO_CONTATTI`. Il lato DB è applicato il 2026-12-13
  (`20261212-06` … `-11`); il lato BE/FE il 2026-12-13 (§4.7: la lista degli operatori per insieme, il percorso del bersaglio provato, D-RS-4
  decisa e costruita); resta il commit, poi la sessione DB archivia. Fuori dal brief: **D-M6** (il negozio) resta in
  `work-in-progress/analisi-modello-area-clienti.md` §7, che aspetta il cantiere del negozio; il **collaudo a
  video** (§5-bis compreso, l'iscrizione da sé) è il copione `work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md`.

### I due residui di `VersioneDrawer` — chiusi il 2026-12-13

Chiusi dal BE/FE in `e8b044c85`: fuori bozza il dialog dei prezzi del kit si apre in sola lettura col motivo del
registro; spec nuovi `ComponentiDialog.spec.js` e `VersioneDrawer.spec.js` (i motivi del registro per gesto). Dalla
stessa revisione è nata la voce «I legami della distinta in un periodo non hanno una sede nel DB», che resta nel
registro.

- **Residui di `work-done/2026/brief-db-stati-documento-dal-vocabolario.md`** (FE, ereditati il 2026-11-15 dalla
  chiusura, giro 6f-ter):
  - ⏭️ **i prezzi del kit di una versione non in bozza non si vedono**: `VersioneDrawer.openBundleDialog` non
    apre il dialog quando `prezzi_bundle_blocco_*` della versione dice un motivo, quindi su una versione attiva o
    chiusa i prezzi dei componenti non si leggono. Strada: aprirlo in sola lettura (la scrittura resta del guard
    `trgfn_listini_righe_comp_guard_immutabilita_v5`). Miglioria, non un difetto del modello;
  - ⏭️ **`VersioneDrawer.vue` senza uno spec sui motivi del registro**: le sei azioni (`AGGIUNGI_RIGA_LISTINO`,
    `VARIA_PREZZI_LISTINO`, `PREZZI_BUNDLE_LISTINO`, `PERIODICITA_KIT_LISTINO`, `MODIFICA_RIGA_LISTINO`,
    `RETTIFICA_RIGA_LISTINO`) leggono il motivo con `useAzioneRiga`, che ha il suo spec; il cablaggio nel drawer
    (quale riga, versione o riga di listino, dà il motivo a quale gesto) non ne ha uno.

### Il ripiego di `IdempotencyStore._resolve_tx_id` — chiuso il 2026-12-13

Chiuso dal BE in `e8b044c85`: `mark_completed` e `mark_failed` non scrivono più il `tx_id`, lo assegna il trigger
`trgfn_tx_id_managed`, e il ripiego esce col metodo. È un pezzo della voce «I lettori applicativi del `tx_id` contano
sulla nascita della riga?», che **resta aperta** nel registro per il censimento dei lettori. Il pezzo chiuso diceva:

> E il ripiego di `IdempotencyStore._resolve_tx_id`: se la `SELECT dbops.fn_get_or_create_session_tx_id()`
> fallisce scrive il `request_id` o un `uuid4()`, cioè un `tx_id` che non è della transazione né del registro;
> proposta: togliere il ripiego e scrivere `tx_id = NULL`, come fa già `mark_failed`.

### `error_detail` con la riga `CONTEXT:` — chiusa il 2026-12-13

Chiusa dal BE in `e8b044c85`: nel digest dei presidi un testo su più righe resta su una riga dell'elenco. Era una
delle voci dei residui di `work-done/2026/brief-db-presidio-job-run-a-chi-tocca.md`, le altre restano nel registro.

- **`error_detail` con la riga `CONTEXT:`** (§5, visto nel collaudo del 2026-10-18): per un errore PL/pgSQL
  `registered_job` scrive `str(exc)`, che porta il `CONTEXT` del driver su una riga nuova, e il digest stampa la
  voce spezzata. BE;

### Le colonne «predefinito» delle liste col `formato = predefinito` — chiusa il 2026-12-13

La parte DB è del 2026-12-04; il FE ha tolto gli ultimi due slot in `e8b044c85` (il terzo era uscito il 2026-12-11
con `bc43887d6`).

- **Le colonne «predefinito» delle liste col `formato = predefinito`** (richiesta al team DB, 2026-11-26, nata
  dall'estrazione del BB FE `PredefinitoSegno`, frontend-standards §«Predefinito — la voce scelta fra le altre»).
  La parte DB è fatta il 2026-12-04: nel seed `80_data/sql/ui/lista_colonna.csv` passano a `formato = predefinito`
  le righe 269 (lista 19, `is_default` del billing account), 311 (lista 24, modelli di documento), 665 (lista 58,
  preset, spenta), 902 (lista 80, magazzini) e 1193 (lista 116, `principale` delle porte dell'azienda: la porta
  principale è la voce scelta fra le altre, una per azienda; decisione di Tid, 2026-12-04). Applicate (Tid) il
  2026-12-04, dal mirror `runOnChange` del CSV.

  Resta al FE: togliere i due slot `#cell-is_default` di `EmittenteFiscaleBillingAccountTab` e
  `TemplateDocumentiSearchTable`, che rendono già il BB (il terzo, `#cell-predefinito` di `MagazziniSearchTable`, è
  uscito il 2026-12-11 con `bc43887d6`). La lista 116 non ha slot. Il
  tooltip della puntina dice «Predefinito» anche sulla colonna «Principale»: accettato. L'export non cambia: il
  booleano resta «Sì»/«No».

### Il verbo di chiusura del listino — passato a un brief il 2026-12-13

Non chiusa: assorbita da `work-in-progress/brief-db-listino-versione-chiusa-dalle-date.md` (Tid: la versione di
listino si chiude dalle date, non da uno stato scritto; il verbo si ritira). Era una delle voci dei residui di
`work-done/2026/brief-db-scadenza-preventivi.md`, l'altra resta nel registro.

- **il verbo di chiusura del listino** (`vendite.fn_chiudi_versioni_listino_scadute`) legge ancora gli stati
  per codice (`'ATTIVA'`/`'CHIUSA'` via `script.fn_doc_stato_id`), mentre il gemello del preventivo legge il
  vocabolario. Team DB.

### Diagrammi di stato — chiusa il 2026-12-12

Lotto, corsa e task-run disegnati in `guide/fatturazione.md` dalle matrici del DB (uscita dal registro in
`329df77ca`). Era fra i residui della roadmap fatturazione (`work-done/2026/fatturazione-roadmap.md`).

- **Diagrammi di stato** (roadmap #8): zero `stateDiagram-v2` nel repo per lotto e task_run; la sostanza è già in
  prosa in `guide/fatturazione.md` — è trasposizione, non analisi

### L'indice `"uq:codice"` di `anagrafiche.emittenti_fiscali` — chiusa il 2026-12-12

Rinominato dal DB (`00_schema/anagrafiche/20261211-27`, `uq_emittenti_fiscali_codice`) e dal BE (`f3822743c`, la
chiave della traduzione per nome). Era fra i residui di `work-done/2026/brief-db-revisione-anagrafiche.md`; il testo
è quello dell'ultima forma, prima che uscisse in `d3edf8b0b`.

- **l'indice `"uq:codice"`** di `anagrafiche.emittenti_fiscali` (la sigla dell'emittente), coi due punti nel nome
  (§36.6). Il DB è scritto il 2026-12-12, da applicare: `00_schema/anagrafiche/20261211-27` lo rinomina in
  `uq_emittenti_fiscali_codice` e riscrive il COMMENT di `fn_crea_emittente_fiscale`, `20_code/dbops/20261211-28`
  riallinea il commento della fixture, e il pgTAP `test-fn-crea-emittente-fiscale-v1` aspetta il nome nuovo. Resta
  il BE: la chiave `"uq:codice"` della traduzione per nome in `emittenti_fiscali_service.py`. La voce esce quando
  il BE l'ha cambiata;

### Colori PrimeVue ancora scritti nei componenti — chiusa il 2026-12-12

Portati a zero dal FE i `var(--p-*)` fuori da `theme.css` (`3bd7d41a4`); li presidia `npm run guard:token-tema`.

- 🟡 **Colori PrimeVue ancora scritti nei componenti** (FE, registrato il
  2026-09-26 alla chiusura di `work-done/2026/analisi-fe-regole-standard-violate-dal-codice.md`
  R-3): circa 60 `var(--p-*)` — `primary-700/500/50`, `yellow-*`, `blue-*`,
  `surface-200/400`, `border-radius-sm`… — che non hanno ancora un token
  `--app-*` perché il loro **significato** non è nominato. Si decide caso per
  caso cosa dicono (il nome è il significato, non la tinta), poi un guard che
  tenga lo zero. Regola: frontend-standards § «Stili CSS».

### `djangorestframework-simplejwt` senza un manutentore certo — tolta il 2026-12-12

Tolta su decisione di Tid: la libreria è già all'ultima release.

- 🟡 **`djangorestframework-simplejwt` senza un manutentore certo** (BE, sicurezza;
  registrato il 2026-10-03): siamo alla 5.5.1 (21-07-2025), ultima release;
  PyPI dichiara il supporto solo fino a Django 5.2 (noi siamo su 6.1). Il
  repo sta ancora su `jazzband/`, ma Jazzband ha annunciato la chiusura il
  14-03-2026, coi progetti da trasferire. Oggi va bene così: la crittografia è
  di PyJWT (mantenuto a parte) e la configurazione è prudente (access token da
  10 minuti, rotazione e blacklist del refresh). Le condizioni: i test su login,
  refresh, rotazione e blacklist vanno fatti girare a ogni salto di Django o DRF;
  poi va seguito dove finisce il repo, l'eventuale nuova release con Django 6 e
  gli advisory. **Da decidere prima della produzione**, se il manutentore non si
  è chiarito: sostituirlo con un nostro strato sopra PyJWT, cioè una dipendenza
  in meno e del codice nostro in più. È una scelta di Tid.

### `DocumentoDrawerHost` tace sul drawer che non si carica — tolta il 2026-12-12

Tolta su decisione di Tid: è il comportamento voluto. Era fra i residui di
`work-done/2026/brief-modello-documento-vendita.md`.

- **`DocumentoDrawerHost` tace sul drawer che non si carica** (`catch { return }`): il click su una tappa dei
  «Passaggi» non fa niente, senza avviso né console (visto a video il 2026-10-31). Proposto un avviso. FE, con
  l'ok di Tid.

### La coerenza tra codice fiscale e sesso — chiusa il 2026-12-09

Il guard nel DB col lotto L1 dell'iscrizione; la copia del BE ritirata in `6b973d2bc`.

- **La coerenza tra codice fiscale e sesso ha una sede sola, e parziale** (DB + BE, ereditata il 2026-10-10
  dalla chiusura di `work-done/2026/brief-db-sesso-senza-default.md`, D5, rimandata da Tid il 2026-10-09): la
  controlla solo `SoggettiService._valida_cf_congruenza`, e solo nella **creazione** di una persona fisica.
  Una modifica (`PATCH`) di sesso o CF, o chi scrive senza passare dal BE, può mettere un CF da donna con
  sesso `M`. `X` e i CF esteri non si possono confrontare. Da decidere, di Tid: se la regola scende nel
  guard del DB, o resta nel BE estesa alla modifica. ✅ **Decisa da Tid il 2026-12-03 (D-IC-1)**: scende nel guard del DB, su
  tutti i dati che compongono il codice fiscale, e la copia del BE si ritira. Si costruisce col giro dell'iscrizione:
  [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.6.5, punto 1. Si toglie da qui alla chiusura di quel giro.

## La testata delle revisioni del registro, fino al 2026-12-13

Spostata dal registro il 2026-12-13. Le due righe «Ultima revisione» che il registro portava quel giorno, una scritta
dal DB e una dal BE, sono riunite in una sola, in ordine di data; il testo è quello del registro.

> Ultima revisione: 2026-12-13 (entrati i residui di `brief-db-revisione-magazzino`, chiuso e archiviato con la
> guida nuova del magazzino); il 2026-12-13 (il verbo di chiusura del listino passa al brief della versione chiusa
> dalle date); il 2026-12-13 (chiuse le colonne «predefinito», tolti gli ultimi due slot dal FE; l'`error_detail`
> spezzato nel digest, ora la riga compatta unisce le righe; i due residui di `VersioneDrawer`, i prezzi del kit in
> sola lettura fuori bozza e lo spec dei motivi; dalla voce dei lettori del `tx_id` esce il ripiego di
> `_resolve_tx_id`; entra la richiesta al DB dei legami della distinta in un periodo); il 2026-12-12 (entrati i
> residui di `brief-db-accessi-area-clienti`, chiuso e archiviato; chiusa «Colori PrimeVue ancora scritti nei
> componenti»: a zero i `var(--p-*)` fuori da `theme.css`, li presidia `npm run guard:token-tema`); il 2026-12-12
> (chiusa «Diagrammi di stato»: lotto, corsa e task-run disegnati in `guide/fatturazione.md` dalle matrici del DB);
> il 2026-12-12 (riverificate le voci sul codice e su dbdev: nessuna chiusa per il codice; poi chiuse l'indice
> `"uq:codice"`, rinominato dal DB e dal BE, e i colori PrimeVue nei componenti, portati a zero dal FE fuori da
> `theme.css`, li presidia `npm run guard:token-tema`; tolta su decisione di Tid la voce di `simplejwt`, già
> all'ultima release, e quella di `DocumentoDrawerHost` che tace sul drawer che non si carica, comportamento voluto;
> delle colonne «predefinito» resta al FE uno slot in meno); il 2026-12-09 (chiusa «La coerenza tra codice fiscale e
> sesso»: il guard nel DB col lotto L1 dell'iscrizione, la copia del BE ritirata in `6b973d2bc`); il 2026-12-08
> (pratiche: anello3 archiviata, il suo percorso corretto; l'immutabilità parla per prima: il brief chiuso e
> archiviato, i quattro debiti del §12 qui); il 2026-12-06 (l'analisi dei contratti: il documento v1 archiviato senza
> essere avviato, l'idea entra qui); il 2026-12-04 (le colonne «predefinito»: la parte DB fatta, resta il FE;
> anagrafiche: la revisione chiusa e archiviata, i residui qui; il `tx_id` dei guard: la bonifica chiusa e archiviata
> in `work-done/2026/brief-db-tx-id-dei-guard.md`, la voce esce); il 2026-12-03 (il `tx_id` dei guard: 137 funzioni,
> riletto il conteggio); il 2026-12-02: i titoli IVA: il brief della restituzione del plafond chiuso, D-T10-3-bis e
> D-T10-12 restano qui; il 2026-12-01: lo storico, il brief chiuso, i residui restano qui; l'unità catastale lasciata
> da un'istanza cancellata, da D-SP-4).
