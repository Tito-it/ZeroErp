# Brief DB — Revisione dello schema `script`: la documentazione, il codice contro la doc, i duplicati e i building block

## ⏭️ Chi riparte — aggiornato al 2026-12-22

**Riparte la sessione DB col resto della riga 5, prima tutto il DB e poi il BE (Tid, 2026-12-21). Il team FE ha la
richiesta delle cifre in aumento (§7), il team BE la rigenerazione delle policy d'errore per
`E_NUMERO_DOCUMENTO_CIFRE_ESAURITE` e per `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`, con la sua riga di fallback (§7).
*Prima, 2026-12-22:* l'annullo del titolo IVA chiamato male ha il suo codice di invocazione: Tid ha rivisto Q-S-21,
perché `E_PARAMETRO_INVALIDO` contraddice la guida degli errori. `20261222-07` (la check) e `-08` (la madre) scritti,
provati sullo scratch (pgTAP rosso senza, verde con), verificati, applicati (dbdev e scratch), pgTAP verde col runner,
doc auto-generata rigenerata; pagine `manual/` e baseline B-7 aggiornate, committato (§8.1).
*Prima, 2026-12-22:* il super admin su un oggetto la cui area non è a catalogo ha BLOCCATO come tutti: `20261221-43`
scritto, provato sullo scratch, verificato, applicato (dbdev e scratch), pgTAP verde col runner, doc auto-generata
rigenerata; pagine e guida aggiornate, committato (§8.1).
*Prima, 2026-12-22:* il numero del documento che finisce le cifre si ferma, e le cifre di un registro che ha già
numerato si possono aumentare (riga 5-ter): `20261221-40` … `-42` verificati, applicati, pgTAP verdi col runner, doc
auto-generata rigenerata, committati.
*Prima, 2026-12-21:* Tid ha accolto le tre proposte del §8.1, nell'ordine dalla più grave. D-21 con D-1, D-7 e Q-S-14
(riga 5-bis) è chiuso: `20261221-35` … `-39` verificati da un'altra sessione, applicati, pgTAP verdi col runner, doc
auto-generata rigenerata, committati (`d97340618`). D-3 e il ritiro dei morti senza dipendenze (righe 2-bis e 4) sono chiusi: `20261221-28` … `-34`
applicati, pgTAP verdi col runner, doc auto-generata rigenerata, committati.
*Prima, 2026-12-21:* ripartiva la sessione DB con D-3. La metà BE/FE del giro 1b e le chiavi di D-3 sono committate (`07e77d46b`, riga 3-bis, §7) e sono nel branch DB. L'area spenta (Q-S-23, riga 3-ter) è applicata e committata (2026-12-21).
Il giro 1b è applicato (2026-12-21): 21 changeSet, `20261221-01` … `-21`, e due righe di catalogo per
`E_CODICE_CIFRE_ESAURITE`; pgTAP verdi col runner, `/verifica-db` fatta, doc auto-generata rigenerata, committato.
Le domande per Tid nate dal giro sono nel §8.1. L'esito voce per voce è nel
§4.2. Il test del backend che era rosso in CI è ritirato con la copia che presidiava (riga 3-bis, §7).
*Prima, 2026-12-20 notte:* ripartiva la sessione DB, col giro 1b al via di Tid. Il giro 1a è applicato, coi pgTAP verdi col runner, la doc
auto-generata rigenerata e committato (2026-12-20 notte, riga 2). *Prima, 2026-12-20:* ripartiva Tid, con l'apply del giro 1a. Il giro 1a era scritto e provato sullo scratch
(2026-12-20): 14 changeSet, `20261220-01` … `-14`, e due righe di catalogo per `E_JOB_RUN_NON_TROVATA`; l'esito voce per
voce è nel §4.2. D-3 resta fuori: aspetta il FE (§7). Le decisioni del §5 sono tutte prese (2026-12-20): non resta nessuna domanda
aperta, salvo la sede della veste di sessione (Q-S-2), che per decisione aspetta la misura del costo nelle policy
(fase 5). Il giro 0, la documentazione, è chiuso su tutte e nove le aree e committato, con la doc auto-generata
rigenerata (2026-12-20): il suo racconto, area per area, sta nell'archivio
[brief-db-revisione-script-storia](../work-done/2026/brief-db-revisione-script-storia.md). Il piano dei giri è stato
rivisto lo stesso giorno (§9): ogni scoperta verificata ha un giro (§4.6). Le correzioni al brief sono committate col giro 1a.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | Tutte le decisioni del §5, Q-S-1 … Q-S-22 (2026-12-20) | §5 | — |
| 2 | ✅ Tid | Giro 1a: applicato `20261220-01` … `-14`, pgTAP del §4.2 verdi col runner, doc auto-generata rigenerata, commit (2026-12-20 notte). Il rosso di `test-fn-get-uo-id-for-user` col runner app (caso 6, `UPDATE` diretto di `identita_digitali`, che l'app non ha) è corretto dalla `/verifica-db` del reseller: la veste si invecchia con `dbops.fn_pgtap_imposta_veste`, 7/7 | §4.2, fase 4 | — |
| 2-bis | ✅ Tid | D-3, i `reason_key` di due check: applicato `20261221-28` e `-29`, pgTAP verdi col runner, doc auto-generata rigenerata, commit (2026-12-21) | §4.2, §4.3, fase 4 | — |
| 3 | ✅ Tid | Giro 1b: applicato `20261221-01` … `-21`, pgTAP del §4.2 verdi col runner, `/verifica-db` fatta, doc auto-generata rigenerata, commit (2026-12-21) | §4.2, fase 4 | — |
| 3-bis | ✅ team BE/FE | La richiesta del giro 1b (`vuole_identita` chiesta al DB e la copia ritirata, le policy rigenerate, il ripiego di `E_CODICE_CIFRE_ESAURITE`, i due testi), le chiavi di D-3 e le due segnalazioni dell'area C2; in più, il ritiro della scorciatoia del super admin (`07e77d46b`, 2026-12-21) | §7 | — |
| 3-ter | ✅ Tid | Q-S-23, l'area spenta: applicato `20261221-22`, `-23`, `-24`, `script/test-permessi-tetto-area-v1.sql` verde col runner, doc auto-generata rigenerata, commit (2026-12-21) | §4.5, fase 5 | — |
| 4 | ✅ Tid | Il ritiro dei morti che non dipendono da niente: applicato `20261221-30` … `-34`, pgTAP verdi col runner, doc auto-generata rigenerata, commit (2026-12-21) | §4.3, fase 5 | — |
| 5 | sessione DB | Building block e sedi uniche, nell'ordine della sessione DB, prima tutto il DB e poi il BE (Tid, 2026-12-21) | §4.4, fase 5 | per Q-S-1 la richiesta al BE (§7) |
| 5-bis | ✅ Tid | D-21 con D-1, D-7 e Q-S-14: `20261221-35` … `-39` e tre righe di catalogo, scritti, verificati, applicati, pgTAP verdi col runner, doc rigenerata, commit `d97340618` (2026-12-21) | §4.4, fase 5 | — |
| 5-ter | ✅ Tid | Il numero del documento che finisce le cifre si ferma, e le cifre si aumentano: `20261221-40` … `-42`, due righe di catalogo nuove e un messaggio riscritto, scritti, verificati, applicati, pgTAP verdi col runner, doc rigenerata, commit (2026-12-22) | §8.1, fase 5 | — |
| 5-quater | team BE/FE | Le cifre in aumento nel drawer del registro, la chiave i18n del blocco, le policy d'errore rigenerate | §7 | — |
| 5-quinquies | ✅ Tid | Il super admin su un oggetto fuori catalogo: `20261221-43` applicato, `script/test-permessi-tetto-area-v1.sql` verde col runner, doc auto-generata rigenerata, commit (2026-12-22) | §8.1, fase 5 | — |
| 5-sexies | ✅ Tid | Il codice di invocazione dell'annullo: `20261222-07`, `-08` e le due righe di catalogo applicati, `anagrafiche/test-stiva-movimenti-annullo-v1.sql` verde col runner, doc auto-generata rigenerata, commit (2026-12-22) | §8.1, fase 5 | — |
| 5-septies | team BE | `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`: policy rigenerate e una riga di fallback | §7 | 5-sexies |
| 6 | sessione DB | I giri nati dalle decisioni: righe e kit (Q-S-11), indirizzi (Q-S-6), registro errori (Q-S-17), trigger function DEFINER (Q-S-18) | §4.5, fase 5 | il via; per Q-S-6 la rilettura della storia degli indirizzi |
| 7 | team BE/FE | Le richieste del §7, scritte col percorso intero al via del giro che le porta | §7 | il giro |
| 8 | sessione DB | Il giro dei metadati: COMMENT e il presidio `test-comment-al-presente` esteso a `script` | §3.5, fase 6 | 4, 5 e 6: non si riscrive il COMMENT di un oggetto che si ritira |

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
> senza cambiarle. Il [registro dei residui](registro-residui-aperti.md) ha la voce «i COMMENT con la marca «rev» di
> sei `fn_scope_ef_whitelist_via_*`»: entra qui (B-15 la corregge: sono 32 adattatori più 7 oggetti) e alla chiusura si
> toglie dal registro.
> **Guide verificate:** `scripts/guide_coinvolte.py` su tutti i 480 oggetti dà 42 guide e 23 note di dominio. Le guide
> indietro sono aggiornate nel giro 0 (storia §3.6, §8); restano le parti **contraddette** dal codice, che aspettano
> una decisione (§3.6). Giro 1a (2026-12-20): sui changeSet `20261220-01` … `-14` lo script dà 46 guide e 8 note di
> dominio, quasi tutte per i nomi che i corpi interi citano. Le guide che descrivono le funzioni cambiate:
> `analisi-tracciamento-processi-e-job` **indietro** su `fn_job_run_end` (l'id inesistente), aggiornata nello stesso
> giro; `contratto-guc-app` §7.2 (`fn_get_uo_id_for_user` riceve l'utente come parametro), `architettura-permessi`
> §7.2, `emittenti-fiscali`, `fatturazione`, `gestione-commesse`, `gestione-ddt`, `gestione-ordini` (i due guard
> d'azienda: ne citano la regola, non gli argomenti) e `configurazione-e-gestione-parametri` (il codice inesistente è un
> errore) **coerenti**; `gestione-mail` §«La mail di un documento stampato» (la bozza è personale se chi la crea non ha
> un reparto: lo è anche col rapporto chiuso) **coerente**, aggiunta dalla verifica del 2026-12-20. Nessuna
> contraddetta. `script.fn_like_letterale`, nuovo, ha la sua pagina `manual/`: è un
> dettaglio interno delle ricerche, non un concetto di dominio che chieda una guida.
> Giro 1b (2026-12-21): sui changeSet `20261221-01` … `-21` lo script dà 39 guide e 18 note, in gran parte per i nomi
> che i corpi interi citano. **Indietro**, aggiornate nello stesso giro: `architettura-permessi-e-autorizzazioni` (il
> super admin e il catalogo), `emittenti-fiscali` (il banner e la vista), `storicizzazione-tabelle` (`origine_schema`),
> `processi-automatici-classe-e-identita` (la regola unica del tesserino), `automazione-db` §7 e
> `numerazione-documenti-e-codici` §2.1 (le cifre, un generatore per tabella), la nota `_guard-di-ruolo` (i valori nella
> frase). **Coerenti**, rilette sui punti che nominano gli oggetti cambiati: `risorse-umane-e-accessi`,
> `soggetti-e-ruoli-anagrafici`, `contratto-guc-app`, `modello-documento-di-vendita`, `generazione-cliente`,
> `audit-e-tracciabilita`. Le altre citano solo tabelle o funzioni che i corpi leggono e che non cambiano. Nessuna
> contraddetta.
> D-3 e ritiri (2026-12-21): sugli oggetti toccati lo script dà 36 guide e 2 note, quasi tutte per le tabelle delle policy.
> **Indietro**, aggiornate nello stesso giro perché nominavano oggetti ritirati: `Messaggi-di-Errore-e-Generazione-Log`,
> `gestione-degli-indirizzi`, `gestione-magazzino`, `storicizzazione-tabelle`, e `linee-guida-sql` §5. **Coerenti**:
> `contratto-guc-app` e le linee guida §10.3 parlano degli adattatori come famiglia, e tredici restano;
> `riclassificazione-vie` descrive la fusione delle vie, non la risalita ritirata. Le altre nominano oggetti che non cambiano. Nessuna
> contraddetta.
> Il super admin su un oggetto fuori catalogo (2026-12-22): sugli oggetti della catena degli oggetti lo script dà una
> guida e una nota. `architettura-permessi-e-autorizzazioni` **coerente** in §3 (il super admin passa su ciò che il
> catalogo ha, e con l'area si chiudono i suoi oggetti: era il codice a non raggiungerla) e **indietro** in §6.1 e §7.3,
> dove il catalogo non precedeva il super admin: aggiornata nello stesso giro. La nota `anagrafiche/_identificativo-fiscale`
> **coerente**: nomina il resolver dei soggetti, che ha un'area a catalogo. Orfana
> `fn_get_user_object_permissions_map`: è un dettaglio interno della mappa di `/me/`, non un concetto di dominio.
> Nessuna contraddetta.
> D-21 (2026-12-21): sugli oggetti toccati lo script dà 7 guide e nessuna nota. **Indietro**, aggiornate nello stesso
> giro: `gestione-listini` §6.1 (il guard unico), `gestione-preventivi` (quando parla `E_DOC_COMPONENTE_OBBLIGATORIO`) e
> `distinta-dei-kit`, che lo script non trovava: non diceva che un obbligatorio non si toglie dal documento. **Coerenti**:
> `righe-del-documento` (una riga in attesa si sposta e non si modifica), `gestione-contratti`,
> `gestione-offerte-commerciali`, `gestione-ordini`, `gestione-ddt`. Nessuna contraddetta.
> Il codice di invocazione dell'annullo (2026-12-22): sulla madre e sulla check lo script dà una guida di dominio,
> `iva-risolutore-di-riga`, **coerente**: parla dell'annullo come contro-movimento e non nomina i codici. La guida che
> conta, `Messaggi-di-Errore-e-Generazione-Log`, lo script la dà per `fn_log_and_raise_error`, insieme alle altre che
> nominano i building block chiamati: letta, la decisione accolta il 2026-12-20 la **contraddiceva** (§«E nella seconda
> riga NON si riusa `E_PARAMETRO_INVALIDO`»), e Tid l'ha rivista. Dopo il giro è coerente. **Coerente**
> `pgtap-come-si-scrive-un-test`: i casi nuovi leggono il codice con `dbops.fn_pgtap_codice_errore`. **Coerente** anche
> la pagina `manual/` del registro (`soggetti_titoli_iva_movimenti`): `E_TITOLO_IVA_ANNULLO_INCOERENTE` resta il codice
> della riga incoerente. Le altre guide dello script nominano solo building block trasversali
> (`fn_log_and_raise_error`, `fn_data_operativa`, `user_emittenti_fiscali`), che il giro non tocca.
> Baseline B-7, le sole tre righe del giro, misurate sullo scratch: `E_PARAMETRO_INVALIDO` 271 → 276 (277 prima del
> giro: i +6 sono di giri già applicati, il giro ne toglie uno); `E_TITOLO_IVA_ANNULLO_INCOERENTE` esce dallo scatto
> (resta nel solo guard del registro, senza famiglia nota); `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE` nasce con
> `PARAMETRO`, 3 punti.

⚠️ Il DDL e il corpo di ogni oggetto si prendono dal catalogo o dalla doc auto-generata, non dagli YAML. Gli id delle
scoperte (`A1-n`, `B-n`…) rimandano all'allegato
[brief-db-revisione-script-censimento](brief-db-revisione-script-censimento.md), dove stanno fatto, citazione e
proposta. Le pagine `manual/` descrivono i difetti aperti in «⚠️ Che cosa oggi non copre»: il giro che ne corregge uno
toglie anche quella riga.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data. Le fasi 1-3 chiuse sono nell'archivio.

* [x] **Fasi 1-3** — censimento, decisioni Q-S-1 … Q-S-5, Q-S-7 … Q-S-10, Q-S-12 ed EH-12, giro 0 della
  documentazione su tutte le aree, doc auto-generata rigenerata (2026-12-20, [storia](../work-done/2026/brief-db-revisione-script-storia.md))
* [x] **Analisi critica del piano** — i buchi fra censimento e giri, le decisioni nascoste nel giro 1, le ricadute BE
  mancanti, i censimenti per Q-S-15 e Q-S-18 (2026-12-20, §9, §4.6, §5.1)
* **Fase 2-bis — Le decisioni aperte** (§5)
  * [x] Q-S-6 e Q-S-11: accolte (Tid, 2026-12-20, notte)
  * [x] Q-S-13, Q-S-16, Q-S-17, Q-S-19, Q-S-20, nate dal giro 0: accolte (Tid, 2026-12-20, notte)
  * [x] Q-S-14, Q-S-15, Q-S-18, nate dal giro 0, e Q-S-21, Q-S-22, nate dall'analisi critica: accolte (Tid,
    2026-12-20, sera)
* **Fase 4 — Giro 1, i difetti verificati** (§4.2), in due lotti, un via per lotto
  * [x] 1a, senza decisione: [x] scritto, [x] provato sullo scratch (2026-12-20, D-3 escluso), [x] applicato da Tid,
    [x] pgTAP col runner, [x] doc rigenerata (2026-12-20, notte); D-3: [x] scritto, [x] provato sullo scratch
    (2026-12-21), [x] applicato da Tid, [x] pgTAP col runner, [x] doc rigenerata (2026-12-21)
  * [x] 1b, con la decisione già presa e gli orfani: [x] scritto, [x] provato sullo scratch, [x] pagine e guide,
    [x] applicato da Tid, [x] pgTAP col runner, [x] verifica critica, [x] doc rigenerata (2026-12-21)
* **Fase 5 — I giri con decisione** (§4.3, §4.4, §4.5), uno per tema, l'ordine di Tid
  * [x] Ritiro dei morti che non dipendono da niente (§4.3, primo elenco): [x] scritto, [x] provato sullo scratch,
    [x] pgTAP, pagine e guide (2026-12-21), [x] applicato da Tid, [x] pgTAP col runner, [x] doc rigenerata (2026-12-21)
  * [ ] Q-S-1: il BB del perimetro, i 13 adattatori vivi, il registro (dopo la richiesta al BE, §7)
  * [x] Il guard del prezzo in attesa sui componenti, D-21 con D-1 e D-7, e il guard di Q-S-14 sulla cancellazione del
    componente obbligatorio, che sta sulle stesse tabelle: [x] censito chi scrive, [x] scritto, [x] provato sullo
    scratch, [x] pagine e guide, [x] verifica critica, [x] applicato da Tid, [x] pgTAP col runner, [x] doc rigenerata
    (2026-12-21)
  * [ ] Le tre proposte del §8.1 accolte da Tid (2026-12-21), dalla più grave:
    * [x] Il numero del documento che finisce le cifre, e le cifre in aumento: [x] scritto, [x] provato sullo scratch,
      [x] pagine e guida, [x] verifica critica (2026-12-21), [x] applicato da Tid, [x] pgTAP col runner, [x] doc
      rigenerata (2026-12-22)
    * [x] Il super admin su un oggetto fuori catalogo: [x] censito chi chiama, [x] scritto, [x] provato sullo scratch,
      [x] pagine e guida (2026-12-22), [x] verifica critica, [x] applicato da Tid (2026-12-22; il corpo vivo è identico
      al file), [x] pgTAP col runner, [x] doc rigenerata (2026-12-22)
    * [x] L'errore di parametro nella madre dell'annullo del titolo IVA, poi esteso alla check (Tid, 2026-12-22):
      [x] censito chi chiama e chi legge, [x] scritto, [x] provato sullo scratch, [x] pagine e baseline B-7
      (2026-12-22), [x] verifica critica, [x] applicato da Tid, [x] pgTAP col runner, [x] doc rigenerata (2026-12-22)
  * [ ] Q-S-18: l'esecuzione delle trigger function DEFINER tolta all'app, nei nove schemi, dal loop dei grant
  * [ ] Le altre sedi uniche del §3.3
  * [ ] La misura di Q-S-2 (il costo della veste di sessione nelle policy) e l'allineamento delle 7 funzioni
  * [ ] Q-S-11, le righe e i kit: D-6, D-2, D-4, D-5, ognuno col pgTAP che costruisce il caso; la guida
    `distinta-dei-kit` §5 resta com'è, è il codice che la raggiunge
  * [ ] Q-S-6, la catena unica dell'indirizzo, dopo la rilettura della storia; la guida `gestione-degli-indirizzi`
    nello stesso giro
  * [ ] Q-S-17, il registro degli errori conserva i valori
  * [x] Q-S-23, l'area spenta nega l'accesso a tutti, super admin compreso (§4.5): [x] scritto, [x] provato sullo scratch,
    [x] pagine e guida, [x] applicato da Tid, [x] pgTAP col runner, [x] doc rigenerata (2026-12-21)
  * [ ] Q-S-13, l'accensione del cambio password obbligato: richiesta al BE (§7)
* **Fase 6 — Il giro dei metadati** (§3.5), dopo i ritiri della fase 5
  * [ ] COMMENT al presente (l'elenco raccolto nel giro 0 è nella storia, §9), tolti gli oggetti che i giri 1 … 5
    hanno ricreato o ritirato
  * [ ] `script` nel presidio `dbops/test-comment-al-presente-v1`, per ultimo: prima sarebbe rosso
  * [ ] Le guide con nomi di brief o fotografie datate segnalate dal giro 0 (§8.2)
* **Fase 7 — Chiusura**
  * [ ] Suite pgTAP intera, archiviazione in `work-done/`
  * [ ] Il debito che resta va in un brief nuovo «aperto, non iniziato» (Q-S-4, le capability di vendita, è già uno),
    con un rimando breve nel registro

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
| G | il giorno operativo | `vendite.fn_sync_contabili_fondo_fattura` ricopia `fn_giorno_operativo` | il BB esistente (chiuso nel giro 1a) |
| A1-1 | «il rapporto di lavoro è in corso alla data operativa» (`ru.attivo`, `valido_dal`, `valido_al` contro `fn_data_operativa`) | `fn_veste_utilizzabile` e, dal giro 1a (`20261220-05`), `fn_get_uo_id_for_user`, che la riscrive per la veste tecnica | un BB del rapporto in corso, che le due chiamano: lo decide Tid (verifica del 2026-12-20) |
| C1-1 | la sorgente di una tabella | `trgfn_doc_stato_iniziale`, `trgfn_doc_stato_solo_dal_verbo` e, dal giro 1a, `trgfn_doc_guard_emittente_ba` cercano in `config.sorgenti` la riga di `TG_RELID` | un BB, quando si decide il modello: `target_table` **non è unica** (unici sono solo `codice` e `codice_interno`), e i tre lettori trattano in modo diverso le due righe; il guard del giro 1a lo rifiuta come errore di montaggio |

**Famiglie che non sono copie** (scelte volute, dette nei rapporti): i nomi-porta `fn_stato_*_id` sopra
`fn_stato_per_colonna_id`; le tre capability di magazzino; i guard di riga `erogazione_obbligatoria`,
`periodicita_canone`, `quantita_per_fonte` (ognuno con regola, codice e CHECK suoi); la famiglia CF e P.IVA (nessuna
copia dell'algoritmo).

### 3.4 Gli oggetti morti

Ricalcolati dalla sessione che coordina ([storia §3.7](../work-done/2026/brief-db-revisione-script-storia.md)): nessuna dipendenza in `pg_depend`, nessun corpo che li nomini fuori dai
commenti, nessun trigger, nessun file del backend fuori dai test, nessun CSV del seed. Restano i pgTAP che li provano.

**Senza chiamanti, e si ritirano** (§4.3):

* 19 adattatori `fn_scope_ef_whitelist_via_*`: `asset`, `attivita_fatturabile`, `commessa_attivita`, `contratto_riga`,
  `ddt_riga`, `documento_generato`, `evento_asset`, `fattura_sdi`, `flusso`, `inventario`, `listino`, `movimento`,
  `offerta_eccezione`, `ordine_riga`, `pratica`, `preventivo_riga`, `reso_riga`, `rettifica`, `trasferimento`;
* `fn_log` (due overload), `fn_get_vie_discendenti`, `fn_get_stradario`, `fn_resolve_codice_postale`,
  `fn_get_indirizzi_by_soggetto`, `fn_get_override_scaduti`;
* `script.log`, aggiunta il 2026-12-21 (G-26, decisione di Tid);
* le viste `vw_ita_province_regioni` e `vw_stati_estesi`.

**Senza chiamanti, ma restano** (⚠️ corretto il 2026-12-20: fino all'analisi critica stavano nell'elenco sopra, e il
§4.3 li avrebbe ritirati contro la decisione Q-S-9):

* `fn_get_record_id_as_of` e `fn_get_snapshot_as_of`: si correggono (G-1, giro 1b), la guida dello storico le raccomanda;
* `fn_subentro_cliente` e `fn_get_conto_bancario_predefinito` (che una guida prescrive): aspettano il consumatore;
* `fn_disdetta_cliente`: come il subentro (Q-S-16, accolta).

⚠️ `fn_subentro_cliente` e `fn_get_conto_bancario_predefinito` sono verbi di un dominio, non resti: «nessun chiamante»
può voler dire «il consumatore non è ancora costruito». Per loro la domanda era diversa (Q-S-9, decisa). Il nome `log` che il primo
censimento dava come usato era un falso positivo (G-26). Vivi solo nei pgTAP perché il registro che dovrebbe guidarli
non lo legge nessuno: `fn_scope_ef_whitelist`, `fn_scope_ba_ownership`, `fn_scope_fornitore_ownership` (B-11, Q-S-1).

### 3.5 I metadati

COMMENT delle 468 firme al 2026-12-20: 107 con «rev» o «latest review», 174 che citano un brief, 89 con un id di
changeSet, 152 con una data, 3 vuoti. Diversi elencano chiamanti che non chiamano più o che non esistono (A2-5, C1,
EH). Lo schema `script` non è nell'elenco del presidio `dbops/test-comment-al-presente-v1`: entra lì nel giro dei
metadati, così il difetto non rientra.

### 3.6 Le guide

Le guide indietro sono aggiornate nel giro 0 ([storia](../work-done/2026/brief-db-revisione-script-storia.md) §3.6 e §8). Restano le parti contraddette dal codice.
Le decisioni sono prese (2026-12-20): ogni guida si riallinea nel giro che costruisce la sua decisione.

| Guida | Che cosa | Decisione |
| --- | --- | --- |
| `gestione-degli-indirizzi` r. 155–159, 196, 198, 806 (al 2026-12-20) | dicono che processi e documenti scelgono l'indirizzo con la catena fra tipi o con `fn_get_indirizzo`; il codice dei documenti non lo fa | Q-S-6 |
| `distinta-dei-kit` §5 | il componente si giudica solo quando il legame nasce o cambia | Q-S-11 |
| `contratto-guc-app` §6 | la sede della veste di sessione | Q-S-2 (la misura) |
| `emittenti-fiscali` | il banner di setup; che cosa fa la riga di un super admin (B-3) | Q-S-3 |
| `contratto-guc-app` §5.1 | usa ancora `fn_scope_ef_whitelist` e `fn_scope_ba_ownership` come esempi | cadono con Q-S-1 |

## 4. I lavori proposti

EH-12 è chiuso nel giro della mail ([storia](../work-done/2026/brief-db-revisione-script-storia.md) §4.1).

### 4.2 Giro 1: i difetti verificati

⚠️ Riscritto il 2026-12-20 dopo l'analisi critica (§9). L'elenco di prima (F-1, A1-1, C1-1, C2-1, C2-2, D-3, G-5,
G-6, EH-1, G-3/G-4, B-1) conteneva due scelte non dette (EH-1, C1-1: ora Q-S-21 e Q-S-22), dava per aperta Q-S-12,
che è accolta, e non portava le voci del §8.1 che dichiarano «stesso giro». Ognuno col pgTAP che costruisce il caso.
Il range dei changeSet si chiede a Tid al via, per lotto.

#### Giro 1a — senza decisione

| Id | Che cosa si fa | Note |
| --- | --- | --- |
| F-1 | il termine passa da `fn_norm_testo` nelle due ricerche dello stradario | con i jolly del §8.1: `fn_norm_testo` toglie `%` ma non `_` (è `\w`), quindi l'escape di `_` va scritto; in `fn_search_soggetti_universale` vanno scritti tutti e due |
| A1-1 | `fn_get_uo_id_for_user` giudica con `fn_veste_utilizzabile` | la funzione sta sotto due policy delle mail: si prova col ruolo dell'app |
| B-1 | il controllo del montaggio, come il gemello | — |
| C1-1 | il guard legge l'etichetta da `config.sorgenti` con `TG_RELID`; l'argomento resta solo dove la tabella non è una sorgente | Q-S-22 ✅ |
| C2-1 | `valori` nei due motivi del preventivo | — |
| C2-2 | `dr.attivo` nel punto 5 della check della bolla | — |
| D-3 | `reason_key` nei due motivi di `fn_check_riga_erogazione` | con `fn_check_listino_cambiabile` (§8.1); le chiavi i18n sono nuove: cambia per primo il FE (§7) |
| G-5 | i due valori di `E_ERRORE_PARAMETRI_TABELLA` nell'ordine giusto | — |
| G-6 | `fn_job_run_end` su un id inesistente dà un errore tecnico | codice nuovo nel catalogo; il BE cattura già l'errore della chiusura (`job_run.py`) |
| EH-1 | il guard di parametro solleva `E_PARAMETRO_INVALIDO` | Q-S-21 ✅; richiesta al BE (§7) |
| G-31 | `vendite.fn_sync_contabili_fondo_fattura` sul BB `fn_giorno_operativo` | Q-S-19 ✅ |

##### Esito del giro 1a (2026-12-20, scritto e provato sullo scratch, non applicato)

| Id | ChangeSet | Che cosa è diventato | pgTAP che costruisce il caso |
| --- | --- | --- | --- |
| F-1 | `-01` … `-04` | BB nuovo `script.fn_like_letterale` (escape di `\`, `%`, `_`); nello stradario il termine passa prima da `fn_norm_testo`, poi dal BB; `fn_search_soggetti_universale` usa il BB | `script/test-search-termine-letterale-v1.sql` (nuovo), `script/test-fn-search-stradario.sql` (9-12) |
| A1-1 | `-05` | `fn_get_uo_id_for_user` filtra `OPERATORE`, `fn_veste_utilizzabile`, risorsa umana attiva e nelle date; via `ORDER BY`/`LIMIT` | `script/test-fn-get-uo-id-for-user.sql` (5-7), costo in `script/test-policy-funzioni-cost-v1.sql`; la sede nuova nell'elenco di `script/test-fn-veste-utilizzabile-v1.sql` (26), aggiunta il 2026-12-21 |
| B-1 | `-06` | il controllo del montaggio (`E_TRIGGER_ARGOMENTI_INVALIDI`); i 36 montaggi di oggi lo passano | `script/test-guard-emittente-scope-montaggio-v1.sql` (nuovo) |
| C1-1 | `-07` | etichetta **e colonna identificativa** dalla riga di `config.sorgenti` per `TG_RELID`; due argomenti su una sorgente, quattro altrove; i 9 trigger rimontati nello stesso changeSet | `vendite/test-guard-emittente-ba-unico-v1.sql` (1, 10-14), `magazzino/test-assets-guard-emittente-ba-v1.sql` |
| C2-1 | `-08`, `-09` | `valori` (il numero) nei due motivi; **in più** il guard dell'annullo passa a `fn_raise_primo_motivo_se_presente`, perché il presidio del primo motivo lo chiedeva | `vendite/test-preventivo-stati-dal-vocabolario-v1.sql` (19), `script/test-rubinetto-primo-motivo-v1.sql` (5: 84 punti) |
| C2-2 | `-10` | **smentito**: solo il COMMENT. Un componente attivo sotto una riga spenta non può esistere (`trgfn_child_requires_active_parent` e `trgfn_prevent_deactivate_if_children`); il pgTAP non riesce a costruire il caso, e il filtro sarebbe codice morto | `script/test-fn-check-ddt-emittibile-v1.sql` (invariato) |
| D-3 | `20261221-28`, `-29` | scritto il 2026-12-21, dopo le chiavi del FE: la `reason_key` nei quattro motivi delle due check, e i due COMMENT riscritti al presente (nominavano `OFFERTA`, che le funzioni rifiutano) | `vendite/test-righe-erogazione-da-articolo-v1.sql` (10-bis, 10-ter), `vendite/test-testata-dopo-emissione-rdb-v1.sql` (29-bis) |
| G-5 | `-11` | i valori nell'ordine del catalogo | `config/test-fn-get-parameter-full-categoria-cliente-v1.sql` (10) |
| G-6 | `-12` + catalogo | `E_JOB_RUN_NON_TROVATA` (TECNICO, messaggio 1735); **scelta**: prima di sollevare rilascia il lucchetto della corsia, se la chiamata ne nomina uno, perché il rollback non lo rilascia | `maintenance/test-job-run-lucchetto-corsia-v1.sql` (11-12) |
| EH-1 | `-13` | `E_PARAMETRO_INVALIDO`, col valore che dice quale. ⚠️ Rivisto il 2026-12-22: `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`, `20261222-07` (§8.1) | `anagrafiche/test-stiva-movimenti-annullo-v1.sql` (12) |
| G-31 | `-14` | il giorno del riporto da `fn_giorno_operativo` | `dbops/test-oggi-dal-fuso-aziendale-v1.sql` (5) |

Ogni pgTAP nuovo o esteso è rosso senza il suo changeSet e verde con. Il lotto intero, estratto sullo scratch, lascia
identici firma, risultato, volatilità, `SECURITY`, `search_path`, ACL e proprietario delle 13 funzioni cambiate; i
presidi del catalogo errori e i cancelli dei changeSet sono verdi.

⚠️ **Da lanciare col runner** (dal proprietario sono rossi per costruzione, con e senza il giro):
`rls/test-rls-email-ambito-reparto-operatore.sql`, che vede `fn_get_uo_id_for_user` sotto le policy delle mail, e il
test 27 di `vendite/test-annullo-documento-con-legami`.

#### Giro 1b — la decisione c'è già, o non serve: erano senza giro

| Id | Che cosa si fa | Decisione | Note |
| --- | --- | --- | --- |
| A1-2 | il super admin non passa su un codename fuori catalogo | Q-S-7 ✅ | con `fn_resolve_livello_area` sull'area fuori catalogo e l'azione spenta in `fn_get_permessi_effettivi_azioni` (§8.1, da verificare col pgTAP) |
| A1-3 | i segnaposto di `E_COD_INT_RUOLO` e di `E_SOGGETTI_RUOLI`; `%TYPE`; via il `LIMIT 1` | — | §8.1 |
| A2-1 | una regola sola per «operatore da assegnare», letta dal banner e da `dbops.vw_operatori_senza_emittente` | Q-S-3 ✅ | il campo del banner cambia valore, non nome; la guida `emittenti-fiscali` nello stesso giro |
| A2-2 | `fn_riattiva_utente_tecnico`: l'eleggibilità dalla sede della creazione, e l'errore se la veste o il legame mancano | — | era in §3.1 e in nessun giro |
| A2-3 | `fn_porta_manutenzione_aperta` con `E_SCRIPT_CHIAMATA_NON_VALIDA` | — | — |
| F-2 | `fn_get_or_create_soggetto_ruolo` restituisce il tipo dell'id | — | cambio di firma: `DROP` e `CREATE`, i sei chiamanti censiti prima |
| F-3 | `fn_get_soggetto_dati_by_ruolo` solleva dal catalogo | — | il suo test fissa il testo grezzo (§8.3): si corregge insieme |
| G-1, G-2 | il filtro `origine_schema` nelle due `*_as_of` e nel `LAG` di `fn_audit_summary` | Q-S-9 ✅ | — |
| Q-S-15 | un trigger su `config.stati` propaga il cambio di `codice_iso2` alle due copie | Q-S-15 ✅ | i lettori delle copie sono nel §5.1 |
| G-3, G-4 | via i tre `DROP TRIGGER` cablati; `UNIQUE (schema_tabella, nome_tabella)`; errore quando le cifre non bastano | Q-S-12 ✅ | codice nuovo nel catalogo; le funzioni generate chiamano `fn_generate_codice`, la correzione sta in una sede |

##### Esito del giro 1b (2026-12-21, applicato, pgTAP verdi col runner)

Decisioni di Tid prese al via (2026-12-21): il range è `20261221-01` … `-22` (il `-22` non è servito); un'azione
**ritirata** (`config.azioni_processo.attivo = false`) è negata a tutti, super admin compreso, e il pannello continua a
vederla; la riattivazione di un utente tecnico **resta chiusa** alla sessione del migratore, perché toglie anche la
revoca.

| Id | ChangeSet | Che cosa è diventato | pgTAP che costruisce il caso |
| --- | --- | --- | --- |
| A1-2 | `-01`, `-02`, `-21` | l'azione fuori catalogo o ritirata e l'area fuori catalogo negate anche al super admin; `-21` è il solo COMMENT di `fn_check_azione_processo` | `script/test-permessi-tetto-area-v1.sql` (24-a … 24-d) |
| A1-3 | `-03` | il ruolo si risolve per primo; `E_SOGGETTI_RUOLI` coi suoi tre valori, `E_COD_INT_RUOLO` col codice; `%TYPE`, via il `LIMIT 1` | `script/test-soggetto-ruolo-guard-e-creazione-v1.sql` (nuovo, 1-5) |
| A2-1 | `-04`, `-05` | la regola sta in `dbops.vw_operatori_senza_emittente`, e il banner conta le sue persone | `script/test-fn-get-setup-status.sql` (riscritto, 9) |
| A2-2 | `-06` … `-10` | BB nuovo `script.fn_processo_ammette_utente_tecnico`: lo leggono la creazione, la riattivazione e le due viste; la riattivazione si ferma se mancano la veste o il legame | `script/test-fn-processo-ammette-utente-tecnico-v1.sql` (nuovo), `script/test-fn-riattiva-utente-tecnico.sql` (11-13), `dbops/test-processo-vivo-v1.sql` (17) |
| A2-3 | `-11` | `E_SCRIPT_CHIAMATA_NON_VALIDA` | `script/test-fn-processo-ammette-utente-tecnico-v1.sql` (7) |
| F-2 | `-12` | `DROP` e `CREATE`: restituisce il tipo di `soggetti_ruoli.id` (bigint) | `script/test-soggetto-ruolo-guard-e-creazione-v1.sql` (6-8) |
| F-3 | `-13` | `E_PARAMETRO_INVALIDO` dal catalogo | `script/test-fn-get-soggetto-dati-and-user-profile.sql` (8-9) |
| G-1, G-2 | `-14` … `-16` | la versione si cerca anche per `origine_schema`, nelle due `*_as_of` e nel diff | `storico/test-storico-origine-schema-v1.sql` (nuovo) |
| Q-S-15 | `-17` | `config.trgfn_stati_propaga_codice_iso2`, `AFTER UPDATE` su `config.stati` | `config/test-stati-propaga-codice-iso2-v1.sql` (nuovo) |
| G-3, G-4 | `-18` … `-20` + catalogo | via i tre `DROP TRIGGER` cablati; `uq_sistema_codici_schema_tabella_nome_tabella`; `E_CODICE_CIFRE_ESAURITE` (TECNICO, messaggio 1739) | `config/test-sistema-codici-cifre-e-tabella-v1.sql` (nuovo) |

**Scelte della sessione, da confermare o smentire:**

* il controllo degli operatori da assegnare chiede anche l'**account acceso**, oltre alla veste utilizzabile di Q-S-3: il
  banner lo chiedeva già, e la regola unica non poteva perderlo;
* togliere il codice ISO2 a uno stato che ha forme giuridiche o nature dei soggetti **si rifiuta**
  (`E_PARAMETRO_INVALIDO`): nelle copie il codice è obbligatorio, e senza il rifiuto uscirebbe un errore su un'altra
  tabella;
* `fn_resolve_livello_area` **non guarda** `config.aree_funzionali.attivo`: un'area a catalogo ma spenta si risolve come
  una accesa, per tutti. Era così anche prima; la decisione di oggi parla delle azioni. Se il ritiro di un'area deve
  negare, è una decisione nuova (§8.1). ✅ Decisa lo stesso giorno: nega a tutti (Q-S-23, §4.5).

**Che cosa era provato prima dell'apply.** Tutto sullo scratch, in `ROLLBACK`, dal **proprietario**. I nove pgTAP nuovi o estesi per il giro
sono rossi senza i changeSet e verdi con; `test-processo-vivo-v1` è verde col giro. Dei 151 test che toccano gli oggetti
cambiati, 12 sono rossi con e senza il giro, e uno solo cambiava esito: il caso 17 di `test-processo-vivo-v1`, che
cercava `fn_e_obsoleto` nel testo, ora corretto. I 143 presidi trasversali danno lo stesso esito con e senza. Firma, ACL,
`SECURITY`, volatilità e colonne delle viste sono identiche, salvo il tipo di ritorno di F-2. La baseline delle famiglie
d'errore non ha rossi; allineate le sole tre righe del giro.

**Verifica critica (2026-12-21, `/verifica-db`).** Corpi confrontati col catalogo vivo: nessuna regressione. Corretti:

* `-14`: `E_QUERY_FAILED_SCHEMA_TABLE` nominava la tabella della madre, che c'è; ora quella di storico, come la gemella
  `-15` (test 8 di `test-storico-origine-schema-v1`);
* il catalogo di `E_PROCESSO_NON_ELEGGIBILE_UTENTE_TECNICO` e di `E_UTENTE_TECNICO_NON_TROVATO` descriveva la regola di
  prima: note, causa e soluzione riscritte, e via gli apostrofi doppi che si leggevano nella frase del secondo;
* due comportamenti senza prova: l'utente tecnico senza azienda fuori dalla vista delle persone
  (`test-fn-riattiva-utente-tecnico`, 10-bis e 10-ter), e il residuo tolto da `-18`, che il test 7 di
  `test-sistema-codici-cifre-e-tabella-v1` non toccava: ora senza `-18` è rosso;
* il censimento dei lettori delle due viste lato BE: mancava un test che ne legge il testo (§7).

✅ **Col runner**, dopo l'apply (Tid, 2026-12-21): verdi. La RLS e i `GRANT`, che la prova dal proprietario non vedeva, li
ha coperti questo passaggio.

### 4.3 Ritiri

⚠️ Riscritto il 2026-12-20: prima diceva «i morti del §3.4, dopo Q-S-1 e Q-S-9», e teneva insieme oggetti che non
dipendono da niente e oggetti che aspettano un building block.

* **Subito, col via**: il primo elenco del §3.4. I 19 adattatori senza chiamanti non aspettano il BB di Q-S-1: nessuno
  li chiama, e ritirarli non cambia nessun lettore. `fn_get_vie_discendenti` è fra questi (Q-S-20, accolta).
* **Con il giro di Q-S-1** (§4.4): i 13 adattatori vivi, `fn_scope_ef_whitelist`, `fn_scope_ba_ownership`,
  `fn_scope_fornitore_ownership` e le due tabelle del registro.
* **Non si ritirano**: il secondo elenco del §3.4.

Ogni ritiro toglie anche i pgTAP che provano l'oggetto, la pagina `manual/` e le righe delle guide che lo prescrivono.

**Esito del primo elenco** (applicato il 2026-12-21, pgTAP verdi col runner):

| ChangeSet | Che cosa |
| --- | --- |
| `20261221-30` | i 19 adattatori `fn_scope_ef_whitelist_via_*` senza chiamanti |
| `20261221-31` | `fn_log` (due overload), `fn_get_vie_discendenti`, `fn_get_stradario`, `fn_resolve_codice_postale`, `fn_get_indirizzi_by_soggetto`, `fn_get_override_scaduti` |
| `20261221-32` | `vw_ita_province_regioni`, `vw_stati_estesi`, senza `CASCADE` |
| `20261221-33` | il COMMENT di undici policy (nove di `vendite`, due di `pratiche`): dicevano di risalire con un adattatore ritirato, che non chiamavano già più. Ora dicono il modo e la chiave dell'espressione viva |
| `20261221-34` | `script.log`, facciata di `fn_log_error_only` (G-26, decisione di Tid del 2026-12-21) |

* **Censimento rifatto** il 2026-12-21 su scratch e dbdev: nessuna dipendenza in `pg_depend`, nessun corpo, nessuna
  espressione di policy; nel repo nessun file del backend, nessun seed, nessun changeSet delle fasi 70, 80, 85 e 90.
* **Garanzie ritirate**: nessuna. Nessun oggetto ritirato era un guard o un vincolo.
* **pgTAP**: gli otto `rls/test-rls-*-satelliti` che interrogavano un adattatore fanno la stessa domanda alla composizione
  (`fn_check_user_emittente_scope` sull'emittente di `fn_resolve_emittente_fiscale_id`), quindi la risalita resta provata.
  `anagrafiche/test-indirizzi-fallback` legge la vista del layer soggetto. Tolti i test che provavano solo un oggetto
  ritirato: il 32 di `dbops/test-fusioni-comune-stradario-v1` (la via soppressa la prova il 31, su `fn_search_stradario`)
  e i 20-21 di `script/test-permessi-funzioni-risoluzione`; i successivi sono rinumerati.
* **Guardrail**: `guardrail_forme_changeset.py`, regola `log-tx-id-della-riga`, prendeva la firma di un
  `DROP FUNCTION IF EXISTS script.fn_log(…)` per una chiamata; ora la riconosce come la regola gemella degli involucri.
* **Prova**: scratch, dal proprietario, in `ROLLBACK`. I tre casi nuovi di D-3 sono rossi senza i changeSet e verdi con. I 14
  pgTAP cambiati, 7 vicini e 113 presidi che leggono il catalogo danno lo stesso esito con e senza il lotto; 13 dei 113 hanno
  rossi che c'erano già. Firma, ACL, proprietario, volatilità e costo delle due check sono identici. `script` passa da
  480 a 453 funzioni e da 13 a 11 viste. La RLS e i `GRANT` li ha coperti il runner.
* **Resta**: altre undici policy hanno un COMMENT che nomina un adattatore ancora vivo. Vanno col giro di Q-S-1, che ritira
  quegli adattatori.

✅ **Col runner**, dopo l'apply (Tid, 2026-12-21): verdi. In prova, dal proprietario, non lo erano tutti:
`rls/test-rls-listini-ef-whitelist-write`, dove cambia solo un commento, dal proprietario ha 2 rossi con e senza il giro.

### 4.4 Building block e sedi uniche

Le righe del §3.3, nell'ordine di Tid. Quelli che cambiano un contratto letto dal backend chiedono una richiesta al
team BE/FE (§7).

* **Q-S-1, il perimetro.** Un BB al posto dei 13 adattatori vivi e delle composizioni inline; il registro si ritira.
  È un cambio di modello: revoca il §4.4 di `work-done/2026/sviluppo-multi-face-auth.md` (2026-04-18), che ha creato
  `config.scope_policy` e `config.identita_scope_bindings` (`20260418-50`, `-51`) come sede generale degli scope. Il
  giro ha la sezione «Garanzie ritirate» per le due tabelle. Il BE ne ha due lettori (§7).
* **D-21, il prezzo in attesa sui componenti**, con D-1, D-7 e Q-S-14. ✅ Chiuso il 2026-12-21: verificato da un'altra
  sessione, applicato da Tid, pgTAP verdi col runner, doc rigenerata. Poggia su un pezzo comune già fatto (`trgfn_righe_guard_pending`), quindi il fermo dei temi trasversali lo
  ammette.

  | ChangeSet | Che cosa |
  | --- | --- |
  | `20261221-35` | `script.trgfn_righe_guard_pending` serve anche i componenti: il secondo argomento del montaggio, `RIGA` (se manca) o `COMPONENTE`, sceglie il codice; un altro valore è un errore di montaggio |
  | `20261221-36` | i cinque montaggi sui componenti passano a quel guard, e le quattro copie si ritirano. Si fermano in più `listino_versione_id`, `listino_riga_id`, `prezzo_resolver_context` |
  | `20261221-37` | `script.trgfn_componenti_guard_obbligatorio` anche in `DELETE`: la cascata passa perché la riga non c'è più (`fn_get_testata_id_di_riga`, fuori dalla RLS) |
  | `20261221-38` | i suoi cinque montaggi, `BEFORE DELETE OR UPDATE OF attivo`, col documento e la colonna |
  | `20261221-39` | D-7: 27 trigger di componenti ed eccezioni d'offerta rinominati col nome intero della tabella |

  Catalogo: il messaggio di `E_DOC_COMPONENTE_OBBLIGATORIO` dice «non si toglie», e due spiegazioni non nominano più le
  funzioni ritirate. In `automation_lock_columns.csv` la nota di `tipo_eccezione` segue i nomi nuovi dei trigger.
  * **Chi scrive sui componenti** (censito il 2026-12-21): nel DB una sola `UPDATE`, `trgfn_componenti_propaga_qta`, su
    `quantita`, che era già ferma. Nel BE `update_componente`, che scrive la provenienza insieme al prezzo, già fermo.
    Altri due scrivono solo `attivo`, che era già ferma: `delete_componente` (spegne) e l'accensione dopo la init in
    `preventivi_repository`. `purge_componenti_riga`, che cancella i componenti di una riga, non ha chiamanti.
  * **Garanzie ritirate**: nessuna. Le colonne ferme prima restano ferme.
  * **pgTAP**: nuovo `vendite/test-componenti-prezzo-in-attesa-e-obbligatorio-v1` (13 casi sulle cinque famiglie). Undici
    test adeguati ai nomi nuovi; `test-offerta-emissione-kit-con-componenti-v1` toglieva a mano i componenti
    obbligatori, che ora non si può: rifà la riga.
  * **Prova**: dal proprietario, in `ROLLBACK`: 87 pgTAP che toccano queste tabelle o i loro presidi, nessun rosso nuovo;
    dopo le correzioni della verifica rilanciati i 60 più vicini, stesso esito. La RLS la copre solo il runner.
  * **Chi parla per primo**: su un obbligatorio in attesa di prezzo ora risponde l'obbligo e non l'attesa, su tutte e
    cinque le famiglie; prima solo sulle offerte. L'obbligo vale sempre, l'attesa finisce (caso 8).
  * **`/verifica-db`** (2026-12-21, altra sessione): nessun difetto nei due guard. Corretti il `COMMENT` di un trigger
    delle offerte che nominava un gemello rinominato (`-39`), il nome storico del montaggio sulle offerte (`-36`), tre
    colonne che il test non provava, le tabelle dei trigger di ordini, DDT e contratti, le guide qui sopra in testata.
  * **Fuori dal giro**: un componente facoltativo in attesa di prezzo si può ancora cancellare in bozza, come la riga in
    attesa. Il guard di `listini_righe_componenti` (`trg_listrighe_comp_a10_…`) tiene il prefisso corto: gira comunque
    dopo gli altri `a10` e prima dell'audit.
* **Q-S-5, Q-S-8, Q-S-10** (accolte): `emittente_selector` nel catalogo, `fn_get_testata_id_di_riga` dal catalogo, il
  BB del «proposto da parametro».
* **EH-2**: `:A:<articolo>` della segment key entra in `fn_segment_key` come parametro; oggi lo compone un chiamante.
* **Le 7 funzioni che leggono le GUC della veste con due significati**: si allineano comunque (Q-S-2). La scelta
  della sede aspetta la misura del costo nelle policy, che è una voce del piano (fase 5) e la fa la sessione DB.
* **C1-B1 e C1-2, le capability di vendita**: cantiere a sé con il team BE/FE (Q-S-4), in un brief nuovo alla chiusura.

### 4.5 Difetti con decisione di modello

⚠️ Riscritto il 2026-12-20, notte: le decisioni del §5 sono tutte prese, e ognuna ha il suo giro nella fase 5.

| Decisione | Che cosa si costruisce | Scoperte |
| --- | --- | --- |
| Q-S-6 | una catena sola dell'indirizzo; sul documento il ripiego dello slot; il livello di provenienza | F-7, F-12; `gestione-degli-indirizzi` |
| Q-S-11 | le quattro regole delle righe e dei kit | D-2, D-4, D-5, D-6 |
| Q-S-13 | l'accensione del cambio password obbligato | richiesta al BE (§7) |
| Q-S-14 | il guard sulla cancellazione del componente obbligatorio, con la cascata che passa | col giro di D-21 (§4.4) |
| Q-S-17 | i valori nel registro degli errori | G |
| Q-S-18 | l'esecuzione delle trigger function DEFINER tolta all'app, nei nove schemi | G-8, §5.1 |
| Q-S-23 | l'area spenta nega a tutti, in **tre** funzioni: `fn_resolve_livello_area` (super admin, override e profilo); `fn_get_permessi_effettivi_azioni` e `fn_get_permessi_effettivi_oggetti`, dove il super admin precede il tetto d'area e passerebbe comunque. `fn_guard_livello_area` la eredita dalla prima. ⚠️ Cinque trigger `a10` su `config.aree_funzionali` rifiutano lo spegnimento finché l'area ha azioni attive, modelli, profili, override o widget: chi la spegne ha già tolto i permessi agli operatori, e chi oggi passa ancora è soprattutto il **super admin**. L'app ha il solo `SELECT` sulla tabella: si spegne e si riaccende dal proprietario. Un pgTAP spegne un'area e prova area, azione e oggetto, da operatore e da super admin; la guida `architettura-permessi-e-autorizzazioni` nello stesso giro | §8.1 |

**Restano da decidere** le domande di dettaglio dei rapporti, quando il giro tocca il loro oggetto: B-2 (con B-12,
richiesta al BE), B-3, C1-3, C1-4, F-4, e i resi senza guard d'ammissione (area D, domanda 6).

**Esito di Q-S-23** (2026-12-21, applicato, pgTAP verde col runner):

| ChangeSet | Funzione | Che cosa cambia |
| --- | --- | --- |
| `20261221-22` | `fn_resolve_livello_area` | il catalogo si guarda prima del super admin, in un passo solo: area assente o spenta, BLOCCATO |
| `20261221-23` | `fn_get_permessi_effettivi_azioni` | l'azione di un'area spenta è negata come quella ritirata, anche se non ha un tetto d'area |
| `20261221-24` | `fn_get_permessi_effettivi_oggetti` | l'oggetto di un'area spenta è BLOCCATO prima del super admin; l'oggetto fuori catalogo non cambia (§8.1) |

`script/test-permessi-tetto-area-v1.sql` ha cinque casi nuovi (24-e … 24-i): 36 su 36 col lotto; senza, tre rossi; tolto uno
qualunque dei tre changeSet, un rosso. Gli otto test che leggono le tre funzioni danno lo stesso esito con e senza (uno,
`config/test-email-verbi-bozza-v1.sql`, ha sullo scratch un rosso che c'era già). Le prove girano dal proprietario, come il
runner di quel test. Guida `architettura-permessi-e-autorizzazioni` aggiornata (§3, §4.1, il bypass del super admin).
Nessuna richiesta al BE: firme e colonne sono le stesse. Il BE e il FE però facevano passare il super admin senza chiedere
al DB: la scorciatoia è ritirata nel giro BE/FE dello stesso giorno (§7).

### 4.6 La mappa: ogni scoperta verificata ha un giro

Scritta il 2026-12-20 dall'analisi critica (§9). Vale per le voci «CODICE» verificate dei nove rapporti e, nella terza colonna, per le copie del §3.3; i sospetti
restano nell'allegato e si verificano col pgTAP nel giro che li tocca.

| Area | 1a | 1b | BB e sedi uniche (§4.4) | Aspetta una decisione (§4.5) |
| --- | --- | --- | --- | --- |
| A1 | A1-1 | A1-2, A1-3 | — | — |
| A2 | — | A2-1, A2-2, A2-3 | le 7 funzioni delle GUC (A2-4, A2-7) | — |
| B | B-1 | — | B-13 (Q-S-1) | B-2, B-3 |
| C1 | C1-1 | — | C1-2 (cantiere a sé, Q-S-4) | C1-3, C1-4 |
| C2 | C2-1, C2-2 | — | C2-8 … C2-11 | — |
| D | D-3 | — | D-1, D-7, D-21 | — |
| EH | EH-1 | — | EH-2 | — |
| F | F-1 | F-2, F-3 | F-13, F-14, F-19 | F-4 |
| G | G-5, G-6, G-31 | G-1, G-2, G-3, G-4 | — | — |

## 5. Le decisioni per Tid

Le domande di modello, raccolte dai nove rapporti. Quelle di dettaglio stanno nei rapporti e si decidono quando il giro
tocca il loro oggetto.

**Decise da Tid il 2026-12-20:** accolte le proposte di tutte, tranne Q-S-6 e Q-S-11, che restano aperte («le decido
dopo»). Per Q-S-2 la decisione è la proposta stessa: la sede della veste di sessione non si sceglie senza la misura del
costo nelle policy; le 7 funzioni che leggono le GUC con due significati opposti si allineano comunque. Le decisioni
non sono il via ai giri: lo dà Tid giro per giro.

| # | Domanda | Da | Proposta della sessione DB | Esito |
| --- | --- | --- | --- | --- |
| Q-S-1 | Adattatori `via_*`: composizione inline, un BB unico `fn_scope_ef_via(u, modo, id)` o i nomi parlanti? E il registro `config.scope_policy` / `identita_scope_bindings`, che nessuno legge: si ritira con le sue tre funzioni? | B-11, B-13 | un BB unico al posto dei 32 adattatori e dei 17 inline; il registro si ritira | ✅ accolta (2026-12-20). Revoca il §4.4 di `sviluppo-multi-face-auth` (2026-04-18); ricadute BE nel §7 |
| Q-S-2 | La veste di sessione ha una sede unica, come `fn_utente_di_sessione` per l'utente, o la lettura inline resta lecita nelle policy? | A2-7 | da analizzare col costo delle policy (il brief del test di ruolo mostra che la forma nelle policy conta): non si decide senza quella misura | ✅ accolta (2026-12-20): accolto il metodo, la sede resta da decidere dopo la misura (fase 5) |
| Q-S-3 | Banner di setup e presidio degli operatori senza azienda: una regola sola? Con o senza super admin e tecnici? | A2-1 | una regola, senza super admin e tecnici, con `fn_veste_utilizzabile` | ✅ accolta (2026-12-20) |
| Q-S-4 | Le 8 capability di vendita su un BB comune, con un contratto unico per `can_change_state`, `reason`/`reasons`, motivo «senza righe»? | C1-B1 | sì, come cantiere a sé con il team BE/FE; qui solo la doc che descrive le divergenze | ✅ accolta (2026-12-20) |
| Q-S-5 | La colonna dell'emittente si dichiara nel catalogo come quella della controparte? (Il preambolo comune è fatto: storia §4.1) | EH-12 | sì, un `emittente_selector` nel catalogo | ✅ accolta (2026-12-20) |
| Q-S-6 | Una catena di indirizzi o due: il fallback fra tipi vale anche per l'indirizzo congelato su fatture e DDT? Dal giro 0: le catene fra tipi sono tre (le due matrici di `fn_get_indirizzo` e il ripiego dello slot dei documenti, `tipi_indirizzi_allowed.ripiego_tipo_indirizzo_id`), e `fn_get_indirizzo` non dice da quale livello viene la riga (al livello del soggetto l'id è di `indirizzi_soggetti`; oggi latente) | F-7, F-12 | una catena sola per trovare l'indirizzo, usata da tutti i lettori. Sul documento il ripiego fra tipi resta quello dichiarato dallo slot del documento (`tipi_indirizzi_allowed.ripiego_tipo_indirizzo_id`): l'indirizzo congelato su fattura e DDT lo decide il documento, non le matrici del ruolo. La catena dice da quale livello viene la riga. ⚠️ Prima di costruire si rilegge la storia di `work-done/2026/brief-db-indirizzi-documento-seguono-il-cliente.md` | ✅ accolta (2026-12-20, notte) |
| Q-S-7 | Super admin e azione fuori catalogo: il bypass vale anche per un codename che non esiste? | A1-2 | no: un codename fuori catalogo è un errore anche per il super admin | ✅ accolta (2026-12-20) |
| Q-S-8 | `fn_get_testata_id_di_riga` legge righe e FK da `config.sorgenti` o resta un elenco a mano? | EH-13 | dal catalogo | ✅ accolta (2026-12-20) |
| Q-S-9 | I verbi senza consumatore (`fn_subentro_cliente`, `fn_get_conto_bancario_predefinito`) e le due `*_as_of`: restano in attesa del loro cantiere, o si ritirano con le guide che li prescrivono? | EH-11, G-1 | `*_as_of`: si correggono (filtro `origine_schema`), la guida dello storico le raccomanda; gli altri due restano, e la guida dice che aspettano il consumatore | ✅ accolta (2026-12-20) |
| Q-S-10 | Il BB «proposto da parametro», guidato da `config.parameter_fk_surrogate`? | F-14 | sì, coi nomi parlanti come involucri | ✅ accolta (2026-12-20) |
| Q-S-11 | Componente di documento e distinta: si giudica solo quando il legame nasce o cambia (come dice la guida dei kit) o a ogni modifica? E le altre domande delle righe (cambio d'articolo, componenti sotto ADESIONE/ESCLUSIONE, kit a quantità a valle, resi senza guard d'ammissione) | D-2, D-4, D-5, D-6 | quattro risposte: (D-6) il componente si giudica contro la distinta solo quando il legame nasce o cambia, come dice la guida; (D-2) al cambio d'articolo la riga rilegge unità e fattore dall'articolo nuovo; (D-4) «niente componenti sotto ADESIONE ed ESCLUSIONE» diventa una regola di tabella, con un codice suo; (D-5) il kit su una riga a quantità a valle è ammesso, e i componenti restano senza quantità finché il padre non ce l'ha. I resi senza guard d'ammissione restano una domanda di dettaglio (§4.5) | ✅ accolta (2026-12-20, notte) |
| Q-S-12 | `config.sistema_codici`: un generatore per tabella o la colonna nei nomi generati? E quando le cifre non bastano: errore o allargamento? | G-3, G-4 | un generatore per tabella (UNIQUE); errore quando le cifre non bastano | ✅ accolta (2026-12-20) |

**Decise da Tid il 2026-12-20, sera:** accolte le proposte di Q-S-14 (nella forma corretta: la cascata dalla riga
padre passa), Q-S-15, Q-S-18, Q-S-21 e Q-S-22. Confermate anche le tre scelte dell'analisi critica: Q-S-1 è una revoca
del §4.4 di `sviluppo-multi-face-auth`, il giro dei metadati aspetta i ritiri, il presidio dei COMMENT si estende a
`script` per ultimo.

**Decise da Tid il 2026-12-20, notte:** accolte le proposte di Q-S-6, Q-S-11 (le quattro parti), Q-S-13, Q-S-16,
Q-S-17, Q-S-19 e Q-S-20, spiegate una per una in chiaro. **Non resta nessuna domanda aperta del §5.** Restano le
domande di dettaglio dei rapporti (§4.5), che si decidono quando il giro tocca il loro oggetto.

**Nate dal giro 0** (2026-12-20; il fatto, verificato sul catalogo, è nella [storia, §8](../work-done/2026/brief-db-revisione-script-storia.md)):

| # | Domanda | Da | Proposta della sessione DB | Esito |
| --- | --- | --- | --- | --- |
| Q-S-13 | Il cambio password obbligato non lo accende nessuno: il BE lo mette solo a falso, `anagrafiche.fn_conferma_reset_password` lo spegne. Il modello lo vuole acceso all'invito, o a una password data dall'amministratore? | A2 | si accende quando la password la imposta qualcun altro (un amministratore per l'utente), non all'invito, dove la sceglie la persona. L'accensione parte dal backend: richiesta al BE (§7) | ✅ accolta (2026-12-20, notte) |
| Q-S-14 | Un componente obbligatorio non si spegne ma, in bozza, si cancella: `trgfn_componenti_guard_obbligatorio` è montato solo per `UPDATE`. Ammesso dal modello o buco? | D | il guard anche sulla cancellazione diretta del componente. ⚠️ Non «in nessun modo»: la FK dalla riga al componente nasce `ON DELETE CASCADE` su tutte e cinque le tabelle, quindi un guard in `DELETE` scatta anche quando si cancella la riga padre in bozza, e la bloccherebbe. Il guard deve lasciar passare la cascata (la riga padre non c'è più) | ✅ accolta (2026-12-20, sera) |
| Q-S-15 | `trgfn_sync_stato_iso2`: la copia di `stato_iso2` in `forme_giuridiche` e `tipi_soggetto_dettaglio` non segue un cambio di `config.stati.codice_iso2`. Si propaga, o la copia si ritira? | F | censimento fatto (§5.1): la copia ha lettori, quindi non si ritira a costo zero. Proposta: si propaga, con un trigger su `config.stati` al cambio di `codice_iso2` | ✅ accolta (2026-12-20, sera) |
| Q-S-16 | Q-S-9 vale anche per `fn_disdetta_cliente`, verbo del modello senza chiamante? | F | sì, come il subentro: resta e aspetta il consumatore (le pagine oggi dicono così) | ✅ accolta (2026-12-20, notte) |
| Q-S-17 | `fn_log_error_only` compone la frase coi valori e la scarta: nel registro restano codice e contesto. Il registro deve conservare la frase o i valori? | G | il registro conserva i **valori**, non la frase: la frase si ricompone alla lettura, nella lingua di chi legge e col testo di catalogo del momento | ✅ accolta (2026-12-20, notte) |
| Q-S-18 | L'esecuzione delle trigger function DEFINER concessa all'app (`trgfn_seed_primo_impianto`, G-8, e gli altri, non censiti; `trgfn_padri_esistenti` è INVOKER ma eseguibile dall'app): si toglie, col controllo del proprietario come nello storico? E `fn_log_error_only`, DEFINER di `postgres` eseguibile da PUBLIC (che è la regola dello schema)? | G | censimento fatto (§5.1): il tema non è di `script`, sono nove schemi. Proposta: si toglie l'esecuzione all'app su tutte, dal loop dei grant (linee guida SQL §11.8) e non con un `REVOKE` a mano, in un giro suo; `fn_log_error_only` passa a `zeroerp_owner` e perde `PUBLIC` | ✅ accolta (2026-12-20, sera) |
| Q-S-19 | G-31: la copia del giorno operativo in `vendite.fn_sync_contabili_fondo_fattura` si allinea nel giro 1, o aspetta un presidio che cerchi le copie? | G | nel giro 1a, sul BB `fn_giorno_operativo`. Non è una scelta di modello: è la regola del 2 applicata, basta il via | ✅ accolta (2026-12-20, notte) |
| Q-S-20 | G-10: `fn_get_vie_discendenti` non resiste a un ciclo nelle trasformazioni, ed è morta: si ritira invece di correggerla? | G | sì, coi ritiri del §4.3. La funzione è già nel primo elenco del §3.4: la domanda coincide col via a quel giro | ✅ accolta (2026-12-20, notte) |

**Nate dall'analisi critica del piano** (2026-12-20, §9): due scelte che il giro 1 conteneva senza dirlo.

| # | Domanda | Da | Proposta della sessione DB | Esito |
| --- | --- | --- | --- | --- |
| Q-S-21 | Il guard di parametro di `fn_check_annullo_movimento_titolo_iva` oggi solleva `E_TITOLO_IVA_ANNULLO_INCOERENTE`, che è la regola di coerenza dell'annullo. Con quale codice si separa? | EH-1 | `E_PARAMETRO_INVALIDO`, che esiste e che usano le sorelle `fn_check_*`: nessun codice nuovo | ✅ accolta (2026-12-20, sera). ⚠️ **Rivista da Tid il 2026-12-22** (§8.1): contraddiceva la guida degli errori, e il guard solleva `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE` (`TECNICO`), come quelli della madre |
| Q-S-22 | L'etichetta del documento in `trgfn_doc_guard_emittente_ba`: si rimonta la bolla con `DDT`, o il guard la legge da `config.sorgenti` e l'argomento si toglie? Il seriale di magazzino non è una sorgente | C1-1 | la legge da `config.sorgenti` con `TG_RELID`, come `trgfn_doc_stato_iniziale`: l'etichetta nel montaggio è la seconda copia di un dato del catalogo. L'argomento resta solo dove la tabella non è una sorgente | ✅ accolta (2026-12-20, sera) |

**Nata dal giro 1b** (2026-12-21, §8.1):

| # | Domanda | Da | Proposta della sessione DB | Esito |
| --- | --- | --- | --- | --- |
| Q-S-23 | Un'area **spenta** (`config.aree_funzionali.attivo = false`) nega l'accesso? | giro 1b | sì, a tutti: è la stessa regola dell'azione ritirata, e la mappa dei permessi l'area la toglie già | ✅ accolta (Tid, 2026-12-21): spegnere un'area nega l'accesso a **tutti**, super admin compreso |

### 5.1 I censimenti per Q-S-15 e Q-S-18

Fatti il 2026-12-20 sul catalogo di dbdev, in sola lettura. Sono letture di struttura (vincoli, ACL, `prosecdef`); i
conteggi sono fatti datati.

**Q-S-15, chi legge la copia di `stato_iso2`.**

* `config.forme_giuridiche`: la colonna è `NOT NULL` ed entra nella chiave `uq_forme_giuridiche_statoiso2_codice`
  `(stato_iso2, codice)`. Ritirarla vuol dire cambiare la chiave.
* `config.tipi_soggetto_dettaglio`: la colonna è `NOT NULL`, senza altri vincoli. La leggono cinque funzioni di
  `anagrafiche` (`fn_crea_soggetto_pf`, `fn_crea_soggetto_pg`, `fn_crea_soggetto_da_iscrizione`,
  `fn_registra_iscrizione`, `fn_provisiona_dati_di_sviluppo`) e i due helper pgTAP che creano i soggetti.
* Nessuna vista dipende dalle due colonne. Nessuna FK le lega a `config.stati`: l'allineamento lo tiene solo il
  trigger, alla scrittura della riga figlia.
* `config.stati.codice_iso2` è nullable e non ha vincoli di chiave: il modello ammette che cambi.

**Q-S-18, le trigger function DEFINER eseguibili dall'app.**

* Le trigger function `SECURITY DEFINER` sono 26, in nove schemi: `anagrafiche` 11, `script` 4, `pagamenti` 3,
  `magazzino` 2, `vendite` 2, `catalogo`, `config`, `documenti` e `pratiche` 1 ciascuno.
* `zeroerp_app` ne può eseguire 25, e nessuna di queste controlla il proprietario della tabella. La sola fuori è
  `script.trgfn_storico_generic`, che ha l'esecuzione tolta e il controllo `fn_is_proprietario_tabella`.
* In `script` le tre esposte sono `trgfn_seed_primo_impianto`, `trgfn_sorgente_in_uscita` e
  `trgfn_righe_rinumera_dopo_cancellazione`.
* L'app può creare tabelle in un solo schema, `django`: è lì che potrebbe montarne una. Il privilegio di esecuzione
  si controlla quando il trigger si crea, non quando scatta: toglierlo all'app non ferma i trigger montati.
* `fn_log_error_only`: fra le 57 funzioni DEFINER di `script` è la sola di proprietà di `postgres` e la sola
  eseguibile da `PUBLIC`. ⚠️ Il testo di Q-S-18 dice «che è la regola dello schema»: per le funzioni DEFINER non lo è.

## 7. Ricadute su BE e FE

Nessuna nel giro 0. Le note per i giri dopo:

* D-3: i motivi di `fn_check_riga_erogazione` e di `fn_check_listino_cambiabile` con `reason_key`. Le chiavi i18n sono
  nuove (C2 ha verificato che le 104 `reason_key` emesse oggi ci sono tutte, e queste non sono fra quelle). **Cambia per
  primo il FE**: una chiave che il DB non emette ancora non rompe niente, mentre un motivo emesso senza chiave fa
  rosso il presidio i18n. **Richiesta al FE (giro 1a, 2026-12-20).** Elenco chiuso dei file:
  `frontend/src/locales/it.json` e `frontend/src/locales/en.json`. Le chiavi da aggiungere, accanto alle sorelle che
  esistono già sotto gli stessi nodi:
  * `vendite.righe.articolo_reason.tipologia_fuori_utility` — motivo `E_RIGA_TIPOLOGIA_FUORI_UTILITY`: l'articolo
    appartiene a una tipologia che la utility del documento non prevede;
  * `vendite.righe.articolo_reason.erogazione_fuori_perimetro` — motivo `E_RIGA_EROGAZIONE_FUORI_PERIMETRO`: l'articolo
    non si eroga così, l'erogazione o la fonte della quantità non sono fra quelle che l'articolo ammette;
  * `vendite.documenti.listino_reason.con_righe` — motivo `E_DOC_LISTINO_CAMBIO_CON_RIGHE`: il listino non si cambia,
    ci sono righe caricate con quello attuale;
  * `vendite.documenti.listino_reason.rimozione_con_eccezioni` — motivo `E_DOC_LISTINO_RIMOZIONE_CON_ECCEZIONI`: il
    listino non si toglie, eccezioni di prezzo o di esclusione dipendono da quello.

  Le frasi a catalogo dei quattro codici, in `config.messaggi_errore`, sono il testo di partenza dell'etichetta.

  Il nodo `vendite.documenti.listino_reason` nasce con queste due chiavi. ✅ **Le quattro chiavi sono scritte** in
  `it.json` e `en.json` (`07e77d46b`, 2026-12-21), e il DB ha scritto D-3 lo stesso giorno (`20261221-28`, `-29`);
* D-21 e Q-S-14 (2026-12-21): nessun percorso del BE si rompe. **Dopo l'apply**, due file da allineare al catalogo:
  `backend/apps/core/services/error_policies_generated.py` (generato: si rigenera) e
  `backend/apps/core/services/error_messages_fallback.py`, riga 529 (`E_DOC_COMPONENTE_OBBLIGATORIO`, il testo nuovo) e
  riga 277 (`E_COMPONENTE_PREZZO_PENDENTE` parla ancora di emissione). `purge_componenti_riga` in
  `backend/apps/vendite/db/_componenti_repo_mixin.py` non ha chiamanti e ora sarebbe rifiutata sugli obbligatori: si
  ritira;
* Le cifre in aumento (§8.1, `20261221-41`, `-42`), **al team FE**, applicate il 2026-12-22: in
  `frontend/src/amministrazione/components/RegistroNumerazioneDrawer.vue` il campo delle cifre è disabilitato quando la
  forma è bloccata (`formaBloccata`), e il payload non le manda. Va abilitato anche a forma bloccata, col minimo alle
  cifre di adesso più una, e mandato nel payload. Il DB rifiuta ogni altro cambio. Il motivo del blocco, con la sua
  `reason_key`, resta quello di oggi; il testo di `E_REGISTRO_FORMA_NUMERO_IMMUTABILE` cambia nel catalogo. Cambia
  anche il testo della chiave `amministrazione.registri_fatturazione.forma_blocco.ha_numerato` in
  `frontend/src/locales/it.json` e `en.json`: dice che la forma «non si può più cambiare», e accanto al campo delle
  cifre abilitato va detto che si possono solo aumentare. ⚠️ Dopo un aumento lo stesso registro ha numeri di
  lunghezze diverse: una lista che li ordina come stringa li mette fuori progressione. Il BE non cambia: la chiamata
  a un argomento della check resta valida;
* Il numero del documento che finisce le cifre (§8.1, `20261221-40`): codice nuovo `E_NUMERO_DOCUMENTO_CIFRE_ESAURITE`,
  TECNICO, applicato il 2026-12-22. Si rigenera `backend/apps/core/services/error_policies_generated.py`, e il testo di ripiego
  va in `backend/apps/core/services/error_messages_fallback.py`, come per `E_CODICE_CIFRE_ESAURITE`. Nessun percorso
  cambia: il documento che prima riceveva un numero tagliato ora riceve l'errore;
* Q-S-4 e Q-S-2 cambiano contratti letti dal backend: se decisi, la richiesta al team BE/FE si scrive col percorso intero;
* Q-S-1 (aggiunta il 2026-12-20, mancava): il BE chiama un adattatore vivo, `fn_scope_ef_whitelist_via_sr`, in
  `pagamenti_repository.py` (riga 1969 al 2026-12-20), e ha i modelli Django delle due tabelle del registro in
  `apps/config/models.py`. La richiesta è «censisci i lettori degli adattatori `via_*` e delle due tabelle», con questi
  due file come elenco di partenza. **Cambia per primo il DB** per il BB (che nasce accanto agli adattatori), **poi il
  BE** passa al BB e toglie i modelli, **poi il DB** ritira adattatori e tabelle;
* ⚠️ Superata dalla voce che segue (2026-12-22). EH-1 (aggiunta il 2026-12-20, mancava): il ramo del parametro cambia codice (Q-S-21). **Censito dal DB il
  2026-12-20, in lettura: nessuna azione BE.** `E_TITOLO_IVA_ANNULLO_INCOERENTE` resta nel catalogo per la sua causa
  vera, e nel backend compare solo in `error_policies_generated.py` e `error_messages_fallback.py`, che non cambiano;
  `E_PARAMETRO_INVALIDO` c'è già in tutti e due;
* **Il codice di invocazione dell'annullo (2026-12-22): richiesta al BE, cambia per primo il DB.** Q-S-21 è rivista
  (§8.1): `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`, `TECNICO`, nasce coi changeSet `20261222-07` e `-08`. Lo sollevano il
  guard di parametro di `script.fn_check_annullo_movimento_titolo_iva`, che prima sollevava `E_PARAMETRO_INVALIDO`, e i
  due di `anagrafiche.fn_annulla_movimento_titolo_iva`, che prima sollevavano `E_TITOLO_IVA_ANNULLO_INCOERENTE`. La
  nota di catalogo di quest'ultimo ora dice solo la coerenza della riga. **Censito dal DB il 2026-12-22, in lettura**:
  nel backend e nel frontend i due codici compaiono solo nei due file qui sotto, e nessun test li nomina.
  Il chiamante (`titoli_iva_service.annulla_movimento`) chiede già il motivo e verifica il movimento prima di chiamare,
  quindi non cambia. Il DB è applicato (2026-12-22): il BE può partire. Elenco chiuso dei file:
  `backend/apps/core/services/error_policies_generated.py`, che si rigenera con `manage.py genera_error_policies`;
  `backend/apps/core/services/error_messages_fallback.py`, una riga a mano senza segnaposto: «L'annullo è stato
  chiamato senza il movimento o senza il motivo.»;
* G-6 (giro 1a, 2026-12-20): **richiesta al BE, cambia per primo il DB.** Il codice nuovo `E_JOB_RUN_NON_TROVATA`
  (TECNICO) esce da `script.fn_job_run_end` quando l'id della corsa non esiste. Elenco chiuso dei file:
  `backend/apps/core/services/error_policies_generated.py` (si rigenera con `manage.py genera_error_policies`, dopo
  l'apply), `backend/apps/core/services/error_messages_fallback.py` (una riga a mano, senza segnaposto: «La corsa non
  esiste: non si può chiudere.»). ✅ Tutti e due fatti il 2026-12-20 notte dal giro BE/FE del reseller, che ha
  rigenerato il modulo ([brief-db-reseller](../work-done/2026/brief-db-reseller.md) §6.6.9; `39a9ac8cf`). L'unico chiamante, `backend/apps/core/services/job_run.py`, cattura già l'errore
  della chiusura; i test di `backend/apps/core/tests/db/` chiudono corse vere e non cambiano;
* **Giro 1b (2026-12-21): richiesta al BE, il DB è già cambiato** (applicato il 2026-12-21). ✅ **Fatta lo stesso
  giorno**, test del blocco verdi, committata (`07e77d46b`). Due esiti da sapere:
  * il processo **ritirato** risponde «non ne vuole», come i verbi: si passa `p.obsoleto_dal` e non `NULL`. La frase del
    drawer dei processi («lo avvia una persona, oppure non tocca i dati di nessuna azienda») sarebbe stata falsa per un
    ritirato: ne ha una sua, `amministrazione.processi.identita_ritirato`, scelta su `vivo`;
  * il test 3 di `test_coda_lavori_tipi_handler_guardrail.py` è ritirato con la copia: la regola la prova
    `script/test-fn-processo-ammette-utente-tecnico-v1.sql`. La guida `processi-automatici-classe-e-identita` è
    coerente; aggiornata `api_amm_software.md` (`vuole_identita`).

  **Verifica critica (2026-12-21, `/verifica`).** Aggiunti i due test che mancavano sul processo ritirato: lista e
  dettaglio (`test_processi_vuole_identita.py`, test 3) e la frase del drawer (`ProcessoDrawer.spec.js`, nuovo).
  ✅ **La scorciatoia del super admin è ritirata (ok Tid, 2026-12-21).** `architettura-permessi-e-autorizzazioni` (§3,
  §4.1) dice che un'area spenta o fuori catalogo e un'azione ritirata sono negate anche al super admin. Il DB lo faceva, ma
  l'applicazione non glielo chiedeva: `ZeroERPPermission.valuta` (`backend/apps/core/api/permissions.py`) lo faceva passare
  prima di guardare area e azione, e così `puo_gestire_tutte_le_code` (`coda_lavori/gestione_service.py`),
  `_require_any_action` (`apps/ui/api/views_admin.py`) e, nel frontend, `getLivelloArea` e `isActionAllowed`
  (`stores/auth.js`). Ora risponde il DB in tutti e cinque i punti; restano su `is_super_admin` le sole porte
  riservate a lui (`IsAdminZeroERP`, le voci `adminOnly`). Prova: `test_permessi_super_admin_db.py` (nuovo). Quattro file
  di test configuravano male il resolver ed erano verdi per la scorciatoia: corretti. Guide aggiornate:
  `configurazione-liste`, `risorse-umane-e-accessi`; `architettura-permessi-e-autorizzazioni` ora è coerente.
  **Doc API riletta contro il codice (2026-12-21, dopo il commit).** Aggiornate `zeroerp_permission.md` (il flusso),
  `api_user_profile.md` (aree spente e azioni ritirate nelle mappe di `/me/`), `api_resi.md` (il rifiuto della riapertura
  dopo l'accredito) e `api_gestione_code.md`. Tolto da altre 14 pagine il superuser Django, che non concede niente dal
  2026-11-24; due di queste (`api_preventivi.md`, `api_contratti.md`) davano per esente dalla soglia di sconto chi non lo è.
  Un'area spenta la riaccende solo il CSV col migrate, non il super admin dall'applicazione (guida, §4.1): è il modello
  di prima, invariato;

  Elenco chiuso dei file:
  * `backend/apps/core/services/error_policies_generated.py` — si rigenera con `manage.py genera_error_policies`: entra
    `E_CODICE_CIFRE_ESAURITE` (TECNICO), da `script.fn_generate_codice` quando il numero non sta più nelle cifre
    configurate. Cambiano anche le note di `E_PROCESSO_NON_ELEGGIBILE_UTENTE_TECNICO` e `E_UTENTE_TECNICO_NON_TROVATO`;
  * `backend/apps/core/services/error_messages_fallback.py` — una riga a mano per lo stesso codice, senza segnaposto:
    «Il generatore di codici ha finito le cifre disponibili.»;
  * ⚠️ `backend/apps/core/tests/db/test_coda_lavori_tipi_handler_guardrail.py`,
    `test_il_mirror_dei_canali_con_identita_segue_il_database` — cerca i nomi dei canali nel testo di
    `dbops.vw_processi_dominio_senza_identita`. Con `-10` la vista chiama
    `script.fn_processo_ammette_utente_tecnico` e i canali non li scrive più: **dopo l'apply il test è rosso**, e gira
    in CI (`ZEROERP_TEST_DB_E2E`). Si adegua insieme alla voce seguente;
  * `backend/apps/core/db/processi_repository.py` — `_CLASSE_CON_IDENTITA`, `_CANALI_CON_IDENTITA`,
    `_SQL_VUOLE_IDENTITA` e `_params_vuole_identita` sono la copia dichiarata della regola che ora ha una sede unica.
    L'espressione diventa `script.fn_processo_ammette_utente_tecnico(p.classe, p.canale, p.obsoleto_dal)`, senza
    parametri, nelle due letture (lista e dettaglio), e la copia si ritira col test che la presidiava. Un effetto da
    sapere: un processo **ritirato** passa a «non ne vuole», come già rispondono i verbi e i due controlli; per tenere
    la risposta di oggi si passa `NULL::date` al posto della data. Va riletto
    `backend/apps/core/tests/db/test_processi_vuole_identita.py`;
  * `backend/apps/core/tests/db/test_azioni_processo_dichiarate_e_lette.py` — il commento di testata (righe 22-24) e il
    messaggio dell'assert (riga 464) dicono che `check_azione` risponde no «a tutti tranne il SUPER_ADMIN» per
    un'azione fuori catalogo o spenta: ora a tutti. Il controllo resta giusto;
  * `backend/apps/core/tests/db/test_aree_dichiarate_a_catalogo.py` — il commento di testata (righe 9-11) e il messaggio
    dell'assert (righe 95-96) dicono che un'area fuori catalogo è bloccata «per tutti tranne il SUPER_ADMIN»: ora lo è
    per tutti. Il controllo resta giusto.

  Censito in lettura, **nessuna azione**: `soggetti_repository.py` chiama `fn_get_or_create_soggetto_ruolo` e riceve un
  intero Python qualunque sia il tipo SQL; il campo del banner `operatori_non_assegnati` tiene il nome e cambia valore;
* Q-S-13 (aggiunta il 2026-12-20, notte): il cambio password obbligato si accende quando la password la imposta un
  amministratore per l'utente. Oggi il BE lo mette solo a falso (`auth_repository.set_deve_cambiare_password`). La
  richiesta chiede il censimento dei punti in cui una password è scelta da qualcuno che non è il titolare, e
  l'accensione lì. Se il censimento non ne trova, lo dice: allora l'interruttore non ha chi lo accende e torna a Tid;
* B-12, nell'allegato: il filtro del backend sopra la RLS dei billing account ha il NULL capovolto rispetto al DB. È una
  segnalazione per il team BE/FE, da girare con la richiesta del giro che tocca il perimetro.
* ✅ dal giro 0, area C2 (fatte il 2026-12-21, `07e77d46b`): la frase di `righe_rettificate` era rovesciata, in
  `it.json` e in `en.json` (su righe del lotto è già registrato un accredito: la frase non nomina un altro documento, perché il check scatta all'accredito, prima che la nota di credito esista); il commento stantio di
  `resi_service.riapri_riconsegna` dava per dormiente il divieto dopo l'accredito.

## 8. Ciò che il giro 0 ha lasciato aperto

Il racconto delle aree è nella [storia](../work-done/2026/brief-db-revisione-script-storia.md), §8. Qui solo ciò che chiede ancora lavoro.

### 8.1 Difetti nuovi, trovati scrivendo (si verificano col pgTAP nel giro che li tocca)

* ✅ Chiuse dal giro 1b (2026-12-21, §4.2): il super admin su un'area fuori catalogo, l'azione spenta, i segnaposto di
  `fn_guard_soggetto_ruolo`.
* ✅ **Chiusa** (Q-S-23, applicata il 2026-12-21): `fn_resolve_livello_area` non guardava
  `config.aree_funzionali.attivo`, e un'area spenta valeva come una accesa, mentre la mappa dei permessi e il riepilogo la
  toglievano. L'esito è nel §4.5.
* `fn_get_permessi_effettivi_oggetti` (verifica del 2026-12-21): il super admin riceve `TUTTO` anche su un oggetto che
  il catalogo non ha, mentre ogni altro operatore è `BLOCCATO`. È lo stesso tema di Q-S-7, che nomina azioni e aree.
  **Domanda per Tid**: la regola vale anche per gli oggetti? ✅ Accolta la proposta (Tid, 2026-12-21). *Proposta della sessione DB:* sì, fuori catalogo è
  `BLOCCATO` per tutti, perché un nome sbagliato si vede subito e non solo quando prova un operatore normale.
  ✅ **Chiusa:** `20261221-43`, scritto, provato sullo scratch, applicato, pgTAP verde col runner, doc rigenerata e
  committato il 2026-12-22. «Fuori catalogo» è l'oggetto la cui
  area, quella di `fn_area_di_oggetto`, `config.aree_funzionali` non ha (anche NULL, se manca l'`app_label`); un
  oggetto fuori da `area_model_overrides` con l'`app_label` di un'area accesa vale la sua area e non cambia. Nella CTE
  dei livelli l'area è **chiusa** quando il catalogo non la ha accesa (`NOT EXISTS` di un'area attiva, la condizione
  del passo 2 di `fn_resolve_livello_area`), e i due `CASE` la guardano prima del super admin: un passo solo per
  l'area assente e per quella spenta. Firma, ritorno, `SECURITY`, volatilità e ACL identici.
  *Chi chiama, censito prima di scrivere:* le 24 chiamate dei verbi a `fn_guard_livello` con l'oggetto scritto nel corpo, i cinque verbi dei
  documenti interni di magazzino e lo scambio delle righe di vendita (app `magazzino` e `vendite`) nominano oggetti
  di aree accese; `config.fn_pannello_scrivi` passa l'oggetto di `config.tabelle_gestibili`, dove l'unica riga con
  un'area fuori catalogo, `ui.lista_definizione`, ha `pannello = false` ed è rifiutata prima del guard. Nel backend
  (in sola lettura) gli oggetti di `model_permission` sono tutti di `anagrafiche`, `catalogo`, `pagamenti`,
  `pratiche` e `vendite`, nessuna view ha un `queryset` ORM, la CRUD di config dà l'oggetto solo alle tabelle del
  pannello; nei test Django nessuna coppia ha un `app_label` che non sia un'area. Le mappe, il riepilogo e il
  pannello leggono il catalogo, la cui area è una FK: non cambiano. Nessuna richiesta al BE.
  *Prova:* `script/test-permessi-tetto-area-v1.sql`, caso nuovo 24-j (37): senza il changeSet rosso, `TUTTO` al super
  admin nel resolver e nella catena, `TUTTO` con l'`app_label` NULL e il guard dei verbi che lo lascia passare; con,
  verde. I sei pgTAP che leggono la catena (`test-area-model-relations-v1`, `test-fn-guard-azione-v1`,
  `test-fn-guard-livello-v1`, `test-fn-resolve-regression-operatore`, `test-permessi-funzioni-risoluzione`,
  `test-permessi-riepilogo-aree-v1`) danno lo stesso esito con e senza, tutti verdi. Pagine `manual/` di
  `fn_get_permessi_effettivi_oggetti` (tolta la riga da «Che cosa oggi non copre») e di `fn_guard_livello`; guida
  `architettura-permessi-e-autorizzazioni` (§3, §6.1, §7.3).
* `vendite.fn_componi_numero_documento` (verifica del 2026-12-21): ha lo stesso difetto di G-4, sul numero dei
  documenti. Il progressivo si completa con `lpad`, che taglia le cifre oltre `lunghezza_numero` del registro. La
  chiama solo `vendite.fn_assegna_numero_documento`. **Domanda per Tid**: si ferma come il generatore dei codici, e in
  quale giro? *Proposta della sessione DB:* si ferma con un errore, come i codici, ed è il primo giro della ripresa:
  un numero doppio su un documento fiscale è il danno più serio dei tre. ✅ Accolta (Tid, 2026-12-21), scritta in
  `20261221-40`, applicata il 2026-12-22: `vendite.fn_assegna_numero_documento`, l'unica che compone, si ferma prima di comporre
  con `E_NUMERO_DOCUMENTO_CIFRE_ESAURITE` (TECNICO, messaggio 1740), come `script.fn_generate_codice`. La composizione
  resta pura. Il COMMENT si riscrive: diceva `SECURITY DEFINER`, la funzione è INVOKER. pgTAP nuovo
  `vendite/test-numero-documento-cifre-esaurite-v1` (5 casi, tre rossi senza il changeSet); 70 pgTAP vicini identici
  con e senza, dal proprietario; `test-commesse-emittente-invariante-v1` e `test-documenti-numerazione-trasloco-v1`
  non aprono con `BEGIN` e li vede solo il runner. La fattura non passa di qui: tiene il progressivo nudo.
* ✅ **Accolta da Tid** (2026-12-21), nata dal giro qui sopra: un registro che ha finito le cifre **non aveva via
  d'uscita**. La forma di un registro che ha già numerato non si cambia (`E_REGISTRO_FORMA_NUMERO_IMMUTABILE`), e per
  DDT, ordini, resi, commesse e distinte il registro è uno solo per azienda e utility. Una serie nuova riparte da 1 ma
  la serie non entra nella stringa, quindi ripete i numeri. *Proposta della sessione DB:* ammettere sul registro usato
  **solo l'aumento** di `lunghezza_numero`. I numeri nuovi hanno una cifra in più e non possono uguagliare i vecchi, se
  prefisso, suffisso e anno restano. Scritta in `20261221-41` e `-42`, applicata il 2026-12-22: la regola sta nella check
  `script.fn_check_registro_forma_modificabile`, che riceve in coda le cifre nuove (`DEFAULT NULL`, `DROP` + `CREATE`,
  privilegi e attributi identici, provato); il guard gliele passa solo quando sono l'unica cosa della forma che cambia.
  Il messaggio di `E_REGISTRO_FORMA_NUMERO_IMMUTABILE` dice che le cifre si aumentano. Verificato prima: il controllo
  della commessa (`test-commessa-chiave-numerazione-v1`, test 3) guardava solo i codici a nove cifre, e un registro
  allungato ne avrebbe escluso i codici nuovi in silenzio: ora guarda nove cifre o più. I tre controlli della forma in
  `test-documenti-numerazione-trasloco-v1` guardano il documento che creano, con le cifre di adesso, e restano validi.
  `test-registro-forma-numero-immutabile-v1` ha cinque casi in più (13). Undici pgTAP vicini identici con e senza.
* Nato dalla verifica critica del giro qui sopra (2026-12-21): la tabella dei contatori si lascia abbassare e
  cancellare, e il motore da solo non lo fa mai. Va in un brief suo,
  [brief-db-contatori-non-arretrano](../work-done/2026/brief-db-contatori-non-arretrano.md), chiuso il 2026-12-22.
* ✅ `fn_check_listino_cambiabile`: motivi senza `reason_key`, come D-3; scritto nello stesso giro (`20261221-29`).
* La ricerca (`fn_search_soggetti_universale`, `fn_search_stradario`): `%` e `_` del termine fanno da jolly; va con F-1.
* D-21, più largo del censimento: **nessuna** delle quattro copie del guard del prezzo in attesa blocca
  `listino_versione_id`, `listino_riga_id` e `prezzo_resolver_context`. ✅ Chiuso con `20261221-35` e `-36`, applicati il
  2026-12-21 (§4.4).
* EH-1 ha una gemella fuori da `script` (verifica del 2026-12-20): la madre `anagrafiche.fn_annulla_movimento_titolo_iva`
  solleva ancora `E_TITOLO_IVA_ANNULLO_INCOERENTE` nei suoi due guard di parametro (id assente o non positivo, motivo
  vuoto), prima di chiamare la check. Q-S-21 nomina solo la check: estendere la decisione alla madre lo dice Tid. ✅ Accolta la proposta (Tid, 2026-12-21). *Proposta della sessione DB:* sì, la
  madre usa l'errore di parametro come la check; il rifiuto resta, cambia il codice, e la ricaduta sul BE va nel §7. Il
  catalogo è allineato a ciò che il codice fa oggi.
  ⚠️ **Superata il 2026-12-22, prima di scrivere** (Tid). La proposta, e prima ancora Q-S-21, contraddicono la guida
  [Messaggi di Errore](../../guide/Messaggi-di-Errore-e-Generazione-Log.md) §«⛔ E nella seconda riga NON si riusa
  `E_PARAMETRO_INVALIDO`» (D11): un guard che scatta solo per un chiamante rotto vuole un codice proprio, `TECNICO`
  (500), e `E_PARAMETRO_INVALIDO` è un debito `DATO_ERRATO` (400) che non si riusa. Q-S-21 non l'aveva confrontata:
  `scripts/guide_coinvolte.py` sugli oggetti dà solo `iva-risolutore-di-riga`, perché la guida degli errori nomina la
  regola e non le funzioni. Tutti e due i guard scattano solo per un chiamante rotto: il BE chiede il motivo e verifica
  che il movimento sia del titolo prima di chiamare la madre (`titoli_iva_service.annulla_movimento`, letto il
  2026-12-22). ✅ **Decisione di Tid (2026-12-22):** nasce `E_TITOLO_IVA_ANNULLO_NON_INVOCABILE`, `TECNICO`, il
  codice di invocazione dell'annullo, come ogni madre del plafond ha il suo (`E_TITOLO_IVA_CONSUMO_NON_INVOCABILE`,
  `E_TITOLO_IVA_RESTITUZIONE_NON_INVOCABILE`). Lo sollevano i due guard della madre **e** quello della check, che
  esce da `E_PARAMETRO_INVALIDO` con un changeSet nuovo: Q-S-21 è rivista. `E_TITOLO_IVA_ANNULLO_INCOERENTE` resta
  alla sola coerenza della riga di annullo. Ricaduta sul BE nel §7.

### 8.2 Guide: residui di forma, per il giro dei metadati

* `gestione-commesse`: due nomi di brief (righe 85 e 847 al 2026-12-20).
* `modello-documento-di-vendita`: §10 (una fotografia datata), §12 (link ai brief).
* `processi-automatici-classe-e-identita`: riga 229, un brief citato per percorso.
* Nessuna guida descrive la grammatica della segment key: oggi sta solo nella pagina di `fn_segment_key`. Si scrive
  nella guida delle commesse o in `sorgente-polimorfa` quando serve a un lettore.

### 8.3 Presidi deboli

* Il caso 25 del pgTAP del prezzo in attesa sui contratti si salta quando manca un componente in attesa: può essere
  verde senza provare niente.
* ✅ Il test di F-3 fissava il testo grezzo del RAISE: ora chiede il codice (giro 1b, 2026-12-21).
* Senza un pgTAP proprio: `fn_sorgente_provenienza`, `fn_segment_key`, `fn_get_catasto_source_by_istanza` e diverse
  funzioni dell'area F (elenco nella storia, §8.8).
* Il seed di `config.scope_policy`, riga `EF_WHITELIST`, dice «whitelist vuota = accesso globale», falso (si ritira col
  registro, Q-S-1).

## 9. L'analisi critica del piano (2026-12-20)

Chiesta da Tid il 2026-12-20, dopo la chiusura del giro 0. Ha riletto brief, allegato e storia e ha verificato alcuni
punti sulla doc auto-generata, sul catalogo di dbdev e nel repo. Il censimento ha retto; il piano dei giri aveva
cinque difetti, corretti lo stesso giorno:

1. **Scoperte verificate senza un giro.** A2-2 stava in §3.1 e in nessun giro. Le decisioni già accolte (Q-S-3, Q-S-5,
   Q-S-7, Q-S-8, Q-S-9, Q-S-10, Q-S-12) non avevano una fase. A1-3, A2-3, C1-2, C1-4, D-7, EH-2, F-2, F-3, F-4 e G-2,
   verificati nell'allegato, non comparivano nel brief. Corretto con la mappa del §4.6 e col giro 1b (§4.2).
2. **Il giro 1 «senza decisioni» ne conteneva.** EH-1 e C1-1 avevano due strade ciascuno (ora Q-S-21 e Q-S-22);
   G-3/G-4 rimandavano a Q-S-12 come se fosse aperta; D-3 non diceva chi cambia per primo; le quattro voci del §8.1
   con «stesso giro» non erano nell'elenco.
3. **L'elenco dei morti contraddiceva Q-S-9.** Le due `*_as_of`, il subentro e il conto predefinito stavano ancora fra
   gli oggetti da ritirare. Corretto nel §3.4, diviso in «si ritirano» e «restano».
4. **Ricadute BE mancanti.** Q-S-1 ed EH-1 hanno lettori nel backend che il §7 non nominava; il ritiro del registro
   non citava la decisione che lo aveva creato.
5. **Domande non ancora decidibili.** Q-S-15 e Q-S-18 chiedevano a Tid ciò che un censimento in sola lettura poteva
   dire. Fatti (§5.1). Q-S-14 aveva una proposta che urta la cascata della FK.

Ciò che l'analisi **non** ha fatto: non ha rieseguito le verifiche «dell'agente» dei rapporti, non ha lanciato pgTAP,
non ha censito chi scrive sui componenti col prezzo in attesa (è il primo passo del giro di D-21, §4.4).
