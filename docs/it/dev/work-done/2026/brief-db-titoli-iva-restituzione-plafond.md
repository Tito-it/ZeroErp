# Brief DB — I titoli IVA: la nota di credito restituisce il plafond, il registro coerente col documento

## ⏭️ Chi riparte — aggiornato al 2026-12-02

**Riparte: nessuno.** ✅ **Chiuso e archiviato il 2026-12-02**, suite pgTAP intera verde alla chiusura (Tid): giro DB applicato su dbdev (`20261201-35 … -52`) e mergiato (PR #334), giro BE/FE in `47ae1a6b8` (PR #335).
D-T10-3-bis e D-T10-12 sono nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md), con la riga
d'indice in PROJECT_CONTEXT. Il collaudo a video ha un copione suo, [collaudo-in-app-titoli-iva-restituzione-plafond](../../work-in-progress/collaudo-in-app-titoli-iva-restituzione-plafond.md)
(2026-12-02), che resta in `work-in-progress/`.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Analisi sul catalogo di dbdev, storia delle decisioni, guide verificate, proposte (2026-12-01) | §1-§3 | — |
| 2 | ✅ Tid | D-T10-1 … -8 e -3-bis, tutte come proposte; D-T10-4 strada (a) (2026-12-01) | §4 | — |
| 3 | ✅ Tid | Il via al giro; range `20261201-35 … -46`; D-T10-9 … -13 (2026-12-02) | §4-bis, §5 | — |
| 4 | ✅ sessione DB | Il giro: pgTAP rossi, changeSet, CSV, pgTAP adeguati, doc; prova sullo scratch (2026-12-02) | §5.1 | — |
| 5 | ✅ Tid | Apply di `-35 … -46` (11:53) e di `-47` (12:06), `db-ci-apply` (PUBLIC chiuso sulle due DEFINER), pgTAP verdi, doc auto-generata rigenerata (2026-12-02) | §5.1, §5.2 | — |
| 6 | ✅ sessione DB | `/verifica-db` in una sessione nuova: pgTAP nuovo a 27 casi, due rilievi (2026-12-02) | §5.3 | — |
| 6-bis | ✅ Tid | V-1 e V-2 accettate, il primo numero libero (2026-12-02) | §5.3 | — |
| 6-ter | ✅ sessione DB | V-1 e V-2: `20261201-48 … -51`, pgTAP a 30 casi, guida e pagine `manual/`; prova sullo scratch (2026-12-02) | §5.4 | — |
| 6-quater | ✅ Tid | Apply di `-48 … -51`, pgTAP verdi (2026-12-02) | §5.4 | — |
| 6-quinquies | ✅ sessione DB | Doc auto-generata rigenerata dopo l'apply; il cancello delle forme ferma `-51` (tx_id della riga al log): `-52` lo corregge, scelto da Tid; prova sullo scratch (2026-12-02) | §5.4 | — |
| 6-sexies | ✅ Tid, sessione DB | Apply di `-52`, pgTAP verdi, doc rigenerata (Tid); il commit (sessione DB) (2026-12-02) | §5.4 | — |
| 7 | ✅ team BE/FE | Il censimento dei lettori, la chiamata della madre nuova dal passo `consuma_plafond_lotto`, i codici, il campo dell'ambito (2026-12-02) | §6.1 | — |
| 7-bis | ✅ Tid | Il commit del giro BE/FE: `47ae1a6b8`, mergiato con la PR #335 (2026-12-02) | §6.1 | — |
| 7-ter | ✅ sessione BE/FE | Il collaudo spostato in un copione suo, [collaudo-in-app-titoli-iva-restituzione-plafond](../../work-in-progress/collaudo-in-app-titoli-iva-restituzione-plafond.md) (2026-12-02); si esegue da lì | §6 punto 7 | — |
| 8 | ✅ sessione DB | D-T10-3-bis e D-T10-12 al tema vendite: il testo del §8.1 copiato nel registro dei residui, la riga d'indice in PROJECT_CONTEXT; guide del §3 allineate; l'archiviazione in `work-done/` coi rimandi corretti (2026-12-02) | §8, §8.1 | — |
| 9 | ✅ Tid, sessione DB | La suite pgTAP intera della chiusura, verde (Tid; la Django gira in CI); il commit dell'archiviazione su `dev/db-tid` (sessione DB) (2026-12-02) | — | — |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** niente. Il giro DB, il giro BE/FE e l'archiviazione sono committati.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid, team DB, team BE/FE (§6).
> **Origine:** T10 di [brief-db-revisione-anagrafiche](../../work-in-progress/brief-db-revisione-anagrafiche.md) (S44, vaglio del §17), dove
> era stato tenuto il 2026-11-23 (§17.1). Analisi e decisioni sono state scritte lì il 2026-12-01 e spostate qui lo stesso
> giorno, così come erano (Tid: «apri il brief nuovo e sposta il §34»). Le ragioni stanno nel §7.
> **Brief vicini verificati** (2026-12-01): in `work-in-progress/` nessun brief ha per tema i titoli IVA o il plafond.
> [registro-residui-aperti](../../work-in-progress/registro-residui-aperti.md) ha D-4 (`COOPERATIVA` senza righe di matrice): è l'ammissione per
> natura, non il registro, e resta lì. [brief-db-storico-scrivibile-dall-app](brief-db-storico-scrivibile-dall-app.md)
> tocca il registro solo per lo storno dell'annullo (T-1), già fatto: questo giro non cambia l'annullo.
> **Guide verificate:** §3.
> **Decisioni da cui parte:** P3, P4, D5 e D10-bis di
> [brief-db-be-iva-risolutore-e-regime-cliente](brief-db-be-iva-risolutore-e-regime-cliente.md)
> (2026-08-27); la decisione C di
> [brief-db-bom-flag-quantita-e-kit-in-fattura](brief-db-bom-flag-quantita-e-kit-in-fattura.md) §13
> (2026-10-04); Q3 e T4 di [brief-be-fe-titoli-iva-soggetto](brief-be-fe-titoli-iva-soggetto.md)
> (2026-08-29); N-1 di [brief-be-fe-iva-fase-3-consumatori-risolutore](brief-be-fe-iva-fase-3-consumatori-risolutore.md).

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data.

* [x] Analisi, esito di ogni parte di S44, cosa esiste già, storia delle decisioni, guide verificate, proposte (2026-12-01, §1-§4)
* [x] D-T10-1 … -8 e -3-bis decise da Tid, tutte come proposte; D-T10-4 strada (a) (2026-12-01, §4)
* [x] Il brief aperto, spostato dalla revisione di `anagrafiche` (2026-12-01, §7)
* [x] Il via di Tid e il range dei changeSet `20261201-35 … -46`, occupato subito; D-T10-9 … -12 (2026-12-02, §4-bis)
* [x] Analisi ripresa sul catalogo del 2026-12-02: nessun changeSet sugli oggetti dopo il 2026-12-01; una nota di
  dominio in più (§3); scrittori e pgTAP censiti (§5) (2026-12-02)
