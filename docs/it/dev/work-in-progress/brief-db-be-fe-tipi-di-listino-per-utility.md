# Brief DB + BE/FE — I tipi di listino di un'utility si configurano dall'interfaccia

> **Aperto il** 2026-12-29 · **Ultima revisione:** 2027-01-02
> **Chi scrive:** sessione DB (`dev/db-tid`), su richiesta di Tid. **A chi:** Tid, team DB, team BE/FE.
> **Origine:** trovato scrivendo la guida [tipo-di-business-utility](../../guide/tipo-di-business-utility.md).

## ⏭️ Chi riparte — aggiornato al 2027-01-02

**Riparte: Tid, col push e il collaudo a video (§7). P0 e P3 sono scritti, verificati e committati il 2026-12-29 (§6-ter): la scheda «Utility/Tipi di listino» delle Matrici, i suoi endpoint, la frase nella tendina del listino. Prima del collaudo il backend va ricaricato. La richiesta DB-8 (§6-ter) è applicata il 2027-01-02, col lotto di «Questo business è pronto?».**

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | ✅ Tid | Q-1, Q-2 e Q-3, come proposte (2026-12-29) | §4 | — |
| 0-bis | ✅ Tid | Q-3 riconfermata (A); Q-4: nessun brief nuovo, basta il lucchetto sul codice interno (2026-12-29) | §4, §9 | — |
| 1 | ✅ Tid | Il via per P1, e il range `20261229-01` … `-12` (2026-12-29). Usati `-01` … `-06`; `-07` … `-12` liberi | — | — |
| 1-bis | ✅ team BE/FE | P0: FE-2, i censimenti, il building block (2026-12-29) | §6-ter | — |
| 2 | ✅ sessione DB | P1: il giro DB, un lotto solo (2026-12-29) | §5, §5-bis, §6-bis | — |
| 3 | ✅ Tid | P2 (2026-12-29): apply e `ci_apply` (14:42), pgTAP verdi sul runner, doc auto-generata, verifica critica, commit. Il push è fatto; resta il messaggio all'altra sessione DB (§8, I-2) | §5-bis | — |
| 4 | ✅ team BE/FE | P3: la pagina della matrice, un giro solo (2026-12-29) | §6-ter | — |
| 4-bis | ✅ sessione DB e Tid (2027-01-02, lotto `20261230-44` … `-56`) | DB-8: il guard dei listini confronta la coppia, non la presenza delle colonne | §6-ter | — |
| 5 | **Tid** | Il push del giro BE/FE, poi il collaudo a video | §7 | 4 |
| 6 | chi chiude | Le guide del §8, poi il brief in `work-done/` | §8 | 5 |

**Decisioni aperte di Tid:** nessuna. **Da committare:** niente; il giro BE/FE è committato il 2026-12-29, manca il push.

---

## 1. Il difetto

Un'utility nuova (per esempio «Mobilificio») si aggiunge dal pannello di configurazione, e i ruoli ammessi si danno dalla
pagina Matrici. Ma **non può avere un listino**:

1. quali tipi di listino ammette un'utility lo dice `config.listini_tipologie_utilities`;
2. senza una riga accesa per la coppia, `vendite.trgfn_listini_guard_tipologia_utility` rifiuta il listino con
   `E_LISTINO_TIPOLOGIA_UTILITY`, e la tendina dei tipi di listino resta vuota;
3. **nessuna pagina e nessun endpoint scrivono quella tabella**: le righe arrivano solo dal CSV del programma.

**La matrice ha un secondo lettore** (verifica del 2026-12-29, §9): `script.fn_check_riga_erogazione`, motivo 1
(`E_RIGA_TIPOLOGIA_FUORI_UTILITY`). La sollevano i guard sulle righe di **contratto** e di **offerta**, e la leggono
`script.fn_check_articolo_riga` e il picker degli articoli. Senza la riga della coppia, quindi, un articolo di quel tipo non
entra nemmeno in un'offerta o in un contratto di quell'utility. Preventivo, ordine e bolla non leggono la matrice.

**Classe B**: l'operatore è fermo, e lo sblocca solo chi sviluppa.

## 2. DB o BE/FE? Tutti e due

| Lato | Che cosa manca |
| --- | --- |
| **DB** | La tabella è un seed di **catalogo**: il CSV comanda, e a ogni suo ritocco riscriverebbe ciò che l'azienda ha configurato. In più il CSV porta l'`id`: una riga nata dall'interfaccia potrebbe prendere un numero che il CSV userà domani |
| **BE/FE** | La pagina e i suoi endpoint |

⛔ **Il BE/FE non parte prima del DB**: una pagina su questa tabella, oggi, farebbe configurare dati che un aggiornamento può
riscrivere.

**Il modello da ricopiare c'è, in parte:** è la matrice gemella `config.utilities_tipi_ruolo` (quali ruoli ammette
un'utility), seed di primo impianto per riga con D-U-10
([brief-db-utility-gestite-dall-emittente](../work-done/2026/brief-db-utility-gestite-dall-emittente.md) §6). Da lei si
ricopiano la riga del registro, il lucchetto sulle due colonne e il caricamento sulla chiave naturale.
⚠️ **Non è un precedente per il passaggio**: il suo CSV non era caricato da nessun changeSet, quindi è **nata** di primo
impianto. Qui un caricamento c'è già, chiavato sull'`id`, e va ritirato (DB-3).

