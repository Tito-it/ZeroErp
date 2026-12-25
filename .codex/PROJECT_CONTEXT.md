# ZeroErp — Contesto di Progetto per Sessioni AI

> Questo file è pensato per essere letto all'inizio di ogni sessione Claude Code,
> su qualsiasi server (DB o backend). Integra AGENTS.md con lo stato corrente del progetto.
>
> In testa restano le righe di revisione degli ultimi quattro giorni; le più vecchie stanno nell'archivio
> [project-context-revisioni-storia.md](../docs/it/dev/work-done/2026/project-context-revisioni-storia.md).
>
> Ultima revisione: 2026-12-25, dopo la pulizia del brief del recupero (il passo 5 passa, senza riscriverlo e con la stessa numerazione, nell'archivio `work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md` §13; nel documento vivo restano le richieste alla sessione DB, la domanda 5 per Tid e la strada A; i «§13.2», «§13.6» delle righe qui sotto si leggono nell'archivio; solo documenti).
> Ultima revisione: 2026-12-25, dopo K-20 del recupero dei numeri (committato su `dev/backend-tid`: la lista dei recuperi fatti lato BE/FE, cioè due rotte `GET /vendite/registri/recuperi-numeri/` ed `export/` con `lista_codice = vendite.recuperi_numeri`, `RecuperoNumeriRepository.list_recuperi` con whitelist e ricerca dichiarate e registrate nei presìdi, e il tab «Recuperi di numeri» di Tool fatturazione, col pulsante «Recupera numeri» che fa scegliere registro e contatore; test backend anche sul database provvisto, spec, lint, guard e `check_i18n_keys` verdi; non provata nel browser: `brief-db-fattura-numerata-non-inviata` §13.6 «Esito di K-20»).
> Ultima revisione: 2026-12-25, dopo K-3, K-15 … K-17 e K-19 (committato su `dev/backend-tid`: la scheda «Legami» della fattura su `GET /vendite/fatture/<id>/legami/`, l'avviso sulla bozza vuota uscita dal lotto, il segno «Superata» sulle stampe, il motivo del rifiuto che resta a video nella mail; K-19: il consumo del plafond rifà riepilogo IVA, totali e rate delle fatture a cui cambia l'IVA, nella stessa transazione, provato sul DB vero; alla sessione DB resta la richiesta di un controllo nella numerazione, il riepilogo contro le righe; K-20 alla riga sopra: `brief-db-fattura-numerata-non-inviata` §13.2 C «Esito» e §13.9).
> Ultima revisione: 2026-12-25, dopo l'analisi di Q-S-6 (revisione dello schema `script`, la catena unica dell'indirizzo: storia riletta, lettori censiti, due controesempi provati sullo scratch in `ROLLBACK`; **niente scritto nel database**; riparte Tid con D-IN-1 … D-IN-4: `brief-db-revisione-script` §5.7).
> Ultima revisione: 2026-12-25, dopo K-12, K-13 e K-14 del recupero dei numeri (committato su `dev/backend-tid`: tre rotte sotto `/vendite/registri/<id>/recupero-numeri/`, la domanda in due letture col perimetro sul registro e il gesto con chiave di idempotenza e `post_permission = recupera_numeri_fatture`; la schermata è il dialog `RecuperoNumeriDialog` aperto dalla riga del contatore nel drawer del registro; test backend, anche sul database provvisto, spec e guard frontend verdi, provata a video da Tid; restano K-20, K-3, K-15 … K-17, la risposta a K-19 e due domande per Tid; tre richieste alla sessione DB, il predicato del registro recuperabile e gli utenti `pgtap_…` rimasti su dbdev, §13.7, e l'annullo del lotto dopo un recupero, che sgancia la fattura col PDF superato, §13.8; estratto il BB `PayloadValidator.interi_positivi`, cinque copie ritirate: `brief-db-fattura-numerata-non-inviata` §13.2 B, «Esito di K-12, K-13, K-14» e «Domande aperte»).
> Ultima revisione: 2026-12-25, dopo il giro BE/FE sui due brief (committato su `dev/backend-tid`: il blocco A di `brief-db-fattura-numerata-non-inviata` §13.2, cioè il file generato degli errori con sei codici e sei ripieghi e diciannove chiavi nei locales, `check_i18n_keys` verde; la richiesta non bloccante di Q-S-2, `PermissionResolver.get_ruolo_applicativo` legge la veste da `script.fn_ruolo_applicativo_di_sessione`, provata con una chiamata vera; restano al team BE/FE i blocchi B e C del recupero, K-12 … K-17, K-20, K-3 e la risposta a K-19, e a Tid Q-S-13).
> Ultima revisione: 2026-12-25, alla chiusura di Q-S-11 (revisione dello schema `script`, righe e kit: `20261224-47 … -54` applicati da Tid, pgTAP verdi, doc autogenerata rigenerata, committato su richiesta di Tid insieme ai documenti di Q-S-13; restano una richiesta non bloccante al BE e due domande a Tid, la riga che cambia kit a parità di quantità e la copia di un kit con un legame chiuso; riparte Tid col via al prossimo giro della fase 5: `brief-db-revisione-script` §5.6 «Chiusura»).
> Ultima revisione: 2026-12-25, dopo la verifica critica di Q-S-11 (`/verifica-db` su `20261224-47 … -54`, righe e kit: nessun difetto nella logica; riscritti al presente i `COMMENT` dei due init in `-52` e `-53`, un caso in più in `vendite/test-righe-e-kit-articolo-e-legame-v1`, 22 casi, corrette le pagine `manual/` dei componenti e dei resi e l'header di `distinta-dei-kit`; prove rifatte sullo scratch, **niente applicato né committato**; riparte Tid con l'apply, e con due domande che non lo fermano: `brief-db-revisione-script` §5.6 «Esito della verifica critica»).
> Ultima revisione: 2026-12-25, a giro di Q-S-11 scritto (revisione dello schema `script`, righe e kit: `20261224-47 … -54` scritti e provati su un clone dello scratch, **non applicati né committati**; il componente si chiede alla distinta solo quando il legame nasce o cambia, il cambio d'articolo rilegge unità e fattore, il guard del reso oltre il consegnato vede ogni ingresso della quantità, niente componenti sotto adesione ed esclusione con `E_DOC_COMPONENTE_RIGA_SENZA_PREZZO`, sede nuova `vendite.fn_tipo_eccezione_porta_prezzo`; pgTAP nuovo `vendite/test-righe-e-kit-articolo-e-legame-v1`; una richiesta non bloccante al BE; riparte Tid con `/verifica-db`, e l'apply; D-5 decaduta senza codice, Tid conferma la I-D6: un kit si vende solo a quantità fissa: `brief-db-revisione-script` §5.6).
> Ultima revisione: 2026-12-25, a Q-S-13 chiusa senza codice (revisione dello schema `script`: il cambio password obbligato resta spento e pronto, perché nessun gesto imposta la password di un altro, né l'invito né il reset; corrette tre guide, due pagine `manual/` e una pagina `backend/` che davano l'accensione all'amministratore o all'invito; soli documenti, da committare; poi Q-S-11: `brief-db-revisione-script` §7).
> Ultima revisione: 2026-12-25, alla chiusura di Q-S-2 (revisione dello schema `script`: `20261224-22 … -42` verificati, applicati da Tid con `ci_apply`, pgTAP verdi, doc autogenerata rigenerata, committato su richiesta di Tid; la veste e l'identità di sessione si leggono dalle sedi `script.fn_ruolo_applicativo_di_sessione` e `script.fn_identita_di_sessione`, in funzioni, viste e policy; resta una richiesta non bloccante al BE; riparte Tid col via al prossimo giro della fase 5: `brief-db-revisione-script` §5.5 «Chiusura»).
> Ultima revisione: 2026-12-25, dopo l'apply della lista dei recuperi (la fattura numerata e non inviata: `20261224-46` e i quattro CSV `ui/lista_*` applicati da Tid, pgTAP verdi dal runner, doc rigenerata, committato su richiesta di Tid insieme alla pulizia del brief, all'archivio e al passo 5; esistono la vista `vendite.vw_recuperi_numeri` e la lista configurabile `vendite.recuperi_numeri`; il lato DB del passo 5 è chiuso, riparte il team BE/FE con K-9 … K-20: `brief-db-fattura-numerata-non-inviata` §13.2 e §13.6 «Esito dell'apply»; `check_i18n_keys` rosso finché mancano le 19 chiavi nei locales).
> Ultima revisione: 2026-12-24, dopo la verifica critica dei due lotti non applicati (`/verifica-db`: `20261224-22 … -42`, la veste e l'identità di sessione dalle loro sedi, e `20261224-46` coi quattro CSV, la lista dei recuperi fatti; nessun difetto nei changeSet; un caso in più in `script/test-sedi-veste-e-identita-di-sessione-v1`, il super admin costruito, 39 casi; il rimando inverso sulla pagina di `script.fn_credenziali`; prove rifatte sullo scratch, niente applicato né committato; riparte Tid: tolti i segnaposto `-43 … -45`, l'apply dei due lotti: `brief-db-revisione-script` §5.5 e `brief-db-fattura-numerata-non-inviata` §13.6, «Esito della verifica critica»).
> Ultima revisione: 2026-12-24, a giro di Q-S-2 scritto (revisione dello schema `script`: D-VS-1 … D-VS-5 accolte da Tid; scritti e provati sullo scratch, non applicati né committati, `20261224-22 … -42`: le sedi `script.fn_ruolo_applicativo_di_sessione` e `script.fn_identita_di_sessione`, le domande `script.fn_sessione_di_altra_veste` e `script.fn_operatore_nel_contesto`, i sette lettori e il generatore dello storico che leggono da lì, le policy che leggevano le due GUC riscritte per schema e lo storico in `90_end`; una veste o un'identità di sessione fuori dominio è `E_SCRIPT_CHIAMATA_NON_VALIDA` per tutti; pgTAP nuovo `script/test-sedi-veste-e-identita-di-sessione-v1` e cinque adeguati; guide, linee guida SQL §10.3 e §10.4 e pagine `manual/` aggiornate; una richiesta non bloccante al BE; riparte Tid con `/verifica-db`, apply e commit: `brief-db-revisione-script` §5.5 «Esito»).
> Ultima revisione: 2026-12-24, a lista dei recuperi scritta (la fattura numerata e non inviata: D-P5-1 accolta da Tid, con lo sviluppo DB subito; scritti e provati sullo scratch, non applicati né committati, `20261224-46` con la vista `vendite.vw_recuperi_numeri` e il seed della lista configurabile `vendite.recuperi_numeri` nei quattro CSV `ui/lista_*`, id 129 e colonne 1299 … 1313; pgTAP della traccia da 16 a 20 casi; pagina `manual/` e guida della fatturazione; al team BE/FE K-20; riparte Tid con `/verifica-db` e l'apply: §13.6 del brief).
> Ultima revisione: 2026-12-24, dopo la scrittura del passo 5 del recupero (la fattura numerata e non inviata: via di Tid; censiti in lettura backend e frontend, nessuno chiama ancora le funzioni nuove e lo SDI non è costruito; scritta nel §13 del brief la richiesta unica al team BE/FE, elenco chiuso K-9 … K-19 con K-3: subito il file generato degli errori (sei codici) e quattro chiavi nei locales, poi la domanda, il gesto, la schermata, il pannello dei legami, la fattura vuota fuori dal lotto, la stampa superata, e la domanda sul ricalcolo dopo la spezzatura delle righe; nessun changeSet; riparte Tid con D-P5-1, la lista dei recuperi fatti).
> Ultima revisione: 2026-12-24, dopo la pulizia del brief del recupero (la fattura numerata e non inviata: prima del passo 5 i giri chiusi sono passati, senza riscriverli e con la stessa numerazione dei paragrafi, nell'archivio `work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md`; nel brief restano chi riparte, il piano a spunta, D-1 e le risposte fiscali, S-7, i contratti e gli elenchi per il team BE/FE, e il §5.1 con ciò che i giri chiusi lasciano dichiarato; i rimandi delle righe qui sotto ai §8 … §12 del brief si leggono nell'archivio; nessun changeSet; si riparte dal passo 5, la richiesta al team BE/FE).
> Ultima revisione: 2026-12-24, dopo la misura di Q-S-2 (revisione dello schema `script`, giro 5-bis col via di Tid: il costo della veste di sessione letta da una sede dentro le policy misurato sullo scratch, i lettori di `app.ruolo_applicativo` e `app.current_identita_id` censiti di nuovo sul catalogo, in sola lettura; la misura non porta un controesempio contro la sede; i due significati della GUC vuota sono due domande e restano, il difetto è il valore fuori dominio, che ha quattro risposte; corretto il §6 di `contratto-guc-app`; nessun changeSet scritto, soli documenti da committare; riparte Tid con D-VS-1 … D-VS-5, il via e il range: `brief-db-revisione-script` §5.5).
> Ultima revisione: 2026-12-24, dopo l'apply del passo 4 del recupero (la fattura numerata e non inviata: `20261224-03 … -12` applicati da Tid su dbdev e sullo scratch, pgTAP verdi dal runner, doc rigenerata, committato su richiesta di Tid; esistono lo stato SDI `IN_INVIO`, i due guard e il lucchetto di colonna su `vendite.fatture_sdi`, `vendite.fn_fattura_inviata_sdi`, `documenti.fn_documento_generato_superato` e `script.fn_motivo_stampa_non_spedibile`; ⚠️ da ora nessuna stampa di fattura si spedisce per mail finché l'invio SDI non scrive `INVIATA`; si riparte dal passo 5, la richiesta al team BE/FE, col via di Tid: `brief-db-fattura-numerata-non-inviata` §12.7 «Esito dell'apply»).
> Ultima revisione: 2026-12-24, alla chiusura del passo 3 di Q-S-1 (revisione dello schema `script`: `20261224-15 … -21` verificati, applicati da Tid con `ci_apply`, pgTAP verdi, doc autogenerata rigenerata, committato su richiesta di Tid; il registro delle regole di scope è ritirato e Q-S-1 è chiusa; riparte Tid col via al prossimo giro della fase 5; §5.4 «Chiusura» di `brief-db-revisione-script.md`).
> Ultima revisione: 2026-12-24, dopo la verifica critica dei due lotti non applicati (`/verifica-db`: `20261224-03 … -12`, la fattura numerata e non inviata, e `20261224-15 … -21`, il ritiro del registro delle regole di scope; nessun difetto nei changeSet; un caso in più in `documenti/test-stampa-non-spedibile-v1`, l'ordine dei motivi nella check dell'allegato; due guide in più fra le verificate del ritiro; prove rifatte sullo scratch, niente applicato né committato; riparte Tid con l'apply dei due lotti: `brief-db-fattura-numerata-non-inviata` §12.7 e `brief-db-revisione-script` §5.4, «Esito della verifica critica»).
> Ultima revisione: 2026-12-24, a passo 4 del recupero scritto (la fattura numerata e non inviata: T-1 … T-4 accolte da Tid; changeSet `20261224-03 … -12`, quattro CSV, due pgTAP nuovi e tre adeguati, guide e pagine `manual/`; nascono lo stato SDI `IN_INVIO`, i due guard su `vendite.fatture_sdi` e il lucchetto su `fattura_id` e `tentativo_num`, i predicati `vendite.fn_fattura_inviata_sdi` e `documenti.fn_documento_generato_superato`, il building block `script.fn_motivo_stampa_non_spedibile` che ferma la mail di una stampa superata o di una fattura non ancora inviata sulle tre strade; provato sullo scratch, **non applicato né committato**; ⚠️ da quando è applicato nessuna stampa di fattura si spedisce finché l'invio SDI non scrive `INVIATA`; riparte Tid con `/verifica-db` e l'apply: `brief-db-fattura-numerata-non-inviata` §12.7).
> Ultima revisione: 2026-12-24, dopo la proposta del passo 4 del recupero (la fattura numerata e non inviata: via di Tid al passo 4; riletti sul catalogo gli oggetti dello SDI e della mail, proposta in chat e nel §12 del brief, lo stato `IN_INVIO`, il guard su `vendite.fatture_sdi` che prende il lucchetto sulla fattura, il motivo che ferma la mail della stampa superata; nessun changeSet scritto; riparte Tid con T-1 … T-4 e il range: `brief-db-fattura-numerata-non-inviata` §12.4).
> Ultima revisione: 2026-12-24, dopo le scelte sul passo 3 di Q-S-1 (revisione dello schema `script`: Tid accoglie D-P3-1 … D-P3-4 come proposte, un giro solo col ritiro di B-12; su sua richiesta i giri chiusi fra il 2026-12-22 e il 2026-12-24 passano dal brief all'archivio `work-done/2026/brief-db-revisione-script-storia.md`, §«Spostato dal documento vivo il 2026-12-24», con la numerazione del documento vivo: chi cerca «§4.4», «§5.2» o «§5.3» di quel brief li trova lì; niente scritto, soli documenti da committare; riparte Tid col via e il range).
> Ultima revisione: 2026-12-24, dopo la scrittura del passo 3 di Q-S-1 (revisione dello schema `script`: `20261224-15 … -21` scritti e provati sullo scratch, **non applicati e non committati**; ritirano `via_sr`, `fn_check_ba_visible_for_emittenti` di B-12, le tre funzioni del registro, `config.scope_policy` e `config.identita_scope_bindings` con le ombre e il trigger sul padre `identita_digitali`; prova con `ci_apply` simulato e ritorno, 113 presidi senza rossi nuovi; pgTAP, pagine `manual/` e guide nello stesso giro; dal registro dei residui esce la voce dei COMMENT «rev» degli adattatori; riparte Tid: `/verifica-db`, apply con `ci_apply`, suite, doc autogenerata, commit; §5.4 «Esito» di `brief-db-revisione-script.md`).
> Ultima revisione: 2026-12-24, alla ripresa del passo 3 di Q-S-1 (revisione dello schema `script`: il ritiro di `via_sr`, delle tre funzioni del registro, delle due tabelle `config.scope_policy` e `config.identita_scope_bindings` con le ombre, e di `fn_check_ba_visible_for_emittenti` di B-12, censito e analizzato in sola lettura, §5.4 del brief; niente scritto; il ritiro delle tabelle sta in `80_data` perché il seed le pretende, e il trigger sul padre `identita_digitali` va tolto a parte; riparte Tid con D-P3-1 … D-P3-4, il via e il range).
> Ultima revisione: 2026-12-24, dopo l'apply del passo 3 del recupero (la fattura numerata e non inviata: `20261223-87 … -99` applicati da Tid, pgTAP verdi dal runner come applicazione — le porte del recupero sono chiuse all'app —, doc rigenerata, committato su richiesta di Tid; esiste il verbo `vendite.fn_recupera_numeri_fatture`, senza ancora un endpoint; al team BE/FE K-9; si riparte dal passo 4, con proposta in chat e il via di Tid: `brief-db-fattura-numerata-non-inviata` §11.6 «Esito dell'apply»).
> Ultima revisione: 2026-12-24, a giro del presidio chiuso (la risalita dei motivi: `20261224-01` e `-02` applicati da Tid, pgTAP verdi, doc rigenerata, committato su richiesta di Tid; una sorgente di motivi è una `fn_check_*`, un building block `fn_motivo_*` o una funzione con `motivi jsonb` in uscita; il recupero riparte dal via di Tid al passo 4: `brief-db-fattura-numerata-non-inviata` §11.7).
> Ultima revisione: 2026-12-24, dopo D-RC-1 (`20261224-01` applicato da Tid coi test verdi; D-RC-1 accolta: è una sorgente di motivi anche il building block `fn_motivo_*`, e `E_FATTURE_LEGAMI_FERMANO` diventa un motivo di sei check e un codice del primo motivo di cinque verbi; `20261224-02` scritto e provato sullo scratch, non applicato, niente committato; riparte Tid con l'apply: `brief-db-fattura-numerata-non-inviata` §11.7).
> Ultima revisione: 2026-12-24, dopo la correzione del presidio rosso del passo 3 del recupero (dopo l'apply `dbops/test-punti-canale-campo-v1` era rosso al test 2: il verbo solleva il primo motivo di una domanda che non si chiama `fn_check_*`; strada scelta da Tid, la risalita `dbops.vw_funzioni_check_codici` riconosce una sorgente di motivi anche dal contratto, la colonna `motivi jsonb` in uscita; `20261224-01` scritto e provato sullo scratch con due casi costruiti in più e la mutazione, **non applicato né committato**; riparte Tid con l'apply e con D-RC-1: `brief-db-fattura-numerata-non-inviata` §11.7).
> Ultima revisione: 2026-12-24, dopo la verifica critica del passo 3 del recupero (`20261223-87 … -99` riprovati sullo scratch, niente applicato né committato; corretto in `-96` l'evento `SUPERATO`, che una stampa già superata prendeva una seconda volta col numero sbagliato, con la sua asserzione nel pgTAP; allineate la pagina degli eventi della stampa e la guida della fatturazione; riparte Tid con l'apply: `brief-db-fattura-numerata-non-inviata` §11.6 «Verifica critica»).
> Ultima revisione: 2026-12-24, dopo la scrittura del passo 3 del recupero (la fattura numerata e non inviata: il verbo `vendite.fn_recupera_numeri_fatture`, la porta e i tre guard, i due nuclei `fn_svuota_fatture_by_ids` e `fn_lotto_riapri_in_bozza`, la testata vuota che esce dal lotto; `20261223-87 … -99` scritti e provati sullo scratch, **non applicati e non committati**; tre asserzioni del pgTAP nuovo, le porte chiuse all'applicazione, si leggono solo nella corsa col runner; riparte Tid con verifica e apply: `brief-db-fattura-numerata-non-inviata` §11.6).
> Ultima revisione: 2026-12-25 (verifica di sicurezza BE/FE in sola lettura, contro le guide: un rilievo critico corretto, il motore dei template dei documenti ora gira in sandbox, `render_service.py` coi test 29-31; gli altri rilievi, uno alto e nove medi, nel brief nuovo `brief-be-fe-db-verifica-sicurezza-2026-12`; decisioni prese, i medi scritti, provati, rivisti con `/verifica` e committati lo stesso giorno su richiesta di Tid, coi manuali API allineati; riparte la sessione DB col §6).
> Ultima revisione: 2026-12-23, dopo il giro BE/FE sulle richieste di `brief-db-revisione-script` §7 e sui messaggi di `brief-db-fattura-numerata-non-inviata` (non committato: il passo 2 di Q-S-1 col BE su `script.fn_scope_ef_via` e i due modelli del registro tolti, `fn_livello_arriva_al_minimo`, `area_configurata` sulla sede della catena d'area, policy d'errore rigenerate con sedici ripieghi, tredici chiavi i18n e il guard che vede `avviso_key`, le cifre in aumento nel drawer del registro, `purge_componenti_riga` ritirato; torna a Tid Q-S-13; il DB può partire col passo 3 di Q-S-1, col via di Tid). Il 2026-12-24, non committato: la metà BE di B-12 (il filtro sui billing account resta e passa a `script.fn_scope_ef_perimetro`; al DB il ritiro di `fn_check_ba_visible_for_emittenti`) e il brief nuovo `brief-db-progressivo-numerico-sui-documenti` (aperto, non iniziato; decisioni prese da Tid il 2026-12-24, riparte la sessione DB).
> Ultima revisione: 2026-12-23, dopo l'apply del passo 1 di Q-S-1 (revisione dello schema `script`: `20261223-77 … -86` applicati da Tid, pgTAP verdi col runner, doc rigenerata, committato su richiesta di Tid; `script.fn_scope_ef_via` è la sola sede della domanda di perimetro su una chiave, restano `via_sr` e `via_efba`; ora tocca al team BE il passo 2, richiesta al §7 di `brief-db-revisione-script.md`; il passo 3 del DB riparte dopo, col via di Tid).
> Ultima revisione: 2026-12-23, dopo l'apply del passo 2 del recupero (la fattura numerata e non inviata: `20261223-72 … -75` applicati da Tid, pgTAP verdi, doc rigenerata, committato; esistono il permesso `recupera_numeri_fatture`, la traccia `vendite.recuperi_numeri` e il vincolo «una fattura in un lotto solo»; si riparte dal verbo, con proposta in chat e range da Tid).
> Ultima revisione: 2026-12-23, dopo la verifica critica dei due giri non applicati (il passo 2 del recupero, `20261223-72 … -75`, e il passo 1 di Q-S-1, `-77 … -86`: riprovati sullo scratch, niente applicato né committato; corretti il motivo dell'unicità di coppia del ponte in `-73`, che nessun `ON CONFLICT` nomina, e il test 16 del pgTAP del BB, che ora vede le `BEGIN ATOMIC`; per Tid V-P2-1, facoltativa; riparte Tid con l'apply dei due giri: `brief-db-fattura-numerata-non-inviata` §10.1, `brief-db-revisione-script` §5.3 «Verifica critica del passo 1»).
> Ultima revisione: 2026-12-23, dopo la scrittura del passo 1 di Q-S-1 (revisione dello schema `script`: `script.fn_scope_ef_via(utente, modo, valore)` al posto di undici adattatori `fn_scope_ef_whitelist_via_*` e della composizione scritta sul posto; `20261223-77 … -86` scritti e provati sullo scratch, col pgTAP del BB e i due presidi estesi e visti rossi sotto mutazione; 58 funzioni ricreate senza cambio di regole, 26 involucri `COALESCE` tolti; restano `via_sr`, per il backend, e `via_efba`; non applicati né committati: riparte Tid con `/verifica-db`, apply, suite e doc autogenerata, poi la richiesta al BE; §5.3 «Esito del passo 1» del brief).
> Ultima revisione: 2026-12-23, dopo la scrittura del passo 2 del recupero (la fattura numerata e non inviata: la domanda `20261223-64 … -71` committata; scritti e provati sullo scratch `-72 … -75`, il permesso `recupera_numeri_fatture`, la traccia `vendite.recuperi_numeri` in sola aggiunta e senza scadenza, l'unicità «una fattura in un lotto solo»; non applicati: riparte Tid con verifica e apply, poi il verbo).
> Ultima revisione: 2026-12-23, alla ripresa di Q-S-1 (revisione dello schema `script`: il BB del perimetro al posto degli adattatori `via_*`, censito di nuovo e analizzato in sola lettura, §5.3 del brief; niente scritto; gli adattatori da sostituire sono 12 e non 13, due presidi vanno estesi col BB, piano in tre passi DB, BE, DB; riparte Tid con D-PE-1 … D-PE-5, il via e il range).
> Ultima revisione: 2026-12-23, dopo l'apply (revisione dello schema `script`, Q-S-18: `20261223-76` applicato da Tid, pgTAP verdi col runner, doc rigenerata; il brief `brief-db-revisione-script.md` è allineato, §0 e §5.2 «Dopo l'apply»; committato su richiesta di Tid, giro chiuso. Si riparte, col via di Tid, da Q-S-1, primo passo del DB).
> Ultima revisione: 2026-12-23, dopo l'apply della domanda di recupero (la fattura numerata e non inviata: `20261223-64 … -71` applicati da Tid, pgTAP verdi, doc rigenerata, non committato; P-4 accolta, P-5 decisa, una fattura non sta in più lotti; baseline B-7 allineata per la riga del giro; proposta del passo 2 nel §10 del brief, permesso, traccia e vincolo del ponte: riparte Tid con l'ok e il range).
> Ultima revisione: 2026-12-23, dopo la verifica critica dei due giri non applicati (la domanda di recupero, `20261223-64` … `-71`, e le funzioni trigger DEFINER, `20261223-76`: riprovati sullo scratch, niente applicato né committato; corretti il conteggio del motivo del fondo in `-67`, due frasi del catalogo errori che davano per fermata la fattura annullata, il pgTAP della domanda col caso della fattura in due lotti, 38 casi, e un punto delle linee guida dei trigger finito in mezzo a un altro; per Tid la mail simulata nell'avviso del PDF, con P-4; da `20261223-77` in poi i numeri sono liberi, Tid; riparte Tid con l'apply: `brief-db-fattura-numerata-non-inviata` §8.6, `brief-db-revisione-script` §5.2)
> Ultima revisione: 2026-12-23, dopo la scrittura della domanda di recupero (la fattura numerata e non inviata: P-1 e P-2 accolte; scritti e provati sullo scratch gli otto changeSet `20261223-64 … -71` della domanda «che cosa si può recuperare», nove codici `E_RECUPERO_*`, il pgTAP `vendite/test-recupero-fatture-domanda-v1`; non applicati né committati: tocca a Tid, poi tabella della traccia e verbo; brief-db-fattura-numerata-non-inviata §8.4, §8.5, §9)
> Ultima revisione: 2026-12-23, alla ripresa (la fattura numerata e non inviata: ripreso il brief, presentata la proposta del primo passo della procedura, la domanda «che cosa si può recuperare»; un fatto di struttura nuovo, un lotto numera su più registri e serie, P-1, e la mappa dei legami più severa di D-6 e D-11 su riporto e fondo dato, P-2; nessun changeSet scritto, riparte Tid con le risposte e il range: §8 del brief).
> Ultima revisione: 2026-12-23, alla ripresa, dopo (revisione dello schema `script`: Q-S-18, D-TF-1 e D-TF-2 accolte da Tid, range `20261223-76` … `-81`; le funzioni trigger DEFINER le monta solo il proprietario, per specie: scritti e provati sullo scratch, rollback e mutazioni comprese, il forward `20261223-76`, il loop dei grant, il provisioning e il pgTAP `dbops/test-trigger-definer-non-montabili-v1`, con linee guida SQL §11.8; la metà su `fn_log_error_only` è ritirata; non applicato né committato, riparte Tid con `/verifica-db` e poi l'apply con `ci_apply`: `brief-db-revisione-script` §5.2 «Esito»).
> Ultima revisione: 2026-12-23, alla ripresa (revisione dello schema `script`: Q-S-18, le trigger function DEFINER tolte all'applicazione, censita di nuovo e analizzata in sola lettura, §5.2 del brief; niente scritto; la metà su `fn_log_error_only` revoca l'eccezione di linee guida SQL §11.8 e si propone di ritirarla; riparte Tid con D-TF-1, D-TF-2 e il range).
> Ultima revisione: 2026-12-23, a giro applicato (revisione dello schema `script`, le righe del §3.3 senza giro: `20261223-41` … `-60` applicati da Tid su dbdev, pgTAP verdi col runner, doc rigenerata, committato; giro chiuso. Si riparte dal resto della riga 5, prima voce libera Q-S-18, col via di Tid: `brief-db-revisione-script`, testata «Da dove si riparte». Il BE ha la richiesta del nome nuovo `fn_livello_arriva_al_minimo`, §7)
> Ultima revisione: 2026-12-23, a fine giornata (la fattura numerata e non inviata: `20261223-61` … `-63` applicati da Tid, pgTAP verdi, doc rigenerata, committato; chiusi il primo pezzo e il motivo generico dei legami; si riparte dal resto della procedura di recupero, dal `20261223-64`, con la proposta in chat prima di ogni changeSet; `check_i18n_keys` rosso finché il team BE/FE non aggiunge le due chiavi di K-4).
> Ultima revisione: 2026-12-23, notte fonda, dopo la verifica (verifica critica dei due giri non applicati: revisione dello schema `script`, `20261223-41` … `-57`, e il motivo generico dei legami della fattura, `-61` e `-62`; riprovati sullo scratch, corpi di rollback e attributi confrontati col vivo; corretti due COMMENT rimasti sul nome ritirato con `20261223-58` e `-59`, il COMMENT, i commenti del corpo (`20261223-63`) e la pagina di `vendite.fn_cleanup_fatture_by_ids` col terzo motivo, il COMMENT dei due guard della data di consegna dentro `-56` e `-57`; le cose da decidere viste da Tid, tutte ok, e il caso delle due vesti spente costruito nel test di A2-9, con `20261223-60` che dà `data_insert` alla fixture delle vesti; niente applicato né committato, riparte Tid con l'apply: `brief-db-revisione-script` §4.4 «Esito della verifica critica», `brief-db-fattura-numerata-non-inviata` in testa)
> Ultima revisione: 2026-12-23, notte fonda, dopo (revisione dello schema `script`, le righe del §3.3 senza giro: D-SP-1 … D-SP-4 accolte da Tid, range `20261223-41` … `-60`; scritti e provati sullo scratch, rollback e mutazione comprese, i changeSet `20261223-41` … `-57`: la sede della catena d'area `fn_get_permessi_effettivi_aree`, `fn_area_consente_azione` rinominata `fn_livello_arriva_al_minimo` e letta anche dai due guard, l'ordine delle vesti per la risorsa umana, `fn_get_stato_testata_documento` dal catalogo e il BB `fn_doc_etichetta`; tre pgTAP nuovi e quattro ritoccati, pagine `manual/` e guida dei permessi; non applicato; riparte Tid con `/verifica-db` e poi l'apply, e il BE ha la richiesta del nome nuovo: `brief-db-revisione-script` §4.4 «Esito» e §7)
> Ultima revisione: 2026-12-23, notte fonda (la fattura numerata e non inviata: primo passo della procedura, il motivo generico dei legami che fermano, `E_FATTURE_LEGAMI_FERMANO`, `20261223-61` e `-62` con le righe nei CSV degli errori e cinque casi pgTAP, scritto e provato sullo scratch, non applicato; al team BE/FE K-4, due chiavi nei locales; riparte Tid con l'apply).
> Ultima revisione: 2026-12-23, a tarda sera, dopo (la fattura numerata e non inviata: primo pezzo chiuso, scritte le tre pagine `manual/` dei legami, aggiornata `guide/fatturazione.md` col paragrafo su che cosa ferma un'uscita dal lotto, scritta la richiesta al team BE/FE, §7 del brief, K-1 … K-3; non committato; riparte Tid col range nuovo e il via alla procedura).
> Ultima revisione: 2026-12-23, a tarda sera (la fattura numerata e non inviata: `20261223-35` … `-40` applicati da Tid, pgTAP verdi, doc rigenerata, committato; decisa la strada B, un motivo solo e generico per gli altri legami che fermano, primo passo della procedura; riparte la sessione DB, serve un range nuovo).
> Ultima revisione: 2026-12-23, in serata, dopo la verifica (la fattura numerata e non inviata: `20261223-35` … `-40` verificati e riprovati sullo scratch; la check dei legami legge `ferma_pulizia` per tutti e due i motivi, due test in più nel pgTAP dei legami; niente applicato né committato, riparte Tid con l'apply).
> Ultima revisione: 2026-12-23, in serata, dopo (revisione dello schema `script`: il giro dopo della fase 5, le righe del §3.3 senza giro, A1-11, A1-12, A2-9, C1-B4 con D-25 e G-30, censito e analizzato in sola lettura, §4.4 del brief; niente scritto, riparte Tid con D-SP-1 … D-SP-4 e il range).
> Ultima revisione: 2026-12-23, in serata (la fattura numerata e non inviata, primo pezzo: `-31` … `-34` applicati e verdi; scritto e provato sullo scratch il ritiro dei due controlli su rettifiche e plafond, `20261223-35` … `-40`, i motivi li dà `script.fn_check_fatture_legami_fermano_pulizia`; riparte Tid con l'apply).
> Ultima revisione: 2026-12-23, più tardi (la fattura numerata e non inviata, primo pezzo: tabella dei tipi di legame, seed, porta, `vendite.fn_fatture_legami` e pgTAP, `20261223-31` … `-34`, provati sullo scratch e non applicati; riparte Tid con l'apply e la conferma del valore `CONTROPARTE`).
> Ultima revisione: 2026-12-23, dopo l'apply (revisione dello schema `script`: il giro delle sedi uniche di sorgenti e anagrafiche, `20261223-01` … `-19`, è applicato da Tid su dbdev, pgTAP verdi col runner, doc rigenerata, scheletri `-20` … `-30` tolti, committato: giro chiuso, §4.4 del brief; riparte Tid col via al giro dopo).
> Ultima revisione: 2026-12-23, notte, dopo la verifica (revisione dello schema `script`: il giro delle sedi uniche, `20261223-01` … `-19`, verificato: prova e rollback confermate sullo scratch, niente applicato né committato; V-1 decisa da Tid, strada (b): il `-05` giudica la FK della colonna che il catalogo dichiara, perché `config.sorgenti` la scrive anche l'applicazione dal pannello, §4.4 del brief; riparte Tid con l'apply).
> Ultima revisione: 2026-12-23, notte (revisione dello schema `script`: il giro delle sedi uniche di sorgenti e anagrafiche, Q-S-5, Q-S-8, EH-2, Q-S-10, F-13, F-19, è scritto e provato sullo scratch, rollback compresa: `20261223-01` … `-19`, sette pgTAP, pagine e guide; niente è applicato né committato, riparte Tid con `/verifica-db` in una sessione nuova, §4.4 del brief).
> Ultima revisione: 2026-12-23, più tardi (revisione dello schema `script`: C2-10 coi due residui, `20261222-28` … `-36`, applicato, pgTAP verdi col runner, doc rigenerata, committato).
> Ultima revisione: 2026-12-23, notte, dopo (la fattura numerata e non inviata: primo pezzo partito, `20261223-31` la tabella `vendite.tipi_legami_fattura` e `-32` il seed di 40 tipi, scritti e provati sullo scratch, non applicati; Tid rilegge la mappa, poi porta, funzione, pgTAP).
> Ultima revisione: 2026-12-23, notte (la fattura numerata e non inviata: D-12 riscritta, i legami della fattura stanno a parte dalla lineage generale, mappa completa con «come si disfa» e coi pezzi; forma confermata: vocabolario dei tipi come tabella di configurazione, funzione e presidio; riparte Tid col via al primo pezzo).
> Ultima revisione: 2026-12-23, sera, in ultimo (la fattura numerata e non inviata: risposte fiscali decise da Tid, il programma non cambia mai la data da solo, la sceglie l'operatore dentro l'intervallo proposto, fuori termine si avvisa; resta la conferma del commercialista, che non ferma il giro).
> Ultima revisione: 2026-12-23, sera, dopo (la fattura numerata e non inviata: C-1 … C-3 decise, la fattura liberata non si cancella, la testata resta e si riusa, torna in bozza col lotto, la traccia ha una tabella sua; nessuna decisione aperta, riparte Tid col via al primo pezzo).
> Ultima revisione: 2026-12-23, sera (la fattura numerata e non inviata: censimento fatto, esito nel §4.3 del brief; tre punti per Tid, C-1 la fattura col PDF non si cancella, C-2 i fondi di una DEFINITIVA non si resettano, C-3 la traccia sul lotto scade a 750 giorni).
> Ultima revisione: 2026-12-23, dopo ancora (la fattura numerata e non inviata: S-3 e S-8 decise, si cancellano tutti i movimenti di plafond e si avvisa, la procedura ha un permesso suo; nessuna decisione aperta, riparte Tid col via al censimento).
> Ultima revisione: 2026-12-23, dopo (la fattura numerata e non inviata: S-4, S-6 e S-7 decise, il PDF resta e si marca superato, stato SDI «in invio», la strada A è il secondo giro; restano a Tid S-3 e S-8).
> Ultima revisione: 2026-12-23 (revisione dello schema `script`: C2-10 coi due residui, `20261222-28` … `-36`, verificato; un test in più sulla riga del motivo del giorno chiuso; riparte Tid con l'apply).
> Ultima revisione: 2026-12-22, notte, dopo ancora (la fattura numerata e non inviata: S-1, S-2 e S-5 decise, il lotto liberato torna in bozza e si rigenera, «liberabile» si decide sul numero; D-6 e D-8 riscritte; restano a Tid S-3, S-4, S-6 … S-8).
> Ultima revisione: 2026-12-22, notte, in ultimo (la fattura numerata e non inviata: seconda analisi critica, otto punti S-1 … S-8 nel §6 del brief, tre su decisioni già prese; riparte Tid).
> Ultima revisione: 2026-12-22, notte, ultima (revisione dello schema `script`: C2-10 coi due residui, `20261222-28` … `-36`, scritto e provato sullo scratch; riparte la verifica critica, poi l'apply).
> Ultima revisione: 2026-12-22, notte, più tardi ancora (revisione dello schema `script`: il giro delle check committato; C2-10, i motivi delegati coi due residui, analizzato; riparte Tid col via, il range e D-C10-1 … 3).
> Ultima revisione: 2026-12-22, notte, ancora dopo (la fattura numerata e non inviata: analisi critica del brief e decisioni D-1 … D-9 di Tid, «inviata» = tentativo SDI partito, la mail della fattura solo dopo lo SDI, lotti interi, una porta sola per numero e contatore; riparte la sessione DB col censimento).
> Ultima revisione: 2026-12-22, notte, più tardi (mail del documento stampato: chiusi due residui, le ventisette pagine `manual/` delle funzioni nuove del giro e le quattro copie a mano della fixture della stampa nei pgTAP; ne restano quattro nel registro).
> Ultima revisione: 2026-12-22, notte, dopo (mail del documento stampato: chiusa e archiviata anche l'analisi madre, `work-done/2026/analisi-email-documenti-stampati.md`; la voce esce dai cantieri aperti, i residui restano al registro).
> Ultima revisione: 2026-12-22, notte (mail del documento stampato: pgTAP verdi, collaudo a video e suite intera fatti; il brief DB è chiuso e archiviato in `work-done/2026/brief-db-email-documenti-stampati.md`, i suoi residui al registro; l'analisi madre la chiude Tid).
> Ultima revisione: 2026-12-22 (mail del documento stampato: la colonna «Allegati» della lista delle mail, le due righe di seed scritte, provate sullo scratch e applicate su dbdev; la guida `gestione-mail` la dice).
> Ultima revisione: 2026-12-22, sera (revisione dello schema `script`: il super admin su un oggetto la cui area non è a catalogo ha BLOCCATO come tutti, `20261221-43` scritto, provato sullo scratch, verificato, applicato, pgTAP verde col runner, doc rigenerata, committato).
> Ultima revisione: 2026-12-22, notte (contatori dei registri: brief chiuso e archiviato, il giro `20261222-01` … `-05` applicato su dbdev e scratch coi pgTAP verdi e committato, con `20261222-06` (la firma del motore torna ai suoi `%TYPE`, corpo identico) applicato su dbdev, test verdi; aperto, non iniziato, il brief della fattura numerata e non inviata; due residui nel registro).
> Ultima revisione: 2026-12-22, sera (`brief-db-contatori-non-arretrano` rivisto dopo l'analisi critica: cinque scritture invece di tre, DELETE_BLOCK e LOCK_COLUMNS al posto del guard a mano, seme estratto; Q-1 … Q-6 per Tid; la correzione della fattura numerata e non inviata si apre a parte).
> Ultima revisione: 2026-12-22 (revisione dello schema `script`: le cifre in aumento, `20261221-40` … `-42`, applicate, pgTAP verdi, doc rigenerata, committate).
> Ultima revisione: 2026-12-21, notte (aperto, non iniziato, `brief-db-contatori-non-arretrano`: la tabella dei contatori dei registri si lascia abbassare e cancellare; quattro decisioni per Tid).
> Ultima revisione: 2026-12-21, sera (le righe di revisione dal 2026-12-12 al 2026-12-17 passano all'archivio `work-done/2026/project-context-revisioni-storia.md`).
> Ultima revisione: 2026-12-21, sera (verifica dei cantieri e del registro dei residui: tolte le voci del listino chiuso dalle date e del secondo fattore D-M5, archiviati il 2026-12-18; dall'indice escono la distinta del fondo fattura fuori lotto, chiusa da S-B8 di `pagamenti`, `SGT-0000121` e `simplejwt`, già usciti dal registro; il prefisso accorciato resta su tre tabelle).
> Ultima revisione: 2026-12-21 (revisione dello schema `script`: D-21 con D-1, D-7 e Q-S-14, i guard dei componenti dei kit, `20261221-35` … `-39`, committati; poi il numero del documento che finisce le cifre si ferma e le cifre di un registro usato si aumentano, `20261221-40` … `-42`, scritti e provati sullo scratch, da applicare).
> Ultima revisione: 2026-12-21 (revisione dello schema `script`: D-3 e il ritiro dei morti, `20261221-28` … `-33`, scritti e provati sullo scratch; riparte Tid con l'apply).
> Ultima revisione: 2026-12-21 (reseller: brief chiuso e archiviato, collaudo a video e suite verdi; il bollino «multi-emittente» della lista applicato, test verdi, doc rigenerata; aperto, non iniziato, il brief di fornitore, venditore e distributore per azienda).
> Ultima revisione: 2026-12-21 (reseller: la lista dei soggetti mostra chi non ha la natura, §6.6.12, fatta, provata e committata; poi l'archiviazione).
> Ultima revisione: 2026-12-21 (mail del documento stampato: le righe delle liste 6 e 90 applicate, la metà BE della lista 90 fatta; la mail proposta dopo l'emissione, D-41, e il drawer della mail corretto sui documenti emessi; da committare e da collaudare a video).
> Ultima revisione: 2026-12-21 (reseller: nessun ruolo su un soggetto senza natura, D-R-36 … D-R-39; il giro DB `20261221-25` … `-27` coi CSV applicato, pgTAP verdi, committato; riparte il BE/FE con la lista dei soggetti).
> Ultima revisione: 2026-12-21 (revisione dello schema `script`: la metà BE/FE del giro 1b e le chiavi di D-3 committate, `07e77d46b`, col ritiro della scorciatoia del super admin; dopo il merge riparte la sessione DB).
> Ultima revisione: 2026-12-21 (revisione dello schema `script`: il giro 1b, `20261221-01` … `-21`, applicato, pgTAP verdi col runner; ripartono il team BE/FE con la richiesta del §7 e la sessione DB con la fase 5).
> Ultima revisione: 2026-12-21 (incassi: il brief riletto sul catalogo, il cantiere è costruito e resta il collaudo a video; archiviato il piano della ricerca rate; chiusa la scala dell'importo).
> Ultima revisione: 2026-12-21 (mail del documento stampato: secondo giro BE/FE fatto e committato, `131413f70`, la data dell'offerta, la data nella mail e l'ambito scelto nel drawer; riparte la sessione DB con le righe delle liste 6 e 90).
> Ultima revisione: 2026-12-20, notte (mail del documento stampato: le due richieste del BE/FE al DB analizzate, D-34 … D-39 proposte; riparte Tid).
> Ultima revisione: 2026-12-20, notte (reseller: la metà BE/FE di D-R-32 fatta e provata, §6.6.9, da committare; resta l'archiviazione).
> Ultima revisione: 2026-12-20, notte (reseller: il giro DB di §6.6.8, `20261219-66` … `-71`, applicato e committato; riparte il BE/FE).
> Ultima revisione: 2026-12-20 (revisione dello schema `script`: analisi critica del piano dei giri, brief corretto; tutte le decisioni Q-S-1 … Q-S-22 prese, riparte Tid col via al giro 1a).
> Ultima revisione: 2026-12-20 (revisione dello schema `script`: aperto il brief col censimento delle nove aree; tolte le righe di due brief già archiviati il 2026-12-10, righe del documento e test di ruolo delle policy).
> Ultima revisione: 2026-12-20, sera (reseller: il BE/FE fa il punto 4 di §6.5, lista, nascita, dettaglio e ritiro, `RE` nella ricerca universale, §6.6.6; committato; resta al DB `entita_tabella` per `RE`; D-R-32, un privato non è reseller, §6.6.7, richiesta al DB).
> Ultima revisione: 2026-12-20 (reseller: la richiesta del BE di §6.6.2, la vista, la lista, il modello di permesso e la `reason_key`, `20261219-24` e `-25` coi CSV: applicata, pgTAP verdi, doc rigenerata, committata; riparte il team BE/FE col punto 4, dopo la PR).
> Ultima revisione: 2026-12-20 (mail del documento stampato: seconda verifica critica del brief DB; D-15 … D-32 accolte, riparte Tid col via allo sviluppo).
> Ultima revisione: 2026-12-19, notte, dopo il commit (reseller: il giro 2 è applicato da Tid, pgTAP verdi, verifica fatta, doc rigenerata, committato; riparte il team BE/FE col §6.5).
> Ultima revisione: 2026-12-19, notte (reseller: giro 2, il censimento prima del giro è fatto; un reseller per azienda, D-R-24 … D-R-28 decise, range occupato).
> Ultima revisione: 2026-12-19 (canone: due pezzi nello stesso mese; la chiave del contratto passa al giorno, `segment_key` a 256, il test BE allineato; il brief è chiuso e archiviato in `work-done/2026/brief-db-canone-due-pezzi-nello-stesso-mese.md`).
> Ultima revisione: 2026-12-19 (reseller: il giro 1 è applicato, verde e committato; decise D-R-10 … D-R-16, il collegamento ruolo–azienda del giro 2).
> Ultima revisione: 2026-12-18 (il giro DB del reseller è scritto e provato sullo scratch, da applicare; prima, lo stesso giorno: il privato non ammette titoli IVA, brief chiuso e archiviato in `work-done/2026/brief-db-titoli-iva-privato-senza-104.md`).
> Ultima revisione: 2026-12-18 (listino: il brief della versione chiusa dalle date è chiuso e archiviato da Tid; il giro a video passa al §8 del collaudo dei listini, il limite del §17.8 a un brief nuovo, `brief-db-canone-due-pezzi-nello-stesso-mese`).
> Ultima revisione: 2026-12-18 (listino: R-G2-2-BE, il builder dell'offerta in forma 4 e le chiavi della colonna «Prezzi bloccati», fatta; riparte Tid col giro a video).
> Ultima revisione: 2026-12-18 (secondo fattore per chi entra per un'azienda, D-M5: R-BE-6 chiusa senza codice; il brief è chiuso e archiviato in `work-done/2026/brief-db-secondo-fattore-vesti-aziendali.md`, il collaudo a video passa nel copione dell'area clienti, §4-bis).
> Ultima revisione: 2026-12-18 (revisione di `pagamenti` archiviata da Tid; resta aperto solo il collaudo a video, nel suo copione).
> Ultima revisione: 2026-12-18 (secondo fattore per chi entra per un'azienda, D-M5: misurato il costo; D-SF-8, la lista «Altri accessi» calcolata prima delle colonne, applicata; ripartono Tid col collaudo a video e il BE/FE con R-BE-6).
> Ultima revisione: 2026-12-18 (revisione di `pagamenti`: R-CH-1 … 3 fatte dal BE/FE, riviste e committate; riparte Tid col collaudo a video).
> Ultima revisione: 2026-12-18 (listino: la frase nell'offerta stampata, forma 4, applicata con le copie; riparte il BE col builder dell'offerta in forma 4).
> Ultima revisione: 2026-12-18 (listino: R-G2-1, la colonna «Prezzi bloccati» nelle liste, scritta e provata; la frase nell'offerta stampata aspetta D-11 e D-12 di Tid).

## Identità del Progetto

- Nome: ZeroErp
- Tipo: ERP open-source (AGPL v3, doppia licenza con licenza commerciale), progetto serio orientato alla produzione
- Autore: Tid (Michele Carlo Titini) — 30+ anni di esperienza ERP (AS/400)
- Repo: https://github.com/Tito-it/ZeroErp
- Lingua doc/commenti: it-IT

## Filosofia Architetturale (NON negoziabile)

1. **DB-first**: tutta la logica di business vive in PostgreSQL (funzioni, trigger, viste)
2. **Django**: orchestrazione, API REST, e logica che non può stare nel DB
3. **Vue**: SOLO presentazione — zero logica business nel frontend
4. **No logica duplicata** tra livelli: se è nel DB non va replicata in Python, e viceversa
5. ⛔ **Si progetta sul modello, mai su una fotografia**: le misure sui *dati* del DB
   di sviluppo (`count(*)`, «zero righe in quello stato», «N su M») non decidono
   nulla — decide ciò che il modello **ammette**. Le misure sulla *struttura*
   (nullabilità, CHECK, RLS, GRANT, corpo di una funzione) sì: quelle sono il
   progetto, non il contenuto. Regola completa, con il corollario sui test, in
   [AGENTS.md § «Regola zero — le misure non disegnano il progetto»](AGENTS.md)

## Stack Tecnico

| Componente | Versione | Note |
|---|---|---|
| Python | da `.python-version` | Fonte unica di verità per la versione |
| Django | da `backend/requirements.in` | DRF, SimpleJWT, drf-spectacular; versioni esatte nel lock `requirements.txt` |
| PostgreSQL | dall'immagine `postgres:` di `.github/workflows/ci-validate.yaml` | PostGIS, pgTAP, pgAgent; ⛔ la versione non si ricopia qui |
| Liquibase | 5 Community | Migrazioni YAML in `db/changelog/migrations_v2/` |
| Frontend Vue | da `frontend/package.json` | **Fonte unica di verità per le versioni** (Vue, Vite, PrimeVue, Pinia, Vue Router, vue-i18n, Axios; Node in `engines.node`): ⛔ non ricopiarle qui. Standard: `docs/it/dev/frontend/frontend-standards.md` + catalogo BB FE |

## Infrastruttura di Sviluppo

- **Server DB**: PostgreSQL su server dedicato
- **Server backend**: Django, accessibile via VSCode SSH
- **Branch centrale**: `Tito-dev` (integrazione); branch di lavoro: `dev/db-tid` e `dev/backend-tid`
- **Flusso PR**: branch lavoro → `Tito-dev` → `main`
- **CI**: due workflow — `ci.yaml` (build+docker+docs) e `ci-validate.yaml` (test backend+DB)

## Struttura Repository

```
ZeroErp/
├── backend/                  # Django project
│   ├── zeroerp_backend/      # Config Django (settings, urls, wsgi)
│   ├── apps/                 # App per dominio — 17, elenco COMPLETO (2026-09-09)
│   │   ├── core/             # Utilities trasversali (error_manager, middleware, throttling)
│   │   ├── ai_assistant/     # Assistente AI: 18 tool, provider pluggabile. Dietro AI_ENABLED
│   │   ├── amm_software/     # Amministrazione software (AdminAPIView, SUPER_ADMIN)
│   │   ├── anagrafiche/
│   │   ├── catalogo/
│   │   ├── config/
│   │   ├── documenti/        # Motore documentale parametrico + ristampa fedele
│   │   ├── pagamenti/
│   │   ├── portale/          # Accessi esterni: veste CLIENTE (per azienda) e FORNITORE_PORTALE (auth, invito, attivazione)
│   │   ├── pratiche/         # Motore di workflow versionato
│   │   ├── shop/             # Shop B2C, solo l'attivazione dei link già emessi: SHOP_CUSTOMER confluita in CLIENTE dal 2026-12-04, che cosa diventa il negozio è da decidere
│   │   ├── ui/               # Liste configurabili: la configurazione è DATO, non DDL
│   │   ├── vendite/          # App più attiva — pipeline fatturazione
│   │   ├── acquisti/         # 🔵 PROSSIMO CANTIERE (Tid, 2026-09-11) — modello a DB, comportamento da scrivere
│   │   ├── magazzino/        # 🔵 CANTIERE APERTO (idem) — Lotti 1-2 chiusi; Lotti 3 e 3-bis fatti, da collaudare a video
│   │   ├── storico/          # ⚠️ scheletro (13 file, 23 righe, 0 test) — nessuna decisione presa
│   │   └── contabilita/      # ⛔ scheletro vuoto — schema DB vuoto, fuori perimetro per decisione
│   ├── requirements.in       # Dipendenze dirette (editare qui)
│   └── requirements.txt      # Generato da pip-compile (non editare)
├── db/
│   └── changelog/migrations_v2/  # Tutte le migrazioni Liquibase
│       ├── 00_schema/        # DDL tabelle
│       ├── 20_code/          # Funzioni, trigger, viste
│       ├── 80_data/          # Seed dati
│       └── 90_end/           # Indici FK (apply_fk_index_policy)
├── db/pgtap/                 # Test DB con pgTAP
├── docs/it/                  # Documentazione MkDocs
│   ├── linee-guida-sql.md    # prima di scrivere SQL: titoli, poi le sezioni toccate
│   ├── linee-guida-trigger.md
│   ├── guide/                # Guide operative (fatturazione, pagamenti, ecc.)
│   ├── dbzero/<schema>/      # Doc auto-generata (NON modificare)
│   └── dbzero/<schema>/manual/  # Doc manuale (modificare qui)
├── .codex/AGENTS.md          # Istruzioni per agenti AI
├── .codex/PROJECT_CONTEXT.md # Questo file
└── .python-version           # Fonte unica versione Python
```

## Schemi DB

| Schema | Scopo |
|---|---|
| `anagrafiche` | Soggetti, indirizzi, contatti, ruoli, emittenti fiscali |
| `catalogo` | Articoli, UoM, distinte base |
| `config` | Dati di riferimento (stati, nazioni, termini pagamento, regimi fiscali…) e credenziali |
| `vendite` | Ciclo vendite: preventivi→ordini→DDT→fatture + pipeline fatturazione |
| `acquisti` | Ciclo acquisti |
| `magazzino` | Movimenti, giacenze, lotti, seriali |
| `pagamenti` | Scadenze, riconciliazioni, contabili |
| `documenti` | Motore documentale: template versionati, documenti generati, ristampa fedele |
| `pratiche` | Motore di workflow versionato |
| `ui` | Liste configurabili (la configurazione è dato) |
| `shop` | Il negozio B2C: oggi le sole ricevute consumer (`shop.ricevute`). La veste SHOP_CUSTOMER è confluita in CLIENTE dal 2026-12-04 |
| `contabilita` | ⛔ **VUOTO e fuori perimetro**: zero tabelle, funzioni e viste. Se servirà sarà un **aggancio a una contabilità esterna**, con la forma dettata dal sistema di destinazione |
| `storico` | Audit temporale (storicizzazione tabelle) |
| `dbops` | Strumenti DBA, registry task, presidi, FK policy |
| `script` | Viste e funzioni applicative riusabili (building block, risoluzione permessi) |
| `maintenance` | Job schedulati (pgAgent) |
| `django` | Tabelle di Django (auth, sessioni) |
| `public` | Estensioni (`dblink`, `unaccent`, `postgis`, `plpgsql_check`, `btree_gist`), **nessuna tabella**. Per la versione applicata: `DATABASECHANGELOG` |

Schemi non applicativi presenti su dbdev: `topology` (PostGIS), `pgagent` (scheduler),
`data_conversion`, `internal`, `test`.

## Struttura App Django (pattern per ogni dominio)

```
apps/<dominio>/
├── api/
│   ├── views.py       # ViewSet / APIView
│   └── urls.py        # Route
├── services/          # Orchestrazione business logic
├── db/ o repositories/ # Accesso DB/SQL (cursor, funzioni PG)
├── models.py          # Minimale, managed=False dove possibile
└── tests/
    ├── api/
    └── services/
```

## Pattern Backend Chiave

### Error handling
```python
# In services: usa ServiceError
from apps.core.services.error_manager import ErrorManager, ServiceError

# Guard su valori richiesti:
ErrorManager.require(value is not None, "CODICE_ERRORE", "messaggio")
assert value is not None  # sempre dopo require, per il type checker (mypy, in CI dal 2026-10-08)

# In views: NON catturare Exception generici
# Il middleware apps/core/middleware/api_exception_middleware.py gestisce il fallback
```

### Endpoint API (pattern uniforme)
```python
from apps.core.api.endpoint_helpers import handle_post_json

# Usa handle_post_json per parsing input + error envelope uniforme
```

### Accesso DB
```python
# Dopo fetchone() aggiungere sempre guard:
row = cursor.fetchone()
if not row:
    raise ServiceError(...)
# oppure: assert row is not None
```

### Commenti Python (obbligatori)
```python
# Scopo: descrizione sintetica della funzione/metodo
def nome_metodo(self, ...):
    ...

# Per metodi complessi (pipeline, transazioni, dispatch):
# Scopo: obiettivo, perimetro e risultato atteso dettagliati
```

## Stato del Progetto — cantieri

> Lo stato reale sta nei documenti di `docs/it/dev/work-in-progress/` e nel repo; qui solo
> le decisioni di rotta e una riga per cantiere aperto.

### ⛔ Fermo dei temi trasversali sui documenti di vendita (Tid, 2026-10-21; allentato il 2026-10-25)

Il modello del documento di vendita è scritto:
[guida del modello](../docs/it/guide/modello-documento-di-vendita.md). Il fermo resta, **allentato**
(Tid, 2026-10-25, scelta C):

- ✅ un tema nuovo che tocca tutti i documenti di vendita (preventivo, offerta, contratto, ordine,
  DDT, reso, commessa, fattura, listino) è ammesso **se poggia su un pezzo comune già fatto** (un
  building block montato su tutte le testate, come la nascita nello stato iniziale) e rispetta la
  guida;
- ⛔ resta fermo il tema che andrebbe **ricopiato documento per documento** (nelle capability, nei
  guard, nei verbi di ciascuno): aspetta che il cantiere porti quei documenti al modello.

Si correggono i difetti; i brief già in esecuzione arrivano in fondo. Il perché, con i fatti datati,
sta nel §1 di `work-done/2026/brief-modello-documento-vendita.md`. La regola generale «un tema, un
brief» è in `.codex/AGENTS.md`.

### 🔵 Il cantiere principale — `acquisti` e `magazzino` (decisione di Tid, 2026-09-11)

Le due app sono il cantiere in corso (voce D11 di
[migliorie-generali-BE-FE-da-test-valutazione.md](../docs/it/dev/work-done/2026/migliorie-generali-BE-FE-da-test-valutazione.md)).
`magazzino` ha il comportamento dei Lotti 1-2; `acquisti` ha il solo modello DB.

⭐ **Ogni decisione presa su `vendite` è presa anche per `acquisti`** — envelope,
capability di riga, scope emittente, ordinamento, export, drawer autonomi,
`ListaConfigurabile`. Quando un'asimmetria fra i due domini emerge, si chiude
**subito**, non in una «fase due».

⚠️ `storico` **resta senza decisione** e `contabilita` resta **fuori perimetro**:
non sono la stessa cosa e non vanno letti insieme ai due sopra.

- ⏳ **Magazzino, Lotti 1, 2, 3 e 3-bis** (il motore; la merce esce con la bolla e rientra col reso): DB e BE/FE
  fatti, i brief in `work-done/2026/`; API in `docs/it/backend/magazzino/manual/api_magazzino.md`. Restano il
  collaudo a video di Tid, `work-in-progress/collaudo-in-app-magazzino.md` (Parte I i Lotti 1-2, Parte II i Lotti 3
  e 3-bis), e i residui di `work-in-progress/piano-be-fe-magazzino-lotto-3.md` §5 (la vista della merce in viaggio,
  in pausa).
- **`acquisti`**: il documento unico del cantiere è `work-in-progress/analisi-simmetria-acquisti-vendite.md`
  (la mappa di tutti i documenti, ordini, ricezione, RFQ). Si parte dalle tabelle:
  `work-in-progress/brief-db-acquisti-allineamento-tabelle.md` (2026-12-11, aspetta Q1 … Q7 di Tid); le funzioni in un
  secondo brief. Le due date di `acquisti.ordini_righe` sono a DB **senza consumatore** (nessun
  repository di righe, nessuna chiave i18n). Alla ripartenza: quali articoli ammettono le righe
  d'acquisto è rinviato a `work-done/2026/brief-db-articoli-ammessi-per-documento.md` §8.4 (D-5). Il documento passivo
  del **fornitore privato** (ricevuta o nota compenso, ritenuta d'acconto, F24, CU; l'indirizzo fiscale chiesto dal
  documento, non dal ruolo) è da progettare: `work-done/2026/brief-db-fornitore-privato-indirizzi.md` §7. Ordini e DDT d'acquisto entrano nel modello del documento (`script.fn_doc_stato_modello`, con la matrice) e allora tornano in classe `E` nel registro dello storico: `work-done/2026/brief-db-storico-documenti-dall-emissione.md` §4, D-E-2 (parte dello sviluppo `acquisti`).

⭐ **I domini nuovi nascono con il permesso applicato dal DB**
(`work-done/2026/brief-db-permesso-nel-verbo-di-scrittura.md`, D-1 → D-5 di Tid). Il modello è
«una scrittura = un verbo»: una funzione DB che nella prima riga chiama un guard —
`script.fn_guard_azione` (azione di processo), `script.fn_guard_livello` (livello sull'oggetto)
o `script.fn_guard_super_admin` (gestione accessi) — e l'app che perde la scrittura diretta sulle
tabelle che il verbo protegge (guida `architettura-permessi-e-autorizzazioni.md` §7.4-7.5).
`magazzino` e `acquisti` nascono così; gli altri domini ci passano quando un cantiere tocca le loro
scritture. Il limite è scritto: il modello protegge da un backend che **sbaglia**, non da uno
**manomesso** (l'identità la dichiara il backend). Già su verbo: le poste di inventario e
rettifica (`registra_magazzino`), il pannello di configurazione (`config.fn_pannello_scrivi`, lista
in `config.tabelle_gestibili`; `config.aree_funzionali` in sola lettura per l'app).

### 🟡 Altri cantieri aperti

- ⏳ **Accessi, il collaudo a video di D-5** (la veste spenta chiude solo le sue sessioni): `work-in-progress/collaudo-in-app-accessi-sessioni-per-veste.md`, da eseguire. Il brief (`work-done/2026/brief-be-accessi-credenziale-e-vesti.md`) è archiviato dal 2026-11-27. ⚠️ Riletto il 2026-12-06: costruisce le persone con l'invito allo shop e prova «Disattiva accesso shop», ritirati il 2026-12-04; va riallineato sulla veste `CLIENTE` prima di eseguirlo.
- 📝 **L'area clienti: una porta sola, l'iscrizione da sé, il documento scelto all'ordine** (`work-in-progress/analisi-modello-area-clienti.md`, Tid 2026-11-25): portale e shop non sono più due porte; la visibilità la decide il soggetto, non il canale; privati e partite IVA si iscrivono da sé con la conferma dell'email; l'email resta la chiave, protegge il secondo fattore. Il brief DB unico è **chiuso e archiviato** il 2026-12-12 (`work-done/2026/brief-db-accessi-area-clienti.md`, con l'archivio `-storia`), con la suite pgTAP intera verde; i suoi residui sono in § «Aperto — Media priorità». L'analisi resta aperta per D-M6 (aspetta il cantiere del negozio) e per la riscrittura della guida multi-face.
- 📝 **Revisione dello schema `script`** (`work-in-progress/brief-db-revisione-script.md`, aperto il 2026-12-20; i rapporti delle nove aree in `brief-db-revisione-script-censimento.md`): la doc (72 pagine `manual/` conformi su 356, 124 oggetti senza pagina), il codice contro la doc, gli oggetti morti (29 funzioni e 2 viste), i duplicati e i building block. Censimento in sola lettura fatto il 2026-12-20; EH-12 deciso (il preambolo comune delle funzioni nuove del giro della mail, prima dell'apply: nota in testa a quel brief); Q-S-1 … Q-S-12 accolte come proposte, tranne Q-S-6 e Q-S-11 ancora aperte (Tid, 2026-12-20). Giro 0 della documentazione chiuso su tutte le aree e committato, doc auto-generata rigenerata (2026-12-20; il racconto in `work-done/2026/brief-db-revisione-script-storia.md`). Lo stesso giorno l'analisi critica del piano (brief §9): ogni scoperta verificata ha un giro (§4.6), il giro 1 è diviso in 1a e 1b, l'elenco dei morti è riallineato a Q-S-9, le ricadute BE di Q-S-1 ed EH-1 sono nel §7, i censimenti per Q-S-15 e Q-S-18 sono fatti (§5.1); correzioni al brief non committate. La sera Tid accoglie Q-S-14, Q-S-15, Q-S-18, Q-S-21 e Q-S-22. La notte accoglie anche Q-S-6, Q-S-11, Q-S-13, Q-S-16, Q-S-17, Q-S-19 e Q-S-20: nessuna domanda del §5 resta aperta. Giro 1a applicato e committato (2026-12-20, notte). Giro 1b, `20261221-01` … `-21`, applicato, pgTAP verdi col runner, doc rigenerata, committato (2026-12-21): la metà BE/FE (brief §7) e le chiavi i18n di D-3 sono committate lo stesso giorno (`07e77d46b`), col ritiro della scorciatoia del super admin in BE e FE; D-3 e il ritiro dei morti senza dipendenze (29 oggetti), `20261221-28` … `-34`, applicati, pgTAP verdi col runner, doc rigenerata, committati lo stesso giorno. Q-S-23 (l'area spenta nega a tutti, super admin compreso), `20261221-22` … `-24`, applicata, pgTAP verde, committata (2026-12-21). D-21 con D-1, D-7 e Q-S-14 (il prezzo in attesa e l'obbligatorio sui componenti), `20261221-35` … `-39`, applicati e committati (2026-12-21); il numero del documento che finisce le cifre si ferma e le cifre si aumentano (`20261221-40` … `-42`, applicati, pgTAP verdi, doc rigenerata e committati il 2026-12-22; ai team BE/FE la richiesta del §7), poi le altre due proposte del §8.1 accolte da Tid: il super admin su un oggetto fuori catalogo, `20261221-43`, scritto, verificato, applicato, pgTAP verde col runner, doc rigenerata e committato il 2026-12-22; poi l'errore di parametro dell'annullo del titolo IVA e il resto della fase 5, prima tutto il DB e poi il BE. Il giro delle check (C2-8, C2-9, C2-11: la sede dei motivi delle fatture del lotto, i `valori` nei motivi e il primo motivo sollevato dall'helper, il «validità finita» dal BB con la forma a due argomenti), `20261222-09` … `-27`, scritto, verificato, applicato, pgTAP verdi col runner e doc rigenerata il 2026-12-22, committato (`5c285271d`, PR #537); poi C2-10 (i motivi delegati, due BB nuovi) coi due residui del giro, `20261222-28` … `-36`, scritto e provato sullo scratch il 2026-12-22 (D-C10-1 … 3 accolte), verificato, applicato, pgTAP verdi col runner, doc rigenerata e committato il 2026-12-23. Q-S-1 (il BB `script.fn_scope_ef_via` al posto degli adattatori, il registro delle regole di scope ritirato con `fn_check_ba_visible_for_emittenti` di B-12): passo 1 `20261223-77` … `-86`, passo 2 del BE `387e179b6`, passo 3 `20261224-15` … `-21`, verificato, applicato, pgTAP verdi, doc rigenerata e committato il 2026-12-24. Q-S-2 (la sede della veste e dell'identità di sessione): misura e censimento il 2026-12-24, D-VS-1 … D-VS-5 accolte, `20261224-22` … `-42` scritti e provati sullo scratch lo stesso giorno, verificati, applicati, pgTAP verdi, doc rigenerata e committati il 2026-12-25 (brief §5.5 «Chiusura»); al BE una richiesta non bloccante (§7). Q-S-13 (il cambio password obbligato) chiusa senza codice il 2026-12-25, con la documentazione corretta (brief §7). Q-S-11 (righe e kit), `20261224-47` … `-54`, verificata, applicata, pgTAP verdi, doc rigenerata e committata il 2026-12-25 (brief §5.6 «Chiusura»); al BE una richiesta non bloccante (§7), a Tid due domande. Restano nella fase 5 Q-S-6 e Q-S-17.
- 📝 **La fattura numerata e non ancora inviata** (`work-in-progress/brief-db-fattura-numerata-non-inviata.md`, aperto; i giri chiusi nell'archivio `work-done/2026/brief-db-fattura-numerata-non-inviata-storia.md`, stessa numerazione dei paragrafi): due strade per una fattura numerata per errore e non ancora inviata allo SDI. **La procedura di recupero è costruita sul DB, applicata e committata** (2026-12-23 e 2026-12-24): libera la coda delle fatture non inviate, a lotti interi e sopra il seme, riporta indietro contatore e data e rimanda lotti e fatture in bozza, con la testata che resta e si riusa. Primo pezzo, i legami della fattura (`20261223-31 … -40`); motivo generico (`-61 … -63`); la domanda (`-64 … -71`); permesso, traccia e vincolo del ponte (`-72 … -75`); il verbo `vendite.fn_recupera_numeri_fatture` (`-87 … -99`); la risalita dei motivi (`20261224-01`, `-02`); lo SDI e la mail intorno al recupero (`20261224-03 … -12`). ⚠️ Nessuna stampa di fattura si spedisce per mail finché l'invio SDI non scrive `INVIATA`. Nasce dalla chiusura di `work-done/2026/brief-db-contatori-non-arretrano.md`. Il passo 5, cioè la richiesta al team BE/FE, la lista dei recuperi fatti (`20261224-46`) e il giro BE/FE (la domanda, il gesto, la schermata, il pannello dei legami, il ricalcolo dopo il plafond), è chiuso e committato il 2026-12-25 (archivio §13). **Restano**: alla sessione DB, che riparte, l'annullo del lotto dopo un recupero (§13.8), il registro recuperabile e gli utenti `pgtap_…` rimasti su dbdev (§13.7), il controllo del riepilogo IVA contro le righe nella numerazione (§13.9) e un indice (§13.2); poi due adeguamenti BE/FE che li aspettano; a Tid la domanda 5 (§13.2); la conferma del commercialista sulle risposte fiscali; il secondo giro, la strada A (correggere tenendo numero e data, rigenerando dalle sorgenti: D-1, S-7).
- 📝 **Clienti: i temi aperti** (`work-in-progress/clienti-temi-aperti.md`, aperto, non iniziato, 2026-12-06): subentro e disdetta dall'applicazione, il conto padre a video, le azioni di permesso del cliente, due domande da verificare alla partenza. Prende il posto di `work-done/2026/sviluppo-gestione-clienti-v2.md`, archiviato perché scritto prima delle regole del DB; le regole stanno nelle guide e nella doc del DB, non lì.
- **GUIDA roll-out multi-dominio** (`work-in-progress/brief-design-guida-rollout-multidominio.md`): il
  milestone della pratica avanza sullo stato del documento anche per offerta, contratto e ordine. Le decisioni
  del 2026-07-07 dicono come e in che ordine (OFFERTA → CONTRATTO → ORDINE); non avviato: il cantiere pratiche è
  fermo, e alla ripresa Tid sceglie fra questa direzione e il secondo consumatore non-vendite
  (`work-in-progress/gestione-pratiche-come-procedere.md` §5.4). Riletto sul catalogo il 2026-12-09 (§2-bis).
- **PrimeVue** (`work-in-progress/piano-migrazione-primevue-5.md`): si resta sulla 4.5.5 per la licenza (§1-bis, da
  leggere prima) e si prepara l'uscita: OpenVue in osservazione (P2 aspetta il via di Tid), Vuetify la riserva. Il
  chiuso (upgrade preparato e fermato, binario delle liste, P1) sta in `work-done/2026/piano-migrazione-primevue-5-storia.md`.
  Nello stesso piano il **Gruppo C** (l'editor delle definizioni di workflow sulle liste configurabili) è ✅ chiuso il
  2026-12-14: seed (DB), R-C1 (BE), R-C2 (FE), il padre senza emittente (strada B) e il collaudo a video. I sei tab dei
  figli e il rientro nell'editor si collaudano alla ripresa delle pratiche (`gestione-pratiche-come-procedere.md` §2).
- ⏳ **Incassi, il collaudo a video di distinte, abbinamento, registrazione e sistemazioni**: `work-in-progress/collaudo-in-app-incassi-distinte-e-sistemazioni.md`, da eseguire (Tid, con un operatore). La revisione dello schema `pagamenti` che l'ha riscritto è archiviata il 2026-12-18 (`work-done/2026/brief-db-revisione-pagamenti.md`, i giri §0-§17 in `work-done/2026/brief-db-revisione-pagamenti-storia.md`) e non aspetta il collaudo: un difetto trovato apre un brief nuovo. L'elenco dei crediti da rimborsare (D8 b) è rimandato allo scadenzario (brief degli incassi §3.4).
- ⏳ **Accessi dei clienti, il collaudo a video della porta, dell'invito e dell'iscrizione** (la veste `CLIENTE` per azienda, le porte, l'ingresso «per chi», l'iscrizione da sé): `work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md`, da eseguire (Tid). Scritto il 2026-12-06 dallo smoke di aprile (`work-done/2026/smoke-b1-invito-shop-checklist.md`, archiviato). Dal 2026-12-11 il form di login segue la porta e il profilo di `/core/me/` è quello della veste della sessione (R-PROFILO-1); dal 2026-12-12 le rotte senza area sono della sola veste `OPERATORE` (Q-PROFILO-1). Il 2026-12-12 vi è entrato il §5-bis, l'iscrizione da sé, dalla chiusura del brief DB: le pagine non le ha mai guardate nessuno; con lui il link «Iscriviti» dal login della porta. Il 2026-12-18 vi è entrato il §4-bis, il secondo fattore di chi entra per un'azienda (D-M5), dalla chiusura di `work-done/2026/brief-db-secondo-fattore-vesti-aziendali.md`.
- ⏳ **Listini e prezzi, il collaudo a video** (i kit nel preventivo, chiedere e approvare un prezzo, la sola lettura; dal 2026-12-18 il §8, la versione finita dalle date e i prezzi bloccati): `work-in-progress/collaudo-in-app-listini-e-prezzi.md`, da eseguire. Il §8 viene da `work-done/2026/brief-db-listino-versione-chiusa-dalle-date.md`, archiviato il 2026-12-18 da Tid, e non lo tiene aperto: un difetto trovato apre un brief nuovo. Scritto il 2026-12-06 dal piano di aprile (`work-done/2026/sviluppo-listini-v5-test-ui.md`, archiviato), riletto sul codice: il già passato non si ripete.
- ⏳ **Titoli IVA, il collaudo a video della restituzione del plafond** (la nota di credito che rende il plafond al titolo): `work-in-progress/collaudo-in-app-titoli-iva-restituzione-plafond.md`, da eseguire. Il brief (`work-done/2026/brief-db-titoli-iva-restituzione-plafond.md`) è archiviato dal 2026-12-02: DB in PR #334, BE/FE in `47ae1a6b8` (PR #335); i due residui verso vendite stanno in «Aperto — Media priorità».
- 📝 **Verifica di sicurezza del 2026-12-25** (`work-in-progress/brief-be-fe-db-verifica-sicurezza-2026-12.md`, aperto): BE/FE letti contro le guide di sicurezza. S-1 (il sorgente del template eseguiva codice sul server) e i nove medi (S-3 … S-11) scritti, provati e committati lo stesso giorno. Decisioni D-VS-1 … D-VS-6 prese. Restano S-2 (la soglia di sconto che l'operatore si alza da solo: cambia per primo il DB, poi il BE), l'esenzione di D-VS-5 a DB (§6) e i rilievi bassi. Riparte la sessione DB (§6).
- 📝 **Fornitore, venditore e distributore per azienda** (`work-in-progress/brief-db-fornitore-venditore-distributore-per-azienda.md`, aperto, non iniziato, 2026-12-21): una riga per azienda come il reseller (D-R-27, D-R-28 di Tid). Prende il residuo di `work-done/2026/brief-db-reseller.md`, chiuso lo stesso giorno.

> I cantieri **chiusi** non stanno qui: ognuno ha il suo documento in `docs/it/dev/work-done/`, e ciò che ha
> lasciato aperto è una voce di § «Aperto — Media priorità». Alla chiusura di un brief la sua voce si **toglie**
> da questa lista, non si marca ✅.

### Aperto — Media priorità

> Qui c'è **una riga per residuo**: il titolo e, per i residui di un brief, i titoli delle sue voci. Il dettaglio
> (da dove viene, le strade, chi decide) sta nel
> [registro dei residui aperti](../docs/it/dev/work-in-progress/registro-residui-aperti.md), alla voce con lo
> **stesso titolo**: si apre quando il lavoro tocca quel punto. Un residuo nuovo si scrive nel registro e si
> aggiunge qui la sua riga; uno chiuso si toglie da tutti e due, e il suo testo passa all'archivio
> [registro-residui-aperti-storia.md](../docs/it/dev/work-done/2026/registro-residui-aperti-storia.md).

- **Residui di `work-done/2026/brief-db-accessi-area-clienti.md`**: D-M6
- **Briciole lasciate aperte da brief chiusi**: D31 resta aperta per ORARIO e CONSUMO; collaudo a video dei form di DDT e ordine; il «perché» nel tooltip di `RIGA_NON_AMMESSA`; la sorgente sugli acquisti; i residui del cliente manuale
- **Residui di `work-done/2026/brief-db-contratto-righe-periodiche-in-commessa.md`**: il collaudo a video; la colonna «Periodicità» della lista 37
- **Residui di `work-done/2026/brief-db-scadenza-preventivi.md`**: `validita_al` dice due cose
- **Residui di `work-done/2026/brief-modello-documento-vendita.md`**: i permessi `emetti_offerta`, `emetti_contratto`, `emetti_ordine`, `attiva_listino` ai profili; due rami del preventivo senza strada dall'interfaccia
- **Residui di `work-done/2026/collaudo-in-app-capability-annidata-e-prezzi-autorizzati.md`**: il reset del rifiuto sta solo nel BE del preventivo
- **Residui di `work-done/2026/brief-db-modelli-documento-standard.md`**: `vendite.fatture.utility_id NOT NULL`
- **Residui di `work-done/2026/brief-db-presidio-job-run-a-chi-tocca.md`**: errori lato client senza SQLSTATE; `SMOKE_GIRO_FALLITO`; il `%TYPE` mancato del giro 1
- **Residui di `work-done/2026/brief-db-dati-fiscali-e-societari-del-soggetto.md`**: D-4, che cosa registra il titolo IVA `COOPERATIVA`; censimento dei titoli IVA fuori regola
- **Residui di `work-done/2026/brief-db-titoli-iva-restituzione-plafond.md`**: la nota di credito «dal segno» esce ad aliquota ordinaria; la rettifica di uno sconto non muove il plafond
- **La commessa vuota lasciata dal push batch** [DB + BE]
- **Residui di `work-done/2026/brief-db-istanza-nasce-col-ba.md`**: collaudo a video delle pratiche
- **La corsa appesa non è «in corso» nella liveness del BE** [BE/FE]
- **La lista dei processi non dice se un processo gira adesso**
- **Presidi, i residui del brief dei testi per chi agisce**: D-4, le quattro misure larghe per costruzione; la postura in sola lettura di `dbops.presidi` per l'app
- **`HTML_MARKDOWN_BLOCKS` si sceglie ma non fa niente** [BE]
- **Le versioni pubblicate stampano coi margini delle colonne (15 mm), non coi 18/16 mm del loro CSS**
- 🟡 **L'editor dei workflow perde le righe in compilazione senza chiedere** [FE]
- **I legami della distinta in un periodo non hanno una sede nel DB** [DB poi BE]
- 🟡 **IVA per cassa: i residui del cantiere** [DB]
- 🟡 **Le variabili di una versione di template non si validano alla pubblicazione** [DB + BE]
- ⏳ **«Annulla» e «Porta a Bozza» sulle distinte non manuali: spenti col motivo** [DB poi BE/FE]
- 🟡 **Tetto d'area dei permessi — due decisioni residue di Tid**
- **Il `codice` delle sei famiglie di documento di seed si perde al migrate** [DB]
- **Il «ripristina il valore di fabbrica» di una riga di seed personalizzata** [DB + BE/FE]
- **Righe di listino: la gamba dei compositi bundle non è provata sul DB** [BE]
- **La porta dell'esito ancora aperta** [DB]
- **`zeroerp_log` in CI non ha `USAGE` su `dbops`: ogni test Django lavora con `tx_id = uuid_nil`** [DB+CI]
- **Su quale documento si può registrare un incasso** [DB]
- **«Riavvia» un servizio dall'interfaccia** [DB + deploy + BE]
- **Il Giornale eventi non è multi-emittente** [DB]
- **Builder XML SDI** (sospeso per decisione di Tid, 2026-08-05)
- **Persistenza esito SDI**
- **Pratica di approvazione prezzo su revisione superata** [BE]
- **L'L3 dei componenti non esiste** [DB + BE]
- **`user_update` nullable su `dbops.transaction_ids`** [DB]
- **`data_update` nullable e senza default su tabelle che hanno l'audit** [DB]
- **I lettori applicativi del `tx_id` contano sulla nascita della riga?** [BE/FE]
- 📝 **La documentazione d'uso: decisa dominio per dominio, mai come insieme, e l'assistente AI non la legge** [Tid, poi BE + doc]
- **Residui di `work-done/2026/brief-db-storico-scrivibile-dall-app.md`**: le assegnazioni esplicite `user_update = current_user`; i COMMENT storici delle viste ricreate dal blocco 2b
- **L'unità catastale lasciata da un'istanza cancellata** [DB]
- **Residui di `work-done/2026/brief-db-revisione-anagrafiche.md`**: `anagrafiche` sul verbo, per tutte le specializzazioni insieme; le pagine delle tre ombre di `storico`; la descrizione di `sync_auth_user_expired_daily` nel seed dei processi; i collaudi a video; i conti di prova sulla filiale 6
- **Residui di `work-done/2026/brief-db-revisione-magazzino.md`**: i due ripieghi del BE dopo la Q27; la prova a video del ritiro e del pannello; il pulsante «Registra» acceso su un seriale che l'operatore non vede
- **L'analisi dei contratti: scadenze, non rinnovati, pricing** [BE/FE]
- **Residui di `work-done/2026/brief-db-immutabilita-parla-per-prima.md`**: il prefisso accorciato su tre tabelle; D-IM-7, DELETE_BLOCK resta in `a10`; due commenti `--` con un nome di trigger vecchio; il `COMMENT` di `vendite.trgfn_doc_fornitura_segue_cliente` [DB]
- **Residui di `work-done/2026/brief-db-email-documenti-stampati.md`**: il contatore `tentativi` può scendere; il tempo riservato alla conferma non ha un tetto; le prove come applicazione non fatte; la mail proposta dopo l'emissione non ha un test suo in quattro drawer
- **Residui di `work-done/2026/brief-db-contatori-non-arretrano.md`**: le sequenze dei codici automatici; due registri della stessa azienda senza prefisso né suffisso
- **Residui della roadmap fatturazione**: Esercizio fiscale come entità; Vista push; Alerting sui dati; Preview di fatturazione del contratto

### Note operative
- `config.stati_doc_fiscale.chiude_lotto = true` → unico meccanismo di chiusura lotto (nessun hardcode)
- Reset lotto MASSIVO: ammesso in DRAFT; la DEFINITIVA fa resume per fattura (non reset globale)
- L'orchestrazione della pipeline è in Django (`run_lotto_pipeline`), non in una procedura SQL

## File Django Chiave (vendite)

```
apps/vendite/
├── services/
│   ├── pipeline_runner.py          # LottoPipelineRunner — orchestrazione step pipeline
│   ├── pipeline_step_executor.py   # Esecuzione singolo step + dispatch task
│   └── fatture_righe_service.py    # Generazione righe fattura
├── db/
│   └── pipeline_repository.py      # Lookup registry DB, fn SQL
├── types.py                        # TypedDict per pipeline/lotto
└── tests/
    ├── services/
    │   ├── test_pipeline_runner.py
    │   └── test_pipeline_step_executor.py
    └── api/
        ├── test_pipeline_api.py
        └── test_reset_lotto_*.py
```

## Comandi Utili

```bash
# Test Django (dalla root backend/)
./manage-test.sh apps.vendite.tests.services -v 2
./manage-test.sh apps.vendite.tests.api -v 2
./manage-test.sh apps.core.tests.api -v 2

# Test DB (pgtap)
scripts/testpgtap.sh db/pgtap/<schema>/<test-file>.sql

# Aggiornare dipendenze backend
pip-compile backend/requirements.in --output-file backend/requirements.txt

# Aggiornare strumenti dev (mkdocs, pre-commit, ecc.)
scripts/update-venv.sh

# Liquibase: wrapper scripts/liquibase5.sh (procedura in docs/it/liquibase-setup-workflow.md).
# ⛔ Le migrazioni le applica Tid: l'hook guardrail_no_db_migrate.py le blocca all'agente.
```

## Documentazione di Riferimento Rapido

- Convenzioni SQL: `docs/it/linee-guida-sql.md`
- Convenzioni trigger: `docs/it/linee-guida-trigger.md`
- Guida fatturazione: `docs/it/guide/fatturazione.md`
- Template doc backend: `docs/it/backend/_templates/manual-standard.md`