* [x] Il giro (§5.1): pgTAP rossi, changeSet, CSV dei codici, pgTAP adeguati, doc, guida; prova sullo scratch (2026-12-02)
* [x] D-T10-13, il tetto per fattura, uscito dai casi del pgTAP e deciso da Tid (2026-12-02, §4-bis)
* [x] La richiesta al team BE/FE (§6), col push del giro (mergiata con la PR #334, 2026-12-02)
* [x] Apply `-35 … -47`, `db-ci-apply`, pgTAP verdi, doc auto-generata rigenerata (Tid, 2026-12-02)
* [x] `/verifica-db` in una sessione nuova (2026-12-02, §5.3): tre casi pgTAP in più, V-1 e V-2 a Tid
* [x] V-1 e V-2 accettate da Tid, il primo numero libero (2026-12-02)
* [x] V-1 e V-2 scritte: `20261201-48 … -51`, pgTAP, guida, pagine `manual/`; prova sullo scratch (2026-12-02, §5.4)
* [x] Apply di `-48 … -51`, pgTAP verdi (Tid, 2026-12-02); doc auto-generata rigenerata dopo l'apply (2026-12-02)
* [x] `-52`: il tx_id della riga fuori dal log dell'accumulatore, provato sullo scratch (2026-12-02, §5.4)
* [x] Apply di `-52`, pgTAP verdi, doc rigenerata (Tid, 2026-12-02); commit (2026-12-02)
* [x] Il giro BE/FE (§6.1): la chiamata, i codici, il campo dell'ambito, il censimento (2026-12-02)
* [x] Il collaudo a video spostato nel copione [collaudo-in-app-titoli-iva-restituzione-plafond](../../work-in-progress/collaudo-in-app-titoli-iva-restituzione-plafond.md) (2026-12-02): si spunta lì
* [x] Il testo della segnalazione al tema vendite, pronto nel §8.1 (2026-12-02)
* [x] D-T10-3-bis e D-T10-12 copiate nel registro dei residui e in PROJECT_CONTEXT (§8.1); l'archiviazione (§8) (2026-12-02)
* [x] La suite pgTAP intera della chiusura, verde (Tid, 2026-12-02); il commit dell'archiviazione (2026-12-02)

Via di Tid all'analisi il 2026-12-01. S44 sono sette segnalazioni in una riga (§7 di [brief-db-revisione-anagrafiche-storia](brief-db-revisione-anagrafiche-storia.md)). Il catalogo è quello di
dbdev del 2026-12-01: nessun changeSet sui titoli IVA dopo l'ultima rigenerazione della doc auto-generata.

## 1. Che cosa diventa ciascuna parte di S44

| # | Segnalazione | Esito sul catalogo | Dove va |
| --- | --- | --- | --- |
| a | Nessuno verifica che il titolo di un movimento di fattura sia del cliente e dell'emittente della fattura | **Difetto.** `fn_consuma_plafond_titolo_iva_righe` controlla che le righe siano della fattura e che la data cada nella validità, non che il titolo appartenga al soggetto del billing account e all'emittente della fattura. `zeroerp_app` ha `INSERT` sul registro: un movimento `FATTURA` scritto a mano non passa da nessun controllo di appartenenza | D-T10-4 |
| b | Un titolo spento si ferma solo al COMMIT | **Difetto di forma.** Il solo presidio è `trgfn_child_requires_active_parent`, differito. La madre fa tutto il calcolo, scrive i movimenti, e l'errore arriva al COMMIT del lotto, lontano dal titolo. Si costruisce solo sul primo consumo: un titolo con movimenti non si spegne (`trgfn_prevent_deactivate_if_children`) | D-T10-5 |
| c1 | Nessuna funzione scrive i movimenti `NOTA_CREDITO` | **Difetto, il più grave.** P4 (brief-db-be-iva-risolutore, 2026-08-27) ha deciso che la nota di credito restituisce plafond. La decisione C (brief-db-bom-flag-quantita-e-kit-in-fattura §13.2 punto 4, 2026-10-04) l'ha lasciata «fuori da questo giro». La madre esclude le righe con `riga_rettificata_id`. La riga di rettifica copia l'IVA della riga rettificata (N-1, brief-be-fe-iva-fase-3): una NC su una riga coperta da dichiarazione d'intento esce non imponibile, e il plafond consumato **non torna** | D-T10-1 … -3 |
| c2 | Niente impedisce di restituire più di quanto la fattura aveva consumato | **Difetto.** `chk_stiva_movimenti_segno` vuole solo `NOTA_CREDITO < 0`. L'accumulatore ferma il totale sotto zero, ma non il caso in cui una NC restituisce il consumo di un'altra fattura | D-T10-2 |
| d | Un titolo sfondato non lo segnala nessuno | ✔︎ **Non è un difetto: è una decisione.** «Il tetto non si controlla nell'accumulatore» (brief-db-be-iva-risolutore, punto 4: una forzatura registra fatturazioni fuori dal sistema, e impedirla impedirebbe di accorgersene). L'altra metà della decisione è la lista dei titoli sfondati del BE (`TitoliIvaSfondatiView`, brief-be-fe-titoli-iva-soggetto T4, 2026-08-29). La segnalazione era stantia | — (la pagina `manual/` dell'accumulatore lo dichiara) |
| e | `imponibile_utilizzato` si aggiorna direttamente e resta fino al movimento successivo | **Difetto.** `zeroerp_app` ha `UPDATE` su `soggetti_titoli_iva`, e nessun lucchetto, guard o voce di `dbops.automation_lock_columns` tocca la colonna. La colonna è memorizzata (P3) proprio perché è la somma del registro (D5): oggi una scrittura diretta la fa divergere, e la lista dei titoli sfondati legge quel numero sbagliato | D-T10-6 |
| f | La regola «un titolo per TUTTO non ha ambiti» sta in due sedi | **Doppione** (regola del 2). `trgfn_soggetti_titoli_iva_guard_coerenza` (BEFORE UPDATE) e `fn_check_titolo_iva_ambito`. La seconda la legge `trgfn_soggetti_titoli_iva_guard_ambito`, AFTER UPDATE dello stesso titolo. Sulla stessa scrittura la regola si controlla due volte, e risponde il BEFORE | D-T10-7 |
| g | Il rifiuto di `trgfn_soggetti_titoli_iva_guard_ambito` indica sempre `valido_al` | **Difetto.** Il guard passa `'valido_al'` come campo per ogni motivo. Per «TUTTO con ambiti» il campo è `ambito`; per la sovrapposizione è il campo che la scrittura ha cambiato. `fn_raise_primo_motivo_se_presente` usa il `campo` del motivo quando il chiamante non ne passa uno | D-T10-7 |

## 2. Che cosa c'è già (struttura, 2026-12-01)

* **Il registro** `soggetti_titoli_iva_movimenti`: tre tipi; `FATTURA ≠ 0` (col segno della riga, decisione C),
  `NOTA_CREDITO < 0`, `FORZATURA ≠ 0` con motivo. Un tipo di documento vuole `fattura_id`. La riga d'origine sta in
  `fattura_riga_id`. È a sole aggiunte (`E_TITOLO_IVA_MOVIMENTO_IMMUTABILE`). C'è un unico per (titolo, tipo, fattura,
  riga): la rete contro la ripetizione.
* **L'accumulatore** (`trgfn_soggetti_titoli_iva_movimenti_accumulatore`, AFTER su ogni movimento): ricalcola la somma
  e rifiuta un totale sotto zero (`E_TITOLO_IVA_UTILIZZATO_NEGATIVO`, il cui messaggio dice già «le note di credito lo
  restituiscono»).
* **La madre del consumo** `fn_consuma_plafond_titolo_iva_righe`: lucchetto sul titolo (`FOR UPDATE`), netto per gruppo,
  idempotenza dalla rilettura del registro. Righe ammesse: della fattura, non parti di una spezzatura
  (`riga_capofila_id`), **non rettifiche** (`riga_rettificata_id`). La chiama il BE dal passo `consuma_plafond_lotto`
  della pipeline (`plafond_fattura_service`), prima della numerazione.
* **La riga di nota di credito** (`fatture_righe.riga_rettificata_id`): è lo specchio di **una** riga di fattura, con la
  stessa IVA, lo stesso prezzo e `|qta|` non superiore (D-NC-9, invariante «riga gemella»). Il movimento `FATTURA` di
  una riga spezzata sta sulla **capofila**, che porta la quota coperta col trattamento del titolo. Le parti successive
  portano l'ordinaria. Quindi la gemella di una capofila è la sola rettifica che ha plafond da restituire.
* **L'annullo** (`fn_annulla_movimento_titolo_iva`, `script.fn_check_annullo_movimento_titolo_iva`): solo sulle
  `FORZATURA`. Un `FATTURA` «si corregge dal documento, con una nota di credito» (brief-db-titoli-iva-movimenti-annullo
  §3, motivo `NON_FORZATURA`): oggi è una strada che non esiste.
* **I BB da riusare**: `anagrafiche.fn_titolo_iva_vigente` (attivo e non scaduto), `fn_raise_primo_motivo_se_presente`,
  il lucchetto della madre.
* **pgTAP** sul tema: `test-consuma-plafond-titolo-iva-righe-v1`, `test-soggetti-titoli-iva`,
  `test-soggetti-titoli-iva-due-emittenti`, `test-soggetti-titoli-iva-tipo-soggetto-v1`, `test-stiva-movimenti-annullo-v1`,
  `vendite/test-reset-fattura-plafond-consumato-v1`, `vendite/test-cleanup-fattura-copertura-figlie-v1`.

## 3. Le guide (`scripts/guide_coinvolte.py --oggetti`, 12 oggetti, 2026-12-01)

| Guida o nota | Esito |
| --- | --- |
| [iva-risolutore-di-riga](../../../guide/iva-risolutore-di-riga.md) §4 | ✅ **Aggiornata nello stesso giro** (2026-12-02: la nota di credito restituisce, i due tetti, il titolo scaduto, la NC dal segno, le regole del registro; gli orfani nel «Vedi anche»). Era: **guida indietro**, in un modo preciso: dice «restituire plafond consumato da un altro documento è il mestiere della nota di credito», come se succedesse. Col giro diventa vera. Si aggiorna nello stesso giro: chi restituisce, il tetto per riga, il titolo scaduto |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) §«I titoli IVA ammessi dalla natura» | **Coerente**: parla dell'ammissione per natura, che il giro non tocca |
| [fatturazione](../../../guide/fatturazione.md) | **Coerente**: nomina `fatture_righe` e rimanda al risolutore per il plafond |
| [_titolo-iva-per-natura](../../../dbzero/anagrafiche/_titolo-iva-per-natura.md) (nota di dominio, trovata dal rilancio del 2026-12-02) | **Coerente**: dice che un titolo con movimenti non si spegne, e si chiude con `valido_al`. È ciò su cui conta D-T10-3 (la restituzione va anche su un titolo scaduto, mai su uno spento) |
| `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`, `gestione-dei-pagamenti`, `integrazione-ai` (2026-12-02) | **Coerenti**: nominano `vendite.fatture` per altri temi (porte, permessi, incassi, strumenti dell'assistente), non il plafond |
| [Messaggi-di-Errore-e-Generazione-Log](../../../guide/Messaggi-di-Errore-e-Generazione-Log.md) §«il codice del primo motivo» (trovata da `/verifica-db` sui file del giro, 2026-12-02) | **Coerente**: D-T10-7 cambia il `campo` che i motivi portano, non come si chiama `script.fn_raise_primo_motivo_se_presente`; la guida non descrive la precedenza fra il campo del chiamante e quello del motivo |
| Le altre 30 che lo stesso rilancio trova (`pgtap-come-si-scrive-un-test`, `emittenti-fiscali`, `generazione-cliente`, …) | **Coerenti**: ci arrivano da oggetti di contorno (`clienti`, `emittenti_fiscali`, `billing_account`, `fn_log_and_raise_error`, le fixture pgTAP), che il giro legge e non cambia |

**Orfani** (8): `fn_annulla_movimento_titolo_iva`, `fn_check_titolo_iva_ambito`, i tre guard del titolo,
l'accumulatore, `script.fn_check_annullo_movimento_titolo_iva`, `vendite.fn_accredita_riga_reso`. Sono dettagli interni
di concetti che la guida del risolutore descrive (il registro, l'annullo, l'ambito). La proposta è di **aggiungerli
all'header «Vedi anche»** di quella guida nello stesso giro, senza una guida nuova: decide Tid (D-T10-8).

## 4. Le decisioni — ✅ prese da Tid il 2026-12-01, tutte come proposte («accetto l'analisi come da tue proposte»)

D-T10-4 è la strada **(a)**: Q3 resta al BE, e lo si dichiara nelle pagine. D-T10-3-bis: la NC dal segno non restituisce, e
la segnalazione va al tema vendite. Lo sviluppo **non** parte: aspetta il via di Tid (2026-12-01).

| # | Domanda | Proposta |
| --- | --- | --- |
| D-T10-1 | **Chi scrive i movimenti `NOTA_CREDITO`.** P4 è decisa: la NC restituisce. Manca la sede | **(a)** una madre nuova `anagrafiche.fn_restituisci_plafond_nota_credito(p_fattura_id, p_data_movimento, p_tx_id)`. Per ogni riga di rettifica della NC, se la riga rettificata ha un movimento `FATTURA` su un titolo con tetto, scrive un `NOTA_CREDITO` sullo **stesso titolo** con `fattura_id` = la NC, `fattura_riga_id` = la riga di rettifica, l'importo come D-T10-2. Stesso lucchetto della madre del consumo, idempotente sull'unico del registro. La chiama il BE dallo stesso passo `consuma_plafond_lotto`, per le NC del lotto. ~~(b) estendere `fn_consuma_plafond_titolo_iva_righe`~~: risponde a un'altra domanda (capienza e netto di una fattura), mentre la restituzione non ha capienza: ha un tetto per riga |
| D-T10-2 | **Il tetto della restituzione** | **Per riga rettificata**: le `NOTA_CREDITO` che rettificano una riga, sommate, non superano il suo movimento `FATTURA`. L'importo è `max(imponibile della rettifica, −(consumo della riga − già restituito))`: oltre il consumo non si restituisce, e la parte che avanza non ha plafond da rendere. La regola sta in un **guard BEFORE INSERT del registro**, non solo nella madre, perché l'app ha `INSERT` sulla tabella (D-T10-4). Codice nuovo `E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO` |
| D-T10-3 | **Quale titolo, quale data**, quando la NC arriva dopo la scadenza del titolo | Il titolo è quello del movimento `FATTURA` della riga rettificata, **anche scaduto**: il plafond è di quella dichiarazione, e la NC corregge un'operazione fatta sotto di essa. La data è quella della NC. Il controllo di validità della madre del consumo **non** si applica alla restituzione. Un titolo spento con movimenti non esiste (D-T10-5) |
| D-T10-3-bis | **La NC «dal segno»** (`fn_lotto_natura_dal_segno`): le sue righe negative **senza** `riga_rettificata_id` passano dal risolutore. Sotto un titolo con tetto la madre del consumo le copre per zero (nessun positivo da nettare), e vanno all'ordinaria | ⚠️ Questo è il bordo del giro. Restituire senza una riga rettificata vorrebbe dire scegliere da quale fattura si toglie, ed è proprio ciò che la decisione C ha escluso. La proposta è **di non restituire** (la regola resta la decisione C) e di **segnalare** al tema vendite che una NC dal segno, per un cliente con dichiarazione d'intento, esce all'aliquota ordinaria su operazioni che erano non imponibili. Se la storia di quella regola dice altro, la decide Tid lì, non qui |
| D-T10-4 | **L'appartenenza del titolo al documento** (S44 a) e la porta del registro | **(a)** un guard BEFORE INSERT su `soggetti_titoli_iva_movimenti` per i tipi di documento, con questi controlli: il titolo è del soggetto del billing account della fattura e dell'emittente della fattura; `FATTURA` su una fattura di natura ≠ `NOTA_CREDITO` e su una riga non di rettifica; `NOTA_CREDITO` su una NC e su una riga di rettifica (più il tetto di D-T10-2). Una `FORZATURA` non nomina documenti e non passa di lì. ~~(b) togliere `INSERT` a `zeroerp_app` e scrivere solo dalle madri `SECURITY DEFINER` più un verbo della forzatura~~: chiude anche Q3 al DB, ma è un verbo nuovo e una richiesta al BE in più. **Da dichiarare:** con (a) un movimento `FATTURA` coerente scritto a mano, senza la madre, resta possibile (Q3 la tiene il BE). La madre è la sola che spezza la riga |
| D-T10-5 | **Il titolo spento nella madre** (S44 b) | La madre del consumo rifiuta **subito**, dopo il lucchetto, un titolo con `attivo = false`, con un codice suo: `E_TITOLO_IVA_CONSUMO_TITOLO_SPENTO`. `E_TITOLO_IVA_CONSUMO_FUORI_VALIDITA` dice «la data non cade nella finestra», e il rimedio è diverso. Il presidio differito resta: è l'automazione, e copre le forzature |
| D-T10-6 | **`imponibile_utilizzato` scritto a mano** (S44 e) | Un guard BEFORE UPDATE su `soggetti_titoli_iva`: la colonna, se cambia, deve valere la somma del registro. Così passa l'accumulatore, che scrive proprio quella somma, e si ferma qualunque altra scrittura. La regola è il significato della colonna (D5), non «chi scrive». ~~Il lucchetto di colonna~~: fermerebbe anche l'accumulatore. Codice `E_TITOLO_IVA_UTILIZZATO_NON_MODIFICABILE`, col rimedio «si scrive una forzatura» |
| D-T10-7 | **La regola dell'ambito in una sede, e il suo campo** (S44 f, g) | La regola «TUTTO non ha ambiti» esce da `trgfn_soggetti_titoli_iva_guard_coerenza` e resta in `fn_check_titolo_iva_ambito`, che già la porta come primo motivo. Ogni motivo di quella check porta il suo `campo` nel `dettaglio` (`ambito` per il primo; per la sovrapposizione `ambito`, perché è la riga d'ambito il punto che si corregge). I due guard non passano più un campo fisso. ⚠️ Il codice e la frase restano quelli di oggi, cambia solo il campo acceso: da annunciare al BE |
| D-T10-8 | **Gli orfani** | Nell'header «Vedi anche» di [iva-risolutore-di-riga](../../../guide/iva-risolutore-di-riga.md), non una guida nuova |