## 3. La strada scartata: il pannello generico

Aggiungere la tabella a `config.tabelle_gestibili` sembrava bastare: il verbo la saprebbe scrivere, e il form risolve
da solo le chiavi esterne. Ma l'**elenco** del pannello mostra codice, descrizione e stato, e una matrice non ha né
codice né descrizione: si vedrebbero righe senza nome.

## 4. Le decisioni

### Q-1 — La specie del seed ✅ Tid, 2026-12-29

**Primo impianto, per riga**, come la gemella. Il CSV crea le righe e le aggiorna finché nessuno le tocca;
una riga modificata dall'installazione resta com'è.

### Q-2 — Chi scrive, e da dove ✅ Tid, 2026-12-29: B

| Strada | Pro | Contro |
| --- | --- | --- |
| A. Il backend scrive la tabella, come fa per la gemella | Meno lavoro | Il permesso sta solo nel backend |
| **B. Un verbo del DB, col guard del super admin nella prima riga** | È il modello «una scrittura, un verbo»; la tabella si chiude all'applicazione | Un verbo in più |

**B.** Nessun codice di prodotto scrive oggi quella tabella dall'applicazione, quindi chiuderla non toglie niente a
nessuno. La scrivono però dei **test**: un test del backend e sei pgTAP, che vanno riletti (DB-6, BE-4). La
gemella resta com'è: ci passa quando un lavoro la riapre.

### Q-3 — Togliere a un'utility un tipo di listino che sta già usando ✅ Tid, 2026-12-29: A, riconfermata

> Tid ha scelto A il 2026-12-29, prima che la verifica trovasse il secondo lettore (§1, §9), e l'ha **riconfermata** lo
> stesso giorno con le conseguenze complete, scritte in «Che cosa succede davvero».

Si spegne **la coppia**, cioè la riga della matrice: né l'utility, né il tipo di listino. «Mobilificio + Servizi» spento
vuol dire che il mobilificio non fa più listini di servizi. Il mobilificio resta, e «Servizi» resta per le altre utility.

La domanda nasce solo se il mobilificio ha **già** un listino di servizi:

| Strada | Che cosa succede |
| --- | --- |
| **A. Si può spegnere** | Il listino che c'è continua a dare prezzi; non se ne creano altri di quel tipo. La pagina avvisa prima: «c'è 1 listino di questo tipo» |
| B. Si rifiuta | Prima si chiude il listino, poi si spegne la coppia |

**A.** È ciò che il guard fa già: guarda il listino che nasce o cambia tipo, non quelli che ci sono.

**Che cosa succede davvero con la strada A** (2026-12-29, dopo la verifica). Spenta la coppia «Mobilificio + Servizi»:

| Che cosa | Dopo lo spegnimento |
| --- | --- |
| Il listino di servizi che c'è | Resta, e dà i prezzi ai documenti che lo usano |
| Un listino nuovo di servizi | Rifiutato |
| Le righe di contratto e di offerta **già scritte** con un articolo di servizi | Restano come sono |
| Una riga **nuova** di contratto o di offerta con un articolo di servizi | Rifiutata, e l'articolo non compare più nella scelta |
| Preventivo, ordine, bolla | Niente: non leggono la matrice |

L'avviso della pagina dice tutte e due le cose: quanti listini ci sono, e che gli articoli di quel
tipo non entreranno più in offerte e contratti nuovi (BE-2).

### Q-4 — L'utility creata dall'interfaccia e il numero che il programma può riusare ✅ Tid, 2026-12-29: nessun brief nuovo

