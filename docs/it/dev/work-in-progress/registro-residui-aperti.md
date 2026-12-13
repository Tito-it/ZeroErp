# Registro dei residui aperti

> Il **dettaglio** di ciò che i brief chiusi hanno lasciato aperto: decisioni rimandate, debiti dichiarati,
> collaudi da fare. L'**indice**, una riga per voce, sta in `.codex/PROJECT_CONTEXT.md` § «Aperto — Media
> priorità», che ogni sessione legge all'avvio; questo file si apre quando il lavoro tocca una voce.
>
> **Come si tiene.** Alla chiusura di un brief i suoi residui si scrivono **qui**, col rimando al documento in
> `work-done/` e al paragrafo, e in PROJECT_CONTEXT si aggiunge **una riga** con lo stesso titolo in grassetto.
> Quando un residuo si chiude, la voce si **toglie** da tutti e due i posti (non si marca ✅). I percorsi
> `work-done/…` e `work-in-progress/…` sono relativi a `docs/it/dev/`.
>
> Ultima revisione: 2026-12-13 (entrati i residui di `brief-db-revisione-magazzino`, chiuso e archiviato con la guida nuova del magazzino); il 2026-12-13 (il verbo di chiusura del listino passa al brief della versione chiusa dalle date); il 2026-12-12 (chiusa «Diagrammi di stato»: lotto, corsa e task-run disegnati in `guide/fatturazione.md` dalle matrici del DB); il 2026-12-12 (riverificate le voci sul codice e su dbdev: nessuna chiusa per il codice; poi chiuse l'indice `"uq:codice"`, rinominato dal DB e dal BE, e i colori PrimeVue nei componenti, portati a zero dal FE fuori da `theme.css`, li presidia `npm run guard:token-tema`; tolta su decisione di Tid la voce di `simplejwt`, già all'ultima release, e quella di `DocumentoDrawerHost` che tace sul drawer che non si carica, comportamento voluto; delle colonne
> «predefinito» resta al FE uno slot in meno); il 2026-12-09 (chiusa «La coerenza tra codice fiscale e sesso»: il guard nel DB col lotto L1 dell'iscrizione, la copia del BE ritirata in `6b973d2bc`); il 2026-12-08 (pratiche: anello3 archiviata, il suo percorso corretto; l'immutabilità parla per prima: il brief chiuso e archiviato, i quattro debiti del §12 qui); il 2026-12-06 (l'analisi dei contratti: il documento v1 archiviato senza essere avviato, l'idea entra qui); il 2026-12-04 (le colonne «predefinito»: la parte DB fatta, resta il FE; anagrafiche: la revisione chiusa e archiviata, i residui qui; il `tx_id` dei guard:
> Ultima revisione: 2026-12-12 (entrati i residui di `brief-db-accessi-area-clienti`, chiuso e archiviato; chiusa «Colori PrimeVue ancora scritti nei componenti»: a zero i `var(--p-*)` fuori da `theme.css`, li presidia `npm run guard:token-tema`); il 2026-12-09 (chiusa «La coerenza tra codice fiscale e sesso»: il guard nel DB col lotto L1 dell'iscrizione, la copia del BE ritirata in `6b973d2bc`); il 2026-12-08 (pratiche: anello3 archiviata, il suo percorso corretto; l'immutabilità parla per prima: il brief chiuso e archiviato, i quattro debiti del §12 qui); il 2026-12-06 (l'analisi dei contratti: il documento v1 archiviato senza essere avviato, l'idea entra qui); il 2026-12-04 (le colonne «predefinito»: la parte DB fatta, resta il FE; anagrafiche: la revisione chiusa e archiviata, i residui qui; il `tx_id` dei guard:
> la bonifica chiusa e archiviata in `work-done/2026/brief-db-tx-id-dei-guard.md`, la voce esce); il 2026-12-03 (il `tx_id` dei guard: 137 funzioni, riletto il conteggio); il 2026-12-02: i titoli IVA: il brief della restituzione del plafond chiuso, D-T10-3-bis e
> D-T10-12 restano qui; il 2026-12-01: lo storico, il brief chiuso, i residui restano qui; l'unità catastale
> lasciata da un'istanza cancellata, da D-SP-4).

- **Briciole lasciate aperte da brief chiusi** (raccolte il 2026-11-11, quando le voci dei cantieri chiusi sono
  uscite da § «Altri cantieri aperti»; il dettaglio è nel documento citato):
  - **D31 resta aperta per ORARIO e CONSUMO** (G-4 di `work-done/2026/brief-db-contratto-righe-periodiche-in-commessa.md`):
    aspettano timesheet e letture;
  - **collaudo a video dei form di DDT e ordine** (`work-done/2026/brief-db-esecutivi-ba-coppia.md`, D21). Di Tid;
  - **il «perché» nel tooltip di `RIGA_NON_AMMESSA`** (`work-done/2026/brief-db-offerta-emissione-ed-erogazione.md` §J.4):
    proposta aperta, non bloccante;
  - **la sorgente sugli acquisti** (`work-done/2026/brief-db-sorgente-documento-e-riga.md`): le quattro tabelle restano
    nella grammatica precedente, elenco dichiarato del presidio; si allineano col cantiere `acquisti`;
  - **i residui del cliente manuale** (§7 di `work-done/2026/brief-db-cliente-manuale-uno-per-soggetto-e-utility.md`, D33):
    fanno parte dello sviluppo delle utility (Tid, 2026-10-15).
- **Residui di `work-done/2026/brief-db-contratto-righe-periodiche-in-commessa.md`** (ereditati il 2026-11-01
  dalla chiusura, §7.14), nessuno bloccante:
  - **il collaudo a video** del form della riga a canone (contratto e offerta) e della colonna «Periodicità»
    della lista 37 (anche sul composito, e nell'export). Di Tid;
  - **la colonna «Periodicità» della lista 37**: codice o descrizione (proposta: la descrizione, col JOIN
    nella proiezione del repository), e se ordinabile (sul ritmo `config.periodicita.mesi`, con la voce in
    `RIGHE_ORDER_COLUMNS` e `ordinabile = t` insieme). Di Tid; poi team DB e BE.
- **Residui di `work-done/2026/brief-db-scadenza-preventivi.md`** (ereditati il 2026-11-01 dalla chiusura, §8.10),
  nessuno bloccante:
  - **`validita_al` dice due cose**: la scadenza dell'offerta e, in `fn_list_preventivi_da_pushare`, il periodo di
    competenza (`validita_dal`/`validita_al` prima di `competenza_mese`, poi `data`); `vw_dash_fatturazione_preventivi`
    ripiega invece su `validita_dal` dietro `competenza_mese`. Se la competenza debba avere una sede sua lo decide
    Tid; poi team DB;
  - ~~**il verbo di chiusura del listino**~~: assorbito il 2026-12-13 da
    `work-in-progress/brief-db-listino-versione-chiusa-dalle-date.md` (Tid: la versione di listino si chiude dalle
    date, non da uno stato scritto; il verbo si ritira).
- **Residui di `work-done/2026/brief-modello-documento-vendita.md`** (ereditati il 2026-10-31 dalla chiusura, §18.6),
  nessuno bloccante:
  - **i permessi `emetti_offerta`, `emetti_contratto`, `emetti_ordine`, `attiva_listino` ai profili** su dbdev:
    al 2026-10-26 nessun profilo li aveva, e senza nessuno emette, attiva o cessa quei documenti. Di Tid;
  - **due rami del preventivo senza strada dall'interfaccia** (§18.4): la riaccettazione di un preventivo già
    accettato (aggiorna la sola modalità di fatturazione) e «Genera pratica» (`genera_pratica`). Ritirarli o dar
    loro un accesso. Di Tid.
- **Residui di `work-done/2026/collaudo-in-app-capability-annidata-e-prezzi-autorizzati.md`** (ereditati il
  2026-10-24 dal collaudo passato, §3; la riga di `test-preventivi-approvazione-prezzo.sql` è uscita da
  `baseline-rossi-ci.tsv` il 2026-11-01, `223269431`):
  - **il reset del rifiuto sta solo nel BE del preventivo** (`preventivi_service.py` `aggiorna_riga`,
    «Auto-reset stato approvazione»), nessun trigger a DB: una correzione del prezzo che non passa da lì
    lascia la riga `REJECTED` e il documento bloccato. Su contratto e offerta un reset equivalente non
    risulta: asimmetria del modello. Da decidere, di Tid, se la regola vada a DB, simmetrica su tutti i
    documenti; brief DB nuovo.
- **Residui di `work-done/2026/brief-db-modelli-documento-standard.md`** (ereditati il 2026-10-21 dalla
  chiusura, §11.5.4 e riga 10; il giro degli smoke su `dev.smoke`, B-11, è fatto, confermato da Tid il 2026-11-29):
  - **`vendite.fatture.utility_id NOT NULL`** (§10.9, facoltativa): l'unico creatore applicativo la
    pretende già, molte fixture pgTAP inseriscono fatture senza. Di Tid.
- **Residui di `work-done/2026/brief-db-accessi-area-clienti.md`** [DB, poi BE/FE] (dalla chiusura, 2026-12-12,
  §0 «La chiusura»): i debiti hanno un brief loro,
  `work-in-progress/brief-db-accessi-area-clienti-residui.md`, **aperto, non iniziato**, con le decisioni D-RS-1 …
  D-RS-3 già prese (Tid, 2026-12-12): i builder pgTAP del soggetto estero e il test 8; «Altri accessi» sui clienti
  della veste per azienda (il quarto parametro di `dbops.fn_pgtap_crea_cliente`); la categoria per insieme in
  `vw_accessi_sistema` e nella lista degli operatori; il bersaglio di `E_SOGGETTO_NO_CONTATTI`. Riparte la sessione
  DB col via e il range di Tid. Fuori dal brief: **D-M6** (il negozio) resta in
  `work-in-progress/analisi-modello-area-clienti.md` §7, che aspetta il cantiere del negozio; il **collaudo a
  video** (§5-bis compreso, l'iscrizione da sé) è il copione `work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md`.
- **Residui di `work-done/2026/brief-db-revisione-magazzino.md`** (dalla chiusura, 2026-12-13, §19), nessuno bloccante:
  - **i due ripieghi del BE dopo la Q27**: in `backend/apps/core/services/error_messages_fallback.py` le soluzioni di
    `E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE` ed `E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE` dicono ancora «annullare il
    documento» senza dire che un confermato si riporta prima in bozza; i testi del catalogo sono già allineati
    (§16.18, la richiesta col testo). Team BE;
  - **la prova a video del ritiro e del pannello** (§15.7), col copione della Parte III di
    `work-in-progress/collaudo-in-app-magazzino.md`. Di Tid;
  - **il pulsante «Registra» acceso su un seriale che l'operatore non vede**: letta dall'applicazione,
    `script.fn_check_documento_interno_registrabile` sta sotto la sicurezza di riga, e un seriale dentro un magazzino
    di un'altra azienda non si vede; la registrazione, da proprietario, lo vede e rifiuta col codice della primitiva.
    Lo dice la pagina `manual/` della funzione. Team DB;
  - **i COMMENT con la marca «rev» di sei `script.fn_scope_ef_whitelist_via_*`** (`asset`, `evento_asset`,
    `inventario`, `lotto`, `rettifica`, `trasferimento`): cominciano con «⭐ rev 2026-10-18 (20261018-…)», contro
    linee-guida-sql §5d; lo schema `script` non è nell'elenco del presidio `dbops/test-comment-al-presente-v1` (§18).
    Team DB.
- **Residui di `work-done/2026/brief-db-revisione-anagrafiche.md`** (dalla chiusura, 2026-12-04, §11 e §32; i giri
  chiusi sono in `work-done/2026/brief-db-revisione-anagrafiche-storia.md`), nessuno bloccante:
  - **`anagrafiche` sul verbo, per tutte le specializzazioni insieme**: fornitori, vettori, PSP e le altre
    specializzazioni oggi sono scrivibili dall'app; T13 non le porta al modello «una scrittura = un verbo» (D-T13-11 a,
    Tid, 2026-11-29, storia §31.5.2). DB + BE;
  - **le pagine delle tre ombre di `storico`** (`storico/manual/indirizzi.md`, `indirizzi_dettaglio.md`,
    `stradario.md`): nel formato vecchio, e dicono cose non vere sullo storico (per esempio «il trigger logga
    l'eccezione senza bloccare»: la solleva). Con la revisione dello schema `storico` (storia §18.4). Doc;
  - **la descrizione di `sync_auth_user_expired_daily` nel seed `80_data/sql/dbops/processi.csv`**: dice «disattiva
    gli utenti Django la cui identita e scaduta», mentre il job riallinea nei due versi; la riga ritirata
    `sync_auth_user_active` porta il nome di un brief (§36.6). DB;
  - **i collaudi a video** dei giri BE/FE chiusi: il ritiro dell'emittente (T12, storia §27.8.3), il giro di §30
    (`f698949ec`, storia §30.3), T13 (`9b268af15`, PR #312, storia §31.9.2); e, se Tid vuole confermarla, la
    baseline B-7 di Q-BE-4 (attesa: niente da allineare, storia §29.4). Di Tid;
  - **i 466 conti di prova sulla filiale 6** «Banca Zero - Filiale Test pgTAP» su dbdev, con IBAN sintetici che non
    portano i codici della filiale: la filiale non potrà cambiare codici (storia §25.11). Di Tid, a mano, se vuole.
- **Residui di `work-done/2026/brief-db-storico-scrivibile-dall-app.md`** (dalla chiusura del giro 2,
  2026-11-30, §5.2.2 e §5.7.2; il brief è chiuso il 2026-12-01, e i giri 3-5 sono in
  `work-done/2026/brief-db-storico-documenti-dall-emissione.md`, chiuso il 2026-12-02, e `work-done/2026/brief-db-storico-continuo-versioni-e-tabelle.md`, chiuso il 2026-12-01), nessuno bloccante:
  - **le assegnazioni esplicite `user_update = current_user`** in circa venti funzioni di `vendite` e in
    `dbops.fn_idempotency_prenota`: testo morto (il trigger di audit riscrive la colonna), D-S-15 di Tid. Si tolgono
    quando un cantiere riscrive quelle funzioni, non in un giro di sole pulizie. DB;
  - **i COMMENT storici delle viste ricreate dal blocco 2b** (`20_code/*/20261129-08`, `-09`, `-11`): ripetuti
    identici dal vivo, portano rev, id e brief; il debito è dichiarato in testa ai tre file per
    `guardrail_comment_al_presente`. Si riscrivono al presente quando un cantiere tocca quelle viste. DB.
- **Residui di `work-done/2026/brief-db-presidio-job-run-a-chi-tocca.md`** (ereditati il 2026-10-18 dalla chiusura),
  nessuno bloccante:
  - **errori lato client senza SQLSTATE** (§12): una connessione che cade dentro un command arriva come
    `OperationalError` senza SQLSTATE e va a `PROGRAMMA`. Se servirà, la strada è riconoscere la classe Python
    (`OSError`, `ConnectionError`), che è la tassonomia lasciata al BE dal §4.2. BE;
  - **`SMOKE_GIRO_FALLITO`** copre sia il tetto di tempo sia lo script uscito con 2 (§12): si separa quando lo
    smoke avrà un caso reale da instradare diversamente. BE;
  - **`error_detail` con la riga `CONTEXT:`** (§5, visto nel collaudo del 2026-10-18): per un errore PL/pgSQL
    `registered_job` scrive `str(exc)`, che porta il `CONTEXT` del driver su una riga nuova, e il digest stampa la
    voce spezzata. BE;
  - **il `%TYPE` mancato del giro 1** (§10.1-bis): debito noto, deciso di non riscrivere (Tid, 2026-10-16). DB.
- **Residui di `work-done/2026/brief-db-dati-fiscali-e-societari-del-soggetto.md`** (ereditati il 2026-10-14 dalla
  chiusura):
  - **D-4, che cosa registra il titolo IVA `COOPERATIVA`** (§4): l'aliquota agevolata delle cooperative sociali
    riguarda di solito le prestazioni rese **dalla** cooperativa, ma il titolo sta sul cliente. Finché non è
    chiarito, `COOPERATIVA` non ha righe nella matrice `config.tipi_titolo_iva_tipi_soggetto_dettaglio`, e quindi
    non è ammesso su nessun soggetto. Se la risposta è «titolare il cliente», basta una riga nel CSV. Altrimenti il
    titolo è nella tabella sbagliata. Da decidere, di Tid;
  - **censimento dei titoli IVA fuori regola** (§8.2, query pronta): la deve lanciare Tid **come owner**, perché
    come app la RLS non mostra nessun titolo. I titoli fuori regola non bloccano niente, ma alla prossima
    modifica il guard li rifiuta;
  - **`SGT-0000121` con `cliente_pa = 'S'`** (§8.1): un privato, il caso della segnalazione. Il guard lo rifiuterà
    alla prossima modifica dei flag o della natura. Da riportare a `N` a mano (Tid).
- **Residui di `work-done/2026/brief-db-titoli-iva-restituzione-plafond.md`** (ereditati il 2026-12-02 dalla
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
- **La commessa vuota lasciata dal push batch** (DB + BE, ereditata il 2026-10-13 dalla chiusura di
  `work-done/2026/brief-db-annullo-a-valle-riapre-a-monte.md` §10.8): nel push batch (`pr_run_commesse_push`,
  best-effort per riga) la commessa nasce prima che il batch delle righe le accetti; se una riga e'
  rifiutata, per qualunque causa, la commessa resta vuota e aperta e il ponte di emittibilita' scrive un
  errore nel report. Strade di modello: (a) il fan-out chiede al DB la commessa aperta del documento prima di
  crearne una; (b) le righe di un documento si scrivono dentro il suo savepoint; (c) il DB non crea la
  commessa vuota. Da decidere, di Tid con il team DB.
- **Residui di `work-done/2026/brief-db-istanza-nasce-col-ba.md`** (ereditati il 2026-10-10 dalla chiusura):
  - ⏭️ **collaudo a video delle pratiche** (§7.4): la tendina della fornitura (una riga per fornitura, con la
    utility), nessun campo fornitura su chi non è cliente, offerta e contratto col cliente ereditato dalla
    pratica. Rimandato da Tid: si fa alla ripresa del cantiere pratiche;
- **La corsa appesa non è «in corso» nella liveness del BE** (BE/FE, ereditata il 2026-10-10 dalla chiusura
  di `work-done/2026/brief-db-corsa-saltata-non-e-una-corsa.md` §8.7): una corsa col processo vivo che tiene il
  lock, seguita da skip, ha come riga più recente la skip, chiusa; `job_liveness`/`list_job_summary` dicono
  `in_corso = false`, e badge e digest non la mostrano. Il caso lo vede `maintenance.vw_job_run_da_guardare`
  («presa e mai chiusa»), coerente con D3 di quel brief. Se la si vuole anche nel BE: `in_corso` dall'ultima
  corsa **vera**, con la sua data di avvio — un campo in più nella forma condivisa con la coda lavori. Da
  decidere, di Tid.
- **La lista dei processi non dice se un processo gira adesso** (ereditato il 2026-10-10 dalla chiusura di
  `work-done/2026/brief-db-presidio-processi-testo-per-causa.md` §6.6): «Attivo» è il flag del catalogo, «Vivo» dice
  se il processo non è ritirato, «Esito» è quello dell'ultima corsa **conclusa** (dal 2026-11-22,
  `work-done/2026/brief-db-lista-processi-esito-con-la-sua-data.md`). Lo stato vivo (`OK`, `MUTO`,
  `JOB_SPENTO`…) lo calcola già `dbops.vw_processi_programmazione`: una colonna «Stato» in `amm.processi`
  vuole la riga nel seed della lista (DB) e la lettura nel repository. Proposta, da decidere di Tid.
- **Presidi, i residui del brief dei testi per chi agisce** (ereditati il 2026-10-06 dalla chiusura di
  `work-done/2026/brief-db-presidi-cosa-significa-cosa-fare.md`):
  - **D-4**, le quattro misure larghe per costruzione (`vw_codici_errore_forme_condizione`,
    `vw_codici_errore_da_dichiarare`, `vw_punti_primo_motivo`, `vw_punti_canale_campo`): il pannello le mostra
    come un numero da guardare. O diventano `INVENTARIO`, o la natura del pannello si separa da quella del
    cancello (§7, decisione del team DB e di Tid);
  - la **postura in sola lettura** di `dbops.presidi` e `dbops.presidi_testi` per l'app (§8.1): oggi il loop
    dei grant di `ci_apply` dà anche la scrittura. Non chiesta, da decidere.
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
- **`HTML_MARKDOWN_BLOCKS` si sceglie ma non fa niente** (BE `documenti`, ereditato il 2026-10-04
  dalla chiusura di `work-done/2026/brief-db-vocabolari-versione-template.md` §5.6): il valore sta nel
  vocabolario `documenti.formati_template` (la Decisione 4, «markdown solo per blocchi controllati»),
  ma il render tratta ogni versione come HTML e non legge `markdown_template`. Da decidere se
  implementarlo o ritirarlo, quando si tocca il trattamento del markdown.
- **Le versioni pubblicate stampano coi margini delle colonne (15 mm), non coi 18/16 mm del loro
  CSS** (dal 2026-10-04, R-BE-V2a di Tid: la pagina la decidono le colonne). Per tornare ai 18/16 mm
  servono versioni nuove con i margini nelle colonne; l'`@page` di formato e margini nel loro CSS
  non ha più effetto (restano i piè di pagina). Le ristampe dei documenti già emessi escono coi 15 mm.
- 🟡 **L'editor dei workflow perde le righe in compilazione senza chiedere** (FE, ereditato il
  2026-10-03 dalla chiusura di `work-done/2026/analisi-fe-chrome-drawer.md`, D-13): `DefinizioneEditorView`
  e i pannelli di passi e archi (`useEditableCollection`) non tengono la fotografia del form di riga,
  quindi cambiare riga o uscire butta cio' che si e' scritto. Il rimedio esiste ed e' provato sui
  documenti: fotografia nel form (`useDrawerFormPreserve`) + `confermaCambio` di `useFormInline`.
  Non fatto con il resto perche' non e' un drawer documento e ha form propri: un giro a se'.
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
- 🟡 **IVA per cassa: i residui del cantiere** (DB, ereditati il 2026-10-03 dalla chiusura
  di `work-done/2026/brief-db-esigibilita-iva-per-cassa-emittente.md` §12):
  **R-DB-1** — i riepiloghi IVA **memorizzati** dei preventivi non si ricalcolano
  quando cambia la regola che li produce (rimandato da Tid, SQL a mano nel §9.5;
  si riapre al prossimo cambio della regola: ricalcolo del pregresso o riepilogo
  derivato come ordini e DDT); **storicità del regime** dell'emittente (D-8,
  oggi senza validità nel tempo); **domande al consulente** (§9.4: RF16, catalogo
  RF, DDT senza cliente); **annotazioni future** (scissione, inversione
  contabile, RF19) come righe di `vendite.fn_annotazioni_fattura`.
- 🟡 **Le variabili di una versione di template non si validano alla pubblicazione**
  (DB + BE, ereditata il 2026-10-01 dalla chiusura di
  `work-done/2026/brief-db-documenti-versione-contesto-template.md`, D-C3 §7 e §14): le
  decisioni 35-36 del 2026-04-29 (`work-done/2026/sviluppo-documenti.md`) volevano
  `context_schema` «contratto leggero delle variabili attese», validato prima di
  pubblicare; il campo è ancora `'{}'` ovunque e nessuno lo legge. Il caso grave
  (pezzi mancanti in silenzio per un cambio di forma) lo chiude già
  `versione_contesto`; questo è il raffinamento per variabile. Sede naturale: la
  pubblicazione, la stessa della verifica degli asset citati
  (`work-done/2026/brief-be-documenti-risorse-esterne-render-pdf.md` §5.3). Con la stessa
  chiusura, facoltativa al team DB: la colonna «Forma dei dati»
  (`versione_contesto`) nella lista configurabile `documenti.template_versioni`
  (88) — il campo viaggia già nelle righe (§12.1 del brief).
- ⏳ **«Annulla» e «Porta a Bozza» sulle distinte non manuali: spenti col motivo**
  (DB poi BE/FE, ereditata il 2026-09-30 dalla chiusura di
  `work-done/2026/brief-db-righe-distinta-annullata-fuori-dalle-code.md`, R-3 + D-6 §11.3-§11.4,
  D-6 approvata da Tid). Oggi le due voci si propongono accese su una GENERATA
  e finiscono in 409 (`E_CONTABILE_ANNULLO_NON_MANUALE`,
  `E_CONTABILE_RIAPERTURA_NON_MANUALE`): le regole vivono solo nel corpo del
  guard `pagamenti.trgfn_vendite_contabili_guard_validazione` e non c'è una check da
  leggere. ⏳ Al team DB: `script.fn_check_contabile_transizione` + il guard che
  la chiama (P-9 … P-12). Poi il BE espone `transizioni_blocco` e il drawer spegne
  le voci col motivo.
- 🟡 **Tetto d'area dei permessi — due decisioni residue di Tid**, non
  bloccanti (brief §9.6). Il cantiere è ✅ **chiuso il 2026-10-06** (DB
  `20261004-50 → -59`, BE/FE in `b8ac544fe`, collaudo a video verde):
  `work-done/2026/brief-db-permessi-tetto-area.md`. Restano: ritiro del parametro
  morto `p_area_schema_db` da `fn_resolve_livello_oggetto` (raccomandato:
  tenerlo finché un cantiere non tocca quella firma) e raggruppamento
  «Trasversali» delle aree (servirebbe una colonna su `aree_funzionali`, brief
  al team DB)
- **Il `codice` delle sei famiglie di documento di seed si perde al migrate**
  (DB, ereditata il 2026-09-24 dalla chiusura di
  `work-done/2026/brief-be-ricerca-full-liste-residue.md`, §13.5): dal 24-09 il
  `codice` dell'operatore si modifica dal CRUD, ma il mirror del CSV
  `vendite.famiglie_documento` lo riscrive a ogni migrate, come già la
  `descrizione`. Una modifica dal CRUD dura fino al migrate successivo. Da
  decidere col team DB se il mirror debba smettere di riscrivere le colonne che
  l'operatore può cambiare. ⏭️ Dal 2026-11-17 il tema generale sta in
  [brief-db-seed-primo-impianto-non-si-riscrive](../work-done/2026/brief-db-seed-primo-impianto-non-si-riscrive.md)
  (§7, Q5). ⚠️ **Aggiornato il 2026-11-20: quel brief ha costruito il
  meccanismo, ma non ha iscritto questa tabella.** Il meccanismo è la forma per
  colonna: la tabella si iscrive in `dbops.automazione_seed_primo_impianto`, le righe stanno nel registro
  `dbops.seed_righe`, le colonne del software si leggono da
  `dbops.fn_seed_colonne_del_software`, la superficie da
  `dbops.fn_seed_superficie`. Ci sono iscritte la posta, le tabelle di catalogo
  di `ui` e, dal 2026-11-27, `config.utilities_tipi_ruolo`. `vendite.famiglie_documento` ha già la sua forma decisa (§7): il
  `codice` è dell'installazione, mentre formato, colonna serie, regole fiscali e
  anno nel numero sono del software. Entra in un giro suo, dopo la lettura del
  codice che la usa. Resta aperta fino a quel giro. Il giro la iscrive al
  registro e ne dichiara le colonne del software; il BE ne espone poi la
  superficie, come per la posta (§16.14 del brief)
- **Il «ripristina il valore di fabbrica» di una riga di seed personalizzata**
  [DB + BE/FE] (Q7 di
  [brief-db-seed-primo-impianto-non-si-riscrive](../work-done/2026/brief-db-seed-primo-impianto-non-si-riscrive.md),
  rinviata il 2026-11-17 fuori dal giro 1, §15.10; ereditata qui il 2026-11-20).
  Quando l'installazione modifica una riga di seed, la riga diventa
  personalizzata: il migrate non la riscrive più e mette i valori del CSV in
  `dbops.seed_righe.scartati`. La riga torna a seguire il CSV solo se la si
  toglie dal registro, a mano (§15.11, limite 5). Dall'interfaccia non c'è
  un'azione per farlo. Il dato per costruirla c'è già: `personalizzata_il` e
  `scartati`, con `scartati_il`. Manca la decisione: se l'azione serve, chi la
  esegue e con quale verbo DB, e se il FE mostra un segno «personalizzata» sulla
  riga. Il segno è facoltativo, è la R5 del §15.12 e la R3 del §11 del brief.
  Superficie e drawer sono quelli di posta e `ui`: oggi espongono `nata_dal_seed`
  e `campi_del_software`, non la personalizzazione. Si apre quando
  l'interfaccia lo chiede. Di Tid, poi team DB, poi BE/FE
- **Righe di listino: la gamba dei compositi bundle non è provata sul DB**
  (BE, stessa origine, §13.3 g): la ricerca libera di `vendite.listini_righe`
  è una condizione sola sulla CTE `unione`, ma
  `vendite/tests/db/test_ricerca_liste_db` costruisce solo la riga standalone
  (la fixture di una BoM con prezzo bundle è pesante). Su quella gamba la
  ricerca non ha un rosso che la presidi
- **La porta dell'esito ancora aperta** (DB, ereditata il 2026-09-23 dalla chiusura di
  `work-done/2026/brief-db-annullamento-chiude-la-vita.md`, §9.9): un
  documento marcato `ERRORE` su un lotto già **congelato** (stato fiscale non più
  pre-fiscale) produce la contraddizione senza toccare `stato_lotto`, quindi le
  guardie del trigger non la vedono. Oggi la sorveglia il presidio a catalogo
  `dbops.vw_lotti_congelati_con_errori_da_guardare` (rinominato il 2026-11-08,
  giro 6 di `work-done/2026/brief-db-revisione-dbops.md`; deve restare vuoto);
  chiuderla a DB è una decisione a sé, di Tid
- **`zeroerp_log` in CI non ha `USAGE` su `dbops`: ogni test Django lavora con
  `tx_id = uuid_nil`** (DB+CI, ereditata il 2026-09-19 dalla chiusura di
  `work-done/2026/brief-db-privilegio-app-job-run-log.md`, §5). La sede del
  privilegio esiste — `scripts/sql/provision_dblink_log_channel.sql` — ma la CI
  non la esegue (il vecchio changeSet `90_end/20260205-42`, `context:
  disabled`, è stato ritirato il 2026-10-15), il bootstrap di `ci-validate.yaml` crea il ruolo e il
  DSN senza concedergli niente su `dbops`, e `90_end/20260905-38` gli dà
  `maintenance`, non `dbops`. Su dev il grant c'è, a mano (§11.9, stessa
  forma). Effetto: `fn_get_or_create_session_tx_id` ripiega su `uuid_nil`
  (progettato apposta, non fa fallire nulla), quindi ogni asserzione sul
  `tx_id` reale in CI è verde per sottrazione e l'audit non correla. Fatto
  datato: 16 114 righe `permission denied for schema dbops` nel log Postgres
  della corsa verde `35451924195`. Due strade, **decisione a Tid**: un passo
  in `ci-validate.yaml` che lancia `provision_dblink_log_channel.sql` dopo il
  bootstrap, oppure un changeSet `90_end` gemello di `20260905-38` per
  `dbops`. Tocca il workflow, condiviso BE/DB. In coda allo stesso brief una
  coda minore: `scripts/sql/check_db_role_access.sql` esclude `maintenance` per intero
  (§3.4, da verificare). L'altra, `maintenance.test_pgagent_log`, è chiusa: la tabella è
  ritirata dal `20261111-23`