## 4-bis. Le decisioni del 2026-12-02 — ✅ prese da Tid con il via al giro

Riprendendo l'analisi per scrivere il giro, sono uscite quattro conseguenze di D-T10-1, -2 e -4 che il §5 non nominava.
Due sono regole nuove sul registro.

| # | Domanda | Decisione |
| --- | --- | --- |
| D-T10-9 | Un movimento `FATTURA` o `NOTA_CREDITO` deve nominare la sua riga? Senza riga il controllo «riga non di rettifica» (D-T10-4) e il tetto per riga (D-T10-2) tacerebbero. Per `FATTURA` lo dice già la decisione C (la forma «riga NULL» è ritirata con `fn_consuma_plafond_titolo_iva`) | **Sì**: il guard del registro rifiuta un movimento di documento senza riga |
| D-T10-10 | Una riga di fattura può consumare due titoli? L'unico del registro contiene il titolo e lo ammette; il risolutore dà un titolo per riga | **No**: il guard rifiuta un secondo movimento `FATTURA` sulla stessa riga verso un altro titolo. La restituzione sa così da quale titolo togliere, senza scegliere per id |
| D-T10-11 | I codici. Il §5 ne contava tre, ne servono cinque | Tutti `E_TITOLO_IVA_*`: `RESTITUZIONE_NON_INVOCABILE` (TECNICO, ogni madre ha il suo), `RESTITUZIONE_OLTRE_CONSUMO` (TECNICO: dalla madre non succede, solo da una scrittura a mano), `MOVIMENTO_INCOERENTE` (TECNICO, il rifiuto di D-T10-4, come `ANNULLO_INCOERENTE`), `CONSUMO_TITOLO_SPENTO` (CONFLITTO_STATO: il titolo è stato spento dopo la risoluzione, una strada lecita), `UTILIZZATO_NON_MODIFICABILE` (CONFLITTO_STATO, come `MOVIMENTO_IMMUTABILE`) |
| D-T10-12 | La NC che rettifica una riga **negativa** della fattura (uno sconto, con movimento `FATTURA` < 0) ha una rettifica positiva: toglie lo sconto e riconsumerebbe plafond. `NOTA_CREDITO` vuole un importo < 0, e il tetto di D-T10-2 su un consumo ≤ 0 è zero | **Non muove il plafond**, e va al tema vendite insieme a D-T10-3-bis: è lo stesso bordo, l'IVA della NC su operazioni coperte |
| D-T10-13 | **Il tetto per fattura.** Uscito costruendo i casi del pgTAP: una fattura con merce +1000 e sconto −100 consuma 900 (decisione C). Una NC sull'intera riga da 1000, col solo tetto per riga, restituisce 1000. Il registro di quella fattura va a −100: se il titolo ha altre fatture, passa in silenzio e regala capienza | **Due tetti** (Tid, 2026-12-02): per riga (D-T10-2) e per fattura rettificata, cioè le restituzioni verso le righe di una fattura non superano il suo consumo netto su quel titolo. È la frase della decisione C letta dalla nota. In una NC con più righe il tetto della fattura si consuma nell'ordine delle righe della NC. Nella madre e nel guard del registro, con lo stesso codice `RESTITUZIONE_OLTRE_CONSUMO`. Completa D-T10-2, non la revoca |