> ⚠️ **Corretta il 2026-12-29.** La prima stesura diceva che il caricamento avrebbe riscritto l'utility
> dell'installazione **senza un errore** (classe A). Era sbagliato: non avevo letto il lucchetto. Tid ha indicato la
> strada («l'`id` può coincidere, ma non deve sovrascrivere il codice interno»), e quella protezione **c'è già**.

`config.utilities` è nel pannello e accetta righe nuove; il suo seed è di catalogo e cerca la riga **per `id`** (da 1 a 5
nel CSV). «Mobilificio», creato dal pannello, prende il numero 6.

**Che cosa succede se il programma esce con una sesta utility sua, col numero 6.** Il caricamento prova ad aggiornare la
riga 6, che è il Mobilificio, cambiandole il `codice_interno`. Il lucchetto `trg_utilities_a03_lock_columns_upd` lo
rifiuta con `E_CODICE_NON_MODIFICABILE`, e l'aggiornamento **si ferma con un errore**. Il Mobilificio resta intatto, e
con lui ruoli, tipi di listino, listini e aziende. Il lucchetto vale anche per chi aggiorna il programma: lo apre solo
la porta di manutenzione, che è un atto voluto e lascia traccia. Il caricamento delle utility gira prima di quelli
delle due matrici, quindi nemmeno loro arrivano a scrivere.

**Che cosa resta.** Nessun dato sbagliato. Resta che su quell'installazione l'aggiornamento si ferma (classe B), e
solo il giorno in cui il programma aggiunge un'utility al suo elenco. Non serve un brief:

* **DB-6** prova la protezione: un aggiornamento che arriva sull'`id` di un'utility con un altro `codice_interno` è
  rifiutato, e la riga resta com'era. Così la garanzia non dipende dal ricordarsela;
* la pagina `manual/` di `config.utilities` scrive il vincolo: **un'utility nuova del programma non entra nel CSV con un
  `id` scelto a mano** finché non è deciso come darle un numero che nessuna installazione può avere già (§8).
  ⚠️ **Superato il 2026-12-29:** quel «come» lo decide il brief del seed per `id` (numeri sotto 100.000 al programma), e
  la regola la scrive lui. Questo punto esce dal giro: §8, I-1.

**Il censimento delle altre tabelle del pannello** (2026-12-29, chiesto da Tid; letto da `tabelle_gestibili.csv`, dai
caricamenti di `80_data` e dalla doc auto-generata, non dal catalogo vivo). Le tabelle del pannello che accettano righe
nuove sono 64:

| Gruppo | Quante | Che cosa succede se il programma riusa un `id` dell'installazione |
| --- | --- | --- |
| `codice_interno` col lucchetto | 44 | L'aggiornamento si ferma con un errore, la riga resta (come `config.utilities`) |
| Senza lucchetto, e nessun caricamento per chiave trovato | 4 | Niente: il programma non le riscrive |
| **Senza lucchetto, seed cercato per `id`** | **16** | **La riga dell'installazione viene riscritta, senza errore** |

Le sedici: `catalogo.unita_misura`, `config.aspetti_beni`, `config.causali_trasporto`, `config.classi_utenze`,
`config.conti_contabili`, `config.forme_giuridiche`, `config.iva_assoggettamenti`, `config.iva_natura`, `config.lingue`,
`config.modalita_pagamento`, `config.tipi_utenze`, `pratiche.handler_flussi`, `pratiche.template_flussi`,
`vendite.articoli_gruppi`, `vendite.articoli_spesa`, `vendite.articoli_tipologie`. Quattordici hanno un `UNIQUE` sul
codice, che ferma solo il caso in cui il codice nuovo esiste già; `forme_giuridiche` e `template_flussi` nemmeno quello.
Fra loro ci sono tabelle fiscali (natura IVA, modalità di pagamento): **classe A**. Una verifica precedente di questo
punto non è stata trovata nei brief. ⛔ **Non è lavoro di questo brief**, che non tocca nessuna delle sedici: ha un
brief suo (Tid, 2026-12-29), [brief-db-seed-per-id-e-righe-nate-dal-pannello](../work-done/2026/brief-db-seed-per-id-e-righe-nate-dal-pannello.md).

## 5. Il giro DB

- [x] **DB-1** (2026-12-29). La riga 10 in `dbops.automazione_seed_primo_impianto`, forma per riga (Q-1).
- [x] **DB-2** (2026-12-29). Il lucchetto di colonna su `utility_id` e `tipologia_id`, col codice
  `E_LISTINO_TIPOLOGIA_UTILITY_IMMUTABILE` (classe `CONFLITTO_STATO`, messaggio id 1789). Si rigenera subito dal runner,
  in `90_end/20261229-06`.
- [x] **DB-3** (2026-12-29). Il CSV senza `id`, caricato sulla chiave naturale `(utility_id, tipologia_id)`.
  ⚠️ **Cambiato rispetto al piano:** nessun caricamento nuovo. Il caricamento che c'è (`80_data/changelog/20260413-04`,
  `runOnChange` con `validCheckSums: ANY`) è stato ritoccato sul posto: chiave naturale al posto dell'`id`, colonna
  `id` tolta. Due caricamenti sullo stesso CSV sarebbero due sedi della stessa regola, e su un database da zero quello
  vecchio spento lascerebbe la matrice vuota fino a quello nuovo.
  **La regola del «rilascio precedente» (§11.7) qui non morde, e il motivo è sul modello:** protegge le righe
  personalizzate dall'installazione, e prima di questo rilascio nessuna strada dell'applicazione le può personalizzare.
  Quando il runner crea il trigger, segna come nate dal seed le righe con `user_insert = SEED`.
- [x] **DB-4** (2026-12-29). Il verbo `config.fn_imposta_tipo_listino_utility` (`20_code/config/20261229-01`) e la
  tabella in sola lettura per l'applicazione, nelle tre sedi: `90_end/20261229-05`, il loop di
  `90_end/ci_apply/20260205-41`, `scripts/sql/provision_zeroerp.sql`. ⚠️ **L'utente non è un parametro**: il verbo lo
  legge dalla sessione, come gli altri verbi del super admin. Il contratto del §6-bis è corretto.
- [x] **DB-5** (2026-12-29). Il guard passa le descrizioni (`20_code/vendite/20261229-03`), e la frase è «L'utility %s non
  ammette listini di tipo %s.» Gli id restano nel contesto dell'errore.
- [x] **DB-6** (2026-12-29). `db/pgtap/config/test-tipi-listino-utility-v1.sql`, 30 asserzioni, si costruisce i dati.
  ⚠️ **Un caso del piano non è nel test, e il motivo è sul modello:** «una riga modificata sopravvive al ricaricamento
  del CSV». Il ricaricamento è una scrittura del software (la sessione del migratore), che un test che gira come
  applicazione non sa fare. La regola è del framework e la prova `dbops/test-seed-primo-impianto-software-v1`; qui si
  prova ciò che dà alla matrice quella garanzia: è iscritta, e il trigger è montato.
  **I sei pgTAP che scrivevano la matrice** passano dal builder nuovo `dbops.fn_pgtap_imposta_tipo_listino_utility`
  (`20_code/dbops/20261229-04`); `dbops/test-guard-attivo-occhi-del-proprietario-v1` chiama il verbo dal suo super admin,
  perché ha dei vincoli differiti aperti che il builder chiuderebbe.