- **La distinta del fondo fattura fuori lotto** (DB, ereditata il 2026-09-17
  dalla chiusura di `work-done/2026/brief-db-distinta-numerata-sul-registro.md`,
  §4-bis.19): `fn_sync_contabili_fondo_fattura` passa `p_lotto_id = NULL` se la
  fattura non è in nessun lotto, e la distinta del fondo cade al **livello 3**
  di `fn_get_emittente_distinta` (l'emittente di chi agisce) invece che a
  quello della fattura — per l'admin globale in «tutti» è un
  `E_CONTABILE_EMITTENTE_OBBLIGATORIO` in mezzo alla pipeline. La strada è che
  la madre dei fondi passi `p_emittente_fiscale_id` dall'emittente della
  **fattura**. Da decidere con Tid, un changeSet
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
- **Su quale documento si può registrare un incasso** (DB, **Q-4**, ereditata
  il 2026-09-18 dallo stesso brief, registro del 18-09): Tid vuole nel picker
  delle rate «solo le definitive, inviate a SDI — ma faremo poi». È un
  predicato di **dominio** e la sede è **una**, a DB, letta dalla lista **e**
  dal guard della riga: oggi `trgfn_vendite_contabili_righe_guard_rata` non
  chiede lo stato del documento (la rata di una bozza si abbina) e il filtro
  `solo_numerate` di `GET /pagamenti/rate/` è presentazione, non cancello. Si
  apre con la **persistenza dell'esito SDI** (voce sotto), che è ciò che
  «inviata» significa; nessun changeSet chiesto prima. ✅ **DECISA da Tid il
  2026-09-18 sera: si aspetta SDI** («a breve farò lo sviluppo SDI») — niente
  passo intermedio «solo numerati» a DB; il filtro BE sulle bozze resta
  presentazione, e il buco (la rata di una bozza è abbinabile per vie diverse
  dal picker) è **dichiarato**, non dimenticato: si chiude nel cantiere SDI
  con la regola intera «definitiva e inviata», in una sede, letta da lista e
  guard. ⚠️ **Aggiornamento 2026-09-23 (Tid), che NON cambia la decisione**:
  `solo_numerate` era scritto nel **frontend** (nei `filterDefaults` del picker)
  e da quel giorno il suo default vive nel **backend**
  (`saldi_service.list_rate`, `None` → `True`, e
  `pagamenti_repository.list_rate_paginata`, `= True`; l'assenza del
  parametro significa «applica la regola»). ⭐ Resta **presentazione, non
  cancello** — il guard della riga non chiede ancora lo stato del documento e il
  buco dichiarato è intatto: cambia solo che la regola non dipende più dal client
  che si ricorda di mandarla. Regola generale in
  [api.md §«Un PERIMETRO non è un filtro»](../api.md)
- **«Riavvia» un servizio dall'interfaccia** (DB + deploy + BE, **decisione
  D1 di Tid**; ereditata il 2026-09-18 dalla chiusura di
  `work-done/2026/analisi-riavvio-processi-da-interfaccia.md`): «Esegui ora» è in
  esercizio dal 15-09 e non aveva bisogno di sapere su quale macchina gira —
  un timer è un comando che parla col DB. `systemctl restart` di un servizio
  (oggi il solo `listen_permessi`) **sì**: senza un *host* nel modello
  il pulsante riavvia «un host a caso» alla seconda macchina, in silenzio.
  Cancello: **D1** — forma A (`ZEROERP_HOST` dichiarato in `.env.systemd`, `host`
  obbligatorio nella richiesta, claim del drenatore filtrato) o B (registro
  `dbops.host` + `abilita` per host); l'analisi raccomanda **A subito, con
  `host` obbligatorio dal primo giorno**. Poi D2…D8 (§7) e la sequenza §9:
  colonna sul claim, tipo `RIAVVIA_UNIT` (`attivo = false`), azione
  `unit_riavvia`, `sudoers` **reso** da `sveglie.json` in `install-timers.sh`,
  handler a lista senza shell, run **non** contato come segno di vita del
  processo riavviato (D6). Zero righe scritte al 18-09, per scelta. Sta anche
  fra le «Decisioni aperte» della mappa concentrica