## 5. Il giro

> ⚠️ La lista qui sotto è il piano scritto il 2026-12-01. Il giro fatto, con quello che è cambiato, è nel §5.1.

1. **pgTAP rossi**, ognuno costruisce il caso:
   * una NC che rettifica una capofila coperta non restituisce niente (D-T10-1);
   * una `NOTA_CREDITO` scritta a mano che supera il consumo della riga passa (D-T10-2);
   * un `FATTURA` su un titolo di un altro soggetto, o verso un altro emittente, passa (D-T10-4);
   * la madre su un titolo spento arriva fino al COMMIT (D-T10-5);
   * un `UPDATE` diretto di `imponibile_utilizzato` passa (D-T10-6);
   * il campo del rifiuto dell'ambito è `valido_al` (D-T10-7).
2. **ChangeSet** in `20_code`:
   * la madre della restituzione;
   * il guard del registro;
   * il guard della colonna;
   * la madre del consumo con il controllo del titolo spento;
   * `guard_coerenza` senza la regola dell'ambito;
   * `fn_check_titolo_iva_ambito` col campo per motivo;
   * i due guard senza campo fisso.

   In `80_data`: i tre codici nuovi in `codici_errore.csv` e `messaggi_errore.csv`.
3. **pgTAP adeguati**: quelli del §2 che asseriscono il campo `valido_al` o scrivono movimenti a mano su titoli non
   coerenti.
4. **Documentazione**: COMMENT del registro e della colonna; pagine `manual/` della madre nuova, dell'accumulatore
   (D-T10 d dichiarata) e dei due guard; guida del risolutore §4 e il suo «Vedi anche».

### 5.1 Il giro fatto — scritto e provato sullo scratch il 2026-12-02