- [x] **DB-7** (2026-12-29). La vista `config.vw_listini_tipologie_utilities_seed` (`20_code/config/20261229-02`). La
  gemella non ce l'ha: resta fuori da questo giro.

## 5-bis. Che cosa è stato provato, e che cosa lancia Tid in P2

**Provato dalla sessione DB** (2026-12-29, `scripts/prova_changeset.py` sullo scratch, transazione in `ROLLBACK`):

| Che cosa | Esito |
| --- | --- |
| Il lotto nell'ordine di Liquibase: `-01` … `-04`, i CSV (simulati: lo strumento non estrae `loadUpdateData`), la convergenza del seed, `-05`, `-06` | ✅ eseguito per intero, catalogo identico dopo |
| Il pgTAP nuovo | 28 ok, 2 rossi: il 3 (l'`INSERT` diretto) e il 16 (`nata_dal_seed`). ⚠️ Rossi **per costruzione**: lo scratch gira da proprietario, che ha i privilegi ed è la sessione del migratore. Come applicazione non si è potuto provare (`SET ROLE` negato sullo scratch) |
| I sei pgTAP riletti | cinque verdi (22, 15, 23, 20, 5). `test-guard-attivo-occhi-del-proprietario-v1`: 6 ok e 6 rossi, **gli stessi** della versione committata sullo scratch (l'RLS da proprietario non si vede) |
| I presidi che leggono i registri toccati (seed di primo impianto, lucchetti, `vw_non_editable_fields`, canale e campo, DEFINER senza `PUBLIC`, `search_path`) | nessun rosso nuovo |
| `dbops/test-viste-app-solo-select-v1` | un rosso nuovo sullo scratch, **della prova**: la vista nuova nasce coi privilegi di default, e li toglie la passata `ci_apply`, che lo scratch non esegue |
| I guardrail dei changeSet e dei pgTAP | ✅ |

⚠️ **Non provato dalla sessione DB:** il caricamento vero del CSV da Liquibase e i test come applicazione. Erano la
prova di P2.

**✅ P2 fatto da Tid (2026-12-29):** il lotto applicato su dbdev, che aveva già le righe con l'`id` di prima, e sullo
scratch, con `ci_apply`; i pgTAP verdi sul runner, come applicazione; la doc auto-generata rigenerata. ⚠️ Il
caricamento **da zero** lo prova la CI al push.

**P2, nell'ordine:** l'apply; `db-ci-apply`; poi i pgTAP: `config/test-tipi-listino-utility-v1`, i sei riletti,
`dbops/test-viste-app-solo-select-v1`, `dbops/test-seed-primo-impianto-postura-v1`,
`config/test-seed-primo-impianto-installazione-v1`, `dbops/test-lock-columns-convergenza`,
`dbops/test-definer-senza-public-v1`; la doc auto-generata; il pre-commit sul range.

**I file del lotto** (l'albero è condiviso con l'altra sessione DB: si committano questi e non altri):

* changeSet nuovi: `20_code/config/20261229-01` e `-02`, `20_code/vendite/20261229-03`, `20_code/dbops/20261229-04`,
  `90_end/20261229-05` e `-06`;
* ritoccati: `80_data/changelog/20260413-04`, `90_end/ci_apply/20260205-41`, `scripts/sql/provision_zeroerp.sql`;
* CSV: `config/listini_tipologie_utilities.csv`, `config/codici_errore.csv`, `config/messaggi_errore.csv` (riga 364
  riscritta, riga 1789 nuova), `dbops/automation_lock_columns.csv`, `dbops/automazione_seed_primo_impianto.csv`;
* pgTAP: quello nuovo e i sei riletti;
* doc: le pagine `manual/` di `config.listini_tipologie_utilities`, `config.fn_imposta_tipo_listino_utility`,
  `config.vw_listini_tipologie_utilities_seed`, `dbops.fn_pgtap_imposta_tipo_listino_utility`,
  `dbops.automazione_seed_primo_impianto`, `vendite.trgfn_listini_guard_tipologia_utility`; le guide automazione-db,
  configurazione-iniziale-e-aggiornamenti, pgtap-come-si-scrive-un-test; questo brief.

## 6. La richiesta al BE/FE

- [x] **BE-1.** Elenco, creazione e modifica della matrice, riservati al super admin (`AdminAPIView`), sul modello di
  `views_utilities_tipi_ruolo.py`. La scrittura chiama il verbo di DB-4. Nell'elenco, le **descrizioni** di utility e tipo,
  e il **segno del seed** dalla vista di DB-7: una riga proposta dal programma, una volta modificata, non riceve più gli
  aggiornamenti, e la pagina lo dice.
- [x] **BE-2.** Il numero dei listini che usano la coppia, per l'avviso di Q-3; il modello c'è,
  `UtilitiesTipiRuoloUsageView`. L'avviso dice anche che gli articoli di quel tipo non entreranno più in offerte e contratti
  nuovi (Q-3).
- [x] **BE-3.** I codici d'errore nuovi (`genera_error_policies`) e la pagina della doc API: il rifiuto del lucchetto
  (DB-2), `E_SEED_COLONNA_DEL_SOFTWARE`, `E_SEED_RIGA_NON_CANCELLABILE`, il rifiuto di chi non è super admin. I nomi
  sono quelli del §6-bis, definitivi dal 2026-12-29.
- [x] **BE-4.** `apps/vendite/tests/db/test_prezzo_riga_commessa_db.py` (riga 411) scrive la matrice con un `INSERT`: con
  la tabella in sola lettura passa dal verbo, o dal costruttore pgTAP
  `dbops.fn_pgtap_imposta_tipo_listino_utility(<utility_id>, <tipologia_id>[, <attivo>])`. ⚠️ **Da P2 quel test è rosso**
  finché non cambia: è il primo passo di P3.
- [x] **BE-5** (trovato in P1, 2026-12-29). `backend/apps/core/services/error_messages_fallback.py` (riga 864) porta la
  frase vecchia di `E_LISTINO_TIPOLOGIA_UTILITY`. Quella nuova è «L'utility %s non ammette listini di tipo %s.», e i due
  valori sono descrizioni. Manca la voce di `E_LISTINO_TIPOLOGIA_UTILITY_IMMUTABILE`: «L'utility e il tipo di listino di
  una riga della matrice non si cambiano.»
- [x] **FE-1.** Una quarta scheda, «Utility/Tipi di listino», in `MatriciListView.vue`, accanto a Utilities/Ruoli, con
  elenco e drawer sul modello di `UtilityTipoRuoloDrawer.vue`. Le etichette in `it.json` e `en.json`. ⚠️ È la quarta
  matrice della pagina: prima di ricopiare si cerca nel catalogo dei building block, e alla seconda copia si estrae
  (regola del 2).
- [x] **FE-2.** Nel drawer del listino, quando la tendina dei tipi è vuota, una frase che dice perché e dove si configura.
- [x] **Da censire:** chi legge la tendina dei tipi di listino e ne tiene una copia in memoria, perché dopo una modifica
  la veda aggiornata.
- [x] **Da censire, la garanzia ritirata (§8):** i lettori di `config.listini_tipologie_utilities` che contano sul fatto che
  le righe siano quelle del seed. Uno è noto: `apps/vendite/tests/db/_listino_di_prova.py` (riga 16) dichiara il seed
  «contratto». L'elenco non è chiuso.

⚠️ La sessione DB ha letto questi file solo per scrivere la richiesta: la forma la decide il team BE/FE. Com'è stato
fatto, e dove è diverso da qui: §6-ter.

## 6-bis. Il piano di sviluppo: un giro DB, un giro BE/FE

**L'idea.** Il team BE/FE riceve dal DB, in **un solo push**, tutto ciò che gli serve: il contratto è scritto qui sotto
prima di cominciare, così non deve tornare a chiedere. Ciò che non dipende dal DB parte subito.

### Il contratto fra DB e BE/FE

| Che cosa | Forma | Chi la usa |
| --- | --- | --- |
| Scrivere la matrice | **Un verbo solo**, `config.fn_imposta_tipo_listino_utility(p_utility_id, p_tipologia_id, p_attivo)`: crea la coppia se manca, altrimenti la accende o la spegne. Restituisce l'`id` della riga. **L'utente non si passa**: il verbo legge `app.current_user_id` dalla sessione, e senza utente rifiuta. Argomenti `NULL`: `E_SCRIPT_CHIAMATA_NON_VALIDA`; utility o tipo inesistenti: `E_PADRE_INESISTENTE`. Un verbo invece di due: creazione e modifica sono la stessa chiamata | BE-1 |
| Leggere la matrice | La tabella, in sola lettura. Le descrizioni vengono dalle due tabelle madri, già lette dal backend | BE-1 |
| Il segno del seed | `config.vw_listini_tipologie_utilities_seed`: `listini_tipologie_utilities_id`, `nata_dal_seed`, `campi_del_software` (sempre vuoto: la forma è per riga). Stessa forma di `config.vw_email_template_seed` | BE-1 |
| Le tendine di utility e tipo | Niente di nuovo: le due tabelle sono già fra quelle leggibili (`config.tabelle_gestibili.lookup`) | FE-1 |
| Il conteggio per l'avviso | Niente dal DB: lo fa il backend, come per la gemella | BE-2 |
| I rifiuti | `E_PERMESSO_NEGATO` (chi non è super admin, da `script.fn_guard_super_admin`), `E_LISTINO_TIPOLOGIA_UTILITY_IMMUTABILE` (il lucchetto sulle due colonne, nuovo), `E_SEED_COLONNA_DEL_SOFTWARE` e `E_SEED_RIGA_NON_CANCELLABILE` (già a catalogo). Il messaggio di `E_LISTINO_TIPOLOGIA_UTILITY` cambia testo, non codice | BE-3 |

✅ **Definitivo dal 2026-12-29** (P1 scritto). Rispetto alla proposta sono cambiate due cose: il verbo non riceve
l'utente, e la chiave della vista si chiama `listini_tipologie_utilities_id`.

### I passi

| Passo | Chi | Che cosa | Dipende da |
| --- | --- | --- | --- |
| **P0** ✅ 2026-12-29 | BE/FE | Ciò che non aspetta il DB: FE-2 (la frase sotto la tendina vuota), i due censimenti del §6 (chi tiene in memoria la tendina; chi conta sul contenuto del seed), la ricerca del building block per la quarta scheda (FE-1) | — |
| **P1** ✅ 2026-12-29 | sessione DB | **Un solo lotto di changeSet**, tutto DB-1 … DB-7: il verbo, la vista, il messaggio del guard; la riga del registro, il lucchetto, il codice e il messaggio nuovi, il CSV senza `id` col suo caricamento portato sulla chiave naturale; il lucchetto rigenerato; la sola lettura nel loop dei grant. Con i pgTAP nuovi e i sei riletti, le pagine `manual/` e le guide del DB | il via di Tid |
| **P2** ✅ 2026-12-29 | Tid | **Un solo** apply, `ci_apply`, pgTAP, doc auto-generata, commit e push | P1 |
| **P3** ✅ 2026-12-29 | BE/FE | **Un solo giro**: BE-1 … BE-4, FE-1, e ciò che P0 ha trovato. Poi la guida tipo-di-business-utility | P2 |
| **P4** | Tid | Il collaudo a video (§7) | P3 |
| **P5** | chi chiude | La suite intera una volta, il brief in `work-done/`, la riga tolta da `PROJECT_CONTEXT.md` | P4 |

### Perché non servono altri passaggi

* **Niente giro DB di ritorno per i codici d'errore:** stanno tutti in P1, e due esistono già.
* **Niente giro DB per il test del backend** (BE-4): quel test chiama il verbo come super admin, e il verbo c'è da P2.
* **Niente attesa del BE/FE sui censimenti:** partono in P0. Se un lettore chiede qualcosa al DB, la richiesta arriva
  **prima** di P1 e ci entra, invece di aprire un secondo giro.
* **Il rischio che resta** è uno: la forma nuova di DB-3 (il caricamento portato dall'`id` alla chiave naturale). Lo
  scratch non esegue `loadUpdateData`: la prova vera è l'apply di P2, da zero e su dbdev che ha già le righe. Se non
  regge, si ferma P2, non P3.

## 6-ter. Il giro BE/FE (2026-12-29): com'è fatto, e che cosa ha trovato

**La forma della pagina è diversa da FE-1, e il motivo è sul modello.** FE-1 chiedeva un elenco con drawer, come la gemella.
Quell'elenco è una lista configurabile, e vuole una definizione nel catalogo `ui.*` che non c'è: sarebbe servito un secondo
giro DB. Ma utility e tipi di listino li decidono i loro cataloghi, e il verbo ha un gesto solo: è una **matrice limitata dal
catalogo**, l'eccezione che lo standard del frontend prevede. A sinistra le utility col numero dei tipi ammessi, a destra
tutti i tipi con un interruttore che salva da solo (`ElencoDettaglio` e `MatriceCatalogo`, già a catalogo). Nessun building
block nuovo, nessuna «riga nuova» da creare.

| Punto | Com'è fatto |
| --- | --- |
| BE-1, BE-2 | `GET /config/utilities-tipi-listino/`: tutte le coppie, col segno del seed e il numero dei listini. `PUT …/<utility_id>/<tipologia_id>/` con `{"attivo"}`: chiama il verbo. Pagina: `backend/config/manual/api_utilities_tipi_listino.md` |
| BE-3, BE-5 | Policy rigenerate (una voce nuova), i due ripieghi scritti. ⚠️ Quello di `E_LISTINO_TIPOLOGIA_UTILITY` non porta i `%s`: è la regola senza argomenti |
| BE-4 | `test_prezzo_riga_commessa_db` passa dal builder; 7 test verdi |
| FE-1 | `UtilitiesTipiListinoView.vue`, seconda scheda delle Matrici. Spegnere rilegge e chiede conferma, con le due conseguenze di Q-3 |
| FE-2 | `TipologiaListinoSelect.vue`: la frase sotto la tendina, solo a lettura riuscita |
| Censimento: chi tiene in memoria la tendina | Solo `TipologiaListinoSelect`: rilegge quando la matrice cambia in un'altra scheda. Il lookup `config.listini_tipologie` è l'elenco dei tipi, non la matrice |
| Censimento: chi conta sulle righe del seed | Nessuno. L'applicazione legge la matrice solo in `ListiniRepository.list_tipologie_per_utility`; i test (`_listino_di_prova`, `test_listini_selezionabili_db`, `test_utility_non_gestita_db`, `test_date_validita_guard_comune_db`) cercano una coppia accesa qualunque |

**Due fatti da sapere guardando la pagina:**

* il **numero dei listini** segue la RLS: con un'azienda di lavoro scelta conta solo i suoi, e l'avviso lo dice;
* il **segno del seed** non cambia dopo una modifica: la pagina può dire «proposta dal programma», non «già modificata».

**Trovato e corretto nel drawer del listino** (`ListinoDrawer.vue`):

* in modifica il tipo appena caricato veniva azzerato, e il Salva restava spento finché non lo si risceglieva. C'era già
  prima di questo lavoro (classe B);
* un listino col tipo spento mostrerebbe il campo vuoto: ora la tendina tiene la sua voce, marcata «non attiva»;
* il salvataggio mandava sempre utility e tipo: ora solo se uno dei due cambia.

**Verifica critica del giro BE/FE** (sessione nuova, 2026-12-29). Un difetto nella pagina, corretto (classe B): non scorreva, e i
tipi o le utility oltre il bordo basso non si raggiungevano. Misurato con Chromium e il CSS del progetto, su una pagina ricostruita
con la stessa catena di contenitori; nell'applicazione vera si guarda al collaudo (§7, passo 2). Aggiornata anche la nota in
[analisi-modello-di-estensione](analisi-modello-di-estensione.md) §4-bis, che diceva ancora «da nessuna pagina».

**Doc API riletta** (2026-12-29). La pagina nuova corrisponde al codice. Corrette due pagine rimaste indietro: `api.md` non la
elencava fra quelle di Config; `api_listini.md` dava la coppia non ammessa come `E_VENDITE_VALIDATION`, mentre esce
`E_LISTINO_TIPOLOGIA_UTILITY` (400), provato su dbdev in transazione annullata. Ora la pagina dice anche che la `PATCH` con la
coppia di prima è rifiutata se il tipo è spento: ✅ nota tolta il 2027-01-02, con DB-8.

**Richiesta al team DB:**

- [x] **DB-8.** ✅ Scritto e applicato il 2027-01-02: changeSet `20261230-46`, test 31, 32 e 33 di
  `config/test-tipi-listino-utility-v1`. Nota della doc API aggiornata. I guard delle righe di contratto e di offerta non
  hanno lo stesso difetto: il loro `WHEN` confronta già articolo, erogazione e fonte, valore vecchio e nuovo.
  La richiesta com'era: `vendite.listini`, trigger `trg_listini_a10_guard_tipologia_utility_ins_upd`: è `UPDATE OF utility_id,
  tipologia_id`, e scatta quando le colonne sono **nominate**, anche se il valore non cambia. Provato su dbdev il 2026-12-29,
  in transazione annullata: spenta la coppia, un `UPDATE` con la descrizione nuova e la coppia di prima è rifiutato con
  `E_LISTINO_TIPOLOGIA_UTILITY`. Contraddice Q-3 («guarda il listino che nasce o cambia tipo»). Serve il confronto fra valore
  vecchio e nuovo. Il drawer non ci arriva più, ma ogni altro chiamante sì (classe B). La sessione DB guardi se i guard delle
  righe di contratto e di offerta, che leggono la matrice da `script.fn_check_riga_erogazione`, hanno la stessa forma.

**Provato:** i test nuovi (API 5, DB vero 5, vitest 12), i test di `apps.config`, vitest di `amministrazione` e dei componenti
di `vendite`, lint, guard del frontend, presìdi di OpenAPI, doc API, codici d'errore e i18n. **Non provato:** la pagina nel
browser (è il §7) e la suite intera (P5).

**I file del giro BE/FE** (l'albero porta anche file del negozio, di un'altra sessione: si committano questi e non altri):

* backend: `apps/config/` (`api/urls.py`, `api/views_utilities_tipi_listino.py`, `db/utilities_tipi_listino_repository.py`,
  `services/utilities_tipi_listino_service.py`, i due test), `apps/core/services/error_messages_fallback.py` e
  `error_policies_generated.py`, `apps/vendite/tests/db/_listino_di_prova.py` e `test_prezzo_riga_commessa_db.py`;
* frontend: `amministrazione/` (`api/utilitiesTipiListino.js`, `views/UtilitiesTipiListinoView.vue` col suo spec,
  `views/MatriciListView.vue`), `vendite/components/` (`TipologiaListinoSelect.vue` e `ListinoDrawer.vue` coi loro spec),
  `core/constants.js`, `locales/it.json` e `en.json`;
* doc: `backend/config/index.md` e `manual/api_utilities_tipi_listino.md`, `backend/vendite/manual/api_listini.md`, `dev/api.md`, la guida tipo-di-business-utility, il catalogo dei
  building block del frontend, `PROJECT_CONTEXT.md`, l'analisi-modello-di-estensione, questo brief.

## 7. Il collaudo a video

1. Dal pannello, un'utility nuova «Mobilificio», senza contatore.
2. In Matrici, i ruoli emittente e cliente; poi, nella scheda nuova, i tipi Prodotti e Servizi. Con la finestra
   bassa, la scheda scorre fino all'ultimo tipo.
3. Sull'azienda, si accende l'utility.
4. Si crea un listino di tipo Prodotti: **deve riuscire**. Nella tendina non c'è «Consumi».
5. Si spegne Prodotti: l'avviso conta un listino; quello esistente resta, uno nuovo è rifiutato (Q-3).
6. Si riapre il listino esistente: il tipo si legge ancora, «non attiva», e la descrizione si corregge e si salva.

Il collaudo prova l'intera catena di un business nuovo: se si ferma in un altro punto, è un difetto da segnare qui.

## 8. Vicini, guide, garanzie

**Brief vicini verificati (2026-12-29):** [brief-db-seed-per-id-e-righe-nate-dal-pannello](../work-done/2026/brief-db-seed-per-id-e-righe-nate-dal-pannello.md),
nato da Q-4: le righe aggiunte dal pannello e il seed cercato per `id`. Non tocca questa tabella. [analisi-modello-di-estensione](analisi-modello-di-estensione.md) §4-bis, che
rimanda qui. Decide come un modulo si lega a un'utility e non serve per questo lavoro.
[listini-fornitori](listini-fornitori.md) e [sviluppo-listini-da-flussi](sviluppo-listini-da-flussi.md) parlano di listini, non
di quali tipi ammette un'utility.

**I due giri in parallelo** (2026-12-29: l'altro brief è di un'altra sessione, coi changeSet `20261228-15` … `-19`,
applicati nello stesso migrate delle 14:42). Gli oggetti non si toccano: il perimetro dell'altro giro è il registro
`dbops.seed_tabelle_per_id`, cioè le tabelle il cui CSV porta l'`id`, e con DB-3 il CSV della matrice non lo porta più
(verificato sul registro dopo l'apply: la matrice non c'è). I punti di contatto sono tre:

| # | Che cosa | Che cosa ne segue |
| --- | --- | --- |
| I-1 | L'altro giro porta a 100.000 la sequenza di `config.utilities`: il «numero 6» di Q-4 non capita più a un'utility creata dopo | Il vincolo di Q-4 sulla pagina `manual/` di `config.utilities` **non si scrive qui**: la regola dei due intervalli la porta l'altro brief (P-7). Resta la prova del lucchetto in DB-6, che è l'allarme. I pgTAP di DB-6 non contano sul numero che prende l'utility nuova |
| I-2 | L'altro giro censisce in coda le tabelle scritte fuori dal pannello col seed cercato per `id`: oggi la matrice è una di quelle | Con DB-3 il CSV ha perso l'`id` (2026-12-29) e la matrice ne è uscita. **Da dire all'altra sessione** (lo fa Tid): la matrice è «chiusa da questo brief», è in sola lettura per l'app e la scrive solo il verbo |
| I-3 | File in comune: la guida configurazione-iniziale-e-aggiornamenti (qui il §4, là il §1), `PROJECT_CONTEXT.md`, e la numerazione dei changeSet | Le due guide si modificano per sostituzione del testo, rilette prima. Il range dei numeri lo dà Tid |

**Guide verificate** (`scripts/guide_coinvolte.py`, 2026-12-29):

| Guida | Esito |
| --- | --- |
| tipo-di-business-utility | ✅ Aggiornata il 2026-12-29: il passo 3 ha la sua pagina, e che cosa succede spegnendo un tipo |
| configurazione-iniziale-e-aggiornamenti | ✅ Aggiornata il 2026-12-29: il §4 nomina i tipi di listino, la gemella, i tipi di garanzia e le causali di magazzino |
| automazione-db | ✅ Aggiornata il 2026-12-29: il §4.9 nomina la vista di DB-7 |
| architettura-permessi-e-autorizzazioni | Coerente: il lavoro usa i meccanismi che descrive |
| pgtap-come-si-scrive-un-test | ✅ Aggiornata il 2026-12-29: il builder della matrice nella tabella dei builder |
| gestione-listini | Riletta il 2026-12-29: coerente. Non parla di quali tipi ammette un'utility |
| emittenti-fiscali, generazione-cliente, gestione-delle-istanze-utility | Restituite per `config.utilities` e per la gemella, che il lavoro non tocca: coerenti |

Le guide si aggiornano nel giro che cambia il comportamento: quelle del DB al passo 2, la guida
tipo-di-business-utility quando la pagina esiste (passo 4). Le pagine `manual/` sono aggiornate dal 2026-12-29 (elenco in §5-bis); il registro del primo impianto ora dice dieci
tabelle. Quella di `config.utilities`, col vincolo di Q-4, non si tocca qui (I-1).

**Garanzie ritirate:** una. Oggi le righe della matrice sono uguali su ogni installazione, perché le scrive solo il CSV.
Dopo, un'installazione può averne di sue.

| Lettore lato DB | Dipende dal contenuto del seed? |
| --- | --- |
| `vendite.trgfn_listini_guard_tipologia_utility` | No: cerca la coppia che gli arriva, accesa |
| `script.fn_check_riga_erogazione` (e, attraverso lei, `script.fn_check_articolo_riga` e il picker) | No: cerca la coppia fra l'utility del documento e il tipo dell'articolo |
| `dbops.fn_pgtap_crea_listino` | No: prende una coppia accesa qualunque, e non scrive la matrice (riletta il 2026-12-29) |

Censimento sulla doc auto-generata, 2026-12-29: si ripete sul catalogo all'inizio del giro. Al BE/FE si chiede il suo (§6).

## 9. Verifica critica della sessione DB (2026-12-29)

Chiesta da Tid sul brief appena scritto. Che cosa ha trovato, e dove è finito:

| # | Che cosa | Classe | Dove |
| --- | --- | --- | --- |
| V1 | La matrice ha un secondo lettore, sulle righe di contratto e di offerta. Q-3 era stata decisa senza | B | §1, Q-3 |
| V2 | `config.utilities` ha il seed chiavato sull'`id` e righe nate dal pannello. ⚠️ Corretta: la riga non si riscrive, il lucchetto sul `codice_interno` ferma l'aggiornamento | B | Q-4, DB-6 |
| V3 | La gemella non è un precedente per il ritiro del caricamento vecchio | C | §2, DB-3 |
| V4 | Il «rilascio precedente» si chiude sul modello, senza aspettare la scrittura | C | DB-3 |
| V5 | I test scrivono la matrice: uno del backend, sei pgTAP | B | DB-6, BE-4 |
| V6 | Il segno del seed non era chiesto | C | DB-7, BE-1 |
| V7 | Lucchetto da rigenerare subito, codici d'errore non elencati, modello di BE-2, quarta copia della scheda, guide | C | DB-2, §6, §8 |

---

{% include-markdown "signature-core.md" %}