- **Il Giornale eventi non è multi-emittente** (DB, **non urgente**, ereditata
  il 2026-09-19 dalla chiusura di `work-done/2026/piano-be-fe-osservabilita-pallino-e-superfici.md`,
  §10 pezzo G): `vendite.giornale` è `multi_emittente = false` perché
  `script.vw_giornale_entita` non proietta l'emittente della riga — su «Tutti
  gli emittenti» la lista chiede di sceglierne uno (422), come `Fatture`. Per
  certificarla serve `emittente_soggetto_ruolo_id` nei **quattro rami** della
  vista (le tabelle lo hanno o lo raggiungono) + la colonna a catalogo. Il
  collaudo in-app dell'osservabilità (`work-done/2026/collaudo-in-app-osservabilita-giornale-errori-pallino.md`,
  chiuso il 2026-10-06) lo dichiara al §3.15
- **Builder XML SDI**: payload pronto, ma generazione file FatturaPA non ancora implementata. ⚠️ Sospeso per decisione (Tid, 2026-08-05); raccoglie anche `EsigibilitaIVA`, `DatiContratto` e le righe spezzate dal plafond (`vw_fattura_righe_esposte`, `PARTE_PLAFOND`) — dettagli in `work-done/2026/fatturazione-roadmap.md` §9
- **Persistenza esito SDI**: `vendite.fatture_sdi` riceve già la riga del tentativo da `fn_prepare_sdi_payload`
  (dal 2026-08-04), ma nessuno ne scrive l'esito né il `nome_file`; `vendite.fatture_sdi_eventi` non ha scrittori