| ChangeSet | Che cosa |
| --- | --- |
| `20261201-35` | la madre `anagrafiche.fn_restituisci_plafond_nota_credito` (D-T10-1, -2, -3, -12, -13) |
| `20261201-36`, `-37` | il guard del registro `trgfn_soggetti_titoli_iva_movimenti_guard_documento`, BEFORE INSERT `WHEN fattura_id` (D-T10-2, -4, -9, -10, -13) |
| `20261201-38`, `-39` | il guard `trgfn_soggetti_titoli_iva_guard_utilizzato`, BEFORE INSERT OR UPDATE OF `imponibile_utilizzato` (D-T10-6) |
| `20261201-40` | la madre del consumo rifiuta subito il titolo spento (D-T10-5) |
| `20261201-41`, `-46` | `guard_coerenza` senza la regola dell'ambito; il suo trigger senza `ambito` nell'`OF` (D-T10-7) |
| `20261201-42` | `fn_check_titolo_iva_ambito`: `campo` = `ambito` nel dettaglio di ogni motivo (D-T10-7) |
| `20261201-43`, `-44` | i due guard d'ambito senza campo fisso, `tx_id` NULL (D-T10-7) |
| `20261201-45` | COMMENT del registro e di `imponibile_utilizzato` |

In `80_data`: i cinque codici di D-T10-11 in `codici_errore.csv` e `messaggi_errore.csv` (id 1586 … 1590).

**Che cosa è cambiato rispetto al piano del §5.** Il guard del registro lascia passare le `FORZATURA`: una forzatura
che nomina una fattura la ferma `chk_stiva_movimenti_documento`, che dice la cosa giusta (il caso 17 di
`test-soggetti-titoli-iva` asseriva il CHECK, e resta). Il trigger di `guard_coerenza` si rimonta (`-46`, il numero
tenuto di riserva). I rifiuti nuovi portano `tx_id` NULL (regola del 2026-11-29), e i guard d'ambito ricreati anche.

**pgTAP.** Nuovo `anagrafiche/test-titoli-iva-restituzione-plafond-v1` (24; 27 dal `/verifica-db`, §5.3). Adeguati: `test-consuma-plafond-titolo-iva-righe-v1`
(il caso 6 consuma un kit gemello: una riga consuma un titolo solo), `test-soggetti-titoli-iva` (il FATTURA ha la sua
riga; il caso 14, una NC scritta a mano sulla fattura, diventa una forzatura negativa: la NC vera è nel test nuovo),
`test-stiva-movimenti-annullo-v1` e `vendite/test-reset-fattura-plafond-consumato-v1` (il FATTURA ha la sua riga),
`test-soggetti-titoli-iva-due-emittenti` (ricostruito: il cliente titolare ha un billing account per emittente e ogni
titolo si consuma con una fattura del suo emittente; nuovo il caso «titolo di un altro emittente», che da operatore non
si costruisce).

**La prova** (`scripts/prova_changeset.py`, da owner, coi due CSV simulati in uno YAML e il loop dei grant di
`ci_apply/20260205-41` in coda):

* il test nuovo: 24/24 col giro. Con la sola madre cadono esattamente i casi 8-15, 18-20, 22 e 24, cioè i guard e le
  correzioni; i casi 21 e 23 sono regressioni, verdi prima e dopo;