- **Pratica di approvazione prezzo su revisione superata** (BE,
  `work-done/2026/refactor-prezzi.md` §4.7, residuo differito dal 2026-06-01): dal
  2026-09-14 (`20260914-14`) riguarda anche i **preventivi** — la rev N+1
  ricopia `stato_approvazione_prezzo` e la pratica 1:1, e una riga `PENDING`
  può trovarsi con la pratica già chiusa sulla rev N. ⚠️ **Dal 2026-09-24 il
  debito morde prima**: un prezzo non autorizzato blocca già l'**emissione**
  (building block `script.fn_check_prezzi_autorizzati`, cinque documenti di
  vendita), non più la sola accettazione — la revisione con quella riga non si
  emette, e resta solo l'annullamento. ✅ **Deciso da Tid lo stesso giorno**
  (§10 di `work-done/2026/brief-db-preventivi-congelamento-pricing.md`,
  `20260924-33…-37`, applicati il 24-09 con test verdi; collaudo a video
  passato il 2026-10-24, `work-done/2026/collaudo-in-app-capability-annidata-e-prezzi-autorizzati.md`):
  una revisione **non si crea** finché un
  prezzo è in attesa, quindi la riga in attesa ricopiata non può più nascere;
  approvato e rifiutato si ricopiano come prima. Resta del BE il ciclo di vita
  della pratica su una rev superata (il suo `meta` nomina la riga della rev N)
  ⚠️ **Dal 2026-10-08 anche sul preventivo annullato** (`work-done/2026/brief-db-righe-e-componenti-debiti-residui.md`
  §4.4, §5): con le righe chiuse fuori bozza l'esito di una pratica su un preventivo annullato con una riga in
  attesa è respinto dal lock (`E_RIGA_DOC_NON_BOZZA`), e la pratica resta `APERTA` in coda. Debito dichiarato da
  Tid il 2026-10-09: si chiude con il resto del ciclo di vita della pratica
- **L'L3 dei componenti non esiste** (DB + BE, ereditata il 2026-10-09 dalla chiusura di
  `work-done/2026/brief-db-righe-e-componenti-debiti-residui.md` §3): nessun verbo mette un componente in attesa
  né gli dà un esito, e non c'è il controllo L2. Dal `20261008-87`/`-88` uno spento in attesa si copia nella
  revisione senza marca: la nuova richiesta alla riaccensione è di quel ciclo. Un brief suo quando si costruisce
- **`user_update` nullable su `dbops.transaction_ids`** (DB, ereditata il 2026-10-09 dalla chiusura di
  `work-done/2026/brief-db-righe-e-componenti-debiti-residui.md` §2 e §4.6): registro tecnico senza audit, lo
  scrivono le funzioni del `tx_id`. È l'unica voce rimasta nel registro del debito di
  `dbops/test-user-update-not-null-v1`: le altre otto (`dbops.fk_index_policy` e sette di `ui`) sono chiuse il
  2026-11-08/09 (giro 7-bis di `work-done/2026/brief-db-revisione-dbops.md`). Da decidere chi scrive la colonna
- **`data_update` nullable e senza default su tabelle che hanno l'audit** (DB, ereditata il 2026-11-13 dalla
  chiusura di `work-done/2026/brief-db-nullvalue-vuoto-cinque-mirror.md` §8, note): `magazzino.causali.data_update` è
  fuori da `linee-guida-sql` §7, e il suo mirror la riempie con `defaultValue: "NOW()"`. Il buco è nel contratto,
  non nel dato: `trgfn_audit_data_user_generic` la scrive sempre, in INSERT e in UPDATE. La stessa forma (nullable,
  quasi sempre senza default), letta dalla doc auto-generata il 2026-11-29, ce l'hanno `config.tipi_soggetto*`,
  `forme_giuridiche*`, `sistema_codici`, `tipi_titolo_iva_tipi_soggetto_dettaglio` e `magazzino.eventi_assets`;
  `config.stradario` e `magazzino.assets` sono nullable ma con `DEFAULT now()`. È un tema di famiglia: Tid ha scelto di deciderlo a parte
  (2026-11-12). Da decidere: `NOT NULL DEFAULT now()` su tutte, col censimento dalla doc auto-generata. Gemella
  della voce qui sopra su `user_update`