* i 14 pgTAP che toccano gli stessi oggetti: verdi come prima. `test-soggetti-titoli-iva-due-emittenti` senza il giro
  ha 2 rossi (il caso nuovo, e il 4, la cui capienza l'ha consumata la fattura sbagliata): è il difetto chiuso;
* i presidi di catalogo (`test-definer-senza-public`, `test-security-definer-search-path`, `test-comment-al-presente`,
  `test-corpo-funzione-senza-commenti`, `test-riferimenti-morti`, `test-rubinetto-primo-motivo`,
  `test-catalogo-messaggi-errore-completo`, `test-tx-id-ultima-scrittura`): verdi;
* ⚠️ rossi già presenti prima del giro, identici con e senza, e della prova da owner: 2 in
  `test-soggetti-titoli-iva-tipo-soggetto-v1`, 1 in `test-reset-fattura-plafond-consumato-v1` (il caso 9, «42501
  dall'app»). L'esito come applicazione arriva dopo l'apply;
* cancelli statici sui 12 file: tutti verdi (`guardrail_comment_al_presente` dopo aver tolto dai COMMENT nuovi i
  rimandi a brief, date e id ereditati dai testi vivi).

✅ **Esito su dbdev (Tid, 2026-12-02):** applicato alle 11:53, pgTAP verdi, doc auto-generata rigenerata;
`db-ci-apply` fatto (le due DEFINER hanno `EXECUTE` solo per `zeroerp_app` e il proprietario, letto da `pg_proc`).

⚠️ **Dopo il migrate, `db-ci-apply`.** Le due funzioni nuove `SECURITY DEFINER` nascono con `EXECUTE` a PUBLIC: le chiude
il loop dei grant di `ci_apply` (§11.8), non un `REVOKE` nel changeSet. Fino ad allora `test-definer-senza-public-v1` è
rosso su dbdev.

### 5.2 Due COMMENT indietro, da un changeSet nuovo (2026-12-02)

Uscito dalla scrittura delle pagine `manual/`, dopo l'apply (i changeSet applicati non si toccano):

* il COMMENT di `trgfn_soggetti_titoli_iva_guard_coerenza` (`-41`) dice ancora che il nome del trigger lo fa scattare
  prima dei require ATTIVO. Su `soggetti_titoli_iva` i require sono `CONSTRAINT TRIGGER AFTER` differiti: l'ordine dei
  nomi con loro non conta. La frase era nel testo vivo e l'ho ripresa senza verificarla. L'intestazione di `-46`, fuori
  dal changeSet, è già corretta; la pagina `manual/` era già giusta;
* il COMMENT dell'accumulatore cita ancora `fn_consuma_plafond_titolo_iva`, la forma ritirata il 2026-10-04, e presenta
  la lista dei titoli sfondati come cosa da fare (la fa il BE dal 2026-08-29). La pagina `manual/` è aggiornata.

✅ Scritto il 2026-12-02 col primo numero libero (Tid): `20261201-47`, un `COMMENT ON FUNCTION` per ciascuna, rollback
ai testi vivi. Cancelli statici verdi; estratto provato sullo scratch in `ROLLBACK`. Applicato da Tid il 2026-12-02.

### 5.3 La verifica (`/verifica-db`, sessione nuova, 2026-12-02)

Guardati: la meccanica dei tredici changeSet (numeri, `id`, `logicalFilePath`, nessun changelog pushato modificato), i
corpi riscritti contro la doc auto-generata di HEAD (nessuna regressione: cambiano solo le righe del giro), i due CSV,
i trigger delle due tabelle, i join del guard del registro (tutte colonne `NOT NULL` con FK: il ritorno anticipato
scatta solo se documento o titolo non esistono, e lì parla la FK), il pgTAP nuovo e le guide (§3).

**Corretto nel pgTAP nuovo** (`test-titoli-iva-restituzione-plafond-v1`, 24 → 27, verde sullo scratch):

* il **tetto per riga** (D-T10-2) non legava in nessun caso: nei casi 6 e 8 lega quello della fattura. Nuovi il 26 (la
  madre restituisce il residuo della riga con la fattura ancora capiente) e il 27 (lo stesso tetto nel guard, da una
  scrittura a mano);
* il ramo «FATTURA su una parte di riga spezzata» del guard non aveva un caso: nuovo il 25;
* i casi 9-15 asserivano solo il codice, lo stesso per tutti: passavano anche se a rifiutare era un motivo diverso da
  quello costruito. Ora asseriscono anche il motivo nella frase.

**Da decidere (Tid)** — entrambi su changeSet applicati, quindi con un changeSet nuovo. ✅ Accettati da Tid il
2026-12-02, col primo numero libero: il giro è nel §5.4.

* **V-1, i due tetti scritti due volte.** La madre (`-35`) e il guard del registro (`-36`) calcolano ciascuno il
  restituibile con le stesse quattro letture (consumo e già restituito della riga, consumo netto e già restituito della
  fattura), e lo chiudono con due formule diverse che oggi danno lo stesso numero (casi 6, 8, 26, 27). È la stessa regola
  in due sedi (regola del 2; §12: guard e chi agisce leggono la stessa check). Proposta: un building block
  `anagrafiche.fn_plafond_restituibile(titolo, riga rettificata)` che ritorna il restituibile (≥ 0); la madre scrive
  `GREATEST(imponibile, -restituibile)`, il guard rifiuta `imponibile + restituibile < 0`. Da decidere anche i diritti
  del building block: oggi la madre legge da invocante (policy di chi chiama), il guard da proprietario.
* **V-2, l'accumulatore senza lucchetto, che il guard del plafond usato ora fa vedere con il codice sbagliato.**
  `trgfn_soggetti_titoli_iva_movimenti_accumulatore` calcola la somma e poi fa l'`UPDATE` del titolo senza aver preso
  il titolo. Uno scrittore che non passa dalle madri (una forzatura, scritta dal BE con un `INSERT`) e corre accanto a un
  consumo o a un'altra forzatura sullo stesso titolo calcola la somma senza le righe dell'altro, aspetta il lucchetto
  della riga e poi scrive una somma vecchia: prima del giro passava in silenzio (il plafond usato smetteva di essere la
  somma del registro). Da `-38/-39` il guard rilegge la somma con una fotografia nuova, la trova diversa e rifiuta con
  `E_TITOLO_IVA_UTILIZZATO_NON_MODIFICABILE`, «non si scrive a mano», a un operatore che ha solo registrato una
  forzatura. La scrittura sbagliata si ferma, ma con la frase sbagliata. Proposta: l'accumulatore prende `FOR UPDATE`
  il titolo prima di sommare, lo stesso lucchetto delle madri (D15-bis). ⚠️ Non provato: la corsa vuole due sessioni,
  e un pgTAP ne ha una; è una lettura del codice.

### 5.4 V-1 e V-2: il giro (2026-12-02)

Via di Tid il 2026-12-02 («V-1 e V-2 accettate, primo progressivo libero»).

| ChangeSet | Che cosa |
| --- | --- |
| `20261201-48` | il building block `anagrafiche.fn_plafond_restituibile(titolo, riga rettificata)`: le quattro parti e il restituibile, `STABLE`, `SECURITY INVOKER` (V-1) |
| `20261201-49` | la madre della restituzione scrive `GREATEST(imponibile, -restituibile)`; le sue quattro letture escono (V-1) |
| `20261201-50` | il guard del registro rifiuta `imponibile + restituibile < 0`; le sue quattro letture escono, il contesto del rifiuto resta (V-1) |
| `20261201-51` | l'accumulatore prende il titolo `FOR UPDATE` prima di sommare, i titoli in ordine di id (V-2) |

Corpi presi dal vivo (`pg_get_functiondef`, identici a `-35`, `-36` e alla doc dell'accumulatore), proprietà vive
lette da `pg_proc` e invariate; i `rollback` tornano ai corpi vivi. `%TYPE` anche nelle firme di `COMMENT ON
FUNCTION` e `DROP FUNCTION`, e nel `DECLARE` dell'accumulatore (`titolo_iva_id%TYPE[]`, che il corpo vivo diceva
impossibile). Il building block è `INVOKER`: chiamato dalla madre legge con la policy dell'operatore, dal guard da
proprietario, come le letture che sostituisce.

**pgTAP** `test-titoli-iva-restituzione-plafond-v1`, 27 → 30: il 28 prova il building block sui casi costruiti (riga,
fattura, sconto; i numeri, non la loro grafia: una funzione SQL non riporta lo zero alla scala dichiarata), il 29 che
madre e guard lo chiamano e non hanno una somma loro (corpo senza commenti), il 30 che l'accumulatore prende il titolo
prima della somma. ⚠️ Il 30 è un presidio di forma: la corsa vuole due sessioni.

**La prova** (`scripts/prova_changeset.py`, i quattro in ordine, da owner sullo scratch):

* il pgTAP nuovo: con l'estratto 30/30; senza si ferma al 28, perché il building block non c'è ancora;
* i vicini (`test-consuma-plafond-titolo-iva-righe-v1`, `test-soggetti-titoli-iva`,
  `test-soggetti-titoli-iva-due-emittenti`, `test-stiva-movimenti-annullo-v1`,
  `vendite/test-cleanup-fattura-copertura-figlie-v1`): identici prima e dopo, verdi.
  `vendite/test-reset-fattura-plafond-consumato-v1`: 1 rosso identico prima e dopo, il caso 9 già noto della prova da
  owner;
* i presidi di catalogo (`test-definer-senza-public`, `test-security-definer-search-path`, `test-comment-al-presente`,
  `test-corpo-funzione-senza-commenti`, `test-riferimenti-morti`, `test-rubinetto-primo-motivo`,
  `test-tx-id-ultima-scrittura`, `test-presidi-codici-corpo-leggibile`, `test-audit-log-perimetro-scrittori`): verdi;
* le precondizioni di `-49` e `-50` (il building block esiste) risultano false lette prima dell'estratto: nell'ordine
  del migrate `-48` gira prima. Cancelli statici verdi.

**Guide.** `scripts/guide_coinvolte.py` sugli oggetti del giro trova solo
[iva-risolutore-di-riga](../../../guide/iva-risolutore-di-riga.md): **guida indietro**, aggiornata nello stesso giro (il
building block nel «Vedi anche», i tetti in una sede, il lucchetto di ogni scrittura). Pagine `manual/` della madre,
del guard e dell'accumulatore aggiornate; nuova quella del building block.

✅ **Esito su dbdev (Tid, 2026-12-02):** applicato, pgTAP verdi. La doc auto-generata in albero era delle 12:07,
prima dell'apply delle 12:30: l'ha rigenerata la sessione DB (`scripts/gen_db_docs.py`), e cambia solo le pagine del
giro più quella nuova di `fn_plafond_restituibile`; `check_i18n_keys` pulito.

**`-52`, uscito dal cancello prima del commit.** `guardrail_forme_changeset` (regola `log-tx-id-della-riga`) ferma
`-51`: l'accumulatore passa a `fn_log_and_raise_error` il tx_id della riga, che era nel corpo vivo e che `-51`, riscrivendo
il corpo, ha riportato. La regola corregge i corpi vivi quando un cantiere li riapre. `-51` era già applicato, e Tid ha
scelto un changeSet nuovo: `20261201-52` passa `NULL::uuid` e toglie `v_tx_id`; `-51` dichiara l'eccezione in testa,
fuori dal changeSet (il checksum non cambia). Prova sullo scratch: estratto pulito, `test-titoli-iva-restituzione-plafond-v1`
30/30, `test-soggetti-titoli-iva` 23/23, i presidi `test-tx-id-ultima-scrittura`, `test-comment-al-presente`,
`test-riferimenti-morti` identici prima e dopo; i sei guardrail dei changeSet verdi sui diciotto file del giro.

**Garanzie.** Nessuna ritirata. Il lucchetto ne aggiunge una (il plafond usato resta la somma anche con scritture
concorrenti fuori dalle madri), e ha un effetto che il BE vede: §6 punto 4.

## 6. La richiesta al team BE/FE (col push del giro)

> Il giro DB è in §5.1. Il percorso: la pipeline di fatturazione emette la nota di credito; il passo
> `consuma_plafond_lotto` (`plafond_fattura_service`) consuma il plafond delle fatture prima della numerazione.

1. **Censisci i lettori** di `anagrafiche.soggetti_titoli_iva_movimenti` e di `soggetti_titoli_iva.imponibile_utilizzato`
   che contano su «una nota di credito non muove il plafond». Noti: la lista dei titoli sfondati (`TitoliIvaSfondatiView`)
   e il registro nel drawer del titolo: dopo una NC cambieranno numeri. L'elenco non è chiuso: si cerca ogni lettore.
2. **La chiamata.** Nel passo `consuma_plafond_lotto`, per ogni nota di credito del lotto:
   `SELECT * FROM anagrafiche.fn_restituisci_plafond_nota_credito(<nc_id>, <data della nota>, <tx_id>)`, prima della
   numerazione, come il consumo. È idempotente: una ripresa del passo rilegge. Non sceglie il titolo: lo legge dal
   movimento della riga rettificata. Ritorna una riga per riga di rettifica con plafond a monte (importo restituito,
   zero se niente, e il movimento).
3. **Il guard del registro.** Un movimento `FATTURA` o `NOTA_CREDITO` deve nominare la sua riga, stare sul titolo del
   cliente e dell'emittente del documento, e una riga consuma un titolo solo. Se il BE scrive movimenti di documento
   fuori dalle due madri (non dovrebbe: Q3), quelle scritture ora si fermano. Q3 resta al BE: l'API rifiuta il `POST` di
   un movimento di documento.
4. **`imponibile_utilizzato` non si scrive.** Il serializer del titolo non lo porta già oggi; un `UPDATE` che lo nomini con
   un valore diverso dalla somma riceve `E_TITOLO_IVA_UTILIZZATO_NON_MODIFICABILE` (campo `imponibile_utilizzato`). Un
   `UPDATE` di tutta la riga con lo stesso valore passa.
   Da `20261201-51` ogni scrittura sul registro prende il titolo prima di ricalcolarne la somma: una forzatura o un
   annullo sullo stesso titolo di un lotto che sta consumando **aspetta** che il lotto chiuda, invece di scrivere una
   somma vecchia (che ora il guard rifiuterebbe con `UTILIZZATO_NON_MODIFICABILE`). Nessun codice nuovo.
5. **Il campo dell'ambito.** Il rifiuto della sovrapposizione nata cambiando una data accende `ambito` e non più
   `valido_al`. Codici e frasi invariati. Il cambio di ambito con righe presenti ora lo rifiuta il guard AFTER, stesso
   codice e stesso campo.
6. **I cinque codici nuovi**, policy e fallback (`error_policies_generated.py` si rigenera dal catalogo):

   | Codice | Classe | Campo | Quando |
   | --- | --- | --- | --- |
   | `E_TITOLO_IVA_RESTITUZIONE_NON_INVOCABILE` | TECNICO | — | la madre senza nota, senza data o su un documento che non è una NC |
   | `E_TITOLO_IVA_MOVIMENTO_INCOERENTE` | TECNICO | — | un movimento di documento scritto a mano e incoerente |
   | `E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO` | TECNICO | — | una restituzione scritta a mano oltre i tetti |
   | `E_TITOLO_IVA_CONSUMO_TITOLO_SPENTO` | CONFLITTO_STATO | — | la fattura va consumata su un titolo spento dopo la risoluzione: riaccendere il titolo o riportare la fattura in bozza e ricalcolare l'IVA |
   | `E_TITOLO_IVA_UTILIZZATO_NON_MODIFICABILE` | CONFLITTO_STATO | `imponibile_utilizzato` | il plafond usato scritto a mano |
7. **Collaudo.** ➡️ Spostato il 2026-12-02 nel copione [collaudo-in-app-titoli-iva-restituzione-plafond](../../work-in-progress/collaudo-in-app-titoli-iva-restituzione-plafond.md): una fattura sotto dichiarazione
   d'intento con merce e sconto, due note di credito sulla stessa riga (la seconda morsa dal tetto della fattura), i
   titoli eccedenti, il registro, il campo dell'ambito, il titolo spento.

### 6.1 Il giro BE/FE fatto (`dev/backend-tid`, 2026-12-02)

Guide verificate (`scripts/guide_coinvolte.py` sui file toccati e sulla madre): [iva-risolutore-di-riga](../../../guide/iva-risolutore-di-riga.md)
**coerente** (descrive la restituzione «nel passo del lotto che consuma il plafond, prima della numerazione», ed è ciò
che il codice ora fa); [fatturazione](../../../guide/fatturazione.md) e Messaggi-di-Errore **coerenti**; le altre ci
arrivano da oggetti di contorno. **Indietro** la pagina BE `docs/it/backend/anagrafiche/manual/api_titoli_iva_soggetto.md`:
aggiornata nello stesso giro (la restituzione, il presidio di `imponibile_utilizzato`, il campo `ambito`).

| Punto | Che cosa | Dove |
| --- | --- | --- |
| 2 | Per ogni nota di credito del lotto, **nel suo posto dell'ordine fiscale** (data, numero, id) e prima del consumo delle sue righe «dal segno», il servizio chiama la madre con la data della nota. Il contesto IVA del lotto porta `is_nota_credito`, letto con `config.fn_get_natura_doc_fiscale_id('NOTA_CREDITO')`, lo stesso building block della madre. Il diario del task conta le `restituzioni` (i movimenti) | `plafond_fattura_service.py`, `pipeline_repository.py` (`restituisci_plafond_nota_credito`, `batch_get_fattura_iva_context`), `pipeline_step_executor.py` |
| 3 | Già chiuso: l'API scrive solo forzature (Q3). Corretto il commento che nominava una sola madre | `titoli_iva_repository.py` |
| 4 | Nessun cambio: il serializer non porta `imponibile_utilizzato` | — |
| 5 | Il drawer accende il campo `ambito` (prima nessun rifiuto d'ambito accendeva un campo: `valido_al` non era legato) | `TitoloIvaDrawer.vue` |
| 6 | Policy rigenerate dal catalogo (cinque voci, nessun'altra differenza); cinque ripieghi senza `%s` | `error_policies_generated.py`, `error_messages_fallback.py` |

**Scelte.** Nessun `tx_id`: il passo non ne ha uno, e il consumo non lo passa (la madre ha `DEFAULT NULL`). Nessun guard
Python sulla data della nota: la madre la rifiuta già con `RESTITUZIONE_NON_INVOCABILE`, e una copia sarebbe una
seconda sede. La restituzione sta nel posto della nota e non in un giro a parte: il plafond che rende è capienza per le
fatture che la seguono.

**Censimento dei lettori** (punto 1) di `soggetti_titoli_iva_movimenti` e `imponibile_utilizzato`:

| Lettore | Esito |
| --- | --- |
| `TitoliIvaRepository.list_movimenti` e il registro nel `TitoloIvaDrawer` | Non ne dipende: legge ogni tipo dalla vista; l'etichetta e il colore di `NOTA_CREDITO` c'erano già (`mov_nota_credito`). La colonna documento mostra `#<id>` della nota, come per una fattura |
| `list_titoli_sfondati` e `TitoliIvaSfondatiView` | Non ne dipende: confronta `imponibile_utilizzato` col plafond; dopo una nota il numero scende, e un titolo può uscire dalla lista. È il significato giusto |
| `get_titolo`, `list_titoli_soggetto` (residuo `plafond - imponibile_utilizzato`) | Non ne dipende: legge la colonna, che resta la somma |
| `IvaResolverService` / `fn_resolve_iva_riga` (la capienza dell'anteprima) | Non ne dipende: la capienza la legge il DB; la nota la libera, ed è l'effetto voluto |
| `count_movimenti` (il guard di eliminazione del titolo, Q6) | Non ne dipende: conta tutti i tipi |
| `smoke-titoli-iva-annullo-movimento.py`, `smoke-consuma-plafond-lotto.py` | Non ne dipendono: costruiscono forzature e consumi, non note |

**Prove.** `test_plafond_fattura_service` 40/40 (cinque casi nuovi: la nota chiama la madre con la sua data, la fattura
no, l'ordine fiscale, il conteggio dei soli movimenti, le righe «dal segno» restano al consumo); `test_error_policies_classi`
verde (ogni codice vivo ha un ripiego); presidio autospec verde; `TitoloIvaDrawer.spec` 2/2; ruff e mypy puliti. Il binding
delle due SQL nuove è provato su dbdev in una transazione annullata (`EXPLAIN` della madre, contesto eseguito): i test
mockano il repository e non lo vedono. ⚠️ Il collaudo del giro intero (fattura e nota emesse) è nel copione [collaudo-in-app-titoli-iva-restituzione-plafond](../../work-in-progress/collaudo-in-app-titoli-iva-restituzione-plafond.md).

## 7. Perché un brief suo (domanda di Tid, 2026-12-01; ✅ deciso: brief suo)

> Scritta nella revisione di `anagrafiche` prima dello spostamento: «qui» è quel brief.

Il 2026-11-23 (§17.1 della revisione) Tid ha deciso che T10 sta **qui**, come giro di questa revisione e non col cantiere delle note di
credito. Spostarlo **revocava** quella decisione, e la sceglieva Tid. La regola del 2026-10-21 (AGENTS.md, «un tema, un
brief») apre un brief solo quando porta qualcosa che i file non portano. Brief vicini verificati il 2026-12-01: in
`work-in-progress/` nessun brief ha per tema i titoli IVA o il plafond. Il registro dei residui ha D-4 (`COOPERATIVA`),
che è un altro punto.

**Per un brief suo:**

* T10 non è più una revisione della documentazione. Completa P4, una decisione di modello dell'agosto 2026, e scrive una
  funzione madre nuova che il BE chiama dalla pipeline di fatturazione. È uno sviluppo con un suo ciclo: richiesta al
  BE, collaudo e i suoi residui (D-T10-3-bis verso vendite);
* questo brief ha 2800 righe e gli restano T11, i metadati e l'archiviazione. Con T10 dentro, la chiusura aspetta il giro
  BE/FE di T10;
* le decisioni D-T10-1 … -8 e il §34 si spostano così come sono: qui resta un rimando, come per T6 e T9.

**Per restare qui:** la decisione di §17.1 c'è già, l'analisi è scritta e il giro DB è uno solo.

**Proposta:** un brief suo, con il §34 spostato e un rimando nella revisione. T11 va avanti lì senza aspettarlo.
✅ **Decisa da Tid il 2026-12-01**: è questo brief. Revoca il «qui» del §17.1 della revisione (2026-11-23) per il solo T10.

## 8. Alla chiusura

Il brief va in `work-done/` quando il giro DB e il giro BE/FE sono committati. D-T10-3-bis deve essere
arrivata al tema vendite, in un brief o come voce del registro dei residui. Le guide del §3 devono essere allineate.
Il collaudo non lo trattiene: vive nel copione [collaudo-in-app-titoli-iva-restituzione-plafond](../../work-in-progress/collaudo-in-app-titoli-iva-restituzione-plafond.md) (2026-12-02), come i collaudi di magazzino, e
all'archiviazione il rimando qui va corretto in `../../work-in-progress/`.

### 8.1 La segnalazione al tema vendite (D-T10-3-bis, D-T10-12) — testo pronto, 2026-12-02

> Scritta dalla sessione BE/FE su richiesta di Tid, per la riga 8. Alla chiusura la sessione DB la copia **così com'è**
> nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) (voce sotto) e aggiunge in `.codex/PROJECT_CONTEXT.md`
> § «Aperto — Media priorità» la riga d'indice qui in fondo, con il percorso `work-done/2026/…` di questo brief.
>
> ✅ **Copiata il 2026-12-02** (sessione DB). La voce è nel registro così com'è, con la data. La riga d'indice no: il
> registro vuole in PROJECT_CONTEXT **lo stesso titolo** della voce («Residui di `work-done/…`») seguito dai titoli delle
> sue voci, come le righe dei residui degli altri brief. È entrata in quella forma; il testo qui sotto resta com'era.

**Voce per il registro dei residui:**

- **Residui di `work-done/2026/brief-db-titoli-iva-restituzione-plafond.md`** (ereditati il <data di chiusura> dalla
  chiusura, §4 D-T10-3-bis e §4-bis D-T10-12). Tutti e due stanno sullo stesso bordo: **la nota di credito, per un
  cliente con dichiarazione d'intento, su operazioni che il titolo aveva coperto**. Il giro dei titoli IVA li ha lasciati
  fuori apposta, perché la risposta è una regola di vendite e non del registro del plafond. Decide Tid, poi team DB:
  - **la nota di credito «dal segno» esce ad aliquota ordinaria** (D-T10-3-bis). `vendite.fn_lotto_natura_dal_segno` fa
    nota di credito un gruppo di attività a somma negativa, per esempio lo storno di un canone anticipato quando il
    contratto cessa a metà periodo. Le righe di quella nota sono righe normali, **senza** `riga_rettificata_id`. Nel
    passo `consuma_plafond_lotto` passano quindi dal risolutore come quelle di una fattura. Sotto un titolo con tetto, la
    madre del consumo le copre per **zero**, perché nella nota non c'è un positivo da nettare, e le righe vanno
    all'**ordinaria**. Ne escono due effetti:
    1. la nota storna ad aliquota piena un'operazione che la fattura aveva emesso non imponibile, quindi l'IVA della nota
       non è quella dell'operazione che corregge;
    2. il plafond che la fattura stornata aveva consumato **non torna** al titolo.

    Il giro non restituisce, perché senza una riga rettificata si dovrebbe scegliere da quale fattura togliere, ed è
    proprio ciò che la decisione C ha escluso. Una strada da valutare è già nel modello: la nota dal segno **cita** le
    fatture che storna. Dallo storno si risale al pezzo addebitato, alla sua riga di fattura e alla fattura
    (`fn_popola_fatture_rettifiche`, `DatiFattureCollegate`). Se lo storno di un pezzo già fatturato diventasse una
    **rettifica di riga**, prenderebbe l'IVA della riga (N-1) e restituirebbe il plafond dalla madre che c'è già, entro
    i due tetti. La domanda per vendite è se lo storno di un pezzo fatturato sia, nel modello, una rettifica di riga;
  - **la rettifica di uno sconto non muove il plafond** (D-T10-12). Una riga negativa della fattura, uno sconto, ha un
    movimento `FATTURA` negativo: restituisce dentro il netto della fattura (decisione C). La nota che la rettifica ha
    una riga **positiva**: toglie lo sconto, e l'operazione coperta torna più grande. Un movimento `NOTA_CREDITO` però
    è solo negativo, e il tetto di D-T10-2 su un consumo minore o uguale a zero è zero, quindi il plafond non si muove.
    Quando la stessa nota rettifica anche la merce (il reso di tutta la fattura), il tetto per fattura (D-T10-13) dà
    comunque il numero giusto. Quando invece la rettifica positiva dello sconto **non** è compensata da rettifiche
    della merce nella stessa nota, sul titolo restano operazioni non imponibili senza il plafond che consumano. La
    domanda per vendite è se quella riga debba **consumare** come una fattura (un movimento `FATTURA` su una nota di
    credito, oggi rifiutato dal guard del registro) o se una nota di credito non debba poter togliere uno sconto da
    sola.

**Riga d'indice per PROJECT_CONTEXT:**

- **La nota di credito su operazioni coperte da una dichiarazione d'intento** (`work-in-progress/registro-residui-aperti.md`,
  da `work-done/2026/brief-db-titoli-iva-restituzione-plafond.md` D-T10-3-bis, D-T10-12): la nota dal segno esce
  all'ordinaria e non restituisce; la rettifica di uno sconto non riconsuma. Decide Tid, poi team DB.