- **I lettori applicativi del `tx_id` contano sulla nascita della riga?** (BE/FE, ereditata il 2026-11-29 dalla
  chiusura di `work-done/2026/brief-db-tx-id-segue-ultima-modifica.md` §4.2 e §9). Da `20261128-33` il `tx_id` di
  una riga è la transazione della sua **ultima** scrittura, non più quella della nascita. Richiesta al team BE/FE:
  censisci i lettori del `tx_id` di una tabella operativa che contano su «è la transazione di nascita della riga»
  (un filtro per `tx_id`, il deep-link `?tx_id=` dal registro degli errori al giornale trasversale, una
  correlazione col `request_log`). File noti, l'elenco non è chiuso: `apps/core/services/idempotency_store.py`,
  `apps/vendite/db/vendite_repository.py`, `apps/core/db/dbops_repository.py`,
  `frontend/src/amministrazione/views/ErrorLogListView.vue`, `frontend/src/vendite/views/GiornaleListView.vue`.
  E il ripiego di `IdempotencyStore._resolve_tx_id`: se la `SELECT dbops.fn_get_or_create_session_tx_id()`
  fallisce scrive il `request_id` o un `uuid4()`, cioè un `tx_id` che non è della transazione né del registro;
  proposta: togliere il ripiego e scrivere `tx_id = NULL`, come fa già `mark_failed`. Un lettore che chiede
  qualcosa al DB riporta la richiesta al team DB
- **La documentazione d'uso: decisa dominio per dominio, mai come insieme, e l'assistente AI non la legge**
  (raccolta il 2026-11-23 in una sessione su `scripts/guide_coinvolte.py`; nessun brief d'origine, la decisione
  d'insieme non è mai stata presa). Cosa c'è:
  - **le guide sono «guide operative»** (PROJECT_CONTEXT, § «Struttura Repository»), e alcune scelte sono già
    prese: il registro per l'operatore (R-2 di `work-done/2026/piano-residui-orchestrazione-e-cruscotti-vendite.md`:
    «linguaggio non tecnico, destinatari operatori», dire ciò che dallo schermo non si deduce); guida operativa e
    guida tecnica separate per i processi di fatturazione (Fase D di `work-done/2026/brief-be-fe-processi-fatturazione.md`);
    una guida sola con gli esempi tecnici in coda, nell'«Area tecnica — esempi» (`standard-guide.md`). Le due forme
    convivono senza una regola che dica quando si usa l'una o l'altra;
  - **fatto datato (2026-11-23): 12 guide su 54 dichiarano gli operatori fra i destinatari** (cruscotti, DDT,
    ordini, pagamenti, termini di pagamento, documenti e stampe, IVA di riga, configurazione di dashboard, liste e
    installazione, operazioni che non si ripetono, riclassificazione vie); le altre sono per sviluppatori e analisti,
    fra cui anagrafiche, indirizzi e magazzino. Alcuni documenti rimandano alla «documentazione utente» come a una
    cosa che esiste (`work-done/2026/analisi-pratiche-domini-anello3.md` §3.4);
  - **l'assistente AI è anche per gli operatori** (Tid, 2026-09-11, D5 di
    `work-done/2026/migliorie-generali-BE-FE-da-test-valutazione.md`), ma della documentazione legge solo
    `docs/it/ai/ai-context.md`, iniettato nel prompt (ultimo commit 2026-05-15). `AI_DOCS_PATH` e le impostazioni
    degli embedding stanno in `settings.py` senza un consumatore; `backend/apps/ai_assistant/indexing/` è vuoto;
  - **`ai-context.md` descrive il modello del dominio** (contratti, listini, stati della pratica) ma non è fra le fonti
    di `scripts/guide_coinvolte.py`: uno sviluppo che lo smentisce non viene avvisato.

  Da decidere (Tid): (1) se la documentazione d'uso diventa un obiettivo d'insieme, e in quale delle due forme;
  (2) se e come l'assistente la legge. Strada valutata il 2026-11-23, non decisa: partire dall'oggetto o
  dall'endpoint della schermata o dell'errore e risalire alle guide col nucleo di `guide_coinvolte.py` estratto in
  un building block (regola del 2: lo script e l'endpoint gemello dello strumento AI lo usano insieme). Serve al
  «perché questa schermata fa così», non alle domande a parole («come cambio l'indirizzo di fatturazione?»), che
  vogliono una ricerca sul testo; e regge solo dove la guida per l'operatore c'è. (3) Se `docs/it/ai/` entra fra le
  fonti di `guide_coinvolte.py` [script]

- **L'unità catastale lasciata da un'istanza cancellata** [DB] (debito residuo del giro T7b,
  `work-done/2026/brief-db-revisione-anagrafiche-storia.md` §22.4 e §22.7; spostato qui da D-SP-4 di
  `work-done/2026/brief-db-spegnimento-del-soggetto.md`, Tid 2026-12-01). D-T7b-7 (b) cancella l'unità che nessuna
  istanza nomina più quando l'istanza **cambia** unità o civico; quando l'istanza si **cancella**, la sua unità resta
  senza nessuno che la nomini (nessuna FK vi arriva da altrove, la si raggiunge solo dallo storico). Da decidere: la
  stessa regola di D-T7b-7 (b) anche alla cancellazione, oppure un lettore delle unità senza istanza.

- **L'analisi dei contratti: scadenze, non rinnovati, pricing** [BE/FE] (da
  `work-done/2026/analisi-contratti-v1.md`, archiviato il 2026-12-06 senza essere avviato). L'idea: una vista
  per l'operatore commerciale con i contratti in scadenza per mese, quelli **non rinnovati** e la distribuzione
  delle variazioni di prezzo per categoria del cliente, più l'export. Nulla è costruito. Il documento è scritto
  sul modello di aprile e **non si riprende da lì**: lo stato è cablato come `'ATTIVO'` (oggi si legge dal
  vocabolario, `script.fn_stato_emissione_id` / `fn_stato_cessazione_id`); il «non rinnovato» va cercato sulla
  quadrupla di `ex_contratti_no_overlap` (anche `istanza_utility_id`, non solo BA, utility, ambito), esclusi gli
  annullati, e ignora la cessazione automatica (`fn_cessa_contratti_scaduti`) e la successione
  (`parent_contratto_id`, `fn_chiudi_contratto_per_successione`), che sciolgono la sua decisione 1; il pricing
  sta in `tipo_variazione_globale` / `valore_variazione_globale` e `categoria_cliente_id_snapshot`; l'export e la
  dashboard hanno già i loro building block (`dash_export_helpers`, le viste dashboard di vendite).
  Da decidere (Tid), quando si riprende: l'orizzonte dei «non rinnovati» (solo cessati, o anche in scadenza
  entro N giorni, e dove si configura N); chi vede l'analisi, con quale azione o area.

- **Residui di `work-done/2026/brief-db-immutabilita-parla-per-prima.md`** [DB] (ereditati il 2026-12-08 dalla
  chiusura, §12; verificati aperti lo stesso giorno sul catalogo di dbdev). Nessuno bloccante: ognuno si chiude
  quando un cantiere riapre gli oggetti, non con un giro suo. Il dettaglio dei giri d'origine è nell'archivio
  `work-done/2026/brief-db-immutabilita-parla-per-prima-storia.md`:
  - **il prefisso accorciato su otto tabelle** (§9.3, decisione di Tid del 2026-12-06): `offerte_eccezioni`,
    `prevrighe_comp`, `ordrighe_comp`, `ddtrighe_comp`, `contrighe_comp`, `tfhe`, `listrighe_comp`,
    `stiva_movimenti`. Il prefisso ordina dopo il nome intero, quindi non cambia chi parla sull'immutabilità.
    Prendono il nome intero quando un cantiere riapre i loro trigger (`uom_conversioni` chiuso dal `20261207-47`);
  - **D-IM-7, DELETE_BLOCK resta in `a10`** (§9.3): eccezione dichiarata alla norma della fase
    (`linee-guida-trigger`). Si sposta quando un cantiere riapre l'automazione;
  - **due commenti `--` con un nome di trigger vecchio** (§9.6): in `anagrafiche.trgfn_efba_guard_storia_emittente`
    (`trg_emittenti_fiscali_ba_a05_block_sposta_upd`) e in `vendite.fn_imposta_data_documento_lotto`
    (`trg_fatture_a10_guard_data_numerata_upd`). Si riscrivono quando un lavoro riapre le funzioni;
  - **il `COMMENT` di `vendite.trgfn_doc_fornitura_segue_cliente`** (§10.9) dice ancora «la coppia si cambia solo in
    bozza (lock di testata)»: vero per `istanza_utility_id`, mentre la utility non si cambia mai e la ferma il
    lucchetto. Si corregge al prossimo giro che ricrea la funzione.

**Residui della roadmap fatturazione** (archiviata il 2026-09-12 in
`docs/it/dev/work-done/2026/fatturazione-roadmap.md`, dove sta il *perché* di
ciascuna; qui solo la riga, perché un promemoria di stato lungo marcisce —
lezione della §Nota di metodo di quel file):

- **Esercizio fiscale come entità** (roadmap #3): nessuna entità né colonna di esercizio fiscale in `migrations_v2` e nel backend (`anno_fiscale` zero occorrenze; «esercizio» compare solo come «in esercizio»); l'esercizio è l'anno solare derivato da `fatture.data`. Serve al primo **bilancio**, non al primo ciclo — la numerazione con reset annuale è coperta
- **Vista push** (roadmap #5): `vendite.commesse_push_log` non ha una UI di lista/ultimo run per sorgente; i contatori `created/updated/skipped/errors` esistono nel payload e nessuno li rende — l'operatore riceve un `push_log_id` in un toast; l'API di dettaglio `commesse/push/<id>/` esiste, ma nessuna schermata la apre e non c'è una lista per sorgente
- **Alerting sui dati** (roadmap #6): la vitalità dei **processi** è coperta (sveglia, `dbops.processi`, digest) e dal 19-09 anche il **lotto fermo** (presidio a catalogo → digest e pallino) e la consultazione **a video** (`vendite/giornale`, «Giornale eventi»); manca ancora un **canale d'uscita** (email) per la query generica su `vendite.event_log` per severità/finestra. ⚠️ Non ha più una casa: `analisi-osservabilita-log.md` è **chiusa e archiviata** il 2026-09-19 (`work-done/`), e questa voce è uno dei residui dichiarati nel suo riquadro
- **Preview di fatturazione del contratto** (roadmap #10): non esiste il punto in cui l'operatore veda *«su questa competenza fatturerà queste righe, per X»*; il dato lo produce `fn_list_contratti_da_pushare`. ⚠️ Non è la lista delle righe `/contratti/<id>/righe/lista/` (sorgente `fn_contratto_righe_preview`, ex `/righe-preview/` fino al 2026-10-04), che è la preview di **pricing**
