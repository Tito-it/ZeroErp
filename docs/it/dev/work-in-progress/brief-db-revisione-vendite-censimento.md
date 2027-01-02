# Censimento dello schema `vendite` — i rapporti per area (2027-01-02)

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> Allegato di [brief-db-revisione-vendite](brief-db-revisione-vendite.md): qui stanno i fatti, una riga per oggetto e una
> voce per scoperta; il brief tiene il piano, le decisioni e i giri. Una scoperta si cita col suo id (`PR-3`, `CO-1`…).

Scritto dalla sessione DB il 2027-01-02, con un agente in sola lettura per area. Le fonti sono il catalogo di dbdev
(`pg_get_functiondef`, `pg_trigger`, `pg_constraint`, `pg_policy`), le schede auto-generate (allineate al catalogo quel
giorno), le pagine `manual/`, i COMMENT, le guide e le note di dominio.

⚠️ **Come leggere i rapporti.**

* «Verificato» = letto sul corpo vivo o sul catalogo; «sospetto» = il ragionamento regge, ma manca un pezzo. **Nessun
  effetto è stato eseguito** e nessun pgTAP è stato lanciato: ogni difetto si prova nel giro che lo corregge.
* Le verifiche della sessione che coordina sono nel brief, §3.7: dove correggono un rapporto, vale il brief.
* ⚠️ Due voci corrette dopo il censimento, nel brief §3.7: la seconda metà di `FA-1` (il «messaggio falso» sulla fattura inesistente non c'è) e la chiusura del lotto giornaliero
  (`LO-23`, `D-LO-1` e la riga di `fatturazione.md` nella sezione LO 3: la frase della guida è vera).
* I file `XX-oggetti.tsv`, `XX-corpi.sql`, `XX-guide.txt` e lo script `q.sh` erano appoggi di lavoro, non conservati: si
  rifanno dal catalogo.
* I conteggi sono fatti datati al 2027-01-02, non motivi.

## Rapporto PR — Preventivi (schema `vendite`)

* Area: testate, righe, componenti, indirizzi e riepiloghi IVA del preventivo; i verbi di stato, annullo, revisione, scadenza, smistamento verso ordine e commessa, generazione della pratica; le viste di lista, dettaglio e smistamento.
* Oggetti: 37 (14 funzioni, 7 trigger function, 6 tabelle di cui una partizione, 10 viste).
* Data: 2027-01-02. Sola lettura. Fonti: `PR-oggetti.tsv`, `PR-corpi.sql` (letto per intero), `PR-guide.txt`; le 36 pagine `manual/` dell'area (lette per intero); catalogo di dbdev con `q.sh` (vincoli, indici, colonne, trigger, `reloptions`, `proacl`, `config.messaggi_errore`, vocabolario e matrice degli stati); corpi di `script.fn_check_preventivo_accettabile`, `script.fn_check_preventivo_annullabile`, `script.fn_natura_e_merce`, `script.trgfn_qta_from_operativa`, `script.trgfn_righe_natura_vendita`, `vendite.fn_ordine_riga_componenti_init`, `anagrafiche.fn_get_emittente_fiscale_pk`; brief in `work-done/2026` e `registro-residui-aperti.md`; backend e frontend solo per i chiamanti.
* Guide principali: `docs/it/guide/gestione-preventivi.md` (letta per intero), `modello-documento-di-vendita.md` (§10 e i punti sul preventivo), `righe-del-documento.md` (§5).

### PR 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_annulla_preventivo | **manca** | — | ok | vivo | verbo di dominio senza pagina (PR-26); marche nei commenti del corpo (PR-33) |
| fn_cambia_stato_preventivo | forma: C6 | **falsa** (un punto) | ok | vivo | la pagina dice «righe attive e totale»: il totale non si giudica più (PR-19) |
| fn_chiudi_preventivi_scaduti | forma: C2-scopo0 C3 C5-firma data | ok | ok | vivo | lo chiama `dbops.fn_apply_chiusura_scadenze` dal registro (`verbo_chiusura`) |
| fn_crea_revisione_preventivo | forma: C2-scopo-rev C3 C6 | **falsa** | **difetto** | vivo | righe negative perse (PR-2); revisione di una rev superata (PR-4); messaggio falso su id assente (PR-5); nessun lucchetto (PR-6); pagina (PR-17) |
| fn_genera_pratica_da_preventivo | ok | ok | ok | vivo | stato non controllato nel DB, dichiarato (D-PR-3); link ROOT scritto in due posti (PR-31) |
| fn_preventivo_ha_residuo_commessa | forma: C3 C5-firma C6 data | stantia | ok | vivo | «Gate EVASO lato BE» superato (PR-21); COMMENT con marche (PR-32) |
| fn_preventivo_ha_residuo_ordine | forma: C3 C5-firma data | stantia | ok | vivo | `ORDINE` al posto di `ORDINE_VENDITA`, «gate BE» (PR-21); COMMENT indietro (PR-33) |
| fn_preventivo_in_smistamento | forma: C1 C5-firma | ok | ok | vivo | letterale `EVASO` dichiarato voluto (D-SMIST, 2026-11-14) |
| fn_preventivo_proietta_stato_smistamento | ok | ok | ok | vivo | — |
| fn_preventivo_riga_componenti_init | forma: C2-scopo0 C4 C5-firma C6 data | **falsa** | **difetto** | vivo | segnaposto sbagliato e data non controllata (PR-8); pagina falsa in quattro punti (PR-13); copia ×4 (PR-28); COMMENT solo storia (PR-32) |
| fn_preventivo_riga_componenti_preview | forma: C2-scopo0 C4 C5-firma C6 data | stantia (lieve) | ok | vivo | tipo di `p_articolo_id` sbagliato in pagina (PR-25) |
| fn_push_preventivo_a_ordine | forma: C2-scopo-rev C3 C5-firma C6 data | stantia | **difetto** | vivo | componenti spenti o a prezzo zero rinascono a listino (PR-3); rev superata smistabile (PR-4); nessun lucchetto (PR-6); vocabolario senza accettazione (PR-9); pagina (PR-20) |
| fn_ricalcola_riepilogo_iva_preventivo | forma: C1 C2-scopo-rev C3 C6 data | stantia | **difetto** | vivo | `quantita > 0` esclude le righe negative dai totali (PR-1); pagina e COMMENT (PR-22, PR-33) |
| fn_ricalcola_totali_preventivo | forma: C2-scopo-rev C3 C6 data | stantia (lieve) | difetto ereditato | vivo | somma il riepilogo di PR-1; «invocata dal backend» non è più vero (PR-22) |
| preventivi | forma: C3 C5-firma data | **falsa** | ok | vivo | pagina con colonna, indice e codici che non esistono (PR-14); nessun guard sulla revisione superata (PR-4) |
| preventivi_indirizzi | forma: C5-firma data | stantia | ok | vivo | ambito `PREVENTIVI` al posto di `PREVENTIVO`, mancano lock e guard (PR-23); COMMENT guasto (PR-33) |
| preventivi_riepiloghi_iva | forma: C1 C2-scopo-rev C3 C6 data | **falsa** | ok | vivo | «esigibilità e split sempre NULL» non è più vero (PR-18) |
| preventivi_righe | forma: C3 C5-firma | stantia | ok | vivo | il modello ammette la quantità negativa, i calcoli no (PR-1, PR-2); pagina (PR-23) |
| preventivi_righe_componenti | forma: C5-firma C6 data | stantia | ok | vivo | elenco trigger parziale, «fallback error/sqlstate» ritirato (PR-23) |
| note_preventivo | forma: C5-firma data | ok | ok | vivo | pagina di rimando a `vendite.note`: basta |
| trgfn_preventivi_default_valuta | forma: C1 C2-scopo-rev C3 data | ok | ok | vivo | tre copie identiche (PR-29) |
| trgfn_preventivi_gen_codice | forma: data | stantia (lieve) | ok | vivo | generata da `config.sistema_codici`; la pagina dice solo `BEFORE INSERT` (PR-25) |
| trgfn_preventivi_guard_annullamento | forma: C1 | stantia (lieve) | ok | vivo | lo Scopo dice «se è entrato in una commessa»: blocca solo l'emessa (PR-25) |
| trgfn_preventivi_guard_transizione | forma: C1 | ok | ok | vivo | non guarda `is_superata` (PR-4); commenti del corpo superati (PR-33) |
| trgfn_preventivi_guard_utility_istanza_coerenza | forma: C2-scopo0 C4 C5-firma C6 data | ok | ok | vivo | — |
| trgfn_preventivi_normalize | forma: data | stantia (lieve) | sospetto | vivo (senza effetto proprio) | condizione sempre vera, effetto già del DEFAULT, nessun pgTAP (PR-10) |
| trgfn_preventivi_righe_ricalcola_totali | forma: C2-scopo-rev C3 data | stantia (lieve) | ok | vivo | «un ricalcolo solo nella revisione» non è più vero (PR-22) |
| vw_preventivi | forma: C2-scopo-rev C3 C6 data | ok | ok | vivo | la «versione valida» è calcolata ma nessun guard la legge (PR-4) |
| vw_preventivi_lista | forma: C2-scopo-rev C3 C6 | stantia | ok | vivo | «prospect senza BA», «vw_preventivi non è invoker» (PR-24) |
| vw_preventivi_pratiche | ok | ok | ok | **morto** | nessun lettore fuori dai pgTAP (PR-27) |
| vw_preventivi_riepilogo_iva_dettaglio | forma: C1 C2-scopo-rev C3 data | **falsa** | ok | vivo | la pagina dice «non è security_invoker» e «tabella senza RLS»: falso tutti e due (PR-15) |
| vw_preventivi_righe_dettaglio | forma: C1 C2-scopo-rev C3 C6 | ok | ok | vivo | mostra l'importo negativo che i totali scartano (PR-1) |
| vw_preventivi_righe_smistabili_commessa | forma: C3 C5-firma data | **falsa** | **difetto** | vivo | `quantita > 0` e `prezzo >= 0` tolgono righe dal residuo senza dirlo (PR-2, PR-7); nota sull'ANNULLATA opposta al corpo (PR-16); COMMENT con marche (PR-32) |
| vw_preventivi_righe_smistabili_ordine | forma: C3 C5-firma | ok | ok | vivo | COMMENT con marche (PR-32) |
| vw_preventivi_smistamento | forma: C5-firma C6 data | stantia | **difetto** | vivo | `righe_residue` non è il residuo che porta a `EVASO` (PR-7); pagina (PR-24) |
| vw_preventivi_smistamento_righe | ok | ok | **difetto** | vivo | `RESIDUA` per righe che la vista dei servizi non smisterà mai (PR-7) |
| vw_stato_sorgente_preventivo | ok | ok | ok | vivo | la legge `script.vw_stato_sorgente` |

### PR 2. Scoperte

#### CODICE

**PR-1 — Le righe con quantità negativa restano fuori dal riepilogo IVA e dai totali del preventivo.** *Verificato* (letto sul corpo vivo e sui vincoli; l'effetto non è stato eseguito). **Classe A.**
Fatto: `vendite.fn_ricalcola_riepilogo_iva_preventivo` costruisce il riepilogo da `WHERE pr.preventivo_id = p_preventivo_id AND pr.attivo IS TRUE AND pr.quantita > 0`. `fn_ricalcola_totali_preventivo` somma quel riepilogo e scrive `totale_imponibile`, `totale_iva`, `totale_documento`.
Perché: il modello ammette la quantità negativa. Su `preventivi_righe` c'è solo `chk_prevrighe_qta_operativa_nonzero` (`qta_operativa <> 0`); nessun trigger della tabella guarda il segno (cercato in `trgfn_qta_from_operativa`, `fn_check_articolo_riga`, `trgfn_righe_guard_articolo_ammesso`). La pagina `preventivi_righe` lo dichiara: «Le quantita possono essere negative (resi/storni); vietato solo lo zero. Non esiste piu' un vincolo di positivita' su quantita». La guida lo ripete (§2.2: «La quantità può essere negativa (per gestire resi o storni)»). Una riga di storno quindi si salva, compare in `vw_preventivi_righe_dettaglio` col suo `importo_riga` negativo, conta come riga attiva all'emissione (il guard conta la presenza), ma non entra nei totali né nel riepilogo IVA: il documento emesso porta un totale più alto della somma delle sue righe, senza errore.
Già noto / deciso: il filtro gemello è stato tolto dal verbo di stato il 2026-07-16 («rimossi il guard PREV_TOTALE_NON_POSITIVO e il filtro quantita > 0», citato in `work-done/2026/brief-db-codice-errore-strutturato.md`); qui è rimasto. Nel registro dei residui non c'è. La pagina della funzione lo descrive come regola («Filtra attivo IS TRUE e quantita > 0») senza motivarlo.
Proposta: decidere una volta sola che cosa è «la riga che conta» (D-PR-2) e scriverlo in un posto solo (PR-30). Se la quantità negativa resta ammessa, il filtro va tolto dal riepilogo; se non lo è, serve un `CHECK` o un guard e la correzione di guida e pagina.

**PR-2 — La riga negativa si perde anche nella revisione e nello smistamento dei servizi.** *Verificato* (letto sui corpi). **Classe A.**
Fatto: `fn_crea_revisione_preventivo` copia `WHERE pr.attivo IS TRUE AND pr.quantita > 0`: la riga negativa non passa nella rev N+1, in silenzio. `vw_preventivi_righe_smistabili_commessa` chiede `pr.quantita > 0 AND pr.prezzo_unitario >= 0`: una riga di servizio negativa non è mai «da mandare in commessa» e non è nemmeno residuo, quindi il preventivo va a `EVASO` senza che lo storno arrivi a valle. La gemella `vw_preventivi_righe_smistabili_ordine` non ha filtro di quantità: la merce negativa va nell'ordine.
Perché: stessa base di PR-1. Tre oggetti applicano «quantità maggiore di zero», tre no (vista ordine, vista di dettaglio, guard di emissione): la stessa riga è viva per alcuni e inesistente per altri.
Già noto / deciso: la guida §4.2 descrive il filtro della revisione («righe attive con `attivo=TRUE` e `quantita > 0`») senza dire che è una scelta. Niente nel registro.
Proposta: la stessa di PR-1; la risposta a D-PR-2 vale per i tre punti.

**PR-3 — Nello smistamento a ordine un componente spento, o a prezzo zero, rinasce attivo e col prezzo di listino.** *Verificato* (letto sui due corpi vivi; l'effetto non è stato eseguito). **Classe A.**
Fatto: `fn_push_preventivo_a_ordine` passa come override solo i componenti `WHERE prc.riga_preventivo_id = v_riga.riga_id AND prc.attivo AND prc.prezzo_unitario <> 0`. Poi chiama `vendite.fn_ordine_riga_componenti_init(v_new_riga_id, v_emittente_sr_id, v_data, v_overrides)`, che scorre **tutta** la distinta alla data dell'ordine (`catalogo.fn_distinta_alla_data(v_articolo_id, p_data_riferimento)`) e per ogni componente senza override chiama il resolver di listino e inserisce con `attivo = TRUE`.
Perché: il modello ammette un opzionale spento sul preventivo (lo dice la stessa `fn_crea_revisione_preventivo`, che li copia spenti) e un opzionale a prezzo zero (guida §5.2: «Componenti opzionali ammettono prezzo zero»). Sull'ordine il primo torna acceso col prezzo di listino, il secondo passa da zero al prezzo di listino; se il listino non c'è, lo smistamento si ferma con l'errore del resolver. Il prezzo del kit sull'ordine è la somma dei componenti attivi: esce più alto di quello accettato dal cliente. In più la distinta si rilegge alla data di oggi: un componente aggiunto o tolto a catalogo dopo il preventivo cambia la composizione dell'ordine.
Già noto / deciso: la decisione D-1 del 2026-10-08 (`work-done/2026/brief-db-righe-e-componenti-le-altre-famiglie.md`, §2.1) si regge sull'opposto: «Non cambia cosa si vende: il push preventivo → ordine filtra già i componenti attivi (20260914-12)». Il filtro c'è, ma solo sugli override. La pagina `fn_crea_revisione_preventivo` ripete «il push a ordine porta solo i componenti attivi». I pgTAP dello smistamento non hanno un caso con un componente spento (cercato in `test-fn-push-preventivo-a-ordine-v1`, `test-provenienza-prezzo-push-v1`, `test-provenienza-prezzo-copie-v1`). Niente nel registro.
Proposta: l'init dell'ordine deve poter ricevere l'elenco chiuso dei componenti da portare (gli spenti spenti, o esclusi; lo zero come zero), non solo i prezzi di alcuni. Un pgTAP col kit che ha un opzionale spento e uno a zero.

**PR-4 — Una revisione superata si accetta, si smista e si revisiona: la «versione valida» è calcolata ma nessun guard la legge.** *Verificato* (letto sui corpi: manca il controllo). **Classe A.**
Fatto: `is_superata` e `is_attiva` vivono solo in `vw_preventivi`. Non le legge `trgfn_preventivi_guard_transizione` (Regola 3), né `script.fn_check_preventivo_accettabile` (validità e prezzi), né `script.fn_available_actions_preventivo` (nessuna occorrenza di `is_superata` o `is_attiva`), né `fn_push_preventivo_a_ordine` (chiede solo lo stato di accettazione), né `fn_crea_revisione_preventivo` (chiede solo stato di emissione o scadenza e nessuna bozza dello stesso numero).
Perché: il modello lascia la rev N in `EMESSO` quando nasce la N+1 (guida §4.5: «resta EMESSA/viva»). Con rev 0 `EMESSO` e rev 1 `EMESSO` il database ammette: accettare la rev 0; accettare anche la rev 1; smistare tutte e due (due ordini per la stessa offerta); creare la rev 2 copiando la rev 0 al posto dell'ultima. L'unica difesa oggi è nel frontend (la pagina `vw_preventivi` racconta che il drawer forza la sola lettura su `!is_attiva`), e il backend non la ripete (nessun uso di `is_superata`/`is_attiva` in `preventivi_service.py`).
Già noto / deciso: la scelta «la revisione valida si calcola, non si scrive» è dichiarata (guida §4.5; `modello-documento-di-vendita.md` §10, «il preventivo la calcola»). Non è dichiarato che il calcolo debba restare senza guard. `brief-db-revisione-attiva-due-domande` tratta solo le colonne della vista.
Proposta: D-PR-1. Se la regola è «si agisce solo sulla revisione non superata», va nelle check che già spengono i pulsanti (`fn_check_preventivo_accettabile`, la check della revisione) e quindi nei guard.

**PR-5 — «Crea revisione» su un preventivo che non c'è risponde «stato corrente non trovato».** *Verificato* (corpo e `config.messaggi_errore`). **Classe B.**
Fatto: `fn_crea_revisione_preventivo` legge stato e numero con un `SELECT … INTO` e, se non trova niente, solleva `E_PREV_STATO_CORRENTE_NON_TROVATO` («Stato corrente non trovato per preventivo %s.»). La funzione è `SECURITY INVOKER`: capita per un id inesistente e per un preventivo fuori perimetro.
Perché: lo stato è `NOT NULL` con FK: «stato non trovato» non può essere il caso. I gemelli (`fn_cambia_stato_preventivo`, `fn_annulla_preventivo`, `fn_genera_pratica_da_preventivo`) rispondono `E_PREV_NOT_FOUND`. La pagina lo sa («`E_PREV_STATO_CORRENTE_NON_TROVATO` | Preventivo non trovato»).
Già noto / deciso: niente trovato.
Proposta: `E_PREV_NOT_FOUND` anche qui; il codice vecchio si ritira.

**PR-6 — Revisione e smistamento non bloccano la testata: due richieste insieme finiscono su un errore nudo di unicità.** *Sospetto* (il ragionamento regge su corpo e indici; non eseguito). **Classe B.**
Fatto: `fn_crea_revisione_preventivo` calcola `MAX(rev) + 1` e cerca la bozza senza `FOR UPDATE` sulla rev N. `fn_push_preventivo_a_ordine` legge la testata e conta le righe residue senza lucchetto. I gemelli di stato (`fn_cambia_stato_preventivo`, `fn_annulla_preventivo`) prendono la testata `FOR UPDATE`.
Perché: due revisioni contemporanee arrivano tutte e due a `uq_preventivi_numero_rev`; due smistamenti contemporanei delle stesse righe arrivano a `uq_ordini_righe_v_preventivo_riga`. Gli indici salvano i dati, ma l'operatore riceve un 23505 senza codice di dominio al posto di `E_PREV_REVISIONE_BOZZA_ESISTENTE` o `E_VENDITA_PREVENTIVO_NESSUNA_RIGA_ORDINE`. In più lo smistamento non vede un annullo che parte nello stesso momento.
Già noto / deciso: niente trovato.
Proposta: il lucchetto sulla testata in testa ai due verbi, come i gemelli.

**PR-7 — Il Pannello Smistamento chiama «residua» una riga che la vista dei servizi non smisterà mai.** *Verificato* (letto sui tre corpi). **Classe B.**
Fatto: `vw_preventivi_smistamento_righe` dà `RESIDUA` a ogni riga attiva non ordinata e col segmento libero. `vw_preventivi_righe_smistabili_commessa` esclude in più le righe con `quantita <= 0` o `prezzo_unitario < 0`. `vw_preventivi_smistamento.righe_residue` conta le prime; `fn_preventivo_proietta_stato_smistamento` decide `EVASO` sulle seconde.
Perché: per una riga di servizio con quantità negativa (ammessa, PR-1) il preventivo è `EVASO` e il pannello mostra ancora una riga residua: il contatore «X/Y smistate» non arriva mai in fondo. La pagina `vw_preventivi_smistamento` promette il contrario: «`righe_residue = 0` è la condizione "tutte le righe smistate", coerente con il passaggio a `EVASO` del DB».
Già noto / deciso: niente trovato. La convenzione «natura NULL = COMMESSA» è invece coerente fra le due viste.
Proposta: `RESIDUA` si calcola dalle due viste-predicato, non da un terzo predicato (si chiude da sola con PR-1/PR-2).

**PR-8 — `fn_preventivo_riga_componenti_init`: un segnaposto riceve il valore sbagliato, e la data non è controllata.** *Verificato* il primo (corpo e messaggio), *sospetto* il secondo. **Classe B.**
Fatto: sul prezzo zero di un componente obbligatorio la funzione solleva `E_PARAMETRO_INVALIDO` passando come valore del messaggio `p_riga_id::text`. Il messaggio è «Parametro non valido: %s»: l'operatore legge «Parametro non valido: 1234», dove 1234 è l'id della riga. Il motivo vero («prezzo override deve essere diverso da zero») resta solo nel contesto. Inoltre `p_data_riferimento` non ha guard: con `NULL` `catalogo.fn_distinta_alla_data` non restituisce niente (provato: zero righe) e la funzione solleva `E_DOC_COMPOSITO_BOM_VUOTA` col secondo segnaposto a `NULL`.
Perché: la regola esiste già col suo codice, `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO`, nel trigger `trgfn_componenti_check_prezzo_obbligatorio` montato sulla tabella: il ramo della funzione è una copia peggiore dello stesso controllo. La pagina dichiara la data obbligatoria.
Già noto / deciso: niente trovato. Lo stesso ramo è nelle gemelle di ordine, contratto e DDT (PR-28).
Proposta: togliere il ramo (lo fa il trigger) o sollevare il codice giusto; guard sulla data.

**PR-9 — Se il vocabolario non ha uno stato di accettazione, lo smistamento risponde «il preventivo non è ACCETTATO».** *Verificato* (corpo). **Classe C.**
Fatto: `fn_push_preventivo_a_ordine` legge `script.fn_stato_accettazione_id(...)` e filtra `p.stato_doc_preventivo_id = v_stato_accettato_id`; con `NULL` la riga non si trova e parte `E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO`, la cui frase ha il letterale `ACCETTATO`.
Perché: la gemella `fn_preventivo_proietta_stato_smistamento` sullo stesso caso solleva `E_CONFIG_MANCANTE`; `fn_chiudi_preventivi_scaduti` pure.
Già noto / deciso: niente trovato.
Proposta: lo stesso controllo dei gemelli; nella frase lo stato dal vocabolario.

**PR-10 — `trgfn_preventivi_normalize` non ha un effetto suo.** *Sospetto* (letto su corpo, ordine dei trigger e default; non eseguito). **Classe C.**
Fatto: su `INSERT`, se `numero` è valorizzato e `data` è `NULL`, scrive `script.fn_data_operativa()`. Il trigger è `BEFORE INSERT OR UPDATE` e su `UPDATE` non fa niente. `numero` a quel punto c'è sempre (lo genera prima `trg_preventivi_a10_gen_codice_ins_upd`), e `data` ha già `DEFAULT script.fn_data_operativa()`: resta solo il caso di un `NULL` esplicito.
Perché: la condizione «se il numero è presente» non distingue più niente. Nessun pgTAP lo copre (colonna pgTAP vuota nel fascicolo). La pagina dice ancora `CURRENT_DATE`.
Già noto / deciso: niente trovato.
Proposta: ritirarlo, oppure tenerlo dichiarando che serve solo al `NULL` esplicito, con un test.

Scartate (classe D): l'asimmetria fra `fn_preventivo_ha_residuo_commessa` (plpgsql, con guard sull'id) e `_ordine` (sql, senza guard): nessun chiamante passa `NULL`. `fn_preventivo_proietta_stato_smistamento` è `DEFINER` senza perimetro ed eseguibile dall'app: scrive solo lo stato che i residui già dicono, ed è dichiarato nel COMMENT. `fn_genera_pratica_da_preventivo` ricava l'emittente dal billing account e non dalla testata: il guard `trgfn_doc_guard_emittente_ba` li tiene uguali.

#### DOC-FALSA

**PR-13 — Pagina `fn_preventivo_riga_componenti_init`.** **Classe C.** Quattro affermazioni che il corpo smentisce: (1) «INSERT: `attivo` = `v_comp.obbligatorio` — … FALSE per i componenti opzionali» e «Componenti opzionali … vengono inseriti con `attivo = FALSE`»: il corpo inserisce sempre `TRUE`; (2) «se il resolver fallisce, solleva immediatamente `E_DOC_COMPONENTE_LISTINO_MANCANTE`»: l'handler è stato tolto il 2026-08-07, l'errore del resolver passa col suo codice; (3) «NOT FOUND → raise `E_PARAMETRO_INVALIDO`»: oggi `E_PREVENTIVO_RIGA_NON_TROVATA`; (4) l'override è descritto come mappa `{componente_id: prezzo}` con origine `MANUALE`: oggi passa da `vendite.fn_componente_override`, che accetta anche prezzo con provenienza. Proposta: riscrivere la pagina sul corpo.

**PR-14 — Pagina `preventivi`.** **Classe C.** «è ammessa una sola revisione attiva per numero tramite indice univoco parziale `ux_preventivi_numero_attiva` (`is_revision_attiva = true)`»: la colonna e l'indice non esistono (`to_regclass` nullo, la colonna non è in `information_schema.columns`); la revisione attiva è calcolata in `vw_preventivi`. «Per cambiare l'emittente serve creare una revisione»: la revisione copia l'emittente. Codice `EMITTENTE_NON_MODIFICABILE`: il trigger solleva `E_DOC_EMITTENTE_IMMUTABILE`. Il «Flusso documentale» porta il preventivo accettato in `attivita_fatturabili` «branch PREVENTIVI»: oggi le righe vanno a ordine e a commessa. Cita `vw_preventivi_list`, rimossa. L'elenco delle regole è ripetuto due volte con numeri diversi. Mancano la porta dello stato, il lock fuori bozza, i verbi.

**PR-15 — Pagina `vw_preventivi_riepilogo_iva_dettaglio`.** **Classe C.** «La vista non dichiara `WITH (security_invoker = on)`» e «`vendite.preventivi_riepiloghi_iva` non ha RLS attiva»: oggi `reloptions = {security_invoker=true}` e la tabella ha RLS con la policy `rls_preventivi_riepiloghi_iva_ef_whitelist`. Anche «se le righe cambiano e nessuno rigenera il riepilogo, questa vista continua a mostrare i valori vecchi» descrive un rischio che i tre trigger `z90` delle righe chiudono.

**PR-16 — Pagina `vw_preventivi_righe_smistabili_commessa`.** **Classe C.** Nelle «Note operative»: «una riga la cui unica attivita e' annullata risulta comunque instradata (esclusa) … Decisione di dominio: una riga annullata a valle non riapre il preventivo». Il corpo fa l'opposto dal 2026-10-12 (segmento `LIBERA` = una riga di commessa `ANNULLATA` non occupa), e la stessa pagina lo dice più su. Restano anche la chiave `PREV:<uid>:R:` (oggi `PREVENTIVO:`) e `destinazione_tipo = 'ORDINE'`.

**PR-17 — Pagina `fn_crea_revisione_preventivo`.** **Classe C.** Il riquadro d'apertura: «la revisione e' ora ammessa solo da preventivi in stato `EMESSO` … `can_create_revisione` = true solo per `EMESSO`», smentito dalle «Regole principali» della stessa pagina e dal corpo (anche dallo stato di scadenza). «Non cambia cosa si vende: il push a ordine porta solo i componenti attivi»: falso per PR-3. «Ottimizzazioni»: «dopo l'INSERT bulk delle righe copiate»: le righe si copiano una alla volta. Mancano la copia delle note di riga e la provenienza (`sorgente_*`, `sorgente_riga`), che il COMMENT invece dice.

**PR-18 — Pagina `preventivi_riepiloghi_iva`.** **Classe C.** «`esigibilita` … NULL nei preventivi», «`split_payment` … NULL nei preventivi», «natura/esigibilita/split sempre NULL oggi»: dal 2026-10-01 la funzione li calcola con `script.fn_esigibilita_iva_documento`. «Builder "fattura da preventivo" copia direttamente le righe del riepilogo»: nessun oggetto dell'area lo fa.

**PR-19 — Pagina `fn_cambia_stato_preventivo`.** **Classe C.** «le condizioni dell'emissione: righe attive e totale»: il guard conta la presenza («un totale zero si emette»).

#### DOC-STANTIA

**PR-20 — Pagina `fn_push_preventivo_a_ordine`.** **Classe C.** Ferma a luglio–ottobre: «`documento_origine=(PREVENTIVO, id)`» (oggi la provenienza `sorgente_*`); «`p_fatturazione_trigger` … (default `CONFERMATO`)» (passa `NULL`, lo risolve `trgfn_ordini_normalize`); il «Follow-up BE» su `transiziona_a_evaso_se_smistato` è chiuso (nel backend resta solo nei commenti). Non dice: indirizzi copiati per l'ambito `ORDINE_VENDITA`, override dei componenti, natura di vendita, provenienza del prezzo, note di riga, bersaglio dell'errore. Il COMMENT è aggiornato: la pagina no.

**PR-21 — Pagine `fn_preventivo_ha_residuo_commessa` e `fn_preventivo_ha_residuo_ordine`.** **Classe C.** Tutte e due elencano come consumatore il «Gate EVASO lato BE (`preventivi_service.py`)»: dal 2026-10-12 la regola è `fn_preventivo_proietta_stato_smistamento`, che nessuna delle due nomina. La seconda dice `destinazione_tipo = 'ORDINE'` (oggi `ORDINE_VENDITA`, da `script.fn_natura_e_merce`) e «l'ordine non richiede billing account (diversamente dalla gemella commessa)», differenza sparita il 2026-10-10. La prima descrive il predicato senza `quantita > 0` e `prezzo >= 0`.

**PR-22 — Pagine `fn_ricalcola_riepilogo_iva_preventivo`, `fn_ricalcola_totali_preventivo`, `trgfn_preventivi_righe_ricalcola_totali`.** **Classe C.** La prima: «preventivo senza emittente» e «Senza cliente la coppia esce NULL/NULL» (emittente e billing account sono `NOT NULL`); non dice la guardia `iva_id IS NOT NULL` (riga senza aliquota: imposta zero, fermata all'emissione). La seconda: «Invocata sia direttamente dal backend»: nessun file del backend la chiama. La terza: «Revisione con copia righe → 1 ricalcolo finale»: dal 2026-10-08 un ricalcolo per riga copiata.

**PR-23 — Pagine `preventivi_righe`, `preventivi_righe_componenti`, `preventivi_indirizzi`.** **Classe C.** `preventivi_righe`: «base informativa per la successiva generazione di `attivita_fatturabili` nel ramo PREVENTIVI»; non nomina natura di vendita, provenienza, provenienza del prezzo, lock fuori bozza; l'etichetta `vendite.trgfn_preventivi_righe_guard_pending` punta a un oggetto che oggi è `script.trgfn_righe_guard_pending`. `preventivi_righe_componenti`: tabella dei trigger parziale (mancano lock fuori bozza, prezzo obbligatorio, provenienza del listino, provenienza del prezzo); «in fallback contiene `error`/`sqlstate`» (il fallback è ritirato); non dice che un opzionale si spegne. `preventivi_indirizzi`: `trgfn_tipi_indirizzi_only_allowed('PREVENTIVI')` (oggi `'PREVENTIVO'`); mancano lock fuori bozza, guard dell'origine e «gli indirizzi seguono il cliente».

**PR-24 — Pagine `vw_preventivi_lista` e `vw_preventivi_smistamento`.** **Classe C.** La prima: «`billing_account_id` opzionale per prospect (NULL ammesso)» e la nota «Prospect senza BA» (è `NOT NULL` dal 2026-10-08); «la sorgente intermedia `vw_preventivi` non è invoker» (lo è); non elenca `emittente_ragione_sociale`, `fase`, `pratica_*`. La seconda: «destinazione effettiva `ORDINE`»; la promessa su `righe_residue` di PR-7.

**PR-25 — Minori.** **Classe C.** `trgfn_preventivi_gen_codice`: la pagina dice `BEFORE INSERT` e non che la funzione è generata da `config.sistema_codici` (il trigger è `BEFORE INSERT OR UPDATE OF numero`; il COMMENT lo dice). `trgfn_preventivi_normalize`: «`data = CURRENT_DATE`», «`BEFORE INSERT`». `trgfn_preventivi_guard_annullamento`: lo Scopo dice «se è entrato in una commessa»; la check blocca solo le righe già emesse (con righe non emesse si annulla con la conferma). `fn_preventivo_riga_componenti_preview`: `p_articolo_id` dato come `bigint`, è `uuid`.

#### DOC-MANCANTE

Concetti di dominio, vogliono una pagina:

* **PR-26 — `fn_annulla_preventivo`.** **Classe C.** È il verbo dell'annullo, chiamato dal backend, e la guida lo linka (§3.1). Il COMMENT è completo e può fare da base: conferma dei legami, ritiro, stato dal verbo, porta.

Dettagli interni, basta il COMMENT: nessuno. Tutti gli altri oggetti dell'area hanno una pagina.

#### MORTO

**PR-27 — `vw_preventivi_pratiche`.** *Verificato*. **Classe C.** Nessun lettore nel backend, nel frontend, nei seed, nei corpi delle funzioni (`prosrc`) né in altre viste (`pg_depend`); restano due pgTAP. Il backend trova la pratica del preventivo con una query sua (`preventivi_repository.py`) e la lista con `pratiche.fn_pratica_del_documento`. È l'unica vista `*_pratiche` dello schema. Pagina e COMMENT sono aggiornati al 2026-11-08: viene mantenuta senza essere letta. Proposta: ritirarla, o dire chi la deve leggere.

#### DUPLICATO / BB

**PR-28 — `fn_preventivo_riga_componenti_init` e le tre gemelle (`fn_ordine_…`, `fn_contratto_…`, `fn_ddt_riga_componenti_init`).** **Classe C.** Stessa regola, stesso corpo riga per riga, cambiano tabella e codice del «non trovato». È una famiglia per documento, ma i difetti viaggiano in copia (PR-8 è in tutte) e PR-3 nasce dal fatto che l'init dell'ordine non sa nulla del preventivo. Candidato building block in `script` col nome della tabella come argomento, come già per i trigger dei componenti.

**PR-29 — `trgfn_preventivi_default_valuta`, `trgfn_offerte_commerciali_default_valuta`, `trgfn_contratti_default_valuta`.** **Classe C.** Corpo identico (la pagina lo dice: «corpo identico: cambia solo la tabella»). È il caso già risolto per l'emittente con `script.trgfn_default_emittente_fiscale`. Candidato building block.

**PR-30 — «La riga che conta» è scritta in almeno cinque posti, in tre forme.** **Classe C** (gli effetti sono in PR-1, PR-2, PR-7). `attivo AND quantita > 0` (riepilogo IVA, revisione); `attivo AND quantita > 0 AND prezzo >= 0` (vista dei servizi); `COALESCE(attivo, true)` senza quantità (vista della merce); `attivo` soltanto (pannello smistamento, guard di emissione). Serve una sede sola.

**PR-31 — Il link `ROOT` preventivo → pratica lo scrivono due funzioni.** **Classe C.** `fn_genera_pratica_da_preventivo` (senza `ON CONFLICT`) e `fn_push_preventivo_a_ordine` (con `ON CONFLICT … DO NOTHING`). Stessa riga, due scritture. In più tre viste dell'area cercano il tipo con `config.sorgenti … codice_interno = 'PREVENTIVO' AND attivo` scritto in linea (`vw_preventivi_lista`, `vw_preventivi_pratiche`, `vw_stato_sorgente_preventivo`).

Famiglie volute, non proposte: il verbo di stato per documento (`fn_cambia_stato_preventivo`), la proiezione (`fn_preventivo_proietta_stato_smistamento`, specchio di quella dell'ordine), il resolver di stato della sorgente (`vw_stato_sorgente_preventivo`), il riepilogo IVA per documento (dichiarato «speculare» a quello della fattura).

#### COMMENT

**PR-32 — COMMENT con marche (`rev`, brief, id di changeSet, date) o fatti di sola storia.** **Classe C.** `fn_preventivo_ha_residuo_commessa` (due `rev`, due brief); `fn_preventivo_riga_componenti_init` (dice solo che cosa è cambiato il 2026-08-07, non che cosa fa); `fn_preventivo_riga_componenti_preview` (due `rev`, un brief); `fn_ricalcola_riepilogo_iva_preventivo` (un racconto di venti righe con due `rev` e due brief); `vw_preventivi` («rev 2026-08-28»); `vw_preventivi_righe_smistabili_commessa` (tre `rev`, tre brief); `vw_preventivi_righe_smistabili_ordine` (tre `rev`, tre brief); `vw_preventivi_smistamento` (una `rev`, un brief). Senza marche e giusti: `fn_annulla_preventivo`, `fn_cambia_stato_preventivo`, `fn_chiudi_preventivi_scaduti`, `fn_crea_revisione_preventivo`, `fn_push_preventivo_a_ordine`, i due guard di stato, le viste di lista, dettaglio, smistamento righe e stato sorgente.

**PR-33 — COMMENT e commenti del corpo che dicono il falso o sono guasti.** **Classe C.**
* `fn_ricalcola_riepilogo_iva_preventivo`: «Senza cliente la coppia esce NULL/NULL» (COMMENT) e «`billing_account_id` e' nullable» (corpo): è `NOT NULL`.
* `fn_preventivo_ha_residuo_ordine`: «capability `can_genera_ordine` + gate stato EVASO (D6, brief-preventivi-ordini.md) … gestita da `push_a_commessa`»: il gate è la proiezione, e `push_a_commessa` non è un oggetto.
* `preventivi_indirizzi`: «Snapshot indirizzi collegati alla preventivo; uno per tipo (preventivozione, spedizione, fornitura, residenza). Includere nello snapshot la mail.» È un cerca-e-sostituisci da «fattura», con un promemoria in coda.
* `preventivi`: «Preventivi/offerte con revisioni; una sola revisione attiva per numero»: le offerte hanno la loro tabella, e l'unicità non è un vincolo (è calcolata).
* `trgfn_preventivi_righe_ricalcola_totali`: «transition tables PG 18».
* `vw_preventivi_smistamento`: «Sostituisce `vw_preventivi_stato_fatturazione`» (storia).
* Corpo di `trgfn_preventivi_guard_transizione`: «la regola "documento senza righe" vive ancora nella porta `vendite.fn_cambia_stato_preventivo` e un UPDATE diretto la aggira» (dal 2026-10-25 sta nel guard, come dice lo stesso corpo più sotto) e «`vendite.preventivi_righe` NON HA `riga_nr`» (ce l'ha, `NOT NULL`, con indice unico).
* Corpo di `fn_push_preventivo_a_ordine`: il blocco «E SI CITA PER UID, non per id» seguito dalla correzione «L'ID, non l'uid»; «scarta righe senza articolo» (`articolo_id` è `NOT NULL`).
* Corpo di `fn_crea_revisione_preventivo`: lo «Scopo» parla ancora di «preventivo in stato EMESSO», «stato DRAFT», e di `is_revision_attiva`.
* Corpi di `fn_annulla_preventivo` e `fn_cambia_stato_preventivo`: «rev 2026-10-25, 20261025-43/-50/-77» dentro i passi.

### PR 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `gestione-preventivi.md` §2.2 | **contraddetta** — «La quantità **può essere negativa** (per gestire resi o storni)»: i totali, la revisione e lo smistamento dei servizi scartano la riga negativa (PR-1, PR-2). Materia di D-PR-2 |
| `gestione-preventivi.md` §4.2 | **guida indietro** — «componenti BoM … con FK rimappata sulle nuove righe via `ROW_NUMBER`» (dal 2026-10-08 per identità, e si copiano tutti, anche gli spenti); nello stesso paragrafo dice prima che la data di consegna si copia e poi «⚠️ Non viene copiata nemmeno la **data di consegna richiesta** delle righe»; non nomina note di riga e provenienza |
| `gestione-preventivi.md` §4.3, §4.5, §9.2 | **contraddetta** (in parte) — «la precedente **torna automaticamente la versione valida**» e «l'operatore può accettarla» valgono, ma il database lascia accettare, smistare e revisionare anche la revisione **superata** (PR-4). Materia di D-PR-1 |
| `gestione-preventivi.md` §7.1, §9.2, §9.5 | **guida indietro** — «l'annullamento manuale è ammesso solo da DRAFT», «da EMESSO in poi non esiste un "Annulla"», e nel disegno «(DRAFT → ANNULLATO: annulla solo da bozza)»: la matrice ha `EMESSO → ANNULLATO` e `ACCETTATO → ANNULLATO` manuali, e lo dice la stessa guida al §3.1. In §9.5 il capoverso sull'eliminazione è doppio e le due copie si smentiscono («Neanche una bozza vuota si cancella se … una pratica che la collega» contro «dal 2026-11-08 una pratica collegata non impedisce più l'eliminazione») |
| `gestione-preventivi.md` §8 | **guida indietro** — «natura con destinazione `ORDINE`» (è `ORDINE_VENDITA`). Da verificare col backend: «Non c'è espansione dei compositi in più attività», mentre pagina e COMMENT di `preventivi_righe_componenti` dicono che al push in commessa i prezzi dei componenti si propagano e il classificatore conta i segmenti `#CMP` (sospetto) |
| `gestione-preventivi.md` §10 | **guida indietro** — `E_PRV_REVISIONE_STATO_NON_AMMESSO` e `E_PRV_REVISIONE_BOZZA_ESISTENTE` non sono a catalogo: i codici sono `E_PREV_REVISIONE_…`; «Crea revisione da stato diverso da EMESSO» (anche da SCADUTO); `E_PREV_NOT_FOUND` «riga / componente» (la riga ha `E_PREVENTIVO_RIGA_NON_TROVATA`) |
| `gestione-preventivi.md` §11.2, §12 | **guida indietro** — «Una revisione produce un **nuovo snapshot** ricalcolato sui dati correnti»: la revisione copia prezzi, componenti e indirizzi così come sono (lo dice la stessa guida a §2.4 e §4.2). Glossario: «Revisione … Si crea da EMESSO» |
| `gestione-preventivi.md` §1–§3, §5, §6 | coerente (§3.1 e §3.2 sono allineati a verbi, matrice e guard) |
| `modello-documento-di-vendita.md` §5–§8, §10 | coerente (verbo, porta, permesso sul passaggio, scadenza dal job, revisione «calcolata») |
| `righe-del-documento.md` §5 | coerente (le note di riga viaggiano in revisione e verso l'ordine: `script.fn_note_righe_copia`) |
| `processi-pgagent-funzionali.md` | coerente (riga `vendite.preventivi` del registro delle chiusure, `verbo_chiusura`) |
| `gestione-commesse.md` (riquadro sulla proiezione) | coerente |
| `gestione-ordini.md` §3.5 | coerente (la data richiesta viaggia con la riga) |
| `gestione-degli-indirizzi.md` («Gli indirizzi congelati sui documenti») | coerente |
| `gestione-listini.md` (elenco dei guard) | **guida indietro** (lieve) — nomina `trgfn_preventivi_righe_guard_pending`: l'oggetto è `script.trgfn_righe_guard_pending` |
| `fatturazione.md` (`fatturazione_immediata`), `contratto-guc-app.md` (esempio di policy), `uso-di-obsoleto.md` (tabella dei padri) | coerente, nei soli punti che nominano `vendite.preventivi` |

### PR 4. Domande per Tid

* **D-PR-1 — La revisione superata è un documento su cui si agisce?** Oggi la «versione valida» è calcolata (`vw_preventivi`; scelta dichiarata in guida §4.5 e nel modello §10) e il database non la usa per fermare niente: una rev superata si accetta, si smista, si revisiona (PR-4). Se la regola è «solo la non superata», va nelle check e nei guard; se è voluto che resti libera, va scritto.
* **D-PR-2 — La quantità negativa sul preventivo è ammessa davvero?** Guida §2.2 e pagina `preventivi_righe` dicono di sì; riepilogo IVA, revisione e vista dei servizi la scartano; vista della merce e guard di emissione la contano (PR-1, PR-2, PR-7). Il filtro gemello è stato tolto dal verbo di stato il 2026-07-16. Serve una risposta sola, e poi una sede sola del predicato (PR-30).
* **D-PR-3 — Lo stato del preventivo per generare una pratica resta un controllo del service?** Il COMMENT di `fn_genera_pratica_da_preventivo` lo dichiara («Il controllo dello stato ACCETTATO e' un pre-check del service», nota del 2026-07-08). Gli altri verbi dell'area giudicano lo stato nel database.
* **D-PR-4 — Che cosa porta lo smistamento a ordine di un kit?** D-1 del 2026-10-08 dà per fatto che passino solo i componenti attivi; il codice li riaccende tutti e riprezza gli spenti e quelli a zero (PR-3). Da decidere: lo spento non passa, o passa spento; e se la distinta si rilegge alla data dell'ordine o resta quella del preventivo.
* **D-PR-5 — `vw_preventivi_pratiche` si ritira?** Nessuno la legge (PR-27).


## Rapporto OC — Offerte commerciali e contratti (schema `vendite`)

* Area: offerte commerciali (testata, eccezioni, componenti, indirizzi, utility), contratti (testata, righe, componenti, indirizzi, utility), i verbi di stato, revisione, passaggio a contratto e a ordine, successione e cessazione, canoni e addebiti maturati, anteprime delle righe.
* Oggetti: 64 (32 funzioni, 16 trigger function, 12 tabelle di cui due partizioni, 4 viste).
* Data: 2027-01-02. Sola lettura. Fonti: `OC-corpi.sql` letto per intero (5639 righe); le 53 pagine `manual/` dell'area, lette per intero; `gestione-contratti.md` e `gestione-offerte-commerciali.md` lette per intero; catalogo di dbdev con `q.sh` (colonne, vincoli, indici unici, trigger con argomenti, `config.messaggi_errore`, vocabolari e matrici degli stati); corpi dei vicini (`script.fn_check_articolo_riga_su_contesto`, `script.fn_articolo_riga_contesto`, `script.trgfn_righe_guard_articolo_ammesso`, `vendite.fn_list_contratti_da_pushare`, `vendite.fn_listino_quote_fisse`, `vendite.fn_articolo_erogazioni`, `vendite.fn_get_valuta_id`, `vendite.fn_documento_ritira_legami`, `script.fn_doc_scrivi_stato`).
* Guide principali: `gestione-offerte-commerciali.md`, `gestione-contratti.md`.
* **Non letto per intero**: le altre guide (solo i punti che nominano offerta o contratto); i brief (solo ricerche per parola e qualche paragrafo); `script.fn_available_actions_offerta`, `vendite.fn_ordine_riga_componenti_init`, `vendite.fn_documento_legami` e `vendite.fn_resolve_prezzo_listino_v2_esito` (solo le parti che servono); `vendite.fn_documento_righe_preview` (area TR, non aperta); le schede auto-generate (colonne, vincoli e trigger letti dal catalogo; il testo delle policy solo per `contratti`). Nessun pgTAP lanciato, nessun effetto eseguito: «verificato» vuol dire letto sul corpo o sul catalogo.

### OC 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_annulla_contratto | **manca** | — | ok | vivo | verbo di dominio senza pagina (OC-28); il contratto chiuso per successione non si riapre (OC-5) |
| fn_annulla_offerta | forma: C2-scopo0 C3 C5-firma data | ok | ok | vivo | — |
| fn_articolo_quota_fissa_a_canone | forma: C2-scopo0 C3 | ok | ok | vivo | il COMMENT nomina un trigger che non esiste (OC-36) |
| fn_cambia_stato_contratto | forma: C2-scopo0 C3 C5-firma data | ok | ok | vivo | — |
| fn_cambia_stato_offerta | forma: C2-scopo0 C3 C5-firma data | stantia (lieve) | ok | vivo | manca il controllo dei kit all'emissione (OC-27) |
| fn_canone_periodi | **manca** | — | ok | vivo | regola di dominio (OC-28) |
| fn_cessa_contratti_scaduti | forma: C2-scopo0 C3 C5-firma data | ok | ok | vivo | la chiama il registro delle chiusure |
| fn_cessa_contratto | forma: C2-scopo0 C3 C5-firma data | ok | ok | vivo | i messaggi portano l'id (OC-10) |
| fn_check_contratto_provenienza | forma: C2-scopo-rev C3 data | ok | ok | vivo | — |
| fn_chiudi_contratto_per_successione | forma: C3 C6 data | **falsa** | sospetto | vivo | data passata e permesso non guardati (OC-6); pagina (OC-21) |
| fn_contratti_addebiti_maturati | forma: C3 | **falsa** (un punto) | difetto ereditato | vivo | proiezione di OC-3; «mese di partenza nel meta» (OC-20) |
| fn_contratti_addebiti_maturati_con_provenienza | **manca** | — | **difetto** | vivo | una tantum persa in silenzio (OC-3); pagina (OC-28) |
| fn_contratto_canone_pezzi | **manca** | — | ok | vivo | regola di dominio (OC-28) |
| fn_contratto_kit_componenti | forma: C2-scopo0 C3 | ok | ok | vivo | — |
| fn_contratto_prezzo_scarto | **manca** | — | ok | vivo | dettaglio interno, basta il COMMENT (OC-29) |
| fn_contratto_riga_componenti_init | forma: C2-scopo0 C4 C5-firma C6 data | stantia (lieve) | sospetto | vivo | data non controllata (OC-11); uuid nel messaggio (OC-10); copia (OC-31) |
| fn_contratto_riga_componenti_preview | forma: C2-scopo0 C4 C5-firma C6 data | ok | ok | vivo | quattro copie identiche (OC-30); COMMENT con marche (OC-35) |
| fn_contratto_righe_preview | forma: C2-scopo0 C3 C4 C5-firma C6 data | stantia | ok | vivo | conta 19 e 24 colonne, sono 26 (OC-24) |
| fn_contratto_sovrapposto | forma: C3 C6 data | **falsa** (un punto) | ok | vivo | criterio vecchio nella sezione «Come decide» (OC-22) |
| fn_crea_revisione_offerta | forma: C2-scopo-rev C3 C6 | stantia | **difetto** | vivo | la valuta si perde (OC-1); nessun lucchetto (OC-8); pagina (OC-23) |
| fn_create_contratto | forma: C2-scopo-rev C3 C5-firma C6 | stantia (lieve) | ok | vivo | chiavi ignote scartate in silenzio, dichiarato nel COMMENT; pagina (OC-27) |
| fn_genera_ordine_da_offerta | **manca** | — | **difetto** | vivo | componente spento o a zero (OC-2); pagina (OC-28) |
| fn_get_contratto_attivo | forma: C2-scopo-rev C3 C6 | **falsa** | **difetto** | vivo | un contratto cessato sparisce anche per le date in cui valeva (OC-4, OC-17) |
| fn_offerta_documenti_vivi | **manca** | — | ok | vivo | regola di dominio (OC-28); il COMMENT dimentica un lettore (OC-36) |
| fn_offerta_eccezione_componenti_espansi | **manca** | — | ok | vivo | dettaglio interno (OC-29); dà solo i componenti attivi (OC-2) |
| fn_offerta_eccezione_componenti_init | forma: C2-scopo0 C3 C4 C5-firma C6 data | stantia (lieve) | sospetto | vivo | OC-10, OC-11, OC-27, OC-31 |
| fn_offerta_eccezione_componenti_preview | forma: C2-scopo0 C4 C5-firma C6 data | **falsa** | ok | vivo | la chiave degli override è un'altra (OC-15); copia (OC-30) |
| fn_offerta_proietta_stato_revisione | forma: C2-scopo0 C3 C5-firma data | ok | ok | vivo | legge lo stato senza lucchetto (OC-8) |
| fn_offerta_righe_espanse | forma: C2-scopo0 C3 C4 C5-firma C6 | stantia | ok | vivo | OC-24 |
| fn_offerta_righe_preview | forma: C2-scopo-rev data | **falsa** (un punto) | ok | vivo | il selettore non è `OFFERTA` (OC-19) |
| fn_offerta_scaduta | forma: C2-scopo0 C5-firma C6 | ok | ok | vivo | — |
| fn_push_offerta_a_contratto | ok | **falsa** (due punti) | **difetto** | vivo | OC-1, OC-5, OC-7, OC-9; pagina (OC-16) |
| contratti | ok | **falsa** | ok | vivo | OC-12 |
| contratti_indirizzi | forma: C5-firma data | stantia | ok | vivo | ambito `CONTRATTI` (OC-26) |
| contratti_righe | forma: C3 | stantia | ok | vivo | OC-25 |
| contratti_righe_componenti | forma: C3 C5-firma data | stantia (lieve) | ok | vivo | elenco dei trigger parziale (OC-27) |
| contratti_utilities | forma: C2-scopo-rev C3 data | **falsa** | ok | vivo | «nessun aggiornamento successivo» (OC-13) |
| offerte_commerciali | forma: C2-scopo-rev C3 | **falsa** | ok | vivo | OC-14 |
| offerte_commerciali_eccezioni | forma: C3 | ok | ok | vivo | COMMENT falso (OC-36) |
| offerte_commerciali_eccezioni_componenti | forma: C2-scopo-rev C3 C5-firma data | **falsa** | ok | vivo | chiave degli override (OC-15) |
| offerte_commerciali_indirizzi | forma: C5-firma data | stantia | ok | vivo | ambito `OFFERTE` (OC-26) |
| offerte_commerciali_utilities | forma: C2-scopo-rev C3 data | stantia (lieve) | ok | vivo | la scheda segue il cliente in bozza (OC-27) |
| note_contratto | forma: C5-firma data | ok | ok | vivo | pagina di rimando: basta |
| note_offerte_commerciali | forma: C2-scopo-rev C3 data | stantia | ok | vivo | colonna `target_tipo_nota` inesistente (OC-27) |
| trgfn_contratti_default_valuta | forma: C1 C2-scopo-rev C3 data | **falsa** (un punto) | ok | vivo | OC-18; tre copie (OC-32) |
| trgfn_contratti_freeze_listino_versione | forma: C3 | stantia (lieve) | ok | vivo | OC-27 |
| trgfn_contratti_gen_codice | forma: data | stantia (lieve) | ok | vivo | generata dal registro, la pagina non lo dice (OC-27) |
| trgfn_contratti_guard_rinnovo_emittente_ritirato | ok | ok | ok | vivo | — |
| trgfn_contratti_guard_transizione_stato | forma: C1 C5-firma | ok | ok | vivo | l'id nel messaggio (OC-10) |
| trgfn_contratti_normalize | forma: data | stantia (lieve) | sospetto | vivo (senza effetto proprio) | gemella di PR-10 (OC-33) |
| trgfn_contratti_set_categoria_cliente_snapshot | forma: C1 | ok | ok | vivo | — |
| trgfn_contratti_snapshot_precontrattuali | forma: C2-scopo-rev C3 data | ok | ok | vivo | — |
| trgfn_contratti_utilities_guard_tipo_classe | forma: C1 C2-scopo-rev C3 data | ok | ok | vivo | messaggi con id (OC-10) |
| trgfn_contratti_versione_solo_se_bloccata | **manca** | — | ok | vivo | dettaglio interno (OC-29) |
| trgfn_offerte_commerciali_default_revisione_radice | **manca** | — | ok | vivo | dettaglio interno (OC-29) |
| trgfn_offerte_commerciali_default_valuta | forma: C1 C2-scopo-rev C3 data | ok | ok | vivo | tre copie (OC-32) |
| trgfn_offerte_commerciali_gen_codice | forma: C1 C2-scopo-rev C3 data | stantia (lieve) | ok | vivo | codice d'errore del lock superato (OC-27) |
| trgfn_offerte_commerciali_guard_transizione | ok | stantia | ok | vivo | manca la regola dei kit senza componenti (OC-27) |
| trgfn_offerte_commerciali_revisione | forma: C2-scopo-rev C3 data | ok | ok | vivo | — |
| trgfn_offerte_commerciali_rientro_padre | **manca** | — | ok | vivo | dettaglio interno (OC-29); la guida la linka |
| vw_contratti_lista | ok | ok | ok | vivo | — |
| vw_offerte_commerciali_lista | forma: C2-scopo-rev C3 C6 | stantia (lieve) | ok | vivo | «Listino opzionale» (OC-27) |
| vw_stato_sorgente_contratto | ok | ok | ok | vivo | la legge `script.vw_stato_sorgente` |
| vw_stato_sorgente_offerta | ok | ok | ok | vivo | la legge `script.vw_stato_sorgente` |

### OC 2. Scoperte

#### CODICE

**OC-1 — La valuta dell'offerta si perde nella revisione e nel contratto.** *Verificato* (elenco delle colonne scritte, sui due corpi). **Classe A.**
Fatto: la `INSERT INTO vendite.offerte_commerciali` di `fn_crea_revisione_offerta` e la `INSERT INTO vendite.contratti` di `fn_push_offerta_a_contratto` non nominano `valuta_id`. Il trigger `_a10_default_valuta_ins` la riempie allora da capo con `vendite.fn_get_valuta_id` (billing account, emittente, gestore).
Perché: `offerte_commerciali.valuta_id` si può scegliere alla creazione (è fra i campi ammessi di `offerte_service.py`, e il drawer la ha) e fuori bozza è ferma come parte dell'identità. Un'offerta in una valuta diversa dal default, rivista o trasformata in contratto, cambia valuta senza un errore: i numeri restano, la moneta no. I gemelli la copiano: `fn_genera_ordine_da_offerta` (`v_offerta.valuta_id`) e `fn_crea_revisione_preventivo` (`p.valuta_id`). La guida delle offerte §8.2 promette: «Testata → contratto DRAFT: … emittente fiscale, valuta, metadati». Il COMMENT di `trgfn_contratti_default_valuta` dice «Skip se valorizzato esplicitamente (push da offerta)».
Già noto / deciso: niente trovato (registro; `brief-db-valuta-offerte-contratti.md` introduce la colonna e non parla della copia). Nessun pgTAP di offerta o push guarda la valuta copiata.
Proposta: `valuta_id` nelle due INSERT; un pgTAP con una valuta diversa dal default. Nota per l'area CO: `fn_list_contratti_da_pushare` emette `NULL::integer` come `valuta_id`, quindi la valuta del contratto oggi non scende in commessa.

**OC-2 — Nell'ordine generato dall'offerta un componente spento, o a prezzo zero, rinasce attivo e a listino.** *Verificato* (sui corpi di `fn_genera_ordine_da_offerta`, `fn_offerta_eccezione_componenti_espansi` e `fn_ordine_riga_componenti_init`). **Classe A.**
Fatto: l'espansione dà solo i componenti con `attivo = true`; il verbo passa come override solo quelli con `(c ->> 'prezzo')::numeric <> 0`; `fn_ordine_riga_componenti_init` scorre tutta la distinta alla data dell'ordine e chiede il prezzo al resolver per ogni componente senza override, con `attivo = TRUE`.
Perché: è lo stesso difetto di PR-3. L'offerta ammette l'opzionale spento («una scelta dell'offerta», dice `fn_crea_revisione_offerta`) e l'opzionale a zero, che l'init dell'offerta crea da sé quando il listino non ha il prezzo (`0, 'MANUALE'`; guida §5.2, «offerta permissiva»). Due effetti: il kit costa più di quanto il cliente ha accettato, in silenzio; oppure, per il componente nato a zero perché il listino non lo prezza, il resolver solleva e «Genera ordine» si ferma, mentre la capability lo mostrava acceso (`script.fn_check_righe_offerta_in_ordine` non guarda i componenti). Il passaggio a contratto invece copia i componenti uno a uno, e non ha il difetto.
Già noto / deciso: lo zero è dichiarato nel corpo e nel COMMENT («Come faceva il Python, un componente negoziato a 0 non va negli override e ricade sul resolver»), senza dire che il prezzo cambia. Lo spento non è nominato da nessuna parte. Guida §8.bis: «preservando i **prezzi negoziati/override**».
Proposta: la stessa di PR-3, in un punto solo: l'init dell'ordine riceve l'elenco chiuso dei componenti.

**OC-3 — Una riga una tantum si perde se il contratto finisce, o cessa, prima del giro; e un giro per mese non recupera i mesi saltati.** *Verificato* (corpo). **Classe A.**
Fatto: nel ramo `una_tantum` di `fn_contratti_addebiti_maturati_con_provenienza` il filtro è `c.stato_doc_contratto_id = v_stato_attivo_id AND (c.valido_al IS NULL OR c.valido_al >= COALESCE(p_competenza_mese, oggi)) AND (p_competenza_mese IS NULL OR script.fn_mese_di(valido_dal) = p_competenza_mese)`.
Perché: un contratto attivato e finito, o cessato dall'operatore, prima che il push passi non addebita la sua una tantum: non esce nemmeno fra gli scartati, quindi il Backlog non lo mostra. I canoni dello stesso contratto invece escono: il `ctr` tiene apposta anche i cessati («I CESSATO generano i periodi mancanti»). Col mese indicato, l'una tantum di un mese precedente mai passato non esce, e se il parametro non è il primo del mese l'uguaglianza è sempre falsa, mentre canoni e storni lo normalizzano con `fn_fine_mese_di`. La guida dei contratti §4-bis.2 promette: «si addebita **una volta**, alla data di inizio del contratto»; §4-bis.3: «Un giro saltato … non si perde».
Già noto / deciso: la pagina e `brief-db-contratto-righe-periodiche-in-commessa.md` §6.12 descrivono il ramo «come prima (… contratti ATTIVO)», ereditato dal lister precedente; nessuna motivazione, niente nel registro.
Proposta: stessi stati e stessa data del giro dei canoni (dovuta quando `valido_dal` è arrivato, in ATTIVO e CESSATO; la chiave di segmento evita il doppio). Vedi D-OC-4 per l'inizio futuro.

**OC-4 — Un contratto cessato non dà più il prezzo né il tipo d'uso ai documenti del periodo in cui valeva.** *Verificato* (corpo). **Classe A.**
Fatto: `fn_get_contratto_attivo` chiede `c.validita @> p_data_riferimento AND s.emissione`: lo stato è quello di **adesso**, la data quella del documento.
Perché: contratto con fine 31/12, cessato dal job il primo gennaio. Una riga datata 20 dicembre e prezzata a gennaio non trova il contratto: il resolver scende al listino di categoria, e `fn_get_tipo_utenza_fornitura` perde il tipo d'uso da cui viene l'aliquota. Nessun errore. Le linee guida SQL §7c dicono l'opposto («le date comandano»; «preferire l'elenco degli stati operativi (`stato IN ('ATTIVO','CESSATO')`)»), la pagina `contratti` pure («la logica operativa … **non** filtra per stato»), e la pagina della funzione chiede «quale contratto valeva allora».
Già noto / deciso: il filtro sull'emissione è dichiarato nel COMMENT, ma come traduzione di `ATTIVO` (2026-11-14), senza parlare dei cessati. L'effetto era già stato visto per i soli canoni: `brief-db-listino-versione-chiusa-dalle-date.md` §12 («un contratto cessato prenderebbe il prezzo di categoria»), risolto lì col contratto esplicito. Niente nel registro.
Proposta: D-OC-1. Se vale la §7c, lo stato ammesso è emissione o cessazione, e decide la data.

**OC-5 — Il passaggio a contratto chiude il contratto in corso per far nascere una bozza, e se la bozza si annulla non lo riapre.** *Verificato* (corpi). **Classe A.**
Fatto: con `p_chiudi_contratto_esistente` il push chiama subito `fn_chiudi_contratto_per_successione` (scrive `valido_al`), poi inserisce il contratto in `DRAFT`. Senza la conferma si ferma con `E_CONTRATTO_OVERLAP_ESISTENTE`. `fn_annulla_contratto` conosce come legami l'offerta e le righe di commessa, non il contratto accorciato; `parent_contratto_id` non viene scritto.
Perché: dal giugno 2026 una bozza non partecipa al vincolo di sovrapposizione, proprio per «preparare» la successione (guida contratti §8.2: «un DRAFT sovrapposto a un ATTIVO — sono ammessi (abilita la preparazione delle bozze di successione)»). Il push fa l'opposto: o chiude prima, o non crea. Se la bozza non si attiva mai, il vecchio contratto cessa alla data scritta: i canoni si fermano e si stornano, e nessuno lo dice.
Già noto / deciso: la chiusura al push è la scelta del brief del 2026-05-31 (`brief-db-offerta-push-successione-contratto-overlap.md` §3.4), quando la bozza entrava nel vincolo. `brief-db-contratti-overlap-draft-scope.md` §2.4 (2026-06) sposta la chiusura all'attivazione («close-before-activate, stessa transazione») e non tocca il push.
Proposta: D-OC-2. Chiudere all'attivazione, o almeno registrare il precedente e mostrarlo come legame nell'annullo.

**OC-6 — La successione scrive una data di fine anche nel passato, e senza l'azione che la cessazione chiede.** *Sospetto* (i controlli mancano nel corpo; non ho seguito tutta la strada del backend). **Classe A.**
Fatto: `fn_chiudi_contratto_per_successione` controlla solo che la nuova fine non preceda l'inizio. Non confronta con `script.fn_data_operativa()` e non chiama `script.fn_guard_passaggio`. Il push da cui passa è sotto il permesso dell'offerta (`views_offerte.py`: `model_permission = ("vendite", "offerta_commerciale")`).
Perché: `fn_cessa_contratto` rifiuta la data passata (`E_CONTRATTO_VALIDO_AL_RETROATTIVO`: «non si riscrive la storia del contratto») e chiede `emetti_contratto` «anche per la cessazione programmata (è la stessa decisione)». Un'offerta con `validita_dal` passata accorcia all'indietro un contratto attivo, e il push successivo storna i canoni.
Già noto / deciso: la pagina `fn_cessa_contratto` dice che il rinnovo «scrive la sua data di fine da sé: è già una cessazione programmata»; non parla né di date passate né del permesso. La guida §6.1 lascia comunque modificare `valido_al` in ATTIVO.
Proposta: D-OC-3.

**OC-7 — «Genera contratto» è acceso sulla versione di listino dell'offerta, ma il contratto si giudica su quella di oggi.** *Verificato* (corpi). **Classe B.**
Fatto: `script.fn_available_actions_offerta` accende il pulsante con `script.fn_check_righe_documento('OFFERTA_COMMERCIALE', …)`, che legge la versione congelata. Il push, se i prezzi non sono bloccati, crea il contratto con `listino_versione_id` NULL; il guard di riga `script.trgfn_righe_guard_articolo_ammesso('CONTRATTO', …)` usa allora `fn_listino_versione_operativa`, cioè la versione in vigore oggi o all'inizio del contratto.
Perché: se fra l'emissione e il push esce una versione nuova, un articolo AGGIUNTA che ora è a listino dà `E_CONTRATTO_AGGIUNTA_GIA_IN_LISTINO`, e un OVERRIDE o un'ADESIONE su un articolo uscito dà `E_RIGA_ECCEZIONE_FUORI_LISTINO`. La provenienza della riga esenta solo dal motivo «ritirato». L'operatore ha il pulsante acceso e un rifiuto; l'offerta è accettata e non si modifica: resta solo annullarla.
Già noto / deciso: il commento della capability dice «stesse regole, stesso listino congelato»: era vero fino al 2026-12-17, quando il contratto ha smesso di ereditare la versione. La guida delle offerte §7 dice che i pulsanti si spengono col motivo.
Proposta: la check del push riceve la versione che il contratto userà. Che cosa debba succedere alla riga è D-OC-5.

**OC-8 — Due «Crea revisione» insieme lasciano due revisioni vive della stessa offerta.** *Sospetto* (il ragionamento regge su corpi e indici; non eseguito). **Classe A.**
Fatto: `fn_crea_revisione_offerta` legge lo stato senza `FOR UPDATE`. Non c'è un indice unico su `revisione_padre_id` (solo `ix_offerte_commerciali_revisione_padre`, non unico).
Perché: le due transazioni vedono `EMESSA` e inseriscono ciascuna la rev. N+1. La seconda proiezione aspetta la riga del padre e poi la trova già superata: `trgfn_offerte_commerciali_guard_transizione` esce subito perché lo stato non cambia. Nascono due revisioni con lo stesso numero, tutte e due emissibili e accettabili: è «l'invariante che il dominio non ammette» (commento dello stesso guard). Nel preventivo la stessa gara finisce su un indice unico (PR-6).
Già noto / deciso: niente trovato. Push e genera ordine hanno già il lucchetto sull'offerta (2026-12-15).
Proposta: la testata `FOR UPDATE` in testa al verbo, come i gemelli; valutare un indice unico sul padre per le figlie vive.

**OC-9 — La rete sul vincolo di esclusione nel push non può scattare, e la successione chiude un contratto solo.** *Verificato* (corpo e vincolo). **Classe C.**
Fatto: il blocco `EXCEPTION WHEN exclusion_violation` avvolge l'inserimento di una bozza, e `ex_contratti_no_overlap` vale `WHERE (partecipa_overlap_snapshot)`, cioè né annullato né bozza. `fn_contratto_sovrapposto` ritorna un solo contratto.
Perché: se l'offerta copre due contratti vincolanti, il push ne chiude uno e crea la bozza; l'altro si scopre all'attivazione, col pulsante spento. Non è un dato sbagliato, ma la conferma data dall'operatore non basta.
Già noto / deciso: il blocco è del brief del 2026-05-31, prima che le bozze uscissero dal vincolo.
Proposta: togliere il blocco; decidere il secondo contratto con D-OC-2.

**OC-10 — Messaggi che mostrano un id o un uuid al posto del nome.** *Verificato* (corpi e `config.messaggi_errore`). **Classe B.**
Fatto: le due `…_componenti_init` passano `v_comp.componente_id::text` a «Componente obbligatorio [%s]»: si legge un uuid, mentre il trigger gemello `trgfn_componenti_check_prezzo_obbligatorio` passa il codice dell'articolo. `fn_push_offerta_a_contratto` passa l'id a «L'offerta %s ha gia' generato il contratto», `fn_genera_ordine_da_offerta` allo stesso messaggio passa il codice `OFC-…`. Passano l'id del contratto e non il numero anche `E_CONTRATTO_STATO_TRANSIZIONE_INVALIDA` ed `E_CONTRATTO_NEGOZIATO_PURO_SENZA_RIGHE`. `trgfn_contratti_utilities_guard_tipo_classe` mostra nomi di colonna e id («classe_utenza_id %s appartiene al tipo %s»).
Già noto / deciso: niente trovato.
Proposta: codice o numero, come fanno i gemelli.

**OC-11 — Le due `…_componenti_init` non controllano la data di riferimento.** *Sospetto*. **Classe B.**
Fatto: `p_data_riferimento` NULL non ha un guard; `catalogo.fn_distinta_alla_data` non dà righe e parte `E_DOC_COMPOSITO_BOM_VUOTA` («BoM scaduta o non configurata»).
Già noto / deciso: stessa metà di PR-8. L'altra metà (codice e segnaposto del prezzo zero) qui è già corretta.
Proposta: con PR-8.

Scartate (classe D): `fn_contratti_addebiti_maturati` e `…_con_provenienza` sono `VOLATILE` pur leggendo soltanto; la seconda registra gli errori col nome della prima; i valori in più passati a messaggi senza segnaposto (`E_OFFERTA_PUSH_STATO_NON_AMMESSO`, `E_OFFERTA_REVISIONE_STATO_NON_AMMESSO`) si ignorano; due contratti in vigore per la stessa coppia, scelto l'id più alto, è dichiarato; il vuoto di listino che finisce a metà periodo resta scoperto fino a una versione che ne copra il primo giorno, deciso (`brief-db-listino-versione-chiusa-dalle-date.md` §17.2); un legame di kit chiuso che ferma il contratto è voluto (D-KIT-1). Sulla coppia di variazione del contratto vedi LI-1, sulla coppia AGGIUNTA/ESCLUSIONE vedi LI-5.

#### DOC-FALSA

Tutte *verificate*, tutte **Classe C**.

**OC-12 — Pagina `contratti`.** (1) Il vincolo di sovrapposizione «è **parziale** (`WHERE NOT is_abortito_snapshot`)», due volte: oggi è `partecipa_overlap_snapshot`, e le bozze sono fuori. (2) «la logica operativa (resolver prezzi, lookup attivi) **non** filtra per stato»: `fn_get_contratto_attivo` filtra (OC-4). (3) «`codice_interno='SOSPESO'` esiste in `config.stati_doc_contratti`»: gli stati sono DRAFT, ATTIVO, CESSATO, ANNULLATO. (4) «push da offerta che propaga la valuta dell'offerta» (OC-1). (5) ATTIVO → ATTIVO e DRAFT → DRAFT «sì, no-op»: il verbo risponde `E_DOC_GIA_NELLO_STATO`. (6) «Il guard fa lookup via `codice_interno`» e «Annulla … leggendo `outgoing_action` dal `meta`»: il guard legge le colonne del vocabolario, le azioni stanno nella matrice. Manca ADESIONE nella tabella dei tipi.

**OC-13 — Pagina `contratti_utilities`.** «**nessun aggiornamento successivo** è previsto: eventuali correzioni richiedono un nuovo contratto» e «se non esiste, la tabella resta vuota». In bozza la scheda si corregge, si rifà al cambio di cliente (`trg_contratti_m50_fornitura_segue_cliente_upd`), nasce anche dalle sole chiavi dell'operatore (`fn_create_contratto`) e il push la sovrascrive con quella dell'offerta. La pagina di `trgfn_contratti_snapshot_precontrattuali` lo dice giusto.

**OC-14 — Pagina `offerte_commerciali`.** «il trigger guard blocca il passaggio BOZZA → EMESSA se NULL»: con `listino_versione_id` vuoto il guard congela la versione in vigore; si ferma solo se non ce n'è una. La stessa pagina, più su, dice giusto. Nel push elenca `listino_versione` fra i campi copiati sempre: passa solo a prezzi bloccati.

**OC-15 — Pagine `fn_offerta_eccezione_componenti_preview` e `offerte_commerciali_eccezioni_componenti`.** «L'`articolo_componente_id` restituito è il valore da usare come chiave in `p_componenti_overrides`» e «`articolo_componente_id` … chiave override». Il corpo cerca `v_comp.componente_id::text`. Chi segue la pagina vede i suoi prezzi ignorati, senza errore. La seconda pagina dice anche che «il workflow L3 sulle offerte non è attivo» e che `user_update` è nullable sul contratto (è `NOT NULL`).

**OC-16 — Pagina `fn_push_offerta_a_contratto`.** «Se il vincolo di esclusione scattasse comunque (… sovrapposizioni multiple), l'errore grezzo è ritradotto»: per una bozza non scatta (OC-9). «`E_CONFIG_MANCANTE` | manca lo stato DRAFT dei contratti, o un tipo atteso in `config.sorgenti`»: il corpo non lo solleva; il tipo mancante dà `E_SORG_CONF`. Le «Note di riga» non copiate non sono dette (lo dice la guida delle righe §5).

**OC-17 — Pagina `fn_get_contratto_attivo`.** «quale valeva **alla data che le si passa**» e «Su un documento di sei mesi fa la domanda è «quale contratto valeva allora»»: per un contratto nel frattempo cessato la risposta è NULL (OC-4).

**OC-18 — Pagina `trgfn_contratti_default_valuta`.** «o quando il documento nasce da un push a partire da un altro documento: il valore esplicito vince sempre»: l'unico push che crea un contratto non passa la valuta (OC-1). Diventa vera correggendo il codice.

**OC-19 — Pagina `fn_offerta_righe_preview`.** «con il documento `OFFERTA`»: il corpo passa `OFFERTA_COMMERCIALE`.

**OC-20 — Pagina `fn_contratti_addebiti_maturati`, «Gli storni».** «date, periodicità e mese di partenza scritti nel suo `meta`»: il corpo prende il mese di partenza dalla testata (`c.mese_partenza_canone`), e il `meta` non lo ha. Il risultato è lo stesso, perché fuori bozza la colonna è ferma.

**OC-21 — Pagina `fn_chiudi_contratto_per_successione`.** «su `contratti` non esiste un trigger parlante sulle date»: c'è `trg_contratti_a10_date_validita_ins_upd`. Il trigger `trg_contratti_a10_lock_post_attivazione_upd` non esiste più. «`E_PARAMETRO_INVALIDO` | … oppure contratto inesistente»: è `E_CONTRATTO_NON_TROVATO`. Il ruolo del vincolo nella successione è quello di prima delle bozze escluse.

**OC-22 — Pagina `fn_contratto_sovrapposto`.** «contratto **non abortito** (`NOT is_abortito_snapshot`)» e «il vincolo … garantisce che i contratti non abortiti esistenti non si sovrappongano»: il criterio è `partecipa_overlap_snapshot`, e due bozze si sovrappongono. Il riquadro più sopra lo dice giusto.

#### DOC-STANTIA

Tutte **Classe C**.

**OC-23 — Pagina `fn_crea_revisione_offerta`.** Non dice che si copiano gli indirizzi (2026-10-11), le note di riga (2026-12-09), generazione e mese del canone, né che la valuta non si copia. «`E_CONFIG_MANCANTE` | Stato `BOZZA` non trovato»: lo stato non lo scrive più lei. ACCETTATA è detta terminale.

**OC-24 — Pagine `fn_contratto_righe_preview` e `fn_offerta_righe_espanse`.** La prima: «stesse 19 colonne», «In tutto 24 colonne» (26: mancano `periodicita` e `generazione_canone`); «Contratto ATTIVO (`listino_versione_id IS NOT NULL`)» vale solo a prezzi bloccati; una riga storica dà ancora `MODIFICA` all'esclusione; ADESIONE assente. La seconda: «il guard stato `ACCETTATA` è nella conversione (BE)» (è `fn_genera_ordine_da_offerta`); la Parte 1 non nomina l'ADESIONE, che porta la quantità.

**OC-25 — Pagina `contratti_righe`.** «Contratto ATTIVO (`listino_versione_id IS NOT NULL`): verifica nella versione fissata all'attivazione» (solo a prezzi bloccati). «il codice 452 resta al lock della testata»: la guida lo dà per ritirato. Il «Vedi anche» ha l'etichetta `vendite.regole_fatturazione_articolo`, che non esiste (la tabella è `articolo_regole_fatturazione`).

**OC-26 — Pagine `contratti_indirizzi` e `offerte_commerciali_indirizzi`.** Ambiti `CONTRATTI` e `OFFERTE`: i trigger sono montati con `CONTRATTO` e `OFFERTA_COMMERCIALE`. Mancano il lock fuori bozza, il guard dell'origine e «gli indirizzi seguono il cliente». È la stessa deriva di PR-23.

**OC-27 — Minori.**
* `trgfn_offerte_commerciali_guard_transizione` e `fn_cambia_stato_offerta`: non nominano `script.fn_check_offerta_kit_con_componenti` ed `E_OFFERTA_EMISSIONE_KIT_SENZA_COMPONENTI`; il COMMENT del guard sì.
* `note_offerte_commerciali`: la colonna è `anchor_tipo`, non `target_tipo_nota`; il trigger citato ha un altro nome.
* `vw_offerte_commerciali_lista`: «Listino opzionale … offerte senza listino»: `listino_id` è `NOT NULL`.
* `fn_create_contratto`: «Stato iniziale … se assente ⇒ `E_CONFIG_MANCANTE`» (lo mette il trigger della nascita); non dice dell'indirizzo di default.
* `fn_contratto_riga_componenti_init` e `fn_offerta_eccezione_componenti_init`: l'override è descritto solo come prezzo, origine `MANUALE`; oggi passa da `vendite.fn_componente_override` e può portare la provenienza. La prima cita come esempio `E_PREZZO_LISTINO_NON_TROVATO`, ritirato.
* `contratti_righe_componenti`: elenco dei trigger parziale (mancano prezzo obbligatorio, provenienza del listino e del prezzo); un paragrafo intero sul rinomino di una colonna di maggio.
* `trgfn_contratti_freeze_listino_versione`: il guard di transizione «check componenti PENDING» (oggi quattro check); la nota in coda dice che la versione la dà `fn_listino_versione_in_vigore`, il corpo della pagina `fn_listino_versione_operativa`.
* `trgfn_contratti_gen_codice`: `BEFORE INSERT` (è anche `UPDATE OF numero`), e non dice che la funzione è generata dal registro. `trgfn_offerte_commerciali_gen_codice`: cita `CODICE_NON_MODIFICABILE` (è `E_CODICE_NON_MODIFICABILE`).
* `trgfn_contratti_normalize`: `CURRENT_DATE` (è `script.fn_data_operativa()`).
* `offerte_commerciali_utilities`: «Nessun aggiornamento automatico successivo»: in bozza la scheda segue il cliente (`trg_offerte_commerciali_m50_fornitura_segue_cliente_upd`).

#### DOC-MANCANTE

Concetti di dominio, vogliono una pagina — **OC-28** (**Classe C**). I COMMENT sono completi e fanno da base.

* `fn_annulla_contratto` — il verbo d'annullo, gemello di `fn_annulla_offerta` che la pagina ce l'ha; la guida lo spiega senza linkarlo.
* `fn_genera_ordine_da_offerta` — il verbo, linkato da due guide; è il gemello documentato di `fn_push_offerta_a_contratto`.
* `fn_canone_periodi` — la regola del calendario del canone, linkata dalla guida dei contratti.
* `fn_contratto_canone_pezzi` — il cammino dei periodi su listino, quote e buchi, linkato dalla guida.
* `fn_contratti_addebiti_maturati_con_provenienza` — oggi è la sede della regola; la pagina di `fn_contratti_addebiti_maturati` la descrive come propria. Basta spostare il testo e lasciare là un rimando.
* `fn_offerta_documenti_vivi` — «l'offerta è già trasformata?», linkata da tre pagine.

Dettagli interni, basta il COMMENT — **OC-29** (**Classe C**): `fn_contratto_prezzo_scarto`, `fn_offerta_eccezione_componenti_espansi`, `trgfn_contratti_versione_solo_se_bloccata`, `trgfn_offerte_commerciali_default_revisione_radice`, `trgfn_offerte_commerciali_rientro_padre` (la regola sta nella pagina della proiezione).

#### MORTO

Nessuno. Tutti i 64 oggetti hanno un lettore nel database o nel backend. `fn_cessa_contratti_scaduti` non ha chiamanti per nome nel codice: la chiama il registro `dbops.automazione_chiusura_scadenze` (`verbo_chiusura`).

#### DUPLICATO / BB

**OC-30 — Le anteprime dei componenti: quattro corpi identici.** *Verificato* (confronto dei corpi senza commenti e spazi). **Classe C.** `fn_contratto_riga_componenti_preview`, `fn_offerta_eccezione_componenti_preview`, `fn_preventivo_riga_componenti_preview` e `fn_ordine_riga_componenti_preview` hanno lo stesso corpo; quella della bolla è diversa. Nessuna legge una tabella del suo documento: il nome non cambia niente. Candidato building block più netto delle init, perché non serve nemmeno il nome della tabella.

**OC-31 — Le init dei componenti.** **Classe C.** È PR-28. Le due di quest'area si sono già staccate dalle altre: hanno il codice giusto sul prezzo zero, che ordine e preventivo non hanno, e l'offerta ha in più il ripiego a zero. La copia ha già prodotto regole diverse.

**OC-32 — `trgfn_contratti_default_valuta` e `trgfn_offerte_commerciali_default_valuta`.** **Classe C.** È PR-29.

**OC-33 — `trgfn_contratti_normalize`.** *Sospetto*. **Classe C.** È la gemella di PR-10: `data` ha già il default `script.fn_data_operativa()` ed è `NOT NULL`; resta solo il NULL esplicito. Nessun pgTAP.

**OC-34 — «I pezzi di canone già addebitati» è scritto due volte.** **Classe C.** Il ramo storni di `fn_contratti_addebiti_maturati_con_provenienza` e `fn_contratto_canone_pezzi` ripetono lo stesso predicato su `commesse_attivita` (`!~ '#STO'`, `tipo_movimento = 'NORMALE'`, `quantita > 0`, non annullata). Se divergono, si storna un pezzo che il cammino non conta, o il contrario. Anche la somma del kit (`CASE WHEN count(*) = 0 OR bool_or(…)`) è scritta due volte nella prima.

Famiglie volute, non proposte: il verbo di stato e d'annullo per documento, le viste `vw_stato_sorgente_*`, le viste di lista, `fn_contratto_righe_preview` e `fn_offerta_righe_preview` come ingressi di `fn_documento_righe_preview`, i due `gen_codice` generati.

#### COMMENT

**OC-35 — COMMENT con marche (`rev`, brief, id di changeSet).** **Classe C.** Funzioni: `fn_articolo_quota_fissa_a_canone`, `fn_canone_periodi`, `fn_chiudi_contratto_per_successione`, `fn_contratto_riga_componenti_preview`, `fn_contratto_righe_preview`, `fn_contratto_sovrapposto`, `fn_create_contratto` (sei `rev`, un racconto), `fn_offerta_eccezione_componenti_preview`, `fn_offerta_proietta_stato_revisione`, `fn_offerta_righe_preview`. Trigger function: `trgfn_contratti_snapshot_precontrattuali`, `trgfn_offerte_commerciali_default_revisione_radice`, `trgfn_offerte_commerciali_revisione`, `trgfn_offerte_commerciali_rientro_padre`. Tabelle: `offerte_commerciali`, `offerte_commerciali_eccezioni`, `offerte_commerciali_eccezioni_componenti`, `offerte_commerciali_utilities`, `note_offerte_commerciali`.

**OC-36 — COMMENT e commenti del corpo che dicono il falso.** **Classe C.**
* `offerte_commerciali_eccezioni`: «Mirror fedele di contratti_righe **senza** stato_approvazione_prezzo / pratica_approvazione_prezzo_id» (le ha dal 2026-06-01) e tre tipi di eccezione su quattro.
* `contratti_righe`: «canoni, una tantum, orari, consumi con regole»: è il modello prima delle eccezioni.
* `trgfn_contratti_default_valuta`: «(push da offerta)» (OC-1).
* `fn_articolo_quota_fissa_a_canone`: fra i lettori `vendite.trgfn_listini_righe_guard_periodicita_quota_fissa`, che non esiste (`to_regproc` NULL).
* `fn_offerta_documenti_vivi`: «Sede unica per» tre lettori; manca `script.fn_check_offerta_annullabile`.
* `fn_offerta_righe_preview`: «24 colonne» e il selettore `OFFERTA`, smentiti in coda allo stesso COMMENT.
* `contratti_indirizzi` e `offerte_commerciali_indirizzi`: «Includere nello snapshot la mail» è un promemoria.
* Corpo di `fn_canone_periodi`: «la leggono il lister del push e la dashboard»: la leggono `fn_contratto_canone_pezzi` e il ramo storni.
* Corpo di `fn_chiudi_contratto_per_successione`: «`E_PARAMETRO_INVALIDO`: parametri NULL / contratto inesistente».
* Corpo di `fn_crea_revisione_offerta`: «ACCETTATA/… sono terminali immutabili».
* Corpo di `script.fn_available_actions_offerta` (fuori area): «stesse regole, stesso listino congelato» (OC-7).

### OC 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `gestione-offerte-commerciali.md` §8.2 | **contraddetta** — «Testata → contratto DRAFT: … emittente fiscale, **valuta**, metadati»: la valuta non si copia (OC-1). Nello stesso elenco mancano gli indirizzi |
| `gestione-offerte-commerciali.md` §8.bis | **contraddetta** (in parte) — «preservando i **prezzi negoziati/override**, … con i componenti BoM»: il componente a zero si riprezza, lo spento si riaccende (OC-2) |
| `gestione-offerte-commerciali.md` §1.1, §14 | **guida indietro** — «**entrambe spariscono in modo permanente** (vale anche se il documento generato viene poi annullato)» e, nel glossario, «in modo permanente»: §8.1, §8.bis e §13.4 dicono il contrario, e il codice conta solo i documenti vivi |
| `gestione-offerte-commerciali.md` §7 | **guida indietro** — «Genera contratto» spento col motivo: non copre una versione di listino uscita dopo l'emissione (OC-7) |
| `gestione-offerte-commerciali.md` §9 | **guida indietro** — catena «billing account → soggetto gestore»: manca l'emittente |
| `gestione-offerte-commerciali.md` §4.2, §10, §12, §14 | **guida indietro** — `vw_offerte_commerciali_list` (è `_lista`); «emetti — guard: versione listino fissata e ATTIVA» e «con `listino_versione_id` non valorizzato» (la versione la congela l'emissione); «I tre tipi di eccezione» (sono quattro); ANNULLATA «prima dell'emissione» (anche da ACCETTATA). Le altre parti di §2–§6, §8.3 e §11 sono coerenti |
| `gestione-contratti.md` §9.5 | **contraddetta** — «quando `valido_dal` del nuovo **coincide** con la cessazione del vecchio»: le validità comprendono l'ultimo giorno, quindi la stessa data si sovrappone (provato sul `daterange` `[]`): serve il giorno dopo. «nessun campo è modificabile» contro §6.1 (`valido_al`, CIG, CUP, commessa, note) |
| `gestione-contratti.md` §4-bis.2 | **contraddetta** (in parte) — «si addebita **una volta**»: non se il contratto finisce prima del giro (OC-3) |
| `gestione-contratti.md` §4.1, §4.3 | coerente col corpo («contratto ATTIVO per il BA alla data richiesta»); è la regola di D-OC-1 |
| `gestione-contratti.md` §8.2 | **contraddetta** (in parte) — le bozze di successione sono ammesse, ma il push dall'offerta chiude prima il contratto in corso (OC-5). L'elenco delle condizioni d'attivazione non ha prezzi rifiutati, indirizzi e righe non ammesse |
| `gestione-contratti.md` §2.1, §5.2, nota finale | **guida indietro** — `categoria_cliente_id` (è `categoria_cliente_id_snapshot`); «versione listino fissata al contratto» (solo a prezzi bloccati); l'accettazione del preventivo genera «Commessa → fattura» (anche un ordine) |
| `gestione-contratti.md` §4.4 | coerente come scelta dichiarata: `VALORE_FISSO` in testata lo rifiuta il service, il `CHECK` lo ammette (D-OC-6) |
| `gestione-contratti.md` §1, §3, §4.2, §4-bis.1, §4-bis.3–5, §6, §7 | coerente |
| `gestione-listini.md` (§2.1 quote fisse, §5, punti sul contratto) | coerente nei punti letti; §1, §8.3 e §9 sono indietro sulle modalità A/B/C: già in LI |
| `righe-del-documento.md` §2, §5 | coerente (le note di riga non passano al contratto: dichiarato) |
| `gestione-ordini.md` §2.2, §6.2 | coerente sulle regole. §12.3 **guida indietro**: «l'offerta non potrà più generare un contratto» senza dire «finché l'ordine è vivo» |
| `processi-pgagent-funzionali.md` (`chiusura_scadenze_daily`) | **guida indietro** (lieve) — `SOSPESO` non esiste; «applicabilità operativa … basata su `validita @> data`, non sullo stato»: per il prezzo conta anche lo stato (OC-4) |
| `modello-documento-di-vendita.md` §10 | coerente |
| `distinta-dei-kit.md` §4, §5 | coerente, con D-KIT-1 presa per decisa |
| `automazione-db.md` (`partecipa_overlap_snapshot`), `emittenti-fiscali.md`, `configurazione-liste.md`, `fatturazione.md`, `gestione-preventivi.md` | coerente, nei soli punti che nominano questi oggetti |
| `linee-guida-sql.md` §7c (non nel fascicolo) | **contraddetta** da `fn_get_contratto_attivo` (OC-4) |

### OC 4. Domande per Tid

* **D-OC-1 — Un contratto cessato vale ancora per i documenti datati quando era in vigore?** Le linee guida §7c dicono che comandano le date; `fn_get_contratto_attivo` chiede anche che il contratto sia attivo oggi, e lo dichiara (COMMENT, 2026-11-14). Da questa risposta dipendono prezzo e aliquota (OC-4).
* **D-OC-2 — Quando si chiude il contratto in corso, nella successione dall'offerta?** Oggi al push (brief del 2026-05-31), prima che il nuovo sia attivo; il brief sulle bozze del giugno 2026 ragiona sull'attivazione. E se la bozza si annulla, il vecchio si riapre, o almeno si dice (OC-5, OC-9)?
* **D-OC-3 — La successione può accorciare nel passato, e chi la può chiedere?** La cessazione rifiuta la data passata e chiede `emetti_contratto`; la successione no (OC-6).
* **D-OC-4 — L'una tantum di un contratto che comincia in futuro parte subito?** Senza mese indicato il push la manda appena il contratto è attivo, con competenza futura; i canoni aspettano l'inizio. La guida dice «alla data di inizio del contratto, appena il contratto è attivo» e si legge nei due modi.
* **D-OC-5 — Che cosa succede a un'offerta accettata se il listino cambia prima del contratto?** Un'AGGIUNTA che ora è a listino diventa OVERRIDE, o il push si ferma? Oggi si ferma, col pulsante acceso (OC-7).
* **D-OC-6 — La variazione globale `VALORE_FISSO` si vieta anche nel database?** La guida dei contratti §4.4 la dà per vietata, ma lo fa solo il service; i `CHECK` di contratto e offerta la ammettono.
* **D-OC-7 — Il kit generato dall'offerta verso l'ordine** segue la stessa risposta di D-PR-4 (OC-2).


## Rapporto LI — Listini, prezzi e promo (schema `vendite`)

* Area: listini, versioni, righe, componenti e kit di listino; i verbi della versione (attiva, clona, chiudi, elimina, varia, rettifica); il risolutore del prezzo; la provenienza del prezzo sulle righe dei documenti; le promo.
* Oggetti: 58 (36 funzioni, 14 trigger function, 6 tabelle, 2 viste).
* Data: 2027-01-02. Sola lettura. Fonti: `LI-corpi.sql` letto per intero (3489 righe); catalogo di dbdev via `q.sh` (vincoli, indici, nullabilità, GRANT, `config.messaggi_errore`, `config.codici_errore`, `config.azioni_riga`, `pg_depend`, `pg_get_functiondef`); le 41 pagine `manual/` dell'area (lette per intero, tranne `trgfn_promo_articoli_guard_data_driven`: righe 1-60 e i punti cercati per parola); `gestione-listini.md` per intero; le altre guide nei punti che nominano gli oggetti; `registro-residui-aperti.md`, `collaudo-in-app-listini-e-prezzi.md` §7, i brief cercati per nome.
* Guide principali: `docs/it/guide/gestione-listini.md`; poi `distinta-dei-kit.md`, `unita-di-misura.md`, `tipo-di-business-utility.md`, `uso-di-obsoleto.md`.
* Non eseguito: nessuna funzione è stata chiamata. «Verificato» vuol dire letto sul corpo vivo e sul catalogo.

### LI 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_attiva_versione_listino | forma: C2-scopo0 C3 | stantia (minore) | ok | vivo | la pagina elenca due motivi su quattro (LI-23); preambolo copiato (LI-29) |
| fn_check_listino_provenienza | forma: C2-scopo-rev C3 data | stantia | ok | vivo | non nomina il BB `_emittente` né i documenti (LI-21) |
| fn_check_listino_provenienza_emittente | **manca** | — | ok | vivo | regola di dominio: vuole una pagina (LI-24) |
| fn_clona_versione_listino | forma: C2-scopo0 C3 | ok | ok | vivo | — |
| fn_componente_override | **manca** | — | ok | vivo | adattatore interno: basta il COMMENT (LI-25) |
| fn_documento_listino_operativo | forma: C2-scopo-rev C3 | **falsa** | ok | vivo | la pagina dice `OFFERTA`, il corpo vuole `OFFERTA_COMMERCIALE` (LI-15); nome senza schema nel log (LI-9) |
| fn_elimina_versione_listino | forma: C2-scopo0 C3 data | ok | ok | vivo | COMMENT indietro e con marche (LI-31, LI-32) |
| fn_espandi_listino_versione | forma: C2-scopo0 C4 C5-firma C6 | stantia | **difetto** | vivo | consumatori ritirati (LI-18); prezzo NULL con variazione senza valore (LI-1); formula copiata (LI-26) |
| fn_listini_attivi_uom_non_convertibili | ok | ok | ok | vivo | — |
| fn_listini_in_scadenza_senza_successore | **manca** | — | **difetto** | vivo | un successore con un vuoto spegne l'avviso (LI-4); vuole una pagina (LI-24) |
| fn_listini_selezionabili | **manca** | — | ok | vivo | letta da BE e FE: vuole una pagina (LI-24); COMMENT con marche (LI-32) |
| fn_listino_contratti_senza_prezzi | **manca** | — | ok | vivo | la guida la rimanda: vuole una pagina (LI-24); terza regola del «successore» (LI-28) |
| fn_listino_ha_storia | forma: C1 C2-scopo-rev C3 | ok | ok | vivo | — |
| fn_listino_periodicita_articolo | forma: C2-scopo0 C3 | stantia | ok | vivo | lettore sbagliato in pagina e COMMENT (LI-19, LI-31) |
| fn_listino_quote_fisse | **manca** | — | ok | vivo | regola di dominio, nessun pgTAP la nomina: vuole una pagina (LI-24) |
| fn_listino_versione_alla_data | **manca** | — | ok | vivo | vuole una pagina con `_operativa` (LI-24); COMMENT con un lettore che non la chiama (LI-31) |
| fn_listino_versione_ferma | **manca** | — | ok | vivo | vuole una pagina (LI-24); regola del «successore» (LI-28) |
| fn_listino_versione_in_vigore | forma: C2-scopo-rev C3 | stantia | ok | vivo | consumatori indietro (LI-20); commento del corpo su uno stato CHIUSA che non c'è (LI-9) |
| fn_listino_versione_operativa | **manca** | — | ok | vivo | vuole una pagina (LI-24) |
| fn_listino_versione_riga_uom_non_convertibile | ok | ok | ok | vivo | nessun pgTAP la nomina (la copre `test-listino-uom-periodo-v1` dal guard) |
| fn_listino_versione_stato_visibile | **manca** | — | ok | vivo | la guida la rimanda, BE e FE la leggono: vuole una pagina (LI-24); parole italiane fisse (LI-8) |
| fn_origine_prezzo_ammessa | **manca** | — | ok | vivo | l'elenco unico delle origini: vuole una pagina (LI-24) |
| fn_prezzi_legame_fuori_perimetro_conta | ok | ok | ok | vivo | — |
| fn_prezzi_legame_oltre_la_fine | ok | ok | ok | vivo | — |
| fn_prezzo_listino_a_periodicita | forma: C2-scopo0 | ok | ok | vivo | nessun pgTAP la nomina (la copre `test-canoni-sconto-e-periodicita-v1`) |
| fn_prezzo_resolver_contesto | **manca** | — | ok | vivo | adattatore interno: basta il COMMENT (LI-25) |
| fn_programma_chiusura_versione_listino | forma: C2-scopo0 C3 | ok | ok | vivo | preambolo copiato (LI-29) |
| fn_promo_vincoli_temporali | ok | ok | ok | vivo | — |
| fn_provenienza_prezzo_coerente | **manca** | — | ok | vivo | la regola dei CHECK di dieci tabelle: vuole una pagina (LI-24); letterali ripetuti (LI-30) |
| fn_provenienza_prezzo_esplosa | **manca** | — | ok | vivo | adattatore interno: basta il COMMENT (LI-25); letterali ripetuti (LI-30) |
| fn_resolve_prezzo_listino_v2 | forma: C2-scopo-rev C3 C4 C6 | **falsa** | ok | vivo | pagina vecchia in più punti (LI-16); nome senza schema nel log (LI-9) |
| fn_resolve_prezzo_listino_v2_esito | forma: C2-scopo-rev C3 C5-firma | stantia | **difetto** | vivo | LI-1, LI-2, LI-3, LI-5; messaggi (LI-8); copie interne (LI-26, LI-27); ripiego del percorso rapido: D-LI-2; pagina LI-17 |
| fn_rettifica_riga_listino | forma: C2-scopo0 | ok | ok | vivo | COMMENT con marche (LI-32) |
| fn_tipo_eccezione_porta_prezzo | ok | ok | ok | vivo | — |
| fn_varia_prezzi_versione_listino | forma: C2-scopo0 | ok | ok | vivo | COMMENT con marche (LI-32) |
| fn_versioni_listino_da_chiudere | forma: C2-scopo0 C3 | ok | ok | vivo | — |
| listini | forma: C3 data | **falsa** | sospetto | vivo | colonna `validita` che non c'è, tabella ritirata, job che non la tocca più (LI-14); codice unico fra aziende (LI-6); COMMENT scarno (LI-32) |
| listini_kit | forma: C2-scopo-rev C3 | ok | ok | vivo | COMMENT con marche (LI-32) |
| listini_righe | forma: C3 | **falsa** | ok | vivo | dimensioni opzionali che non esistono (LI-12); COMMENT indietro (LI-31) |
| listini_righe_componenti | forma: C2-scopo0 C4 C5-firma C6 | **falsa** | sospetto | vivo | «DELETE sempre bloccato», origine inesistente (LI-13); prezzo negativo ammesso (LI-3) |
| listini_versioni | forma: C2-scopo-rev C3 C6 | stantia (minore) | ok | vivo | «fotografia immutabile» e motivi dell'attivazione incompleti (LI-23); COMMENT scarno (LI-32) |
| promo_articoli | forma: C2-scopo-rev C3 C6 | **falsa** | **difetto** | vivo | formula col segno opposto (LI-11); senza azienda e senza RLS (LI-2); COMMENT indietro (LI-31) |
| trgfn_componenti_guard_riga_con_prezzo | ok | ok | ok | vivo | — |
| trgfn_listini_guard_spegnimento_storia | forma: C1 C2-scopo-rev C3 data | ok | ok | vivo | — |
| trgfn_listini_guard_tipologia_utility | ok | ok | ok | vivo | COMMENT scarno (LI-32) |
| trgfn_listini_kit_guard | **manca** | — | ok | vivo | è il verbo di `PERIODICITA_KIT_LISTINO`: vuole una pagina (LI-24) |
| trgfn_listini_righe_comp_guard_immutabilita_v5 | forma: C2-scopo0 C3 C4 | stantia (minore) | ok | vivo | la pagina dice fase a10, il trigger è a05 (LI-23) |
| trgfn_listini_righe_guard_stato | ok | ok | ok | vivo | COMMENT falso sul verbo di `VARIA_PREZZI_LISTINO` (LI-31) |
| trgfn_listini_righe_guard_uom_periodo | ok | stantia | ok | vivo | «come rettifica» non è più vero (LI-22) |
| trgfn_listini_versioni_guard_per_stato | forma: C2-scopo0 C3 | ok | ok | vivo | — |
| trgfn_listini_versioni_guard_transizione_stato | forma: C2-scopo0 C3 data | stantia (minore) | ok | vivo | motivi incompleti (LI-23); messaggio con l'id (LI-8) |
| trgfn_listini_versioni_guard_uom_periodo | ok | ok | ok | vivo | — |
| trgfn_promo_articoli_guard_campi_fermi | ok | ok | ok | vivo | messaggi con l'id (LI-8) |
| trgfn_promo_articoli_guard_data_driven | forma: C1 C2-scopo-rev C3 C6 | ok (letta in parte) | **difetto** | vivo | il messaggio dice «o uguale a oggi» per una fine che oggi è ammessa (LI-7) |
| trgfn_riga_documento_guard_listino_provenienza | **manca** | — | ok | vivo | montato su dieci tabelle: vuole una pagina (LI-24) |
| trgfn_riga_documento_provenienza_prezzo | **manca** | — | ok | vivo | vuole una pagina (LI-24); il contesto resta senza prezzo (LI-10, scartata); letterali (LI-30) |
| vw_listini_righe_azioni | forma: C2-scopo0 | ok | ok | vivo | — |
| vw_listini_versioni_azioni | forma: C2-scopo0 C3 | ok | ok | vivo | — |

### LI 2. Scoperte

#### CODICE

**LI-1 — Un contratto con il tipo di variazione e senza il valore dà un prezzo NULL, senza esito.** *Verificato* (corpo e catalogo; effetto non eseguito). **Classe A.**
Fatto: nel nucleo, stadio 1b: `WHEN 'PERCENTUALE' THEN v_prezzo_base * (1 + v_contr_valore_var / 100.0)`, poi `v_origine := 'CONTRATTO_LISTINO'` e uscita con `esito_codice := NULL`. Con il valore NULL il prezzo finale è NULL e l'esito dice «risolto». Lo stesso in `fn_espandi_listino_versione` (`lr.prezzo * (1 + p_valore_var / 100.0)`), che riceve la coppia da `fn_documento_listino_operativo`.
Perché: `vendite.contratti` ha `tipo_variazione_globale` e `valore_variazione_globale` nullable e il solo `chk_contratti_tipo_variazione_globale` (i valori del tipo). Manca il vincolo di coppia che hanno `vendite.offerte_commerciali` (`chk_offerte_variazione_globale_coerenza`) e `anagrafiche.categorie_clienti_listini` (`chk_categ_cli_listini_variazione_coerente`). Nessun trigger dei contratti guarda il valore. La pagina del resolver promette: «Il resolver non restituisce mai `NULL`».
Già noto / deciso: `work-done/2026/brief-db-refactor-contratti-completo.md` (riga 240): «`chk_contratti_variazione_globale_coerente` → drop (era il vincolo che impediva coesistenza variazione + override; ora rilassato)». Il drop ha tolto anche la coerenza della coppia. Nel registro dei residui non c'è.
Proposta: il CHECK di coppia sui contratti, uguale a quello delle offerte; un pgTAP che confronti i tre vincoli.

**LI-2 — Le promo non hanno un'azienda: la promo di una vale per i prezzi di tutte.** *Verificato* (catalogo e corpo). **Classe A.**
Fatto: `vendite.promo_articoli` non ha una colonna di emittente, ha `relrowsecurity = false`, nessuna policy, e `zeroerp_app` ha INSERT, UPDATE, DELETE, SELECT. Il nucleo la cerca solo per `articolo_id`, `uom_id`, `validita @> data`, `attivo`. `ex_promo_articoli_no_overlap` e `uq_promo_articoli_codice` valgono per tutte le aziende insieme.
Perché: i listini hanno il perimetro per emittente dal 2026-09-05 (pagina `listini`: «un operatore di un'azienda vedeva e scriveva i listini, cioè i PREZZI, di tutte le altre»). La promo cambia lo stesso prezzo ed è rimasta fuori: un operatore dell'azienda A scrive una promo che il resolver applica ai clienti dell'azienda B, e occupa il periodo (l'esclusione) anche per B.
Già noto / deciso: in parte. `work-in-progress/analisi-negozio-area-clienti.md` S-4 (classe A) segna `promo_articoli` fra le tabelle senza RLS, ma solo per la lettura dall'area clienti. La dimensione dell'azienda non è decisa da nessuna parte (cercato nei brief e nelle guide).
Proposta: è una decisione di modello (D-LI-1). Se la promo è dell'azienda: colonna, policy, guard di perimetro, e il filtro nel nucleo.

**LI-3 — Niente ferma un prezzo negativo: variazioni senza limite e prezzo del componente senza `>= 0`.** *Sospetto* (catalogo letto, effetto non eseguito). **Classe A.**
Fatto: sul valore delle variazioni c'è solo il vincolo «finito» (`promo_articoli`, `contratti`, `offerte_commerciali`, `categorie_clienti_listini`). Una PERCENTUALE sotto −100, un VALORE_FISSO più grande del prezzo o un PREZZO_FISSO negativo danno `prezzo_finale < 0`, e il nucleo lo rende come risolto. `vendite.listini_righe_componenti.prezzo` ha `NOT NULL` e «finito», non `>= 0` (la riga di listino ha `chk_listini_righe_prezzo`).
Perché: la guida §4 dice «`PREZZO_FISSO` … prezzo assoluto ≥ 0» e «Zero: vietato dal service»: la regola sta nel backend, il modello non la tiene. `commesse_attivita` ha `chk_commesse_attivita_prezzo`: lì il prezzo negativo si ferma con un errore di vincolo, non con un esito del prezzo.
Già noto / deciso: niente trovato. La pagina `promo_articoli` dice che `chk_promo_articoli_valore` è stato tolto il 15-04-2026 per lasciare il segno libero: la scelta riguarda il segno, non il risultato.
Proposta: un esito del nucleo quando il prezzo finale è negativo; il CHECK `>= 0` sul prezzo del componente, o la frase che lo dichiara voluto.

**LI-4 — Il listino in scadenza smette di essere segnalato anche se fra le due versioni resta un vuoto.** *Verificato* (corpo letto). **Classe B.**
Fatto: in `fn_listini_in_scadenza_senza_successore` il successore è `succ.valido_dal > v.valido_al AND succ.validita && daterange(v.valido_al + 1, NULL, '[)')`. La seconda condizione è sempre vera quando vale la prima: non chiede che il successore cominci il giorno dopo. Una versione attivata che comincia tre mesi dopo la fine spegne l'avviso.
Perché: il commento del corpo dice «il successore contiguo nasce il giorno dopo la fine»; la guida §2.1 dice che un vuoto fra due versioni lascia i contratti senza prezzi; `fn_listino_contratti_senza_prezzi` chiede `succ.validita @> x.giorno`. Il pgTAP `test-listini-in-scadenza-senza-successore-v1` prova solo il successore contiguo (L3, L4) e la bozza.
Già noto / deciso: niente trovato (changeSet `20261217-23`, registro dei residui).
Proposta: `succ.validita @> (v.valido_al + 1)`, e un caso di pgTAP col vuoto. Le due regole in una sede (LI-28).

**LI-5 — Lo stadio 1a sceglie una riga di contratto con `LIMIT 1` senza ordine.** *Sospetto*. **Classe A.**
Fatto: `SELECT cr.tipo_eccezione, cr.prezzo_unitario … WHERE contratto_id, articolo_id, attivo, tipo_eccezione <> 'ADESIONE' LIMIT 1`.
Perché: gli indici unici sono due e parziali: `uq_contrighe_one_aggiunta_per_articolo` (AGGIUNTA) e `uq_contrighe_one_eccezione_per_articolo` (OVERRIDE, ESCLUSIONE, ADESIONE). Il modello ammette sullo stesso articolo un'AGGIUNTA e un'ESCLUSIONE (o un OVERRIDE): la prima dà un prezzo, la seconda un esito, e la scelta è quella del piano. Non ho verificato se un guard delle righe di contratto vieta la coppia (l'articolo entra ed esce dal listino fra una versione e l'altra).
Già noto / deciso: la pagina del resolver dice che i `LIMIT 1` sono «difensivi»; di questo non parla.
Proposta: verificare il guard; se la coppia è ammessa, un ordine dichiarato (l'ESCLUSIONE prima).

**LI-6 — Il codice del listino e della promo è unico fra tutte le aziende.** *Sospetto*. **Classe B.**
Fatto: `uq_listini_codice UNIQUE (codice)` e `uq_promo_articoli_codice UNIQUE (codice)`, senza l'emittente.
Perché: la guida §2.1 dice «Un solo listino per ogni quadrupla (utility, tipologia, emittente, codice)», la pagina `listini` «tupla univoca (utility, tipologia, emittente)». Un operatore che sceglie un codice già usato da un'altra azienda riceve un rifiuto su una riga che non vede.
Già noto / deciso: il registro (V-5, «le tabelle col solo `codice`») nomina `listini` e `promo_articoli` per un'altra domanda. Questa non c'è.
Proposta: domanda di modello (D-LI-4).

**LI-7 — `E_PROMO_RETROATTIVA` dice «antecedente o uguale a oggi» anche per la fine, che oggi è ammessa.** *Verificato* (messaggio e corpo). **Classe B.**
Fatto: il messaggio è «il campo %s ha valore %s antecedente o uguale a oggi (%s)». Il guard rifiuta `valido_al < v_min_al`, e `v_min_al` è oggi: la fine uguale a oggi passa.
Perché: chi legge il messaggio sulla fine capisce che oggi non vale, mentre è il modo dichiarato per chiudere una promo in corso.
Già noto / deciso: niente trovato.
Proposta: due frasi (o il minimo ammesso nel messaggio), dal valore di `fn_promo_vincoli_temporali`.

**LI-8 — I messaggi del prezzo parlano per id e con parole ritirate.** *Verificato* (`config.messaggi_errore`, lingua `it`, e i valori passati dal corpo). **Classe B.**
Fatto: `E_ARTICOLO_NON_NEGOZIATO_SU_CONTRATTO_C`: «Contratto %s modalita' C: articolo %s/uom %s non negoziato» (id, uuid, id). `E_PREZZO_LISTINO_RIGA_NON_TROVATA`, `E_CATEGORIA_LISTINO_NON_MAPPATA`, `E_LISTINO_VERSIONE_NON_ATTIVA`, `E_ARTICOLO_ESCLUSO_DA_CONTRATTO` («tipo_eccezione=ESCLUSIONE»): id e uuid. I tre messaggi delle promo ricevono `OLD.id`, non il codice. `E_VERSIONE_STATO_TRANSIZIONE_INVALIDA` riceve l'id e la parola `NULL`. `E_LISTINO_VERSIONE_CAMPO_NON_MODIFICABILE` riceve la parola italiana di `fn_listino_versione_stato_visibile` («in vigore»), fissa nel corpo.
Perché: la guida §2.4 dice «Le vecchie modalità A/B/C non esistono più». I messaggi nuovi dell'area parlano per codice (`E_PREZZO_LISTINO_VERSIONE_BOZZA`: codice della versione e del listino).
Già noto / deciso: niente trovato.
Proposta: un giro sui sei messaggi del nucleo, coi codici al posto degli id.

**LI-9 — Residui nei corpi.** *Verificato*. **Classe C.**
Fatto: nel nucleo `v_bundle_riga_id` è scritto tre volte e mai letto; i commenti «Bug A fix: stato IN ('ATTIVA','CHIUSA')» e «ORDER BY c.id DESC» descrivono codice che non c'è più; in `fn_listino_versione_in_vigore` il commento dice «le date di una CHIUSA sono bloccate» (il vocabolario ha BOZZA e ATTIVA); due righe del nucleo sono senza rientro. `fn_resolve_prezzo_listino_v2`, il nucleo e `fn_documento_listino_operativo` passano al log il nome senza schema; i guard di transizione e delle promo passano `'database'` al posto di `'vendite'`. Marche `rev` e id di changeSet nei corpi di `fn_elimina_versione_listino`, `fn_listini_in_scadenza_senza_successore`, `trgfn_listini_kit_guard`.
Proposta: pulizia al primo giro che tocca il nucleo.

**LI-10 — Senza prezzo il contesto del resolver resta sulla riga.** **Classe D.** Scartata: `trgfn_riga_documento_provenienza_prezzo` azzera origine, versione e riga ma non `prezzo_resolver_context`; chi lo legge (`fn_provenienza_prezzo_esplosa`) lo ignora quando l'origine è NULL.

#### DOC-FALSA

**LI-11 — `promo_articoli`: la formula ha il segno opposto.** **Classe C.**
Pagina: «`PERCENTUALE`: `prezzo_base * (1 - valore_variazione / 100)`», «`VALORE_FISSO`: `prezzo_base - valore_variazione`», «DB conserva solo il valore assoluto». Corpo: `v_prezzo_base * (1 + v_promo_valore_var / 100.0)` e `+`. La stessa pagina, più sopra, dice «negativo=sconto». Chi segue la tabella scrive una maggiorazione al posto di uno sconto. Falsa anche: «si creano due `promo_articoli` con criteri distinti» per due categorie (l'esclusione lo vieta, e la promo non ha la categoria).

**LI-12 — `listini_righe`: descrive il modello di prima del pricing v5.** **Classe C.**
Pagina: «eventualmente specializzati per contesto (BA, utility, emittente fiscale)», «dimensioni opzionali: `billing_account_id`, `utility_id`, `emittente_soggetto_ruolo_id`», «`uq_listini_righe_key_attiva` con coalesce delle dimensioni opzionali», «supporto fallback da combinazioni specifiche a combinazioni generiche». Catalogo: quelle colonne non esistono; l'indice è `(listino_versione_id, articolo_id, uom_id) WHERE attivo`.

**LI-13 — `listini_righe_componenti`: regole di scrittura revocate e un'origine che non esiste.** **Classe C.**
Pagina: «DELETE è sempre bloccato dal trigger di immutabilità: usare `attivo = FALSE`», «UPDATE di `prezzo`, `iva_id`, `validita` è bloccato se la versione è in stato diverso da `BOZZA`», origine «`LISTINO_STANDALONE`». Corpo: in bozza il DELETE passa; fuori dalla bozza è ferma ogni colonna, `attivo` compreso (revoca del 15-11-2026, scritta nella pagina del guard). `fn_origine_prezzo_ammessa` non ha `LISTINO_STANDALONE`. Il DDL riportato non ha `valido_dal` e `valido_al`.

**LI-14 — `listini`: una colonna che non c'è, una tabella ritirata, un job che non la tocca.** **Classe C.**
Pagina: «`validita` | `daterange` NOT NULL, colonna generata da `valido_dal`/`valido_al`» (la tabella non ha date); «Base per mapping contesto (`listini_associazioni`)» (ritirata, lo dice la stessa pagina); «`chiusura_scadenze_daily` tocca ogni notte `vendite.listini_versioni`» (oggi `dbops.automazione_chiusura_scadenze` ha contratti e preventivi, e `dbops.fn_apply_chiusura_scadenze` non nomina la tabella); «tupla univoca (utility, tipologia, emittente)» (l'unico vincolo è sul codice, LI-6).

**LI-15 — `fn_documento_listino_operativo`: il valore dell'argomento è sbagliato.** **Classe C.**
Pagina: «Primo argomento: il documento (`CONTRATTO`, `OFFERTA`)». Corpo: `ELSIF p_documento = 'OFFERTA_COMMERCIALE'`; `OFFERTA` solleva `E_DOC_TIPO_NON_GESTITO`. Indietro anche «Chi la chiede»: nomina `script.fn_check_articolo_riga`, mentre la chiamano `script.fn_articolo_riga_contesto` e `script.trgfn_righe_default_periodicita_da_listino`; non nomina `fn_listino_versione_operativa`, che oggi è la regola.

**LI-16 — `fn_resolve_prezzo_listino_v2`: la pagina è di maggio e contraddice il nucleo in più punti.** **Classe C.**
* «`vendite.promo_articoli` ha `CHECK (valore_variazione > 0 OR tipo_variazione = 'PREZZO_FISSO')` … Convenzione da confermare con il business»: il vincolo non c'è più dal 15-04-2026.
* Tabella degli errori: `E_PREZZO_LISTINO_NON_TROVATO` (ritirato il 2026-08-19; la stessa pagina più sotto dice che il ramo è stato tolto). Mancano `E_PREZZO_LISTINO_VERSIONE_BOZZA` e `E_VENDITE_PRICING_ESITO_ASSENTE`.
* «usa `ORDER BY c.id DESC LIMIT 1`»: il contratto lo sceglie `vendite.fn_get_contratto_attivo`.
* Stadio 1a: non dice che l'ADESIONE è esclusa (`tipo_eccezione <> 'ADESIONE'`).
* «Il resolver non restituisce mai `NULL`» (LI-1). «Tutti via `script.fn_log_and_raise_error`», «nove parametri», «dieci chiamanti», `config.stati_doc_contratti` fra le dipendenze.

#### DOC-STANTIA

**LI-17 — `fn_resolve_prezzo_listino_v2_esito`.** Consumatori diretti: la pagina dice i due del DDT; la chiamano anche `shop.fn_prezzo`, `vendite.fn_contratti_addebiti_maturati_con_provenienza`, `vendite.fn_contratto_kit_componenti` e il backend (`pricing_repository.py`). «Otto esiti» in un punto e «nove casi» in un altro. La sezione del 2026-09-28 parla di versioni «CHIUSE». **Classe C.**

**LI-18 — `fn_espandi_listino_versione`.** Nomina come consumatore `vendite.fn_contratto_righe_preview`, che non esiste più (`to_regproc` NULL). Oggi: `fn_documento_righe_preview`, `fn_offerta_righe_espanse`, `script.fn_articolo_riga_contesto`, `shop.fn_articoli_in_vista`. **Classe C.**

**LI-19 — `fn_listino_periodicita_articolo`.** La tabella dei lettori ha `vendite.fn_contratti_addebiti_maturati`, che non la chiama (né nel corpo né in `pg_depend`): la chiama `…_con_provenienza`. Manca `vendite.fn_listino_quote_fisse`. **Classe C.**

**LI-20 — `fn_listino_versione_in_vigore`.** «Consumatori»: `fn_documento_listino_operativo` e `trgfn_contratti_freeze_listino_versione` oggi passano da `fn_listino_versione_operativa`; mancano `script.fn_check_listino_riga_rettificabile`, `fn_listini_in_scadenza_senza_successore`, `shop.fn_articoli_in_vista`. **Classe C.**

**LI-21 — `fn_check_listino_provenienza`.** Descrive le tre regole come sue. Dal corpo sono di `fn_check_listino_provenienza_emittente`, che vale anche per righe e componenti dei documenti; la pagina non lo nomina. **Classe C.**

**LI-22 — `trgfn_listini_righe_guard_uom_periodo`.** «Lo guarda su un prezzo nuovo (in bozza, o in una versione attiva come rettifica)». Il trigger è `INSERT` e `UPDATE OF attivo`; la rettifica cambia solo il prezzo e non lo fa scattare, e fuori dalla bozza l'INSERT lo ferma il guard di stato. Il COMMENT è giusto. **Classe C.**

**LI-23 — Minori.** `fn_attiva_versione_listino`, `trgfn_listini_versioni_guard_transizione_stato` e `listini_versioni`: i motivi dell'attivazione sono «spenta, senza prezzi», mentre la check ne ha quattro (`E_LISTINO_VERSIONE_QUOTA_FISSA_SENZA_PERIODICITA`, `E_LISTINO_UOM_NON_CONVERTIBILE`). `listini_versioni`: «fotografia immutabile dei prezzi» (c'è la rettifica). `trgfn_listini_righe_comp_guard_immutabilita_v5`: «Fase `_a10_`», il trigger è `_a05_`. **Classe C.**

#### DOC-MANCANTE

**LI-24 — Concetti di dominio, vogliono una pagina (14).**
* `fn_listini_in_scadenza_senza_successore` — la regola dell'avviso, letta dal backend in tre punti.
* `fn_listini_selezionabili` — la tendina dei listini di contratto e offerta.
* `fn_listino_contratti_senza_prezzi` — l'avviso prima di «Chiudi»; la guida la rimanda a `/funzioni/`.
* `fn_listino_versione_stato_visibile` — i quattro stati che l'operatore vede.
* `fn_listino_versione_ferma` — quando una versione non cambia più niente.
* `fn_listino_versione_operativa` e `fn_listino_versione_alla_data` — quale versione dà i prezzi a un documento: una pagina per la coppia.
* `fn_listino_quote_fisse` — le quote fisse di una versione, base dell'addebito.
* `fn_origine_prezzo_ammessa` — l'elenco unico delle origini.
* `fn_provenienza_prezzo_coerente`, `trgfn_riga_documento_provenienza_prezzo`, `trgfn_riga_documento_guard_listino_provenienza`, `fn_check_listino_provenienza_emittente` — la provenienza del prezzo sulle righe dei documenti (dieci tabelle): oggi la regola sta solo nei COMMENT.
* `trgfn_listini_kit_guard` — è il verbo di `PERIODICITA_KIT_LISTINO` in `config.azioni_riga`; gli altri verbi del registro hanno la pagina.

**LI-25 — Dettagli interni, basta il COMMENT (3).** `fn_componente_override`, `fn_prezzo_resolver_contesto`, `fn_provenienza_prezzo_esplosa`: adattatori fra forme, COMMENT giusto.

#### MORTO

Nessun oggetto morto. Una variabile morta: `v_bundle_riga_id` nel nucleo (LI-9).

#### DUPLICATO / BB

**LI-26 — La formula della variazione, quattro copie.** `PERCENTUALE → base * (1 + valore / 100)`, `VALORE_FISSO → base + valore`: tre volte nel nucleo (contratto, categoria, promo) e una in `fn_espandi_listino_versione`. Nessun BB in `script` (cercato per nome e per corpo). Un BB darebbe anche una sede a LI-1 e LI-3. **Classe C.**

**LI-27 — La ricerca «bundle, poi riga» è scritta tre volte nel nucleo** (percorso rapido, stadio 1b, stadio 2), con lo stesso testo. **Classe C.**

**LI-28 — «La versione successiva attivata» ha tre definizioni.** `fn_listino_versione_ferma` (`succ.valido_dal > lv.valido_dal`), `fn_listini_in_scadenza_senza_successore` (`succ.valido_dal > v.valido_al`), `fn_listino_contratti_senza_prezzi` (`succ.valido_dal > lv.valido_dal` e `validita @> giorno`). Le ultime due rispondono alla stessa domanda («il listino è coperto dopo la fine?») in modo diverso: è la radice di LI-4. **Classe B.**

**LI-29 — Il preambolo dei verbi DEFINER è copiato.** `fn_attiva_versione_listino` e `fn_programma_chiusura_versione_listino` hanno lo stesso blocco (riga del listino `FOR NO KEY UPDATE`, versione `FOR UPDATE` nel perimetro, `NOT FOUND`), commenti compresi. **Classe C.**

**LI-30 — «Le origini che non citano un listino» sono un letterale in tre corpi.** `('MANUALE', 'COMPONENTI')` in `fn_provenienza_prezzo_coerente`, `fn_provenienza_prezzo_esplosa`, `trgfn_riga_documento_provenienza_prezzo`. L'elenco delle origini ha una sede (`fn_origine_prezzo_ammessa`); questa distinzione no. **Classe C.**

Famiglie volute, non proposte: `fn_check_listino_provenienza` sopra `…_emittente` (la commessa e i documenti); i tre lati della regola delle unità (`fn_listini_attivi_uom_non_convertibili`, `fn_listino_versione_riga_uom_non_convertibile`, il guard di riga); i tre guard «solo in bozza» di righe, componenti e kit, che sollevano la stessa check.

#### COMMENT

**LI-31 — COMMENT che dicono il falso o sono indietro.** **Classe C.**
* `trgfn_listini_righe_guard_stato`: «E' il verbo delle azioni … e VARIA_PREZZI_LISTINO». In `config.azioni_riga` il verbo è `vendite.fn_varia_prezzi_versione_listino`.
* `fn_listino_versione_alla_data`: fra i lettori `fn_contratti_addebiti_maturati_con_provenienza`, che non la chiama (passa da `fn_contratto_canone_pezzi`).
* `fn_listino_periodicita_articolo`: lettore `vendite.fn_contratti_addebiti_maturati` (è `…_con_provenienza`); mancano `fn_listino_quote_fisse`, `fn_prezzo_listino_a_periodicita`, `script.fn_check_versione_listino_attivabile`.
* `fn_elimina_versione_listino`: «poi componenti, righe e versione»: il corpo cancella prima i kit.
* `listini_righe`: «Prezzi per combinazione dimensionale» (le dimensioni non ci sono più). `promo_articoli`: «STADIO 0 del resolver prezzi v5».

**LI-32 — COMMENT con marche o scarni.** **Classe C.**
* Marche: `fn_elimina_versione_listino` («Brief: brief-modello-documento-vendita §16.11 … Tid 2026-10-28»), `fn_listini_selezionabili` («richiesta F-2.3», «Nasce il 2026-10-08, brief-…»), `fn_listino_periodicita_articolo` («Nasce il 2026-10-31 (20261031-32), brief-…»), `listini_kit` («D-2-bis, decisione B di Tid, 2026-10-31», «Brief: …»), `fn_rettifica_riga_listino` («sviluppo-listini-v3 N6»), `fn_varia_prezzi_versione_listino` («sviluppo-listini-v3 N8a»).
* Scarni: `listini` («Anagrafica listini di vendita.»), `listini_versioni` («Versioni temporali del listino.»), `trgfn_listini_guard_tipologia_utility` (non dice il codice né gli eventi).

### LI 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `gestione-listini.md` §1, §3, §8.3 | **guida indietro**: «modalità A/B/C» («scegliendo modalità A/B/C», «se C: obbligatorie») dopo che §2.4 dice che non esistono più; lo stadio 1 cerca «riga override per (articolo, uom)» (il corpo cerca per articolo e per tipo di eccezione); mancano ESCLUSIONE, ADESIONE, percorso rapido, contratto esplicito |
| `gestione-listini.md` §9 | **guida indietro**: nomina `trgfn_contratti_modalita_c_righe_complete` (non esiste); §6.2 nomina `trgfn_preventivi_righe_guard_pending` (non esiste) |
| `gestione-listini.md` §10 | **guida indietro**: elenca `E_PREZZO_LISTINO_NON_TROVATO` (ritirato il 2026-08-19); mancano `E_PREZZO_LISTINO_VERSIONE_BOZZA`, `E_ARTICOLO_ESCLUSO_DA_CONTRATTO`, `E_LISTINO_VERSIONE_NON_ATTIVA`. **Contraddetta** nella regola «Nessun fallback silenzioso»: il percorso rapido ripiega sulla categoria (D-LI-2) |
| `gestione-listini.md` §2.1 | **contraddetta** su «Un solo listino per ogni quadrupla (utility, tipologia, emittente, codice)»: il vincolo è sul solo codice (LI-6). Sul listino in scadenza la guida è giusta e il codice no (LI-4). Il resto di §2.1 (stati, riapertura, rettifica, clone) è coerente |
| `gestione-listini.md` §2.5, §8.4 | coerente col corpo sulla promo che «batte» (D-LI-3); non dice che la promo vale per tutte le aziende (LI-2) |
| `gestione-listini.md` §4 | **guida indietro**: «`PREZZO_FISSO` … ≥ 0» e «Zero: vietato dal service» sono regole del backend, non del modello (LI-3) |
| `gestione-listini.md` §5, §6, §7 | coerente nei punti che toccano l'area (provenienza del prezzo, origini, kit) |
| `distinta-dei-kit.md` | coerente nei rimandi ai tre oggetti; §4.3 non riletto per intero |
| `unita-di-misura.md` §6 e tabella errori | coerente |
| `tipo-di-business-utility.md` | coerente |
| `uso-di-obsoleto.md` (copia della versione, `listini_kit`) | coerente |
| `gestione-contratti.md` §4.1, riga 312, riga 518 | coerente nei punti letti |
| `gestione-commesse.md` (righe 808-813), `fatturazione.md` (riga 315) | coerente: le otto origini sono quelle di `fn_origine_prezzo_ammessa` |
| `gestione-preventivi.md` | coerente (un solo rimando) |

### LI 4. Domande per Tid

* **D-LI-1 — La promo è di un'azienda o di tutte?** Oggi è di tutte (LI-2): nessuna colonna, nessuna RLS, un'esclusione e un codice comuni. I listini hanno il perimetro dal 2026-09-05. Decisione esistente: nessuna trovata; `analisi-negozio-area-clienti.md` S-4 nota solo la RLS mancante.
* **D-LI-2 — Il percorso rapido ripiega sulla categoria: resta?** Con `p_listino_versione_id_preferito`, se l'articolo non è nella versione (o la versione non esiste) il nucleo passa allo stadio 2 e rende un prezzo del listino di categoria, senza esito. È dichiarato nella pagina del resolver («fallback silenzioso a STADIO 2», 2026-05-20, «pensato per contesti di anteprima»). Contro: la guida §10 («Nessun fallback silenzioso»); il contratto esplicito, dove «un articolo che il listino del contratto non ha è un esito, non un ripiego»; la decisione D-4 del 2026-10-16 (`brief-db-coerenza-listino-della-riga-di-commessa` §6), che per la bozza ha scelto l'esito «perché il ripiego nasconderebbe il chiamante». Oggi lo usano contratti e offerte dal backend.
* **D-LI-3 — La promo batte anche il prezzo negoziato?** Il corpo applica la promo al prezzo base e scarta la variazione del contratto o della categoria; su un OVERRIDE sostituisce il prezzo del cliente. Un cliente con −20% di categoria e una promo −5% paga −5%. È dichiarato (guida §2.5: «batte qualsiasi altro stadio»; pagina `promo_articoli`: «mai su un prezzo già scontato»). La domanda è se vale anche quando la promo peggiora il prezzo.
* **D-LI-4 — Il codice del listino (e della promo) è unico per azienda o in assoluto?** Oggi in assoluto (LI-6), e la guida dice per azienda.
* **D-LI-5 — Il prezzo di un componente di kit può essere negativo?** Il modello lo ammette (LI-3), la riga di listino no. Se è lo sconto di un componente va detto; se no, il CHECK.


## Rapporto OR — Ordini di vendita (schema `vendite`)

* Area: l'ordine con righe, componenti, indirizzi, note e legami di evasione; i verbi di stato, conferma della vendita e annullo; la proiezione dello stato di evasione, il residuo, la situazione della merce; le viste di lista, dettaglio, IVA e azioni.
* Oggetti: 32 (12 funzioni, 6 trigger function, 6 tabelle, 8 viste). Coperti tutti.
* Data: 2027-01-02. Sola lettura. Fonti: `OR-oggetti.tsv`, `OR-corpi.sql` (letto per intero), `OR-guide.txt`; le 24 pagine `manual/` dell'area (lette per intero); catalogo di dbdev con `q.sh` (vincoli, indici, trigger, policy, GRANT, `config.messaggi_errore`, matrice e vocabolario degli stati, corpi delle funzioni di contorno); brief in `work-done/2026` e `registro-residui-aperti.md`; backend e frontend solo per i chiamanti.
* Guide principali: `docs/it/guide/gestione-ordini.md`; poi `negozio-area-clienti.md` §9, `modello-documento-di-vendita.md` §10, `righe-del-documento.md`, `gestione-ddt.md` nei punti sul legame di evasione.

### OR 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_annulla_ordine | **manca** | — | ok | vivo | verbo di dominio senza pagina (OR-20); codice del parametro diverso dal gemello (OR-24) |
| fn_cambia_stato_ordine | forma: C2-scopo0 C3 C5-firma data | ok | ok | vivo | rende `stato_nuovo` = il parametro com'è arrivato (classe D) |
| fn_check_ordine_vendita_confermabile | **manca** | — | ok | vivo | dettaglio interno: basta il COMMENT, che è giusto (OR-21) |
| fn_ordine_conferma_vendita | **manca** | — | ok | vivo | verbo di dominio senza pagina (OR-20); lucchetto preso prima del perimetro (classe D) |
| fn_ordine_ha_residuo_evasione | forma: C2-scopo-rev C3 C5-firma C6 | stantia | ok | vivo | i chiamanti elencati non la chiamano più (OR-15); COMMENT con marche (OR-27); formula copiata (OR-23) |
| fn_ordine_proietta_stato_evasione | **manca** | — | **difetto** | vivo | conferma una bozza senza permesso (OR-1); verbo di processo senza pagina (OR-20) |
| fn_ordine_riga_componenti_init | forma: C2-scopo0 C4 C5-firma C6 data | **falsa** | **difetto** | vivo | pagina falsa in sei punti (OR-7); messaggio povero e regola doppia (OR-4); COMMENT di sola storia (OR-26) |
| fn_ordine_riga_componenti_preview | forma: C2-scopo0 C4 C5-firma C6 data | ok | ok | vivo | nessun pgTAP la nomina; COMMENT con marche (OR-27); famiglia per documento (OR-25) |
| fn_ordine_riga_qta_riconsegna | forma: C2-scopo-rev C3 C5-firma data | stantia | ok | vivo | «letta solo da due» è superato: i lettori sono quattro (OR-15, OR-26) |
| fn_ordine_riga_spedita | **manca** | — | ok | vivo | dettaglio interno: basta il COMMENT (OR-21); COMMENT con marche (OR-27) |
| fn_ricalcola_totali_ordine | forma: C1 C2-scopo-rev C3 C6 data | **falsa** | ok | vivo | «la cancellazione delle righe è bloccata» è falso (OR-13); il backend la nomina solo nei commenti |
| fn_situazione_merce_ordine | forma: C2-scopo-rev C3 C6 | stantia | ok | vivo | «⏳ richiesta BE» già fatta, chiave `ORD:` superata (OR-16) |
| ordini | forma: C3 | **falsa** | — | vivo | BA «nullable», tre policy con lo shop, stati che non esistono; manca la conferma della vendita (OR-8); COMMENT superato (OR-26) |
| ordini_indirizzi | forma: C5-firma C6 data | stantia | — | vivo | elenco «Verifiche / Migliorie» mai chiuso, mancano i guard (OR-17); COMMENT con refusi (OR-28) |
| ordini_righe | ok | **falsa** | **difetto** | vivo | lucchetto fuori bozza descritto com'era (OR-9); prezzo negativo ammesso dal modello (OR-3); stato di riga: già noto (OR-22) |
| ordini_righe_componenti | forma: C5-firma C6 data | **falsa** | — | vivo | «`utility_id` non presente su `ordini`» (OR-10) |
| ordini_righe_fulfillment | forma: C5-firma C6 | **falsa** | sospetto | vivo | nomi di trigger inesistenti, colonna `r.qta`, residuo senza reso (OR-11); il guard non guarda lo stato dell'ordine (OR-6); guide «append-only» (§3) |
| note_ordini | forma: C5-firma data | ok | — | vivo | rimanda a `vendite.note`: giusto così |
| trgfn_ordini_ful_guard_consistenza | forma: C3 | stantia | **difetto** | vivo | messaggio `E_QTA_SUPERA_RESIDUO` falso (OR-2); pagina senza cliente e senza reso (OR-18); COMMENT con marche (OR-27) |
| trgfn_ordini_gen_numero | forma: C2-scopo-rev C3 | ok | ok | vivo | la sequenza `vendite.ordini_numero_seq` che la pagina nomina è orfana (OR-22) |
| trgfn_ordini_guard_transizione | forma: C1 C5-firma | ok | **difetto** | vivo | messaggio `E_ORDINE_TRANSIZIONE_NON_AMMESSA` falso (OR-2) |
| trgfn_ordini_normalize | forma: data | **falsa** | sospetto | vivo | «solo su INSERT, no-op su UPDATE» è falso (OR-12); anno dalla data operativa e non dalla data dell'ordine (OR-5); COMMENT con marche (OR-27) |
| trgfn_ordini_righe_guard_data_consegna_spedita | **manca** | — | ok | vivo | dettaglio interno: la regola sta nella pagina di `ordini_righe` (OR-21) |
| trgfn_ordini_righe_guard_onere_senza_data_consegna | **manca** | — | ok | vivo | dettaglio interno, come sopra (OR-21); COMMENT con marche (OR-27) |
| trgfn_ordini_righe_ricalcola_totali | forma: C1 C2-scopo-rev C3 data | **falsa** | ok | vivo | «DELETE fisico bloccato» è falso (OR-13); nessun pgTAP la nomina |
| vw_ordini_lista | ok | stantia | ok | vivo | «prospect senza billing account», policy dello shop (OR-19) |
| vw_ordini_riepilogo_iva_dettaglio | forma: C1 C2-scopo-rev C3 C6 data | ok | ok | vivo | COMMENT con marche (OR-27) |
| vw_ordini_righe_dettaglio | forma: C2-scopo-rev C3 | ok | ok | vivo | residuo di riga senza l'addendo del reso, come la copia ordine → bolla (OR-23) |
| vw_ordini_righe_iva_base | forma: C1 C2-scopo-rev C3 C6 data | ok | ok | vivo | `quantita > 0` ripete il CHECK (classe D) |
| vw_ordini_vendita_azioni | **manca** | — | ok | vivo | vista letta dal backend, senza pagina (OR-20) |
| vw_situazione_merce_ordine | forma: C1 C2-scopo-rev C3 C6 | **falsa** | ok | vivo | `CURRENT_DATE`, «le righe non hanno controllo di visibilità», «⏳ BE» (OR-14); COMMENT falso e pieno di marche (OR-26, OR-27) |
| vw_stato_sorgente_ordine | ok | ok | ok | vivo | — |

### OR 2. Scoperte

#### CODICE

**OR-1 — La proiezione dell'evasione, chiamata su un ordine in bozza, lo conferma: senza il permesso del passaggio e senza perimetro.** *Verificato* (letto su corpo, matrice e GRANT; l'effetto non è stato eseguito). **Classe A.**
Fatto: `vendite.fn_ordine_proietta_stato_evasione` è `SECURITY DEFINER`, con `EXECUTE` a `zeroerp_app`, e non controlla né il perimetro né lo stato di partenza. Ramo 1: `IF NOT EXISTS (… ordini_righe_fulfillment … merce) THEN v_stato_target_id := script.fn_stato_emissione_id(…)`. Un ordine in bozza non ha legami, quindi la destinazione è lo stato di emissione; lo stato è diverso e la funzione scrive con `script.fn_doc_scrivi_stato`. La porta guarda solo la GUC (`trgfn_doc_stato_solo_dal_verbo` non nomina `manuale`), e il guard di transizione trova `DRAFT → CONFERMATO` attivo nella matrice: applica righe, aliquote e prezzi, ma non il permesso. `script.fn_guard_passaggio`, che rifiuta i passaggi manuali senza l'azione `emetti_ordine`, la chiama solo `fn_cambia_stato_ordine`.
Perché: la matrice marca `DRAFT → CONFERMATO` come `manuale: true` con `azione_processo_codename = emetti_ordine`. Il COMMENT promette che la proiezione è «il verbo dei passaggi di processo dell'ordine (manuale = false nella matrice)»: il corpo non lo verifica. Il modello ammette la chiamata: la funzione è eseguibile dall'applicazione, e i consumatori `INVOKER` (`fn_genera_ddt_da_ordine`, `fn_ddt_riga_ritira_legami`) hanno bisogno di quel GRANT. Che oggi i consumatori la chiamino solo su ordini già confermati non è una garanzia del modello. L'ordine confermato così non ha PDF e non ha passato il permesso.
Già noto / deciso: `brief-modello-documento-vendita.md` (riga `-79`, 2026-10-25) decide che la proiezione è DEFINER e «vale per ogni ordine»: il perimetro aperto è voluto. Sul passaggio manuale raggiunto dalla proiezione: niente trovato, né nel brief né nel registro dei residui. `test-ordine-al-modello-v1.sql` presidia solo che la funzione scriva dalla porta.
Proposta: nella proiezione, prima di scrivere, leggere il passaggio (`script.fn_doc_passaggio`) e non scrivere un passaggio `manuale` (errore `E_DOC_PASSAGGIO_…` o `RETURN`, da decidere: D-OR-1). Un pgTAP col caso: bozza con righe, chiamata diretta, lo stato resta bozza.

**OR-2 — Due messaggi d'errore dicono il falso perché ricevono più valori dei segnaposto; un terzo mostra l'id al posto del numero.** *Verificato* (composti con `script.fn_messaggio_errore_composto`, `STABLE`, con i valori nell'ordine in cui il corpo li passa). **Classe B.**
Fatto:
* `trgfn_ordini_guard_transizione`, Regola 1: passa `NEW.id, v_codice_da, v_codice_a` a «…non ammessa: da %s a %s.». Esce «da 123 a DRAFT»: l'id al posto dello stato di partenza, lo stato di partenza al posto della destinazione.
* `trgfn_ordini_ful_guard_consistenza`, punto 6: passa dieci valori (etichetta e valore, a coppie) a `E_QTA_SUPERA_RESIDUO`, che ha sei segnaposto. Esce «Quantità ordine qta_ordine , quantità evasa10 , qtà nuovaevasa_pre, residuo 7»: il «residuo» mostrato è la quantità già evasa.
* `trgfn_ordini_guard_transizione`, Regola 2: passa `NEW.id, NEW.numero` a «Ordine %s senza righe»: esce l'id, il numero non entra mai.
Perché: `format()` ignora i valori in più, quindi nessun `W_MESSAGGIO_ARITA` viene registrato (scatta solo se i valori non bastano). L'operatore legge una frase falsa senza che niente lo segnali.
Già noto / deciso: niente trovato (registro dei residui, `brief-ordini-azioni-data-driven.md`, `brief-db-be-terzo-lato-presidio-codici.md`). Il presidio statico (test 5 di `test-catalogo-messaggi-errore-completo.sql`) guarda i valori che mancano, non quelli in eccesso.
Proposta: allineare chiamate e messaggi (nel messaggio del residuo togliere le etichette dai valori; nella transizione togliere l'id o aggiungere un segnaposto; nel «senza righe» passare il numero). Vale la pena che il presidio statico guardi anche l'eccesso: è lavoro dell'area degli errori, qui solo segnalato.

**OR-3 — Il prezzo di riga negativo è ammesso dal modello, mentre pagina e guida dicono che non lo è.** *Verificato* (catalogo). **Classe A.**
Fatto: su `vendite.ordini_righe` i CHECK sul prezzo sono due: `chk_ordini_righe_prezzo_unitario_finito` e `chk_ordini_righe_provenienza_prezzo` (`vendite.fn_provenienza_prezzo_coerente`, che non guarda il segno). Nessun trigger montato sulla tabella nomina un prezzo negativo. In tutto lo schema `vendite` non c'è un CHECK `prezzo_unitario >= …`.
Perché: la pagina `ordini_righe.md` dice «`prezzo_unitario` non è negativo: l'omaggio è una quantità positiva a prezzo zero»; la guida `gestione-ordini.md` §3.2 dice «prezzo ≥ 0». La stessa pagina, nelle note di migrazione, ricorda che fino al 2026-06-03 `chk_ordini_v_r_qta_pos` «ripeteva per errore il controllo del prezzo»: corretto quel CHECK, il controllo del prezzo non è rimasto da nessuna parte. Un prezzo negativo entra nei totali e nel riepilogo IVA senza errore.
Già noto / deciso: niente trovato. La guida parla di «vincoli per l'operatore»: se il controllo è solo nel backend, il database non lo fa valere per le altre strade (conversioni, carrello).
Proposta: decidere (D-OR-2). Se la regola vale, un CHECK; se il prezzo negativo serve (uno sconto in riga), correggere pagina e guida.

**OR-4 — `fn_ordine_riga_componenti_init` rifiuta il prezzo zero di un componente obbligatorio con un messaggio che non dice niente, e copia una regola che sta già nel trigger.** *Verificato* (corpo; messaggio composto). **Classe B.**
Fatto: `IF v_prezzo = 0 AND v_comp.obbligatorio THEN … 'E_PARAMETRO_INVALIDO' …, p_riga_id::text`. Il messaggio è «Parametro non valido: %s», e il valore è l'id della riga: esce «Parametro non valido: 77». Sulla tabella il trigger `…_a10_prezzo_obbligatorio_ins_upd` (`script.trgfn_componenti_check_prezzo_obbligatorio`) solleva per la stessa regola `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO`, col codice del componente e il campo. Il controllo nella funzione arriva prima e nasconde quello giusto.
Perché: è la stessa regola in due posti (regola del 2), e vince la copia col messaggio peggiore. Inoltre un override con prezzo `NULL` passa il confronto (`NULL = 0` non è vero) e arriva all'INSERT su una colonna `NOT NULL`: errore grezzo 23502 (sospetto, non eseguito).
Già noto / deciso: niente trovato. La pagina nomina tutti e due i codici senza dire quale vince.
Proposta: togliere il controllo dalla funzione e lasciare il trigger; un errore di dominio per l'override senza prezzo. Le gemelle degli altri documenti vanno guardate insieme (OR-25).

**OR-5 — Con un numero arrivato da fuori, `trgfn_ordini_normalize` mette l'anno della data operativa e non quello della data dell'ordine.** *Sospetto* (letto sul corpo; non eseguito). **Classe A.**
Fatto: Regola 1: `IF NEW.anno IS NULL OR NEW.anno = 0 THEN NEW.anno := EXTRACT(YEAR FROM script.fn_data_operativa())`. Non guarda `NEW.data`.
Perché: `trgfn_ordini_gen_numero` rispetta «un numero fornito da fuori» ed esce senza scrivere l'anno; il trigger di normalizzazione, che gira dopo per nome, lo completa. Il motore dei registri prende l'anno dalla data del documento; qui una data di un altro anno dà un ordine con anno e data che non si parlano, senza errore. L'anno è nella chiave unica `(registro_id, anno, serie, numero)`.
Già noto / deciso: niente trovato. La pagina dice «anno corrente» e «`CURRENT_DATE`», cioè descrive il ramo com'era prima della data operativa (OR-12).
Proposta: l'anno da `NEW.data` quando c'è; oppure dichiarare che il numero da fuori porta sempre il suo anno e rifiutare la coppia incompleta.

**OR-6 — Il guard del legame di evasione non guarda lo stato dell'ordine: lo guarda solo il verbo che copia.** *Sospetto* (corpo e GRANT; non eseguito). **Classe A.**
Fatto: `trgfn_ordini_ful_guard_consistenza` controlla quantità, articolo, unità, cliente, onere intero e residuo. Non controlla che l'ordine sia evadibile. La regola «ordine nello stato di emissione o parzialmente evaso» sta in `script.fn_check_ordine_evadibile`, chiamata solo da `vendite.fn_genera_ddt_da_ordine`. `zeroerp_app` ha `INSERT, UPDATE, DELETE` sulla tabella e la policy dell'operatore è `ALL`.
Perché: il COMMENT del guard dichiara che le sue regole valgono «per ogni porta che scrive il legame (copia, legame a mano, correzione della quantità evasa)». Un legame verso la riga di un ordine in bozza o annullato passa il guard; da lì la riga non si cancella più e la proiezione, se chiamata, si ferma sulla matrice col messaggio di OR-2.
Già noto / deciso: niente trovato. Oggi le due funzioni che inseriscono il legame sono `fn_genera_ddt_da_ordine` e `fn_genera_ddt_riconsegna`: l'effetto dipende dall'esistenza di una terza strada.
Proposta: decidere se la regola sta nel guard (D-OR-3). Se no, dirlo nel COMMENT.

Scartate, classe D (nessun effetto su chi usa): `fn_ordine_conferma_vendita` prende il lucchetto prima di controllare il perimetro (la check subito dopo risponde «non trovato»); `fn_cambia_stato_ordine` rende `stato_nuovo` dal parametro e non dal vocabolario (il codice è già stato risolto per uguaglianza); `v_uom_id` inutilizzata e blocco `BEGIN … END` vuoto in `fn_ordine_riga_componenti_init` (dichiarato nel commento); `partite_con_conto` calcolata e non letta in `fn_situazione_merce_ordine`; `quantita > 0` in `vw_ordini_righe_iva_base` ripete il CHECK; i trigger function dell'area passano `'database'` come area dell'errore al posto di `'vendite'`.

#### DOC-FALSA

**OR-7 — `manual/fn_ordine_riga_componenti_init.md` descrive una funzione che non c'è più.** *Verificato.* **Classe C.**
* «se il resolver fallisce, solleva `E_DOC_COMPONENTE_LISTINO_MANCANTE`»: il gestore è stato tolto il 2026-08-07, l'errore del resolver passa col suo codice.
* «NOT FOUND → raise `E_PARAMETRO_INVALIDO`»: il corpo solleva `E_ORDINE_RIGA_NON_TROVATA`.
* «INSERT: `attivo` = `v_comp.obbligatorio`» e «Componenti opzionali: vengono inseriti con `attivo = FALSE`»: il corpo inserisce sempre `TRUE`.
* «`utility_id` … nullable su `ordini`»: la colonna è `NOT NULL`.
* «Path override: prezzo = valore della mappa, `origine_prezzo = 'MANUALE'`»: l'override passa da `vendite.fn_componente_override` e può portare origine, versione e riga di listino e contesto.
* Il JSON del contesto non è più quello (porta sempre `utility_id` e il contesto del resolver da `vendite.fn_prezzo_resolver_contesto`); la distinta si legge da `catalogo.fn_distinta_alla_data`, non dalla tabella.
Proposta: riscrivere la pagina sul corpo; la tabella «Differenze rispetto ai preventivi» va in una pagina sola della famiglia (OR-25).

**OR-8 — `manual/ordini.md` dà il billing account per facoltativo, elenca una policy che non esiste e stati che non esistono.** *Verificato* (catalogo). **Classe C.**
* «`billing_account_id` — aggancio billing (nullable…)», «skip se BA NULL (a differenza di contratti, qui il BA è nullable)», «gli ordini con `billing_account_id` NULL sono identificati dal solo `soggetto_ruolo_id`»: la colonna è `NOT NULL`.
* «`vendite.ordini` ha ora TRE policy PERMISSIVE» con `rls_ordini_shop` e le vesti `CLIENTE_PORTALE` e `SHOP_CUSTOMER`: le policy sono due (`rls_ordini_cliente_ownership` per la veste `CLIENTE`, `rls_ordini_ef_whitelist`); le due vesti sono ritirate (`architettura-multi-face-auth.md`, riga 125).
* «Stato documento: … (bozza, confermato, spedito, fatturato, annullato)»: il vocabolario ha `DRAFT`, `CONFERMATO`, `PARZIALMENTE_EVASO`, `EVASO`, `ANNULLATO`.
* Indice `ix_ordini_v_statoid`: non esiste (c'è `ix_vendite_ordini_stato_doc_ordine_id`); `uq_ordini_v_anno_serie_numero` è su `(registro_id, anno, serie, numero)`, non su tre colonne.
* «Regole di gestione» 3 e 4 («Cancellazione vietata … vincolo logico», «Cambio valuta ammesso solo finché non esistono righe evase») e la sezione «Totali» («ricalcolo sincrono o tramite job automatico») descrivono regole di un altro tempo: oggi la testata è ferma fuori bozza (`trg_ordini_a05_lock_fuori_bozza_upd`, valuta compresa) e i totali li tiene il trigger delle righe.
* Manca del tutto: la conferma della vendita (`vendita_confermata_at`, `vendita_confermata_da_auth_user_id`, `chk_ordini_vendita_confermata_intera`), il verbo di stato e la porta, `utility_id` obbligatoria, `is_abortito_snapshot`.
Proposta: riscrivere le sezioni RLS, cliente, stato, totali e regole; aggiungere la conferma della vendita.

**OR-9 — `manual/ordini_righe.md` dice che inserimento e modifica fuori bozza sono aperti, e che lo stato lo riallinea un trigger.** *Verificato* (`pg_get_triggerdef`). **Classe C.**
* «`trg_ordini_righe_a05_doc_righe_lock_fuori_bozza_dlt` … Inserimento e modifica restano **aperti di proposito** … il verbo che la governa non esiste ancora»: il trigger oggi è `…_ins_upd_dlt`, `BEFORE INSERT OR DELETE OR UPDATE`, con la sola `data_consegna_confermata` ammessa in `CONFERMATO` e `PARZIALMENTE_EVASO`.
* «Lo stato della testata lo riallinea il trigger del fulfillment»: sulla tabella dei legami non c'è un trigger che scrive lo stato; lo fa `fn_ordine_proietta_stato_evasione`, chiamata dai verbi.
* «`prezzo_unitario` non è negativo»: vedi OR-3.
Proposta: correggere i tre punti; il primo è quello che inganna di più chi legge.

**OR-10 — `manual/ordini_righe_componenti.md`: «`utility_id` sulla testata … ❌ Non presente su `ordini`».** *Verificato.* **Classe C.**
Fatto: `vendite.ordini.utility_id` esiste ed è `NOT NULL`; `fn_ordine_riga_componenti_init` la legge e la passa al resolver. Nella stessa pagina: «`prezzo_resolver_context` … in fallback contiene `error`/`sqlstate`» (il ripiego non c'è più) e la tabella dei trigger elenca 9 trigger su 17 (mancano il lucchetto fuori bozza, il prezzo obbligatorio, la provenienza del prezzo e del listino, i padri esistenti).
Proposta: togliere la riga, aggiornare contesto e trigger (o rimandare alla scheda auto-generata).

**OR-11 — `manual/ordini_righe_fulfillment.md` nomina un trigger e una funzione che non esistono, una colonna che non esiste e un residuo senza reso.** *Verificato.* **Classe C.**
* «`trg_ordini_a10_ins_upd_ful_guard_consistenza` → `vendite.trgfn_a10_ins_upd_ordini_ful_guard_consistenza()`»: i nomi veri sono `trg_ordini_righe_fulfillment_a10_guard_consistenza_ins_upd` e `vendite.trgfn_ordini_ful_guard_consistenza`.
* La query «Residuo per riga d'ordine» usa `r.qta`: la colonna è `quantita`.
* «residuo … `qta_ordine - Σ qta_evasa`» e «impedisce che `Σ qta_evasa` superi `qta_ordine`»: il residuo ha l'addendo del reso (`fn_ordine_riga_qta_riconsegna`), e con una ri-consegna la somma evasa supera l'ordinato per regola.
* Mancano: il cliente uguale (`E_DOC_CLIENTE_DIVERSO_DA_SORGENTE`), l'onere intero, il guard del legame (`trgfn_ddt_riga_legame_guard`), il lucchetto sulla bolla in bozza. Le sezioni «Checklist» e «Migliorie puntuali» sono appunti di lavoro.
Proposta: riscrivere regole e trigger sul corpo, togliere query e appunti.

**OR-12 — `manual/trgfn_ordini_normalize.md`: «Tutte le regole operano solo su `INSERT`» e «su `UPDATE` è un no-op».** *Verificato* (corpo). **Classe C.**
Fatto: la Regola 3 (ruolo del cliente e utility dal billing account, con `script.fn_cliente_dal_billing_account`, errore `E_DOC_CLIENTE_DIVERSO_DA_BA`) gira su INSERT e su un UPDATE che tocca utility, ruolo o billing account. La pagina non la nomina. Dice anche «eredita il `fatturazione_trigger` dal billing account» senza la precedenza testata → billing account → `CONFERMATO`, «`CURRENT_DATE`» dove il corpo usa `script.fn_data_operativa()`, e «il lock in fase `a10`» dove il trigger è `_a03_`.
Proposta: riscrivere le regole (tre, non due).

**OR-13 — Due pagine dicono che la cancellazione fisica di una riga d'ordine è bloccata.** *Verificato* (corpo di `vendite.trgfn_dlt_block_ordrig_ddtrig`). **Classe C.**
Fatto: `fn_ricalcola_totali_ordine.md` («l'hard-delete di `vendite.ordini_righe` è bloccato dal guard `trg_ordini_righe_a10_block_dlt`») e `trgfn_ordini_righe_ricalcola_totali.md` («DELETE fisico → bloccato dal guard `_a10_`», «registrato per completezza»). Il guard rifiuta solo la riga che ha legami di evasione o righe di reso; una riga di un ordine in bozza si cancella (lo dice `ordini_righe.md`, e c'è il trigger che rinumera dopo la cancellazione). Il ricalcolo dopo DELETE è un caso ordinario.
Proposta: correggere le due note.

**OR-14 — `manual/vw_situazione_merce_ordine.md`: il ritardo «conta con `CURRENT_DATE`», e «le righe d'ordine da sole non hanno un controllo di visibilità».** *Verificato.* **Classe C.**
* «`giorni_ritardo` conta con la data della **sessione** (`CURRENT_DATE`)»: il corpo usa `script.fn_data_operativa()`.
* «Il legame con `vendite.ordini` … è l'unica cosa che fa applicare il controllo di visibilità. Le righe d'ordine da sole non ne hanno uno»: `vendite.ordini_righe` ha RLS con due policy.
* «⏳ La riga di SQL nel repository è la richiesta BE del brief; finché resta sulla vista…»: il backend chiama già la funzione (`vendite_repository.py`, `list_situazione_merce_ordine`).
* I conteggi usati come motivo («Su 89 righe d'ordine su 107», «su 107 righe, 60 erano su ordini in bozza», «Oggi non succede mai») sono misure datate scritte come ragioni.
Proposta: correggere i tre fatti; togliere i conteggi o datarli.

#### DOC-STANTIA

**OR-15 — Le pagine del residuo elencano i lettori di prima.** *Verificato* (`pg_depend`, corpi). **Classe C.**
`fn_ordine_ha_residuo_evasione.md`: «il gate con cui `fn_genera_ddt_da_ordine`, `fn_conferma_reso` e `fn_genera_ddt_riconsegna` proiettano lo stato»: oggi la chiama solo `fn_ordine_proietta_stato_evasione`, che la pagina non nomina. `fn_ordine_riga_qta_riconsegna.md`: «letta **solo** dal residuo ordine e dal guard fulfillment», «La formula del residuo vive in **due** consumatori»: oggi la leggono anche `fn_situazione_merce_ordine` e `vw_dash_fatturazione_ordini`.

**OR-16 — `manual/fn_situazione_merce_ordine.md`: «⏳ richiesta BE nel brief … oggi legge la vista».** *Verificato.* **Classe C.**
Il backend chiama la funzione. La chiave del fatturato è scritta `ORD:<uid>:R:<riga>`: `script.fn_segment_key` rende `ORDINE_VENDITA:<uid>:R:<id>`.

**OR-17 — `manual/ordini_indirizzi.md` tiene un elenco «Verifiche / Migliorie» e non dice le regole.** *Verificato.* **Classe C.**
Il punto 1 (refusi del COMMENT) è ancora vero (OR-28), i punti 2-4 sono appunti. Mancano il guard del cliente (`trgfn_doc_indirizzi_guard_cliente`) e il lucchetto fuori bozza. L'indice unico si chiama `uq_ordini_indirizzi_uno_per_tipo`.

**OR-18 — `manual/trgfn_ordini_ful_guard_consistenza.md` non ha il cliente né il reso.** *Verificato.* **Classe C.**
Mancano il punto 5-bis (`E_DOC_CLIENTE_DIVERSO_DA_SORGENTE`, 2026-10-09) e l'addendo della ri-consegna nel residuo; i codici d'errore non sono elencati.

**OR-19 — `manual/vw_ordini_lista.md`: «i prospect senza billing account (`ba_codice` resta vuoto)» e le policy «(operatore, portale, shop)».** *Verificato.* **Classe C.**
Il billing account è obbligatorio; la policy dello shop non c'è.

#### DOC-MANCANTE

**OR-20 — Concetti di dominio, vogliono una pagina** (classe C):
* `fn_annulla_ordine` — il verbo d'annullo con la conferma dei legami; lo chiama il backend.
* `fn_ordine_conferma_vendita` — il verbo della vendita al cliente sospeso; due guide rimandano alla sua scheda.
* `fn_ordine_proietta_stato_evasione` — il verbo di processo dell'ordine: lo nominano la guida, il modello del documento e cinque pagine.
* `vw_ordini_vendita_azioni` — la vista che il backend legge per il pulsante «Conferma la vendita».

**OR-21 — Dettagli interni, basta il COMMENT** (classe D; i COMMENT ci sono e dicono il vero):
* `fn_check_ordine_vendita_confermabile` — la check del verbo: va raccontata nella pagina del verbo.
* `fn_ordine_riga_spedita` — lettore del guard della data confermata.
* `trgfn_ordini_righe_guard_data_consegna_spedita`, `trgfn_ordini_righe_guard_onere_senza_data_consegna` — la regola sta già in `ordini_righe.md`, §«Che cosa la ferma».

#### MORTO

**OR-22 — Nessun oggetto dell'elenco è morto. Due resti fuori elenco.** **Classe C.**
* Sequenza `vendite.ordini_numero_seq`: esiste, nessuna colonna la usa come default (`pg_depend` vuoto) e nessuna funzione la nomina. La pagina di `trgfn_ordini_gen_numero` dice che «non è più il contatore». *Verificato.* Proposta: ritirarla.
* Colonna `vendite.ordini_righe.stato_doc_ordine_id`: la scrivono solo `fn_push_preventivo_a_ordine` e `shop.fn_carrello_conferma` alla nascita, nessuno la aggiorna. **Già noto: «lo stato sulla riga d'ordine» (V-8, classe C) nel `registro-residui-aperti.md`.**

#### DUPLICATO / BB

**OR-23 — Il residuo di una riga d'ordine è scritto sei volte, in due versioni.** *Verificato* (corpi, `pg_depend`). **Classe C** (diventa A il giorno in cui una copia cambia da sola).
Con l'addendo del reso (`quantita − Σ qta_evasa + fn_ordine_riga_qta_riconsegna`): `fn_ordine_ha_residuo_evasione`, `trgfn_ordini_ful_guard_consistenza`, `fn_situazione_merce_ordine` (`da_spedire`), `vw_dash_fatturazione_ordini` (`valore_riga_residua`). Senza l'addendo (`quantita − Σ qta_evasa`): `vw_ordini_righe_dettaglio` (`qta_residua_operativa`, letta dal dialog «Genera DDT») e `fn_genera_ddt_da_ordine`. Il building block esiste solo per l'addendo.
Già noto / deciso: la pagina di `fn_ordine_riga_qta_riconsegna` dichiara voluto l'helper dell'addendo; la pagina di `vw_situazione_merce_ordine` dichiara che `da_spedire` usa «la formula che c'è già». Che dialog e copia usino il residuo senza reso è coerente fra loro (la ri-consegna ha il suo verbo), ma non è scritto da nessuna parte.
Proposta: un lettore solo del residuo di riga, con un parametro o due nomi per le due versioni; e una frase nella guida che dica perché sono due (D-OR-4).

**OR-24 — Lo stesso controllo «id obbligatorio e maggiore di zero» solleva tre codici diversi nella stessa area.** *Verificato.* **Classe C.**
`E_VALIDAZIONE` (`fn_ordine_ha_residuo_evasione`, `fn_ordine_riga_qta_riconsegna`), `E_PARAMETRO_INVALIDO` (`fn_cambia_stato_ordine`, `fn_ricalcola_totali_ordine`, `fn_ordine_riga_componenti_init`), `E_VENDITE_CHIAMATA_NON_VALIDA` (`fn_annulla_ordine`, `fn_ordine_proietta_stato_evasione`). I due verbi gemelli, annullo e cambio di stato, ne usano due diversi. Proposta: il codice tecnico più recente in tutta l'area; ha una ricaduta sulle policy d'errore del backend, da scrivere nel brief.

**OR-25 — I componenti del kit: `init` e `preview` copiati per documento.** **Classe C.** Famiglia per documento (preventivo, ordine, contratto, bolla). Il commento nel corpo di `fn_ordine_riga_componenti_init` dice che la gemella del contratto aveva «stessa forma, stesso difetto»: la copia ha già prodotto due volte lo stesso errore, e OR-4 è il terzo candidato. Se è una famiglia voluta va detto; se no è un building block (D-OR-5).

Famiglie volute, non proposte: un riepilogo IVA e una vista base per documento (`vw_*_riepilogo_iva_dettaglio`, con il pgTAP di equivalenza fra documenti); `fn_ricalcola_totali_*` col suo trigger di istruzione; un guard di transizione per documento; `vw_stato_sorgente_*` sotto `script.vw_stato_sorgente`; `trgfn_*_gen_numero` (resta solo «il momento»); verbo di stato e verbo d'annullo per documento.

#### COMMENT

**OR-26 — COMMENT che dicono il falso o non dicono che cosa fa l'oggetto.** *Verificato.* **Classe C.**
* `vw_situazione_merce_ordine`: «impegnata := stato dell'ordine >= soglia(CONFERMATO, per codice_interno)»: dal 2026-11-14 la soglia è la colonna `emissione` del vocabolario. Rimanda a «le intestazioni dei changeSet» per le ragioni.
* `ordini`: «con campi già utili alla futura emissione di DDT»: le colonne di trasporto sono state tolte.
* `ordini_righe`: «e idempotenza sorgente»: l'indice unico d'idempotenza è stato ritirato il 2026-11-06.
* `fn_ordine_riga_qta_riconsegna`: «Single source per `fn_ordine_ha_residuo_evasione` e `trgfn_ordini_ful_guard_consistenza`»: i lettori sono quattro.
* `fn_ordine_riga_componenti_init`: una frase di scopo e poi solo la storia di due correzioni.
* `trgfn_ordini_normalize`: «entrambe SOLO su INSERT» seguito dalla regola che gira anche su UPDATE: si legge male.

**OR-27 — COMMENT con marche (`rev`, data, brief, id di changeSet).** **Classe C.**
`fn_ordine_ha_residuo_evasione`, `fn_ordine_riga_componenti_init`, `fn_ordine_riga_componenti_preview`, `fn_ordine_riga_qta_riconsegna`, `fn_ordine_riga_spedita`, `trgfn_ordini_ful_guard_consistenza`, `trgfn_ordini_normalize`, `trgfn_ordini_righe_guard_onere_senza_data_consegna`, `vw_ordini_riepilogo_iva_dettaglio`, `vw_ordini_righe_iva_base` («unificata 2026-06-05»), `vw_situazione_merce_ordine` (cinque `rev`, quattro id), `ordini_righe_componenti` («modello unificato del 2026-05-13»). Senza marche e giusti: `fn_annulla_ordine`, `fn_cambia_stato_ordine`, `fn_check_ordine_vendita_confermabile`, `fn_ordine_conferma_vendita`, `fn_ordine_proietta_stato_evasione`, `fn_situazione_merce_ordine`, `fn_ricalcola_totali_ordine`, `trgfn_ordini_gen_numero`, `trgfn_ordini_guard_transizione`, `trgfn_ordini_righe_guard_data_consegna_spedita`, `vw_ordini_lista`, `vw_ordini_righe_dettaglio`, `vw_ordini_vendita_azioni`, `vw_stato_sorgente_ordine`.

**OR-28 — `ordini_indirizzi`: COMMENT con refusi e un appunto.** **Classe C.** «Snapshot indirizzi collegati alla ordine; uno per tipo (ordinezione, spedizione…). Includere nello snapshot la mail.» La pagina manuale lo segnala da tempo al punto 1 delle «Verifiche».

### OR 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `gestione-ordini.md` | **guida indietro**, in cinque punti. §3.1: «**per cosa** (`utility_id`) — opzionale» (la colonna è obbligatoria, la ricava il billing account). §3.2: «Vincoli per l'operatore: quantità > 0 e prezzo ≥ 0» (il database non ha il vincolo sul prezzo: OR-3, da decidere). §3.4: «`ordini_righe_fulfillment` … (residuo per riga, append-only)» (i legami si correggono e si ritirano: `fn_ddt_riga_correggi_qta_evasa`, `fn_ddt_riga_ritira_legami`). §4.1: «Il catalogo … prevede più stati; quelli raggiunti dai processi di oggi sono cinque. Gli altri sono predisposti per il futuro» (il vocabolario ne ha cinque). §8.1: «Niente gate prezzi L2/L3 sull'ordine» contro il §4.4 della stessa guida, che con la quinta regola ferma la conferma sui prezzi dei componenti in attesa o rifiutati. Il resto (§4.2-4.4, §9.2, §13) è coerente col codice |
| `negozio-area-clienti.md` (§9) | coerente |
| `modello-documento-di-vendita.md` (§10, riga dell'ordine) | coerente sul verbo e sull'annullo. Non dice che la proiezione può scrivere un passaggio manuale (OR-1): se la decisione è «non deve», la guida resta giusta e si corregge il codice |
| `righe-del-documento.md` | coerente nei punti che nominano `ordini_righe` e `note_ordini` |
| `gestione-ddt.md` | **guida indietro**: riga 136 «Il residuo è tenuto da `vendite.ordini_righe_fulfillment` (append-only)» e §15.3 «Evasione append-only + residuo»: il legame oggi si corregge e si ritira |
| `architettura-multi-face-auth.md` | coerente (dichiara ritirate `CLIENTE_PORTALE` e `SHOP_CUSTOMER`: è la pagina `ordini.md` a essere indietro, OR-8) |
| `automazione-db.md` | coerente (solo la riga del registro) |
| `fatturazione.md` | coerente (`fatturazione_immediata` su `vendite.ordini`) |
| `gestione-preventivi.md` | coerente (solo l'elenco delle tabelle di riga) |

### OR 4. Domande per Tid

* **D-OR-1 — La proiezione dell'evasione può scrivere un passaggio manuale?** Oggi, chiamata su una bozza, la porta a confermato senza l'azione `emetti_ordine` (OR-1). La decisione esistente (`brief-modello-documento-vendita`, `-79`, 2026-10-25) dice solo che è DEFINER e vale per ogni ordine. Le strade: rifiutare con un errore, oppure non fare niente quando il passaggio è manuale.
* **D-OR-2 — Il prezzo di riga può essere negativo?** Pagina e guida dicono di no, il database lo ammette (OR-3). Vale anche per le righe degli altri documenti: è una regola del modello della riga, non dell'ordine.
* **D-OR-3 — «L'ordine è evadibile» è una regola del verbo o della tabella dei legami?** Oggi sta solo nel verbo che copia, mentre il guard dichiara di valere per ogni porta (OR-6).
* **D-OR-4 — I due residui di riga sono una scelta?** Con l'addendo del reso per lo stato e il «da spedire», senza per il dialog «Genera DDT» e per la copia (OR-23). Se sì, va scritto nella guida; se no, una delle due famiglie è sbagliata.
* **D-OR-5 — `init` e `preview` dei componenti: famiglia per documento o building block?** Quattro copie, lo stesso difetto già trovato in due (OR-25).
* **D-OR-6 — Il numero arrivato da fuori porta il suo anno?** Oggi il trigger lo completa con l'anno della data operativa (OR-5).


## Rapporto DD — DDT di vendita (schema `vendite`)

* Area: la bolla con righe, componenti, prelievi, indirizzi e note; i verbi che la generano (dall'ordine, per riconsegna), la muovono di stato, la annullano, ne confermano la vendita e ne correggono la quantità evasa; la posta di magazzino; i legami con ordine e reso; la partita di merce e il contatore delle attività fatturabili; le viste di lista, dettaglio, IVA, azioni e stato.
* Oggetti: 53 (23 funzioni, 16 trigger function, 6 tabelle, 8 viste). Coperti tutti.
* Data: 2027-01-02. Sola lettura. Fonti: `DD-oggetti.tsv`, `DD-corpi.sql` (letto per intero), `DD-guide.txt`; le 34 pagine `manual/` dell'area (lette per intero); catalogo di dbdev con `q.sh` (vincoli, indici, trigger, policy, GRANT, `proacl`, `config.messaggi_errore`, matrice e vocabolario degli stati, `config.sorgenti`, `config.causali_trasporto`); corpi vivi di contorno (`script.fn_check_ddt_emittibile`, `fn_check_ddt_merce`, `fn_guard_passaggio`, `fn_doc_stato_id`, `fn_check_ddt_riga_correggi_qta_evasa`, `vendite.fn_documento_ritira_legami`, `fn_doc_porta_ritiro_ammette` e altri); backend e frontend solo per i chiamanti.
* Guide principali: `gestione-ddt.md` (letta per intero); `gestione-magazzino.md`, `gestione-ordini.md`, `modello-documento-di-vendita.md` solo nei punti sulla bolla.
* **Non letto per intero**: le altre guide di `DD-guide.txt` (solo le righe che nominano gli oggetti); le schede auto-generate (al loro posto il catalogo); i brief (solo i paragrafi trovati con `grep`); i pgTAP (solo i nomi e poche righe). Il corpo di `vendite.fn_partite_merce` è letto per intero, ma i suoi numeri non sono stati ricalcolati su casi costruiti. Nessun effetto di scrittura è stato eseguito.

### DD 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_af_merce_per_riga | forma: C3 C6:sql data | **falsa** | ok | vivo | chiavi `DDT:` e `ORD:` che non esistono più (DD-13); COMMENT con marche (DD-31) |
| fn_annulla_ddt | **manca** | — | ok | vivo | verbo di dominio senza pagina (DD-23) |
| fn_cambia_stato_ddt | **manca** | — | **difetto** | vivo | l'arrivo del trasferimento dipende dalla configurazione di oggi (DD-2); verbo senza pagina (DD-23) |
| fn_check_ddt_riga_richiede_prezzo | forma: C2-scopo-rev C3 C5-firma data | ok | ok | vivo | COMMENT con marche (DD-31); `boolean` al posto di `%TYPE` (DD-8) |
| fn_check_ddt_vendita_confermabile | **manca** | — | ok | vivo | interno, basta il COMMENT (DD-24) |
| fn_ddt_beneficiario | ok | ok | ok | vivo | — |
| fn_ddt_causale_magazzino | **manca** | — | ok | vivo | interno, basta il COMMENT (DD-24); COMMENT con marche (DD-31) |
| fn_ddt_conferma_vendita | **manca** | — | ok | vivo | verbo senza pagina (DD-23); il segno si scrive anche senza di lei (DD-3) |
| fn_ddt_merce_da_movimentare | **manca** | — | ok | vivo | regola di dominio letta dal backend, senza pagina (DD-23); COMMENT con marche (DD-31) |
| fn_ddt_muove_merce | **manca** | — | ok | vivo | interno (DD-24); risponde sulla configurazione di oggi (DD-2); COMMENT con marche (DD-31) |
| fn_ddt_push_diagnosi | forma: C3 C5-firma | **falsa** | ok | vivo | «il BA dalla testata, altrimenti dall'ordine» (DD-14) |
| fn_ddt_riga_componenti_init | forma: C2-scopo0 C3 C4 C5-firma C6 data | **falsa** | **difetto** | vivo | pagina falsa in cinque punti (DD-10); messaggio povero e regola doppia, come OR-4 (DD-7) |
| fn_ddt_riga_componenti_preview | forma: C2-scopo0 C4 C5-firma C6 data | ok | ok | vivo | nessun pgTAP la nomina; COMMENT con marche (DD-31) |
| fn_ddt_riga_correggi_qta_evasa | **manca** | — | ok | vivo | verbo senza pagina (DD-23); permesso solo nel backend, dichiarato (D-DD-3) |
| fn_ddt_riga_evasa | **manca** | — | ok | vivo | interno (DD-24); COMMENT con marche (DD-31) |
| fn_ddt_riga_ritira_legami | **manca** | — | ok | vivo | interno (DD-24); COMMENT falso su porta e consumatore (DD-30) |
| fn_ddt_trigger_ordine_testata | **manca** | — | ok | vivo | interno (DD-24) |
| fn_ddt_vendita_confermata | **manca** | — | ok | vivo | interno (DD-24); il limite dell'`INVOKER` è dichiarato |
| fn_ddt_vincoli_cliente | forma: C2-scopo-rev C3 C5-firma data | ok | ok | vivo | — |
| fn_genera_ddt_da_ordine | ok | ok | **difetto** | vivo | nessun permesso nel DB (DD-4); una riga chiesta e già evasa salta in silenzio (DD-5) |
| fn_genera_ddt_riconsegna | ok | stantia | **difetto** | vivo | il kit rinasce senza componenti e la merce non esce (DD-1); l'aliquota copiata «in attesa del risolutore» (DD-9, DD-19) |
| fn_partite_merce | ok | stantia | ok | vivo | la «richiesta BE ⏳» è già fatta (DD-20); COMMENT con marche (DD-31) |
| fn_posta_ddt | **manca** | — | ok | vivo | concetto di dominio, vuole una pagina (DD-23) |
| ddt | ok | **falsa** | **difetto** | vivo | sei punti falsi, mancano verbi, magazzino e conferma (DD-11); il segno della vendita è scrivibile (DD-3) |
| ddt_indirizzi | forma: C1 C5-firma | **falsa** | ok | vivo | trigger, FK e indici con altri nomi e altri effetti (DD-16) |
| ddt_righe | forma: C3 C5-firma C6:sql | **falsa** | ok | vivo | colonne che non esistono, query che non girano (DD-12) |
| ddt_righe_componenti | forma: C5-firma C6 data | **falsa** | ok | vivo | «guard L3 non ancora implementato» (DD-17) |
| ddt_righe_prelievi | ok | **falsa** | ok | vivo | un solo punto: la sorgente `DDT_VENDITA_PRELIEVO` non c'è (DD-18); COMMENT uguale (DD-30) |
| note_ddt | forma: C5-firma data | ok | ok | vivo | rimanda a `vendite.note`: giusto così |
| trgfn_ddt_default_magazzino | **manca** | — | ok | vivo | interno, basta il COMMENT (DD-24) |
| trgfn_ddt_gen_numero_emesso | forma: C2-scopo-rev C3 | ok | ok | vivo | la sequenza `vendite.ddt_numero_seq` è orfana (DD-25) |
| trgfn_ddt_guard_causale_emissione | forma: C2-scopo-rev C3 C6:sql | **falsa** | **difetto** | vivo | l'id al posto del numero di riga nella frase (DD-6); esempio che non gira, motivo del cliente assente (DD-21) |
| trgfn_ddt_guard_cliente_emissione | **manca** | — | ok | vivo | interno (DD-24) |
| trgfn_ddt_guard_cliente_sorgente | forma: C3 C5-firma data | ok | ok | vivo | — |
| trgfn_ddt_guard_destinatario | ok | ok | ok | vivo | — |
| trgfn_ddt_guard_indirizzi_obbligatori | forma: C2-scopo-rev C3 | **falsa** | ok | vivo | «le bolle create EMESSO via INSERT»; manca il secondo motivo (DD-21) |
| trgfn_ddt_guard_magazzino | **manca** | — | ok | vivo | interno (DD-24); COMMENT con marche (DD-31) |
| trgfn_ddt_guard_transizione | forma: C2-scopo-rev C3 C5-firma data | stantia | **difetto** | vivo | l'id al posto del numero (DD-6); manca la regola delle righe (DD-21) |
| trgfn_ddt_guard_transizione_approvazione | forma: C2-scopo-rev C3 C5-firma | ok | ok | vivo | — |
| trgfn_ddt_guard_vettore_attivo | ok | ok | ok | vivo | — |
| trgfn_ddt_normalize | ok | ok | sospetto | vivo | l'anno dalla data operativa, come OR-5 (DD-7) |
| trgfn_ddt_riga_legame_guard | **manca** | — | ok | vivo | regola di dominio che la guida racconta, senza pagina (DD-23) |
| trgfn_ddt_righe_guard_riga_evasa | **manca** | — | ok | vivo | interno (DD-24); COMMENT falso in un punto (DD-30) |
| trgfn_ddt_righe_prelievi_guard | ok | ok | ok | vivo | la pagina dichiara tre rami senza test |
| trgfn_dlt_block_ordrig_ddtrig | forma: C3 C5-firma data | **falsa** | ok | vivo | dice che la riga di bolla evasa non si toglie, e che i legami non hanno RLS (DD-15) |
| vw_af_merce_per_riga | forma: C1 C2-scopo-rev C3 C6:sql data | **falsa** | ok | senza consumatore | corsie `ORD`/`DDT`, «non guarda lo stato» (DD-13); la leggono solo i pgTAP (DD-25) |
| vw_ddt_lista | ok | ok | ok | vivo | — |
| vw_ddt_riepilogo_iva_dettaglio | forma: C1 C2-scopo-rev C3 data | ok | ok | vivo | COMMENT con marche (DD-31) |
| vw_ddt_righe_dettaglio | forma: C2-scopo-rev C3 | stantia | ok | vivo | due ordini del documento diversi nella stessa pagina (DD-22) |
| vw_ddt_righe_iva_base | forma: C1 C2-scopo-rev C3 C6:sql data | stantia | ok | vivo | «se l'emittente non è valorizzato»: non può (DD-22) |
| vw_ddt_vendita_azioni | **manca** | — | ok | vivo | vista letta dal backend, senza pagina (DD-23) |
| vw_partite_merce | forma: C1 C2-scopo-rev C3 C6:sql data | **falsa** | ok | senza consumatore | `misurabile` e la visibilità, origine `ORDINE`, lettori di prima (DD-13); la leggono solo i pgTAP (DD-25) |
| vw_stato_sorgente_ddt | ok | ok | ok | vivo | — |

### DD 2. Scoperte

#### CODICE

**DD-1 — La bolla di riconsegna di un kit nasce senza componenti: se il kit si muove per componenti, la merce riparte e il magazzino non la scarica.** *Verificato* (corpi e catalogo; l'effetto non è stato eseguito). **Classe A.**
Fatto: `fn_genera_ddt_riconsegna` inserisce solo `vendite.ddt_righe`. In tutto il database l'`INSERT INTO vendite.ddt_righe_componenti` sta in due funzioni, `fn_genera_ddt_da_ordine` e `fn_ddt_riga_componenti_init`; nessun trigger di `ddt_righe` li crea, e il backend della riconsegna (`resi_service.py`) non chiama l'`init`. `fn_ddt_merce_da_movimentare` dà una voce per il kit solo se il kit è gestito a magazzino, oppure dai suoi `ddt_righe_componenti`: con zero componenti non dà niente.
Perché: il modello ammette il kit non gestito con componenti gestiti (è la regola D-L3-f). All'andata escono i componenti; il reso li fa rientrare (`fn_reso_merce_da_rientrare` li legge dai prelievi); la riconsegna li rispedisce senza uscita. Se sulla bolla non c'è altra merce, `fn_ddt_muove_merce` è falsa e anche la check della merce tace. La giacenza resta gonfiata. Il presidio `dbops.vw_ddt_emessi_senza_scarico` non lo vede: conta i prelievi, e non ce ne sono. Un secondo reso di quella bolla non farebbe rientrare niente, per la stessa ragione.
Già noto / deciso: **deciso prima che il magazzino ci fosse**. `brief-db-ddt-riconsegna-eredita-testata.md` §8.7 e §9.5 (2026-08-28): «un fatto da sapere, non da curare adesso … una scelta di completezza del documento, non un difetto di calcolo». Lo scarico dalla bolla è del 2026-09-28 (lotto 3) e ha cambiato la conseguenza. Il brief chiedeva anche di dirlo nel corpo della funzione: non c'è. Nel registro dei residui niente trovato.
Proposta: copiare i componenti della riga di bolla d'origine come fa il gemello (D-DD-1), con un pgTAP: kit non gestito, reso per riconsegna, riconsegna emessa, i componenti escono.

**DD-2 — Alla consegna di un trasferimento gli arrivi si scrivono solo se la causale è mappata *oggi*: se la mappatura è cambiata durante il viaggio, la merce sparisce senza errore.** *Verificato* (corpo, trigger e GRANT; l'effetto non è stato eseguito). **Classe A.**
Fatto: `fn_cambia_stato_ddt`: `v_consegna_tr := p_stato = 'CONSEGNATO' AND v_causale = 'TRASF_OUT' AND v_muove`. `v_causale` e `v_muove` si leggono da `config.causali_trasporto.causale_magazzino` nel momento della consegna. Se non vale più `TRASF_OUT`, il passaggio riesce, non scrive arrivi e non chiede nemmeno `registra_magazzino`.
Perché: l'uscita è già a registro dall'emissione. `config.causali_trasporto` è nel pannello di configurazione (`config.tabelle_gestibili`: `pannello` vero, `solo_super_admin` falso), l'applicazione ha `UPDATE`, e nessun trigger protegge `causale_magazzino`. Il presidio `dbops.vw_ddt_trasferimenti_consegnati_senza_arrivo` filtra con le stesse due funzioni: si spegne nello stesso caso. Lo stato `CONSEGNATO` non si annulla (passaggio spento nella matrice). La guida del magazzino promette: «la bolla di trasferimento, alla consegna, la carica in quello d'arrivo». Per l'articolo il rischio è coperto (`trgfn_articoli_guard_struttura_se_usato`).
Già noto / deciso: il principio è già deciso per l'**annullo** (`brief-db-revisione-magazzino.md`, D-3: «quella risposta si calcola sulla configurazione di oggi … Decide il registro»). Per la consegna niente trovato.
Proposta: alla consegna decidere dal registro (i movimenti d'uscita della bolla con `transfer_uid`) o dal magazzino d'arrivo, che fuori bozza è fermo; lo stesso nel presidio. In alternativa, `causale_magazzino` ferma quando una bolla la usa.

**DD-3 — Il segno «vendita confermata» si scrive anche senza il verbo.** *Verificato* (GRANT, trigger e vincoli). **Classe A.**
Fatto: `zeroerp_app` ha `INSERT` e `UPDATE` su `vendita_confermata_at` e `vendita_confermata_da_auth_user_id`. Nessun trigger le nomina: non sono nel lucchetto di colonna (`numero`, `progressivo`) né nell'elenco di `trg_ddt_a05_lock_fuori_bozza_upd`. L'unico vincolo è «tutte e due o nessuna» (`chk_ddt_vendita_confermata_intera`).
Perché: è il segno che toglie il freno del cliente sospeso all'emissione (`E_DDT_VENDITA_DA_CONFERMARE`). Il verbo chiede l'azione `emetti_ordine` e la bozza; una scrittura diretta nel perimetro salta tutte e due, può indicare un altro operatore e può riscrivere il segno a bolla emessa. Lo stato e i legami della stessa tabella hanno invece una porta che apre solo al proprietario.
Già noto / deciso: niente trovato (`brief-negozio-area-clienti.md` descrive il verbo, non la porta). Oggi il backend passa dal verbo.
Proposta: la stessa porta dello stato, oppure la revoca delle due colonne all'applicazione (il verbo è `DEFINER`). Da guardare insieme alle due colonne uguali di `vendite.ordini` (D-DD-2).

**DD-4 — `fn_genera_ddt_da_ordine` non controlla nessun permesso; la gemella della riconsegna sì.** *Verificato* (corpi). **Classe A.**
Fatto: `fn_genera_ddt_riconsegna` comincia con `script.fn_guard_livello(v_utente,'vendite','reso','TUTTO')`. `fn_genera_ddt_da_ordine`, `INVOKER`, non ha controlli: sotto resta la RLS del perimetro. Eppure crea una bolla, scrive i legami e cambia lo stato dell'ordine.
Perché: stesso mestiere, due regole. È la forma di RE-3. Il permesso oggi lo fa il backend (`model_permission = ("vendite", "ordine")`). Che l'`EXECUTE` sia di `PUBLIC` non è un difetto: per le `INVOKER` è deciso (`linee-guida-sql` §11.8, citata in `brief-db-revisione-magazzino.md` D-1).
Già noto / deciso: la riconsegna ha avuto il controllo quando è diventata `DEFINER` (`brief-db-porte-aperte-dalla-sola-guc.md`, giro 11). Per questa niente trovato.
Proposta: decidere con D-RE-1 (D-DD-3).

**DD-5 — Una riga chiesta e già evasa salta in silenzio; se ha un residuo più piccolo del chiesto è invece un errore.** *Verificato* (sul corpo). **Classe A** (nel dubbio con B).
Fatto: nel ciclo di `fn_genera_ddt_da_ordine`, `IF v_residuo_base <= 0 THEN CONTINUE`. Vale anche per una riga nominata in `p_righe`. Anche un `ordine_riga_id` di un altro ordine, una quantità mancante o zero e una riga ripetuta (`LIMIT 1` senza ordine) non danno errore. L'unico rifiuto è «nessuna riga di merce».
Perché: chiedere 5 su un residuo di 3 dà `E_QTA_SUPERA_RESIDUO`; chiedere 5 su un residuo di 0, con un'altra riga buona, dà una bolla senza quella riga e nessun avviso. Succede se un'altra bolla ha esaurito la riga fra l'apertura del dialogo e il clic.
Già noto / deciso: la pagina dice «per ogni riga con residuo > 0», senza distinguere la riga chiesta. Per la riconsegna il troncamento è dichiarato voluto («una richiesta di 10 viene troncata a 3»): non lo segnalo.
Proposta: con `p_righe` esplicito, un errore per la riga che non si può evadere; l'onere aggiunto da sé resta fuori dalla regola.

**DD-6 — Due frasi dell'emissione mostrano un id interno al posto di ciò che l'operatore riconosce.** *Verificato* (la prima composta con `script.fn_messaggio_errore_composto`). **Classe B.**
Fatto:
* `trgfn_ddt_guard_causale_emissione` passa `riga_id` a `E_DDT_PREZZO_NON_RISOLVIBILE`: esce «la riga 18234 non ha un prezzo risolvibile». I fratelli nello stesso ciclo passano il numero di riga. La check non emette `riga_nr` per questo motivo.
* `trgfn_ddt_guard_transizione` passa `NEW.id, NEW.numero` a «DDT %s senza righe attive»: esce l'id, il numero non entra mai (la forma di OR-2). In bozza il numero non c'è: la frase dovrebbe farne a meno.
Già noto / deciso: la prima è **dichiarata** nella pagina del guard («il 545 non è stato corretto nello stesso giro»), ma non è nel registro dei residui.
Proposta: `riga_nr` nel motivo e nella frase; una frase senza id per la bolla senza righe.

**DD-7 — Due difetti dell'ordine copiati nella bolla.** **Classe A** il primo, **B** il secondo.
* *Sospetto.* `trgfn_ddt_normalize`, regola 1: con un numero arrivato da fuori `NEW.anno := EXTRACT(YEAR FROM script.fn_data_operativa())`, senza guardare `NEW.data`. È **OR-5**. L'anno è nella chiave unica `uq_ddt_v_anno_serie_numero`. Nessun verbo di oggi passa il numero; l'applicazione può farlo all'`INSERT`.
* *Verificato* (corpo). `fn_ddt_riga_componenti_init`: prezzo zero su un componente obbligatorio → `E_PARAMETRO_INVALIDO` con l'id della riga; il trigger `…_a10_prezzo_obbligatorio_ins_upd` avrebbe detto `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO`. È **OR-4**; qui la regola porta anche la sua condizione, scritta due volte.
Vale anche per la bolla **OR-3**: `vendite.ddt_righe` non ha un vincolo sul prezzo negativo (D-OR-2).
Proposta: le cure di OR-4 e OR-5, nello stesso giro.

**DD-8 — Tipi e codici non uniformi.** *Verificato.* **Classe C.** `v_fatturabile boolean` in `fn_check_ddt_riga_richiede_prezzo` e `v_testata_id bigint` in `trgfn_dlt_block_ordrig_ddtrig` hanno una colonna da cui prendere il tipo. «Id obbligatorio» solleva tre codici: `E_VENDITE_CHIAMATA_NON_VALIDA` (annullo, stato, correzione, ritiro, posta), `E_VALIDAZIONE` (le due generazioni), `E_PARAMETRO_INVALIDO` (`init`): è OR-24. L'area dell'errore è ora `'database'` ora `'vendite'`, anche fra i guard della stessa emissione.

**DD-9 — La riconsegna copia ancora l'aliquota della bolla d'origine «finché il risolutore non c'è», e il risolutore c'è.** *Verificato* (corpo e catalogo). **Classe C.**
Fatto: il corpo dice «la copia è una MISURA DI ATTESA … QUESTA COPIA VA TOLTA». `vendite.fn_resolve_iva_riga` esiste e il backend la usa per le righe di bolla; la riconsegna senza ordine copia `iva_id`.
Perché: sono due meccanismi per lo stesso campo, il caso che il commento voleva evitare. La copia dell'ordine nella bolla è invece la regola dell'evasione.
Già noto / deciso: la misura d'attesa è di `brief-db-ddt-riconsegna-eredita-testata.md` (2026-08-28). Che sia da togliere ora è una domanda (D-DD-4).

Scartate, classe D: `fn_ddt_conferma_vendita` prende il lucchetto prima del perimetro (come l'ordine; la check risponde «non trovato»); `v_uom_id` inutilizzata e blocco vuoto in `fn_ddt_riga_componenti_init`; `E_DOC_COMPONENTI_PENDING_VALORIZZAZIONE` riceve un valore che la frase non usa; `quantita > 0` in `vw_ddt_righe_iva_base` ripete il `CHECK`; gli stati `CONSEGNATO`, `SPEDITO` e `RESO` si nominano col codice: nessuna colonna del vocabolario li distingue.

#### DOC-FALSA

Tutte *verificate* sul corpo o sul catalogo, **classe C**.

**DD-10 — `manual/fn_ddt_riga_componenti_init.md` descrive la funzione di prima** (gemella di OR-7).
* «NOT FOUND → raise `E_PARAMETRO_INVALIDO`»: è `E_DDT_RIGA_NON_TROVATA`.
* «INSERT: `attivo` = `v_comp.obbligatorio`», «opzionali … inseriti con `attivo = FALSE`»: sempre `TRUE`.
* «`prezzo_unitario` sempre NOT NULL»: la stessa pagina, in testa, dice che può mancare.
* «Path override … `origine_prezzo = 'MANUALE'`»: passa da `vendite.fn_componente_override`, che porta anche origine e listino.
* «Prezzo = 0 → raise» per ogni obbligatorio: solo se la causale vende.

**DD-11 — `manual/ddt.md`.**
* «RESO anche da SPEDITO»: il passaggio `SPEDITO → RESO` è spento nella matrice.
* «Una riga di bolla con un fulfillment … non si cancella (`E_DELETE_BLOCKED_FUL`)», ripetuto tre volte: in bozza si cancella e il legame si ritira con lei; quel codice è solo della riga d'ordine.
* «La funzione di sync degli stati ordine legge anche lo stato del DDT», «Al cambio stato a CONSEGNATO … via trigger di sync»: non c'è un trigger così; lo stato dell'ordine dipende dai legami (`fn_ordine_proietta_stato_evasione`).
* «`ENABLE` senza `FORCE` → l'owner-app la bypassa … Protezione attiva oggi = filtro applicativo»: l'applicazione è `zeroerp_app`, non il proprietario `zeroerp_owner`: la policy vale.
* Guard di perimetro: «skippa se `app.current_user_id` non è settato»: una sessione applicativa senza utente si ferma (`E_SCOPE_SENZA_UTENTE`).
* «UQ consigliate: `anno+serie+numero`»: l'indice c'è, ed è su `(registro_id, anno, serie, numero)`.
* Mancano: i verbi di stato e d'annullo, il magazzino di partenza e di arrivo coi movimenti, la conferma della vendita. La «Checklist di conformità» è un appunto.

**DD-12 — `manual/ddt_righe.md` parla di colonne che non esistono.** `lotto`, `seriale`, `uom_id` non ci sono: lotto e seriale stanno sui prelievi. La query «Ricerca per lotto o seriale» e il test suggerito (`a.richiede_lotto`) non girano. «`trg_a10_ins_upd_ddt_righe_qta_from_operativa` … `('true','false')`»: il trigger è `trg_ddt_righe_a10_qta_from_operativa_ins_upd`, con altri argomenti. «Aggiungere un CHECK (quantita > 0)»: c'è (`k_ddt_righe_qta_pos`). Su `trg_ddt_righe_a10_block_ddt_dlt` vale DD-15. Mancano la riga evasa, la provenienza del prezzo e i prelievi.

**DD-13 — Le pagine del contatore e della partita usano chiavi e valori ritirati il 2026-10-20.**
* `fn_af_merce_per_riga.md`: «`DDT:<uid>:R:<id>`, `ORD:<uid>:R:<id>`», anche nell'esempio: oggi sono `DDT_VENDITA:` e `ORDINE_VENDITA:` (`script.fn_segment_key`). L'esempio rende zero righe, senza errore.
* `vw_af_merce_per_riga.md`: corsie `ORD` e `DDT`, `WHERE corsia = 'DDT'`: stesso effetto. «Non guarda lo stato di emissione»: il corpo esclude `ANNULLATA`. La nota di credito è raccontata al futuro.
* `vw_partite_merce.md`: `origine` «`ORDINE` / `NESSUNA` / `MULTIPLA`»: è `ORDINE_VENDITA`. «Chi vedesse la spedizione ma non la sua commessa leggerebbe fatturato zero … È il motivo per cui esiste `misurabile`»: il corpo fa `COALESCE(fd.misurabile, true)`, quindi in quel caso risponde **misurabile**. `misurabile` parla solo dei kit. È il punto che inganna di più.

**DD-14 — `manual/fn_ddt_push_diagnosi.md`: «il BA della riga: testata, altrimenti l'ordine sorgente», «né in testata né dall'ordine sorgente».** Il corpo legge solo `d.billing_account_id`; il COMMENT lo dice giusto.

**DD-15 — `manual/trgfn_dlt_block_ordrig_ddtrig.md` è ferma a prima del 2026-10-11.** «2a: sulla riga c'è un legame di evasione → rifiuto» e «2b: citata da un reso o da una riconsegna → rifiuto»: per la riga di bolla i legami si **ritirano** (`fn_ddt_riga_ritira_legami`); resta il rifiuto per la riga che è origine di un reso. «Le tabelle dei legami a valle non hanno RLS»: l'hanno tutte e tre. «Il ramo 2 … è un traduttore»: per la bolla oggi scrive.

**DD-16 — `manual/ddt_indirizzi.md`.** Trigger «`trg_ddt_indirizzi_a10_ins_upd_only_allowed_tipi` … `('DDT')`»: il nome è `trg_ddt_indirizzi_a10_only_allowed_tipi_ins_upd`, l'ambito `DDT_VENDITA`. «FK … (SET NULL)» per le due origini: nessuna azione alla cancellazione. I due indici hanno altri nomi (`ix_vendite_ddt_indirizzi_origine_*`). Mancano il guard del cliente, il lucchetto fuori bozza e il trigger che toglie gli indirizzi quando il cliente cambia.

**DD-17 — `manual/ddt_righe_componenti.md`.** «Guard L3 PENDING … ❌ Non ancora implementato»: è montato (`…_a10_guard_pending_upd`), e la tabella dei trigger della stessa pagina lo elenca. «Numero trigger 7»: la pagina ne elenca 9, il catalogo 18. «In fallback contiene `error`/`sqlstate`»: oggi c'è `esito_codice`.

**DD-18 — `manual/ddt_righe_prelievi.md`: «la sorgente del movimento di magazzino (`DDT_VENDITA_PRELIEVO`)».** Quel tipo non è in `config.sorgenti`. Il movimento dichiara `DDT_VENDITA`, con la riga e il prelievo come dettaglio (`fn_posta_ddt`). È il gemello del caso del reso in RE-30.

#### DOC-STANTIA

**Classe C**, *verificate*.

**DD-19 — `manual/fn_genera_ddt_riconsegna.md`.** «Con il risolutore IVA la riga prenderà l'aliquota da lì … Finché il risolutore non c'è» (DD-9). L'ambito degli indirizzi è scritto `DDT`, è `DDT_VENDITA`. Non dice che il kit rinasce senza componenti (DD-1). «Nessun guard impone che la riga di reso appartenga al DDT citato dalla testata» è ancora vero: è RE-1, e qui era già scritto.

**DD-20 — Partita per documento: «⏳ richiesta BE».** `fn_partite_merce.md` e `vw_partite_merce.md` dicono che il pannello «Situazione merce» legge la vista: `vendite_repository.py` (riga 5265) chiama `vendite.fn_partite_merce`. «Chi legge tutto — il cockpit — continua a leggere la vista»: nessuna vista e nessun file del backend la legge. Il test `test-vw-contatore-merce-v1` citato fra i presidi non esiste più.

**DD-21 — Tre pagine dei guard d'emissione.**
* `trgfn_ddt_guard_causale_emissione.md`: manca `E_DDT_CLIENTE_OBBLIGATORIO`, che il corpo solleva. L'esempio (`UPDATE … SET stato_doc_ddt_id`) è **falso**: lo ferma prima la porta (`E_DOC_STATO_SOLO_DAL_VERBO`). Il brief citato sta in `work-done/2026`.
* `trgfn_ddt_guard_indirizzi_obbligatori.md`: manca `E_INDIRIZZO_DOC_NON_DEL_CLIENTE`; l'ambito `DDT` è `DDT_VENDITA`; la logica è quella della check, non più sua. «I DDT creati direttamente in stato `EMESSO` via INSERT non passano da questo guard» è **falso** come possibilità: l'`INSERT` è rifiutato (`script.trgfn_doc_stato_iniziale`).
* `trgfn_ddt_guard_transizione.md`: manca la regola 2, `E_DDT_EMISSIONE_SENZA_RIGHE`. «L'INSERT non è vincolato»: lo vincola il trigger dello stato iniziale.

**DD-22 — Ritocchi minori.** `vw_ddt_righe_dettaglio.md`: «l'ordine del documento è `riga_nr`» nelle Regole, «`sezione_documento, riga_nr`» più sotto. `vw_ddt_righe_iva_base.md`: «se l'emittente non è valorizzato»: su `vendite.ddt` è `NOT NULL`.

#### DOC-MANCANTE

**DD-23 — Concetti di dominio, vogliono una pagina** (8, **classe C**):
* `fn_cambia_stato_ddt` — il verbo di stato: permesso, prelievi automatici, uscite, arrivi, storno. Lo nominano la guida e molte pagine.
* `fn_annulla_ddt` — il verbo d'annullo con la conferma dei legami.
* `fn_ddt_conferma_vendita` — il verbo della vendita al cliente sospeso; due guide rimandano alla sua scheda.
* `fn_ddt_riga_correggi_qta_evasa` — il verbo della quantità evasa, nella guida §6.3.
* `fn_ddt_merce_da_movimentare` — la regola del kit, letta da backend e frontend.
* `fn_posta_ddt` — i movimenti della bolla; la nomina la guida del magazzino. Da scrivere con `fn_posta_reso` (RE-24).
* `trgfn_ddt_riga_legame_guard` — chi può toccare il legame: la guida §15.3 lo racconta e rimanda alla scheda.
* `vw_ddt_vendita_azioni` — la vista del pulsante «Conferma la vendita».

**DD-24 — Dettagli interni, basta il COMMENT** (11, **classe D**): `fn_check_ddt_vendita_confermabile`, `fn_ddt_causale_magazzino`, `fn_ddt_muove_merce`, `fn_ddt_riga_evasa`, `fn_ddt_riga_ritira_legami` (COMMENT da correggere, DD-30), `fn_ddt_trigger_ordine_testata`, `fn_ddt_vendita_confermata`, `trgfn_ddt_default_magazzino`, `trgfn_ddt_guard_cliente_emissione`, `trgfn_ddt_guard_magazzino`, `trgfn_ddt_righe_guard_riga_evasa` (COMMENT da correggere, DD-30).

#### MORTO

**DD-25 — Nessun verbo morto; due viste senza consumatore e qualche resto.** *Verificato* (funzioni, viste, backend, frontend). **Classe C.**
* `vw_partite_merce` e `vw_af_merce_per_riga`: le leggono solo i pgTAP. Le funzioni chiamano `fn_…(NULL)` direttamente; backend e frontend le nominano nei commenti. Le pagine le tengono come «la stessa cosa, senza filtro» (D-DD-5).
* Sequenza `vendite.ddt_numero_seq`: nessuna colonna e nessuna funzione la usa (come OR-22 e RE-25).
* Codici che nessuna funzione del database solleva e che nel backend stanno solo nei cataloghi d'errore: `E_DDT_ANNULLO_CON_LEGAMI`, `E_DDT_STATO_SOLO_DA_VERBO`, `E_DDT_EMITTENTE_BA_INCOERENTE`.

#### DUPLICATO / BB

**DD-26 — L'emissione chiede gli stessi motivi cinque volte, e un motivo nuovo senza guard passa.** *Verificato* (corpi e trigger). **Classe C** (diventa A col primo motivo dimenticato).
Cinque trigger `_a10_` su `UPDATE OF stato_doc_ddt_id` (transizione, causale, indirizzi, approvazione, cliente) chiamano ognuno `script.fn_check_ddt_emittibile(NEW)`, che rifà anche la check della merce. Ognuno solleva i codici che conosce, e nessuno ha un `ELSE`. Quattro ripetono lo stesso blocco «leggi `emissione`, altrimenti esci». Oggi tutti i motivi sono coperti. La pagina del guard della causale ricorda che senza il suo ramo «il motivo spegnerebbe il pulsante ma l'emissione passerebbe».
Già noto / deciso: la divisione è dichiarata voluta nei commenti («un catch-all farebbe uscire gli indirizzi con l'area e il nome sbagliati»).
Proposta: un guard solo che solleva il primo motivo con `script.fn_raise_primo_motivo_se_presente`, come fa già il verbo per la merce; oppure un pgTAP che confronta i codici della check con quelli dei guard (D-DD-6).

**DD-27 — Residuo di riga.** La copia in `fn_genera_ddt_da_ordine` (`quantita − Σ qta_evasa`, senza l'addendo del reso) è già in **OR-23**. Vedi D-OR-4.

**DD-28 — `init` e `preview` dei componenti.** Le copie della bolla sono già in **OR-25**. Qui la differenza è vera (il prezzo può mancare); il resto è uguale.

**DD-29 — «Questa bolla evade righe d'ordine»: quattro scritture.** **Classe C.** La stessa join `ddt_righe → ordini_righe_fulfillment` per testata sta in `fn_check_ddt_vendita_confermabile`, `fn_ddt_vendita_confermata`, `fn_ddt_vincoli_cliente` e nella CTE `articoli_ordinati_per_ddt` di `fn_partite_merce`. Le prime due decidono insieme lo stesso pulsante. Candidato piccolo: «gli ordini che la bolla evade».

Famiglie volute, non proposte: un riepilogo IVA e una vista base per documento; `vw_stato_sorgente_*`; `trgfn_*_gen_numero`; `trgfn_*_default_magazzino` e `_guard_magazzino` di bolla e reso (la regola comune è già in `script.fn_magazzino_dell_emittente`); verbo di stato e verbo d'annullo; `fn_*_conferma_vendita` di ordine e bolla.

#### COMMENT

**DD-30 — COMMENT che dicono il falso.** *Verificato.* **Classe C.**
* `fn_ddt_riga_ritira_legami`: «porta `zeroerp.ddt_annullo` del verbo `vendite.fn_annulla_ddt`» e consumatore «`vendite.fn_annulla_ddt`». La porta è `zeroerp.doc_ritira_legami`, e la chiama `vendite.fn_documento_ritira_legami`. Lo stesso nel corpo, che dice anche «`colonna%TYPE[]` non esiste»: lo usa `fn_genera_ddt_da_ordine` (vedi RE-18).
* `ddt_righe_prelievi`: «sorgente del movimento (`DDT_VENDITA_PRELIEVO`)» (DD-18).
* `vw_af_merce_per_riga`: «corsia ORD/DDT da `split_part(segment_key)`»: il codice della sorgente, da `script.fn_segment_key_sorgente`.
* `fn_af_merce_per_riga`: in testa le chiavi `DDT:` e `ORD:`, corrette solo dall'ultima revisione in coda.
* `fn_partite_merce` e `vw_partite_merce`: fra i chiamanti c'è `fn_list_ddt_da_pushare`, che passa dalla diagnosi; la vista dice «chi legge tutto (cockpit, le tre viste a valle …)» (DD-20).
* `trgfn_ddt_righe_guard_riga_evasa`: «come la porta del registro di `trgfn_ddt_guard_transizione`»: quella regola è ritirata.

**DD-31 — COMMENT con marche (`rev`, data, brief, id di changeSet).** **Classe C.** `fn_af_merce_per_riga`, `fn_check_ddt_riga_richiede_prezzo`, `fn_ddt_causale_magazzino`, `fn_ddt_merce_da_movimentare`, `fn_ddt_muove_merce`, `fn_ddt_riga_componenti_init`, `fn_ddt_riga_componenti_preview`, `fn_ddt_riga_evasa`, `fn_ddt_riga_ritira_legami`, `fn_partite_merce` (più di cinquemila caratteri, quasi tutti di storia), `trgfn_ddt_guard_magazzino`, `trgfn_ddt_righe_guard_riga_evasa`, `trgfn_dlt_block_ordrig_ddtrig`, `vw_af_merce_per_riga`, `vw_ddt_riepilogo_iva_dettaglio`, `vw_partite_merce`, `ddt_righe_componenti`. Nessun COMMENT vuoto; quelli di `ddt`, `ddt_righe`, `note_ddt` e `ddt_indirizzi` dicono poco più del nome, e l'ultimo porta un appunto («Includere nello snapshot la mail», come OR-28). Gli altri sono senza marche e, salvo DD-30, giusti.

### DD 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `gestione-ddt.md` | **guida indietro**, in sei punti. §2.1 «(append-only)», §16 «append-only» e il titolo §15.3: lo stesso §15.3 dice poi che la quantità si corregge e si ritira (già nel rapporto OR). §2.2 «Il cliente è **obbligatorio** alla creazione», contro il §6.2 («nasce **senza cliente**») e il modello (`billing_account_id` facoltativo). §3.1: mancano il magazzino di partenza e di arrivo; in tutta la guida non ci sono i **prelievi**, lo scarico all'emissione, l'arrivo alla consegna del trasferimento né i motivi della merce che spengono «Emetti» (§9 elenca solo indirizzo e cliente). §3.1 «per cosa (`utility_id`) … opzionali»: col cliente la utility è obbligatoria (`chk_ddt_ba_utility_insieme`). §11-bis «per la futura nota di credito» e il rimando ai brief: già in RE. §14: `E_DDT_VALIDAZIONE` e `E_DDT_NESSUNA_RIGA` sono codici del backend, la tabella li mescola con quelli del database. Il resto (§3.6, §4.2-4.4, §6.3, §7, §9 sul cliente sospeso, §15.3 «Chi toglie un legame») è coerente col codice |
| `gestione-magazzino.md` | coerente nel testo. La frase «alla consegna, la carica in quello d'arrivo» il codice non la mantiene sempre (DD-2); la riconsegna di un kit non scarica (DD-1). Se si corregge il codice la guida resta giusta |
| `modello-documento-di-vendita.md` (§10, riga del DDT) | coerente |
| `gestione-ordini.md` (nei punti sulla bolla) | «append-only» alla riga 287: già nel rapporto OR. Il resto è coerente |
| `righe-del-documento.md` | coerente nei punti che nominano la bolla |
| `negozio-area-clienti.md` | coerente (rimanda al verbo di conferma) |
| `uso-di-obsoleto.md` | coerente coi trigger montati |
| `automazione-db.md` | coerente (il vettore della bolla è storia) |
| `fatturazione.md`, `gestione-preventivi.md`, `storicizzazione-tabelle.md` | coerenti nelle righe che nominano le tabelle; non lette oltre |
| `statistiche-del-planner.md`, `database-che-resta-veloce.md` | coerenti (solo esempi) |
| `dbzero/anagrafiche/_soggetto-da-verificare.md` | coerente col guard del cliente |

### DD 4. Domande per Tid

* **D-DD-1 — La riconsegna di un kit copia i componenti?** La decisione del 2026-08-28 (`brief-db-ddt-riconsegna-eredita-testata` §8.7) dice di no, ed è di prima del magazzino. Oggi senza componenti la merce non esce (DD-1). Se sì: i componenti della riga di bolla d'origine, in proporzione alla quantità, col prezzo solo quando non c'è un ordine.
* **D-DD-2 — Il segno della vendita confermata vuole una porta come lo stato?** (DD-3.) Vale per la bolla e per l'ordine.
* **D-DD-3 — Il permesso di generare una bolla dall'ordine sta nel database?** La riconsegna ce l'ha, l'evasione no (DD-4). Anche `fn_ddt_riga_correggi_qta_evasa`, che è `DEFINER`, dichiara nel COMMENT «nessun guard di permesso a DB». È la stessa domanda di D-RE-1.
* **D-DD-4 — Ora che il risolutore IVA c'è, la riconsegna senza ordine smette di copiare l'aliquota?** (DD-9.) Oppure si tiene, perché si restituisce ciò che è uscito, e allora si toglie la promessa dal corpo e dalla pagina.
* **D-DD-5 — `vw_partite_merce` e `vw_af_merce_per_riga` restano?** Nessuno le legge fuori dai pgTAP (DD-25). Ritirarle vuol dire portare i test sulle funzioni.
* **D-DD-6 — Cinque guard d'emissione o uno?** La divisione di oggi è dichiarata voluta; il costo è che un motivo nuovo va aggiunto in due posti (DD-26).


## Rapporto RE — resi di vendita (schema `vendite`)

* Area: il reso con le sue righe e i quattro ponti (rientri, riconsegne, rinunce, accrediti); i verbi di conferma, annullo, posta di magazzino, accredito e annullo dell'accredito, chiusura e riapertura della riconsegna; tetti e residui; le viste di lista, dettaglio, «da accreditare» e «da riconsegnare».
* Oggetti: 39 (13 funzioni, 13 trigger function, 7 tabelle di cui una partizione, 6 viste).
* Data: 2027-01-02. Sola lettura. Fonti: `RE-oggetti.tsv`, `RE-corpi.sql` (letto per intero), `RE-guide.txt`; le 32 pagine `manual/` dell'area (lette per intero); catalogo di dbdev con `q.sh` (vincoli, indici, trigger, policy, `proacl`, `config.codici_errore`, `config.messaggi_errore`, `config.sorgenti`); corpi vivi di `script.fn_check_reso_annullabile`, `script.fn_check_rinuncia_reversibile`, `vendite.fn_genera_ddt_riconsegna`; backend solo per i chiamanti (`resi_repository.py`, `_coda_documento_filtro.py`, `views_resi.py`); `registro-residui-aperti.md` (nessuna voce sui miei oggetti).
* Guide principali: `gestione-ddt.md` §11-bis, `gestione-magazzino.md`, `fatturazione.md` §«Il documento che torna indietro», `righe-del-documento.md`, `iva-risolutore-di-riga.md`, `uso-di-obsoleto.md`.
* Decisione rispettata e non riproposta: sulle righe di reso il guard dell'articolo ammesso non è montato, ed è voluto.

### RE 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_accredita_riga_reso | forma: C2-scopo-rev C3 C6:sql data | stantia | sospetto | vivo | coda letta prima del lucchetto (RE-2); nessun permesso nel DB (RE-3); manca un codice nella pagina (RE-22) |
| fn_annulla_accredito_riga_reso | forma: C1 C2-scopo-rev C3 data | **falsa** | **difetto** | vivo | nessun permesso nel DB (RE-3); pagina senza parametri né errori, e una frase falsa su `%TYPE[]` (RE-18, RE-22); COMMENT falso sulla RLS del ponte (RE-30) |
| fn_annulla_reso | forma: C2-scopo-rev C3 C5-firma | stantia | sospetto | vivo | ri-flip della bolla senza lucchetto (RE-4); pagina indietro su permesso e vista (RE-23) |
| fn_chiudi_riconsegna_reso | forma: C2-scopo-rev C3 C5-firma | stantia | **difetto** | vivo | nessun permesso nel DB (RE-3); messaggio di un altro verbo (RE-6); «senza modulo magazzino» (RE-20) |
| fn_conferma_reso | forma: C2-scopo-rev C3 C5-firma | stantia | sospetto | vivo | la pagina non dice che la conferma muove la merce (RE-19); flip della bolla senza lucchetto (RE-4) |
| fn_posta_reso | **manca** | — | ok | vivo | concetto di dominio, vuole una pagina (RE-24); COMMENT con marche (RE-31) |
| fn_resi_da_accreditare | forma: C2-scopo-rev C3 C6:sql data | stantia | ok | vivo | la «richiesta BE ⏳» è già fatta (RE-21) |
| fn_resi_riga_accreditato_partita | forma: C2-scopo-rev C3 C6:sql data | stantia | ok | vivo | consumatori indietro (RE-23); COMMENT indietro (RE-30) |
| fn_resi_riga_residuo_riconsegna | forma: C2-scopo-rev C3 C5-firma data | ok | ok | vivo | la pagina dice il vero, il COMMENT no: i guard non la chiamano (RE-30); `%TYPE` (RE-10) |
| fn_resi_riga_tetti_accredito | forma: C2-scopo-rev C3 data | **falsa** | **difetto** | vivo | `accredito_dovuto` non ha lettori e costa a ogni riga di ponte (RE-8); la pagina lo dà alla madre (RE-13) |
| fn_reso_merce_da_rientrare | **manca** | — | ok | vivo | regola di dominio letta da BE e FE, vuole una pagina (RE-24) |
| fn_reso_muove_merce | **manca** | — | ok | vivo | interno, basta il COMMENT; ma oggi il COMMENT dice il falso sull'annullo (RE-30) |
| fn_riapri_riconsegna_reso | forma: C2-scopo-rev C3 C5-firma | **falsa** | **difetto** | vivo | la pagina dice «gate non ancora attivo», ed è attivo (RE-12); nessun permesso nel DB (RE-3); messaggio falso (RE-6) |
| resi | ok | ok | **difetto** | vivo | niente lega le righe alla bolla d'origine (RE-1); COMMENT con marche (RE-31) |
| resi_righe | forma: C5-firma | ok | **difetto** | vivo | riga non legata alla bolla del reso (RE-1); COMMENT con marche (RE-31) |
| resi_righe_accrediti | forma: C2-scopo0 C3 C6:sql data | ok | ok | vivo | pagina giusta, COMMENT falso sui due tetti (RE-30) |
| resi_righe_riconsegne | forma: C2-scopo-rev C3 C5-firma data | stantia | ok | vivo | scrittori e stato `RINUNCIATA` mancano (RE-23) |
| resi_righe_rientri | ok | ok | ok | vivo | pagina giusta, COMMENT falso in due punti (RE-30) |
| resi_righe_rinunce | forma: C2-scopo-rev C3 C5-firma data | stantia | ok | vivo | «senza modulo magazzino» (RE-20) |
| note_resi | **manca** | — | ok | vivo | le sorelle `note_ddt`, `note_ordini`… hanno la pagina (RE-24) |
| trgfn_resi_accrediti_guard | forma: C2-scopo-rev C3 data | ok | ok | vivo | — |
| trgfn_resi_default_magazzino | **manca** | — | ok | vivo | interno: il significato sta in `resi.md`; COMMENT giusto (RE-24) |
| trgfn_resi_gen_numero | forma: C2-scopo-rev C3 vedi-anche | ok | ok | vivo | la sequenza `vendite.resi_numero_seq`, che la pagina dice fuori uso, esiste ancora (RE-25) |
| trgfn_resi_guard_cliente_ddt | ok | ok | ok | vivo | — |
| trgfn_resi_guard_ddt_consegnato | ok | ok | ok | vivo | — |
| trgfn_resi_guard_magazzino | **manca** | — | ok | vivo | interno: il significato sta in `resi.md`; COMMENT con marche (RE-24, RE-31) |
| trgfn_resi_guard_transizione | forma: C2-scopo-rev C3 C5-firma data vedi-anche | ok | ok | vivo | COMMENT con marche (RE-31) |
| trgfn_resi_normalize | ok | ok | ok | vivo | — |
| trgfn_resi_riconsegne_guard | forma: C2-scopo-rev C3 C5-firma data vedi-anche | ok | ok | vivo | formula del residuo in copia, dichiarata voluta (RE-29); `%TYPE` (RE-10) |
| trgfn_resi_righe_guard_origine_coerente | forma: C1 C2-scopo-rev C3 | ok | sospetto | vivo | legge il fulfillment sotto RLS (RE-11); non controlla la bolla del reso (RE-1) |
| trgfn_resi_righe_guard_quantita | forma: C2-scopo-rev C3 C5-firma vedi-anche | ok | **difetto** | vivo | tace se la riga di bolla non si vede (RE-5); conta le righe disattivate (RE-7) |
| trgfn_resi_righe_rientri_guard | **manca** | — | ok | vivo | interno: il significato sta in `resi_righe_rientri.md`; COMMENT con marche (RE-24, RE-31) |
| trgfn_resi_rinunce_guard | forma: C2-scopo-rev C3 C5-firma data | ok | ok | vivo | formula in copia, voluta (RE-29) |
| vw_resi_da_accreditare | forma: C2-scopo-rev C3 C6:sql data | **falsa** | ok | vivo | «solo merce nata da un ordine e non composita», «27 colonne», «NC futura» (RE-17) |
| vw_resi_da_riconsegnare | forma: C2-scopo-rev C3 C5-firma data | **falsa** | **difetto** | vivo | due stati che la vista non può mai restituire (RE-9, RE-14) |
| vw_resi_lista | ok | ok | ok | vivo | — |
| vw_resi_righe_dettaglio | forma: C2-scopo-rev C3 C6:sql data | **falsa** | ok | vivo | «`resi_righe` non ha la RLS»: ce l'ha (RE-15); CASE dello stato in copia (RE-28) |
| vw_resi_righe_effettive | forma: C1 C2-scopo-rev C3 C6:sql data | **falsa** | ok | vivo | la pagina descrive il filtro sul letterale `CONFERMATO`, che non c'è più (RE-16) |
| vw_stato_sorgente_reso | ok | ok | ok | vivo | — |

### RE 2. Scoperte

#### CODICE

**RE-1 — Niente lega la riga di reso alla bolla da cui il reso dichiara di nascere.** *Verificato* (sul catalogo: assenza del controllo; l'effetto non è stato eseguito). **Classe A.**
Fatto: `vendite.resi` dichiara la bolla in `sorgente_id` (`chk_resi_sorgente_forma`, `trgfn_resi_guard_cliente_ddt`). `vendite.resi_righe.ddt_riga_id` ha solo la FK verso `ddt_righe(id)`. Fra i trigger montati su `resi_righe` (elenco in `RE-corpi.sql`) nessuno confronta `ddt_righe.ddt_id` con `resi.sorgente_id`: né `trgfn_resi_righe_guard_origine_coerente` (guarda natura e ordine), né `trgfn_resi_righe_guard_quantita` (guarda la quantità), né `trgfn_padri_esistenti` (guarda che il padre esista). La policy `rls_resi_righe_ef_whitelist` giudica solo il `reso_id`.
Perché: il modello ammette una riga di reso su una riga di un'altra bolla, anche di un altro cliente. I lettori a valle prendono strade diverse: `fn_conferma_reso` e `fn_annulla_reso` cambiano lo stato della bolla di `resi.sorgente_id`; `fn_posta_reso` carica la merce dai prelievi della riga di bolla della riga; `fn_accredita_riga_reso` rettifica la fattura della bolla della riga. Il billing account del reso è quello della bolla di testata (`trgfn_resi_guard_cliente_ddt`), quindi un accredito può nascere su una fattura di un altro cliente, senza errore. La pagina di `trgfn_resi_righe_guard_origine_coerente` dice che i guard servono a «coprire le scritture che non passano dal service»: qui manca proprio quello.
Già noto / deciso: niente trovato (`brief-db-resi-vendita`, `brief-db-sorgente-documento-e-riga`, registro dei residui). Il backend controlla la coppia riga–bolla nel service (`resi_service.py`, riga 1017).
Proposta: un guard su `resi_righe` (INSERT e UPDATE di `ddt_riga_id`, `reso_id`) che chiede `ddt_righe.ddt_id = resi.sorgente_id`, letto fuori dalla RLS; un pgTAP col caso «riga di un'altra bolla».

**RE-2 — `fn_accredita_riga_reso` legge la coda prima di prendere il lucchetto: due chiamate insieme possono accreditare due volte.** *Sospetto* (letto sul corpo, non eseguito). **Classe A** (B nel caso a una sola unità fatturante).
Fatto: il passo 2 legge `accredito_dovuto` da `fn_resi_da_accreditare` e lo tiene in `v_coda`; il lucchetto (`pg_advisory_xact_lock` sulla riga di bolla) arriva al passo 5, e il `FOR UPDATE` su `resi_righe` solo dentro il guard del ponte, alla prima `INSERT`. Dopo il lucchetto la funzione rilegge il progressivo `#RET` e le unità fatturanti, ma non la coda: `v_residuo := v_coda.accredito_dovuto`.
Perché: la seconda chiamata aspetta sul lucchetto, poi riparte col dovuto vecchio. Se la partita ha due unità fatturanti (corsia bolla e corsia ordine: il modello le ammette, `fatturato_merce` e `fatturato_da_ordine`) la prima unità risulta piena (`qta_padre - accreditato_padre = 0`, `CONTINUE`), e la quota finisce sulla seconda: coppia nuova per `uq_resi_accrediti_pair`, tetto del documento rispettato, uguaglianza finale soddisfatta. Risultato: doppio accredito, senza errore. Con una sola unità e un reso parziale la seconda chiamata cade sulla `UNIQUE`: errore grezzo `23505` al posto di `E_ACCREDITO_GIA_ESEGUITO`. La pagina promette «l'idempotenza non dipende da una finestra temporale»; il test 9 di `test-fn-accredita-riga-reso-v1.sql` prova due clic in fila, non due insieme.
Già noto / deciso: niente trovato. `fn_annulla_accredito_riga_reso`, lo specchio, prende il `FOR UPDATE` su `resi_righe` in testa, prima di leggere.
Proposta: prendere il `FOR UPDATE` sulla riga di reso (o il lucchetto consultivo: la riga di bolla si conosce già dal primo `SELECT`) prima di leggere la coda.

**RE-3 — Quattro verbi dei resi scrivono senza il guard del permesso che i gemelli hanno, e sono eseguibili da `PUBLIC`.** *Verificato* (corpi e `proacl`). **Classe A.**
Fatto: `fn_conferma_reso` e `fn_annulla_reso` chiamano `script.fn_guard_passaggio`; `fn_genera_ddt_riconsegna` chiama `script.fn_guard_livello(v_utente,'vendite','reso','TUTTO')`; tutti e tre hanno `EXECUTE` solo a `zeroerp_app`. `fn_chiudi_riconsegna_reso`, `fn_riapri_riconsegna_reso`, `fn_accredita_riga_reso` e `fn_annulla_accredito_riga_reso` non hanno nessun controllo di permesso e il loro `proacl` è `{=X/…}`: eseguibili da chiunque.
Perché: il COMMENT di `fn_chiudi_riconsegna_reso` dice «la stessa porta» della generazione; la porta dello stato sì, quella del permesso no. La guida `gestione-ddt.md` §11-bis dichiara per la riconsegna «lo genera chi ha il livello pieno (`TUTTO`) sul reso»: per le due uscite gemelle (chiudere, riaprire) la regola non è nel database. Sotto resta solo la RLS del perimetro.
Già noto / deciso: per i due verbi dell'accredito la scelta è dichiarata («Il presidio permessi vive sul backend», pagina e COMMENT di `fn_accredita_riga_reso`). Per chiusura e riapertura niente trovato.
Proposta: per chiusura e riapertura, lo stesso `fn_guard_livello` della gemella e la revoca da `PUBLIC`. Per l'accredito è una domanda (D-RE-1).

**RE-4 — Il passaggio della bolla a `RESO` (e il ritorno a `CONSEGNATO`) si calcola senza lucchetto sulla bolla, quando il reso non muove merce.** *Sospetto.* **Classe A.**
Fatto: `fn_conferma_reso` prende `FOR UPDATE` sulla bolla solo dentro `IF v_muove`; `fn_annulla_reso` non lo prende mai. «Tutto reso» si calcola da `vw_resi_righe_effettive`, che vede solo ciò che è confermato e visibile alla transazione.
Perché: due resi della stessa bolla confermati insieme, che insieme la coprono, non si vedono a vicenda: la bolla resta `CONSEGNATO` con tutta la merce resa. Allo specchio, due annulli insieme possono lasciarla `RESO`. Nessun errore.
Già noto / deciso: niente trovato. Le pagine dicono che `RESO` e `CONSEGNATO` «si nominano col codice»: i due letterali sono una scelta, non li segnalo.
Proposta: il `FOR UPDATE` sulla bolla in tutti e due i verbi, sempre.

**RE-5 — `trgfn_resi_righe_guard_quantita` lascia passare se non vede la riga di bolla.** *Verificato* (sul corpo). **Classe A.**
Fatto: `SELECT quantita INTO v_consegnato FROM vendite.ddt_righe WHERE id = NEW.ddt_riga_id`, senza controllo di `FOUND`; poi `v_residuo := v_consegnato - v_gia_reso; IF NEW.quantita > v_residuo`. La funzione è INVOKER e `ddt_righe` ha la RLS.
Perché: con la riga di bolla fuori perimetro `v_consegnato` è NULL, il confronto è NULL e il guard tace: la quantità non ha tetto. La FK passa comunque (non guarda la RLS). È la strada aperta da RE-1. I gemelli (`trgfn_resi_guard_cliente_ddt`) sul non trovato rifiutano.
Già noto / deciso: niente trovato.
Proposta: rifiutare sul non trovato, o leggere il tetto fuori dalla RLS come fa `fn_resi_riga_tetti_accredito`.

**RE-6 — Chiusura e riapertura della riconsegna sollevano frasi che parlano di un'altra operazione.** *Verificato* (`config.messaggi_errore`). **Classe B.**
Fatto: `fn_riapri_riconsegna_reso`, quando non c'è nessuna rinuncia da riaprire, solleva `E_RESO_NESSUNA_RICONSEGNA_PENDENTE`: «Nessuna riga di ri-consegna pendente da ri-spedire per il reso». Le due funzioni, su un reso non emesso, sollevano `E_RESO_NON_CONFERMATO`: «Il reso non e' in stato CONFERMATO: ri-spedizione non ammessa». `fn_conferma_reso` solleva `E_RESO_STATO_NON_CONFERMABILE`: «Il reso non e' in stato DRAFT».
Perché: chi riapre legge che manca una riconsegna da rispedire, mentre manca una rinuncia; chi chiude legge «ri-spedizione non ammessa». Le frasi nominano `CONFERMATO` e `DRAFT` dopo che i verbi sono passati al vocabolario (colonna `emissione`, matrice).
Già noto / deciso: il riuso del codice è dichiarato («riuso del codice della gemella: la condizione è la stessa»); per la riapertura la condizione non è la stessa.
Proposta: una frase neutra per i due codici, o un codice suo per la riapertura; togliere i nomi di stato dalle frasi.

**RE-7 — Il tetto del reso conta anche le righe disattivate.** *Sospetto.* **Classe B.**
Fatto: la somma di `trgfn_resi_righe_guard_quantita` filtra `s.is_abortito IS NOT TRUE` e non `rr.attivo`; il trigger non scatta su `UPDATE OF attivo`.
Perché: `resi_righe` ha la colonna `attivo` e cinque trigger «block_deact»: la disattivazione è un caso del modello. Una riga disattivata in una bozza continua a occupare quantità: un altro reso sulla stessa riga di bolla riceve `E_RESO_QTA_SUPERA_CONSEGNATO` per merce che nessuno sta rendendo. Al contrario, riattivare una riga non ripassa dal guard (ma la quantità era già contata, quindi non sfonda).
Già noto / deciso: è dichiarato voluto che il guard conti le bozze («prenotazione», COMMENT di `vw_resi_righe_effettive`); sulle righe disattivate niente trovato.
Proposta: decidere se la riga disattivata prenota; se no, `AND rr.attivo` nella somma.

**RE-8 — `fn_resi_riga_tetti_accredito` calcola `accredito_dovuto` a ogni riga scritta sul ponte, e nessuno lo legge.** *Verificato.* **Classe C.**
Fatto: l'unico chiamante nel database è `trgfn_resi_accrediti_guard`, che legge `qta_riga_fattura` e `righe_fattura`. `fn_accredita_riga_reso` legge il dovuto direttamente da `fn_resi_da_accreditare`. La funzione è `SECURITY DEFINER` con `SET`: non si incorpora, quindi la coda del documento si calcola lo stesso, una volta per riga di ponte (tre volte per un kit a tre componenti). Restano i pgTAP (`test-fn-resi-da-accreditare-chiusura-v1`).
Perché: il commento interno e la pagina dicono «lo consuma la madre, che verifica l'uguaglianza»: non è così.
Già noto / deciso: niente trovato.
Proposta: togliere la colonna (è un `DROP` + `CREATE`), o farla leggere alla madre se si vuole il dovuto «sopra la RLS»; correggere commento e pagina.

**RE-9 — `vw_resi_da_riconsegnare` ha due stati che non può restituire.** *Verificato* (definizione della vista). **Classe C.**
Fatto: la `WHERE` chiede `fn_resi_riga_residuo_riconsegna(rr.id) > 0`; i rami `RINUNCIATA` (residuo = 0 con rinunce) e `COMPLETATA` (residuo = 0) del `CASE` di `stato_riconsegna` non sono raggiungibili.
Perché: i due stati vivono davvero solo in `vw_resi_righe_dettaglio`. Vedi RE-14 per la pagina.
Proposta: togliere i due rami, o dire nella pagina che sono della vista di dettaglio.

**RE-10 — Variabili senza `%TYPE`, nomi e codici non uniformi.** *Verificato.* **Classe C.**
Fatto: `numeric` nudo dove la colonna c'è: `v_residuo`, `v_qta` (`fn_chiudi_riconsegna_reso`), `v_da_riaprire`, `v_scala` (`fn_riapri_riconsegna_reso`), `v_ric`, `v_rin` (`fn_resi_riga_residuo_riconsegna`), `v_gia_ric`, `v_gia_rin`, `v_residuo` (i due guard dei ponti), `v_gia_reso`, `v_residuo` (`trgfn_resi_righe_guard_quantita`). Tre codici per lo stesso «parametro non valido»: `E_PARAMETRO_INVALIDO` (accredito, chiusura, riapertura), `E_VALIDAZIONE` (conferma, annullo), `E_VENDITE_CHIAMATA_NON_VALIDA` (posta). Il nome passato a `fn_log_and_raise_error` è ora `'fn_annulla_reso'` ora `'vendite.fn_annulla_reso'` nella stessa funzione; lo schema è `'database'` nei guard dei ponti e `'vendite'` altrove.
Proposta: allineare al prossimo passaggio su ciascuna funzione.

**RE-11 — `trgfn_resi_righe_guard_origine_coerente` conta le origini sotto la RLS di chi scrive.** *Sospetto.* **Classe A.**
Fatto: la funzione è INVOKER e legge `vendite.ordini_righe_fulfillment` (che ha la RLS) per contare le origini. Con zero origini visibili e `ordine_riga_id` vuoto, passa.
Perché: è il caso che il guard esiste per fermare («campo vuoto su merce ordinata: l'ordine non se ne accorge»). La pagina di `fn_resi_riga_tetti_accredito` scrive che in questo guard «la riga correlata si legge da una `SECURITY DEFINER`»: il corpo vivo non lo fa. Se un operatore possa vedere la riga di bolla e non il suo fulfillment dipende dalla policy del fulfillment, che non ho verificato.
Già noto / deciso: niente trovato.
Proposta: verificare la policy; se il caso esiste, leggere il conteggio fuori dalla RLS.

#### DOC-FALSA

**RE-12 — `fn_riapri_riconsegna_reso.md`: «il gate per la nota di credito — progettato, non ancora attivo».** **Classe C.**
Citazione: «il ramo NC non esiste ancora […] `script.fn_check_rinuncia_reversibile`, che oggi non produce motivi ostativi». Fatto: il corpo vivo della check restituisce `E_RESO_RINUNCIA_ACCREDITO_ESEGUITO` quando la riga ha un accredito, e la madre lo solleva. Il COMMENT della funzione dice il vero; i commenti interni («Gate dormiente: oggi nessun motivo») no. In più la pagina nomina `vendite.storico`, che non esiste (`to_regclass` nullo): lo storico è `storico.resi_righe_rinunce`.

**RE-13 — `fn_resi_riga_tetti_accredito.md`: chi consuma `accredito_dovuto`, e la cura nel guard dell'origine.** **Classe C.**
Citazioni: «`accredito_dovuto` … `fn_accredita_riga_reso`, come uguaglianza»; «È esattamente il difetto già visto in `trgfn_resi_righe_guard_origine_coerente`, e la cura è la stessa: la riga correlata si legge da una `SECURITY DEFINER`». Fatti: la madre non chiama questa funzione (RE-8); il guard dell'origine è INVOKER e legge direttamente (RE-11). La stessa frase sulla cura sta in `trgfn_resi_accrediti_guard.md`.

**RE-14 — `vw_resi_da_riconsegnare.md`: `RINUNCIATA` e `COMPLETATA` «restano per chi legge la vista per `resi_riga_id`».** **Classe C.**
Fatto: il filtro sul residuo è nella vista, quindi vale anche per chi la legge per chiave: quelle righe non escono mai (RE-9).

**RE-15 — `vw_resi_righe_dettaglio.md` (e il COMMENT della vista): «`vendite.resi_righe` non ha la RLS».** **Classe C.**
Citazione: «Misurato: `vendite.resi` ha `relrowsecurity = t`, `vendite.resi_righe` **no**». Fatto: `relrowsecurity` è vero su `resi_righe`, con la policy `rls_resi_righe_ef_whitelist`. Il join alla testata resta corretto, ma il motivo scritto non è più vero. La pagina porta anche una misura come motivo («le tre righe con un accredito…», «0 differenze su 17 righe»).

**RE-16 — `vw_resi_righe_effettive.md`: il filtro descritto non è quello della vista.** **Classe C.**
Citazione: «`stati_doc_reso.codice_interno = 'CONFERMATO'` — whitelist», con `config.stati_doc_reso` fra i join. Fatto: la vista incontra `script.vw_stati_doc_reso_merce_rientrata` e filtra `sr.merce_rientrata`; nessun letterale. Il COMMENT lo dice giusto.

**RE-17 — `vw_resi_da_accreditare.md`: il perimetro scritto in fondo contraddice la vista (e la testa della stessa pagina).** **Classe C.**
Citazioni: «Perimetro ereditato dal contatore: solo merce nata da un ordine e non composita. Le righe reso senza `ordine_riga_id` (standalone) non entrano più»; «stesse 27 colonne»; «La generazione della nota di credito arriva con una slice successiva»; «Il conto però vive sulla partita (riga d'ordine)». Fatti: la coda si aggancia a `ddt_riga_id` (la pagina stessa lo dice in testa) e i kit si accreditano (`fn_accredita_riga_reso`); le colonne sono 32; il verbo dell'accredito esiste; la partita è la riga di bolla. Non ho verificato la frase sul motivo `FISIOLOGICO` del backlog (è di un'altra area).

**RE-18 — `fn_annulla_accredito_riga_reso.md`: «`colonna%TYPE[]`, che PostgreSQL non supporta».** **Classe C.**
Fatto: `trgfn_resi_accrediti_guard`, nella stessa area, dichiara `v_righe vendite.fatture_righe.id%TYPE[]` ed è viva. La stessa frase sta nel corpo della funzione.

#### DOC-STANTIA

**RE-19 — `fn_conferma_reso.md` descrive la conferma di prima del magazzino.** **Classe C.** Gli «Effetti (in ordine)» sono tre: stato, ordine, bolla. Mancano: il permesso dalla matrice (`fn_guard_passaggio`), la testata presa nel perimetro, il lucchetto della bolla, la check della merce (`script.fn_check_reso_merce`), i rientri automatici, i carichi (`fn_posta_reso`). In più dice «resi non-ANNULLATI» per il reso totale: il corpo conta i resi effettivi (merce rientrata), quindi non le bozze. La pagina di `resi` racconta tutto giusto.

**RE-20 — «Senza modulo magazzino non c'è nulla da movimentare, ma quando il magazzino arriverà il movimento partirà da qui».** **Classe C.** Sta in `fn_chiudi_riconsegna_reso.md`, in `resi_righe_rinunce.md`, nei due COMMENT e nel corpo di `fn_chiudi_riconsegna_reso`. Il magazzino c'è, e la merce del reso è già caricata alla conferma. Che cosa succede alla merce di una quota rinunciata va detto al presente (D-RE-3).

**RE-21 — La «richiesta BE ⏳» della coda per documento è già fatta.** **Classe C.** `fn_resi_da_accreditare.md` («oggi leggono la vista, che risponde giusto ma paga tutto») e `vw_resi_da_accreditare.md`. Fatto: `_coda_documento_filtro.py` (riga 141) porta da `vw_resi_da_accreditare` a `fn_resi_da_accreditare`.

**RE-22 — Pagine dei due verbi dell'accredito incomplete.** **Classe C.** `fn_accredita_riga_reso.md`: la tabella dei codici non ha `E_ACCREDITO_KIT_SENZA_PADRE`, che il corpo solleva. `fn_annulla_accredito_riga_reso.md`: non ha parametri, passi né codici (`E_ACCREDITO_MOTIVO_OBBLIGATORIO`, `E_VALORE_MANCANTE`, `E_ACCREDITO_ANNULLO_INCOMPLETO`, i motivi di `script.fn_check_accredito_annullabile`), né il lucchetto; tutto questo sta solo nel COMMENT.

**RE-23 — Ritocchi minori.** **Classe C.** `fn_resi_riga_accreditato_partita.md`: «la consuma `vw_resi_da_accreditare`»; oggi la chiamano `fn_resi_da_accreditare` e `vw_resi_righe_dettaglio`; porta una misura («partita 17163»). `resi_righe_riconsegne.md`: «popolata solo da `fn_genera_ddt_riconsegna`»; la correggono anche `fn_ddt_riga_correggi_qta_evasa` (UPDATE) e `fn_ddt_riga_ritira_legami` (DELETE); fra gli stati derivati manca `RINUNCIATA`; non nomina i due trigger di blocco e di legame. `fn_annulla_reso.md`: non dice il permesso (`fn_guard_passaggio`) né il `FOR UPDATE` nel perimetro; dice che `vw_resi_righe_effettive` «filtra i soli `CONFERMATO`». `fn_chiudi_riconsegna_reso.md` e `vw_resi_righe_dettaglio.md`: «consumatore previsto» e «la capability lo espone come `can_riconsegna`» sono veri, ma scritti al futuro.

#### DOC-MANCANTE

**RE-24.** **Classe C.**

Concetti di dominio, vogliono una pagina:

* `fn_posta_reso` — il posting del reso: un carico per rientro, al costo dell'uscita d'origine. La guida del magazzino la nomina.
* `fn_reso_merce_da_rientrare` — la regola delle voci (riga o componenti, proporzione, «automatico»). La leggono backend e frontend.
* `note_resi` — la partizione delle note del reso. Le sorelle (`note_ddt`, `note_ordini`, `note_preventivo`, `note_contratto`, `note_fatture`, `note_offerte_commerciali`) hanno la pagina.

Dettagli interni, basta il COMMENT:

* `fn_reso_muove_merce` — un predicato sopra la funzione delle voci. Il COMMENT va corretto (RE-30).
* `trgfn_resi_default_magazzino`, `trgfn_resi_guard_magazzino` — il significato sta in `resi.md` §«La merce rientra in magazzino».
* `trgfn_resi_righe_rientri_guard` — il significato sta in `resi_righe_rientri.md`.

#### MORTO

**RE-25.** Nessuno dei 39 oggetti è morto. Fuori elenco, di passaggio: la sequenza `vendite.resi_numero_seq` esiste ancora, senza dipendenze in `pg_depend` e senza funzioni che la nominino; la pagina di `trgfn_resi_gen_numero` dice che «non c'entra più niente». **Classe C.** Candidata al ritiro. Rami morti: RE-9; la colonna senza lettori: RE-8.

#### DUPLICATO / BB

**RE-26 — «Riproietta lo stato degli ordini toccati dal reso»: quattro copie.** **Classe C.** Lo stesso ciclo (`SELECT DISTINCT orr.ordine_id … PERFORM vendite.fn_ordine_proietta_stato_evasione`) sta in `fn_conferma_reso`, `fn_annulla_reso`, `fn_chiudi_riconsegna_reso`, `fn_riapri_riconsegna_reso` (e, dice il commento, in `fn_genera_ddt_riconsegna`). Due varianti: conferma e annullo filtrano `riapre_residuo`, chiusura e riapertura no. Candidato: una funzione «ordini del reso da riproiettare».

**RE-27 — «La bolla è resa per intero»: due copie.** **Classe C.** Il predicato (`bool_and(reso >= quantita)` sulle righe attive di merce, da `vw_resi_righe_effettive`) sta in `fn_conferma_reso` e in `fn_annulla_reso`. Le pagine avvertono che «le due madri cambiano insieme»: è la definizione di una copia. Candidato: una funzione di lettura.

**RE-28 — Lo stato della riconsegna: due copie.** **Classe C.** Il `CASE` di `stato_riconsegna` e le due sottoquery delle somme stanno in `vw_resi_da_riconsegnare` e in `vw_resi_righe_dettaglio` («allineato 1:1», dice la pagina).

**RE-29 — Copie piccole, e una dichiarata voluta.** **Classe C.** La porta «reso emesso» e la lettura di `p_righe` (`[{resi_riga_id, qta}]`) sono uguali in chiusura e riapertura (e nella generazione). La ricerca del tipo `DDT_VENDITA` per `codice_interno` è scritta in quattro trigger function della testata. La formula del residuo nei due guard dei ponti è una copia **dichiarata voluta** (`fn_resi_riga_residuo_riconsegna.md` §«Perché non la usano i guard»): non la propongo. I tre guard dei ponti sono una famiglia voluta, uno per ponte.

#### COMMENT

**RE-30 — COMMENT che dicono il falso.** **Classe C.**

* `fn_reso_muove_merce`: «`vendite.fn_annulla_reso` li storna solo per lui». L'annullo storna sempre, «senza ricalcolare se il reso muove merce» (corpo, COMMENT e pagina di `fn_annulla_reso`, guida del magazzino).
* `fn_resi_riga_residuo_riconsegna`: «prima ripetuta in … `trgfn_resi_riconsegne_guard`: modificarla qui la allinea in tutti». Il guard ha la sua copia (RE-29).
* `fn_annulla_accredito_riga_reso`: «`commesse_attivita` ha la RLS e il ponte no». Il ponte ha la RLS (`rls_resi_righe_accrediti_ef_whitelist`). Lo stesso nel corpo («Si legge dal ponte, che non ha RLS»).
* `vw_resi_righe_dettaglio`: «`vendite.resi_righe` NON ce l'ha» (RE-15).
* `resi_righe_accrediti`: «Due tetti, imposti dal guard». Il guard ne tiene uno; quello della merce sta nella madre (la pagina lo dice giusto).
* `resi_righe_rientri`: «Si scrive solo in bozza (`trgfn_resi_righe_rientri_guard`)»: lo dice `trgfn_doc_righe_lock_fuori_bozza`. «È la SORGENTE del carico (`RESO_VENDITA_RIENTRO`)»: quel tipo non è in `config.sorgenti`; il carico dichiara `RESO_VENDITA` con il rientro come dettaglio.
* `fn_resi_riga_accreditato_partita`: «consumato da `vendite.vw_resi_da_accreditare`» (oggi dalla funzione della coda e dalla vista di dettaglio).
* `fn_chiudi_riconsegna_reso`, `resi_righe_rinunce`: «senza modulo magazzino» (RE-20).

**RE-31 — COMMENT con marche (`rev`, nome di brief, id di changeSet, data).** **Classe C.** `fn_annulla_accredito_riga_reso`, `fn_posta_reso`, `fn_resi_riga_accreditato_partita`, `fn_resi_riga_residuo_riconsegna`, `fn_reso_merce_da_rientrare`, `trgfn_resi_guard_magazzino`, `trgfn_resi_guard_transizione`, `trgfn_resi_riconsegne_guard`, `trgfn_resi_righe_guard_origine_coerente`, `trgfn_resi_righe_rientri_guard`, `trgfn_resi_rinunce_guard` (anche gli id numerici dei codici, 533 e 560), `vw_resi_righe_dettaglio`, `vw_resi_righe_effettive`, e le tabelle `resi`, `resi_righe`, `resi_righe_accrediti`, `resi_righe_riconsegne`, `resi_righe_rientri`, `resi_righe_rinunce`. Nessun COMMENT vuoto. Senza marche e giusti: `fn_accredita_riga_reso`, `fn_annulla_reso`, `fn_conferma_reso`, `fn_resi_da_accreditare`, `fn_resi_riga_tetti_accredito`, `fn_riapri_riconsegna_reso`, le viste di coda e di lista, `note_resi`.

### RE 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `gestione-ddt.md` §11-bis «Reso della merce» | **guida indietro**. «reso a credito → alimenta la coda "da accreditare" … per la futura nota di credito»: la coda non dipende più dal tipo (entra chi ha il conto in rosso, anche la riconsegna, con l'etichetta `FACOLTATIVA`) e la nota di credito esiste. Non nomina la chiusura e la riapertura della riconsegna (le rinunce), né le etichette `DOVUTA` / `FACOLTATIVA`: nessuna guida le racconta. Chiude rimandando a due brief («Il modello completo del reso … è nei brief»). Il resto (nascita dalla bolla, stati, annullo, permesso della riconsegna) è coerente. |
| `gestione-magazzino.md` (rientro del reso, annullo, costo) | **coerente**. «annullo della bolla e del reso chiamano sempre: che cosa c'è da stornare lo dice il registro» è ciò che fa `fn_annulla_reso` (ed è il COMMENT di `fn_reso_muove_merce` a dire il contrario, RE-30). |
| `fatturazione.md` §«Il documento che torna indietro: la nota di credito» | **coerente** nei punti che nominano i miei oggetti (arco reso → nota da `resi_righe_accrediti`, gruppo delle attività nate `NOTA_CREDITO`). |
| `iva-risolutore-di-riga.md` §«Il reso di una riga spezzata va su tutte e due le metà» | **coerente** con il ciclo delle parti di `fn_accredita_riga_reso`. |
| `righe-del-documento.md` (note e righe del reso, frecce) | **coerente**. |
| `uso-di-obsoleto.md` (tabella: `resi.magazzino_id`, `resi_righe_rientri.ubicazione_id`) | **coerente** con i trigger montati (`magazzino_non_ritirato`, `ubicazione_non_ritirata`). |

### RE 4. Domande per Tid

* **D-RE-1 — Il permesso dei verbi dell'accredito resta solo nel backend?** Decisione esistente: «Il presidio permessi vive sul backend, non qui: la madre deve restare usabile da un processo autorizzato» (pagina e COMMENT di `fn_accredita_riga_reso`, 2026-08-18). Dopo, i verbi del documento hanno avuto il permesso nel database (`fn_guard_passaggio`, 2026-10-25; `fn_guard_livello` nella riconsegna). Vale ancora l'eccezione per accredito e annullo dell'accredito? E chiusura e riapertura della riconsegna, che non hanno nessuna dichiarazione, seguono la gemella (RE-3)?
* **D-RE-2 — Una riga di reso può stare su una riga di una bolla diversa da quella del reso?** Se no, serve il guard di RE-1. Se sì (un reso che raccoglie più bolle), cambiano testata, stato della bolla e cliente.
* **D-RE-3 — Che cosa succede alla merce di una quota rinunciata?** I testi dicono ancora «quando il magazzino arriverà il movimento partirà da qui». Oggi la merce è già caricata alla conferma: la rinuncia non muove niente per scelta, o manca un movimento (per esempio verso un altro magazzino)?
* **D-RE-4 — Una riga di reso disattivata prenota ancora la quantità della bolla?** (RE-7.)


## Rapporto CO — commesse e attività fatturabili (schema `vendite`)

* Area: la commessa (testata, sorgenti, stati e transizioni), le sue attività coi log, il push dei documenti (cinque lister e il giro), approvazione, annullo, ritiro e oneri, l'emissione verso le attività fatturabili, la chiave del gruppo fatturabile, la selezione e la liberazione delle attività fatturabili, i guard delle due tabelle.
* Oggetti: 67 (38 funzioni, 18 trigger function, 10 tabelle di cui una partizione, 1 vista).
* Data: 2027-01-02. Sola lettura. Fonti: `CO-oggetti.tsv`, `CO-corpi.sql`, `CO-guide.txt`; catalogo di dbdev con `q.sh` (colonne, vincoli, indici, `pg_get_triggerdef`, policy, GRANT, `pg_depend`, `config.messaggi_errore`); pagine `manual/`; brief chiusi e `registro-residui-aperti.md`; backend letto solo per i chiamanti.
* Guide principali: `gestione-commesse.md`, `fatturazione.md` (Fasi 1-3, snapshot del prezzo, emissione mirata).
* **Letto per intero**: i 67 corpi o definizioni; le 59 pagine `manual/` esistenti (la riga degli elenchi «Vedi anche» no); `gestione-commesse.md` da «Panoramica» in poi.
* **Non letto per intero**: `fatturazione.md` (solo i paragrafi che parlano dell'area) e le altre nove guide (solo le righe che nominano gli oggetti); i brief (per parola e per paragrafo); i pgTAP (due intestazioni e ricerche per parola); le schede auto-generate (al loro posto ho interrogato il catalogo). Fuori area, letti solo quanto serve: `fn_ddt_push_diagnosi` (no), `fn_contratti_addebiti_maturati_con_provenienza` (solo il trattamento del mese), `fn_check_listino_provenienza` e `fn_check_contratto_provenienza` (no).
* Nota di metodo: nessuna scrittura. Ho chiamato solo funzioni senza effetti (`script.fn_messaggio_errore_composto`, `vendite.fn_split_gruppo_fatturabile_key`). I file di appoggio nello scratchpad li ho cancellati.

### CO 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_aggiungi_onere_commessa | ok | ok | ok | vivo | l'onere da solo non basta a emettere (CO-7); COMMENT con marche (CO-32) |
| fn_annulla_commessa | forma: C2-scopo-rev C3 data | ok | ok | vivo | |
| fn_annulla_commessa_attivita | ok | **falsa** | sospetto | vivo | la corsa con l'emissione (CO-3); tre affermazioni false (CO-19); riga assente (CO-6) |
| fn_approva_commessa_attivita | forma: C6 | ok | ok | vivo | |
| fn_batch_upsert_commessa_attivita | ok | ok | ok | vivo | |
| fn_build_gruppo_fatturabile_key | ok | stantia | ok | vivo | esempio di chiave superato (CO-23) |
| fn_cambia_stato_commessa | forma: C2-scopo0 C3 data | ok | ok | vivo | |
| fn_check_commessa_sorgente_emittente_omogeneo | **manca** | — | ok | vivo | dettaglio interno (CO-25) |
| fn_close_commessa_push_run | forma: data | ok | ok | vivo | |
| fn_commessa_proietta_stato_emittibile | forma: C2-scopo0 C3 data | ok | sospetto | vivo | senza perimetro con elenco vuoto (CO-11) |
| fn_commessa_viva_di_sorgente | ok | ok | ok | vivo | |
| fn_diagnostica_gruppi_fatturabili | ok | ok | ok | vivo | pulisce le chiavi, le sorelle no (CO-13); COMMENT con marche |
| fn_documento_uid_di_attivita | **manca** | — | ok | vivo | dettaglio interno (CO-25) |
| fn_emit_attivita_fatturabili_da_commessa | forma: C3 | stantia | **difetto** | vivo | CO-1, CO-3, CO-7, CO-14; pagina CO-23 |
| fn_get_commessa_stato | forma: C2-scopo-rev C3 C6 data | ok | **difetto** | vivo | commessa assente (CO-6); un contatore senza scrittore (CO-27) |
| fn_get_gruppo_fatturabile_riferimento | ok | ok | sospetto | vivo | eredita CO-12 |
| fn_get_or_create_commessa | forma: C2-scopo-rev C3 C6 | stantia | **difetto** | vivo | controllo irraggiungibile (CO-5); pagina CO-23 |
| fn_gruppo_fatturabile_key_di_attivita | **manca** | — | ok | vivo | concetto di dominio (CO-24) |
| fn_guard_commessa_sorgente_emittente | **manca** | — | ok | vivo | dettaglio interno (CO-25) |
| fn_libera_attivita_fatturabili | forma: C2-scopo-rev C3 C6 data | **falsa** | ok | vivo | «senza RLS» (CO-17); consumatori (CO-23, CO-31) |
| fn_link_commessa_sorgente | ok | ok | **difetto** | vivo | commessa assente (CO-6) |
| fn_list_commessa_attivita | ok | ok | **difetto** | vivo | commessa assente (CO-6); COMMENT falso sulla RLS (CO-17) |
| fn_list_commesse_emittibili | forma: C2-scopo-rev C3 C5-link C6 data | stantia | **difetto** | vivo | mese uguale e non «fino a» (CO-2); CO-23 |
| fn_list_consumi_da_pushare | ok | **falsa** | sospetto | vivo | consumo senza periodo (CO-8), mese (CO-9); pagina CO-22 |
| fn_list_contratti_da_pushare | forma: C3 | stantia | sospetto | vivo | CO-9, CO-23 |
| fn_list_ddt_da_pushare | forma: C3 | stantia | sospetto | vivo | CO-9, CO-23 |
| fn_list_emittibili_lane | forma: C2-scopo-rev C3 C6 data | stantia | ok | vivo | pagina senza il trattenuto (CO-23); COMMENT con marche |
| fn_list_ordini_da_pushare | forma: C3 | stantia | sospetto | vivo | CO-9, CO-23 |
| fn_list_preventivi_da_pushare | ok | stantia | sospetto | vivo | CO-9, CO-23 |
| fn_rendi_commessa_emittibile | forma: C2-scopo-rev C3 data | ok | sospetto | vivo | CO-11 |
| fn_riferimento_gruppo_fatturabile | forma: C2-scopo-rev C3 C6 | ok | ok | vivo | |
| fn_riga_documento_dell_attivita | **manca** | — | ok | vivo | building block: vuole una pagina (CO-24) |
| fn_riporta_attivita_da_emettere | forma: C2-scopo-rev C3 | **falsa** | ok | vivo | le tre condizioni sono superate (CO-16); «senza RLS» (CO-17) |
| fn_ritira_commessa_attivita_da_sorgente | ok | stantia | ok | vivo | l'onere può avere un documento (CO-23) |
| fn_select_attivita_fatturabili | ok | stantia | ok | vivo | la pagina tace il perimetro del giro (CO-23); è la seconda metà di CO-1 |
| fn_split_gruppo_fatturabile_key | ok | ok | **difetto** | vivo | «non solleva mai» non è vero (CO-12) |
| fn_start_commessa_push_run | forma: C6 data | ok | ok | vivo | |
| fn_upsert_commessa_attivita | forma: C3 | stantia | ok | vivo | la pagina non dice la descrizione (CO-23) |
| attivita_consumi | forma: C2-scopo-rev C3 | stantia | ok | vivo | colonna che non c'è (CO-23) |
| attivita_fatturabili | forma: C3 | stantia | ok | vivo | nome di vincolo (CO-23); COMMENT vecchio (CO-31) |
| commesse | forma: C2-scopo-rev C3 | stantia | sospetto | vivo | la chiave protetta per due colonne su undici (CO-10); pagina CO-23 |
| commesse_attivita | forma: C3 | ok | ok | vivo | `prezzo_da_riallineare` senza scrittore (CO-27) |
| commesse_attivita_log | forma: C3 data | **falsa** | ok | vivo | un evento dichiarato, sei veri (CO-20) |
| commesse_push_log | forma: data | ok | ok | vivo | |
| commesse_sorgenti | ok | ok | ok | vivo | COMMENT indietro (CO-31) |
| stati_commessa | forma: C2-scopo-rev C3 data | ok | ok | vivo | `emittibile` senza unicità (CO-15) |
| transizioni_stati_commessa | forma: C1 C2-scopo-rev C3 C6 data | stantia | ok | vivo | INSERT e azioni «future» (CO-23) |
| note_attivita_fatturabili | forma: C5-firma data | ok | ok | vivo | |
| trgfn_attivita_fattore_alla_data | ok | ok | ok | vivo | |
| trgfn_attivita_fatturabili_guard_ba_coerenza | forma: C2-scopo-rev C3 data | ok | ok | vivo | COMMENT con marche |
| trgfn_attivita_fatturabili_guard_commessa | ok | ok | ok | vivo | |
| trgfn_attivita_fatturabili_guard_fatturato | ok | ok | ok | vivo | |
| trgfn_attivita_fatturabili_guard_quantita_immutabile | ok | stantia | ok | vivo | ramo senza commessa impossibile (CO-23) |
| trgfn_attivita_fatturabili_normalize | ok | **falsa** | ok | vivo | descrive un ramo che il corpo non ha (CO-18) |
| trgfn_attivita_fatturabili_note_alla_riga_fattura | **manca** | — | ok | vivo | concetto di dominio (CO-24) |
| trgfn_attivita_guard_contratto | forma: C2-scopo-rev C3 data | ok | ok | vivo | |
| trgfn_attivita_guard_listino_riga | forma: C2-scopo-rev C3 data | ok | ok | vivo | |
| trgfn_commesse_attivita_guard_prezzo_rettifica | forma: C1 C2-scopo-rev C3 data | stantia | ok | vivo | la fase è `a03`, la pagina dice `_a10_` (CO-23) |
| trgfn_commesse_attivita_guard_quantita_immutabile | ok | ok | ok | vivo | |
| trgfn_commesse_attivita_guard_sorgente_segment | **manca** | — | ok | vivo | dettaglio interno (CO-25) |
| trgfn_commesse_attivita_guard_tipo_doc_emittibile | forma: C1 C2-scopo-rev C3 data | stantia | ok | vivo | il CHECK è validato (CO-23) |
| trgfn_commesse_attivita_proietta_stato_preventivo | forma: C2-scopo-rev C3 data | ok | ok | vivo | |
| trgfn_commesse_default_emittente | forma: C2-scopo-rev C3 C5-firma data | ok | ok | vivo | COMMENT nomina un guard che non esiste (CO-31) |
| trgfn_commesse_guard_chiave_immutabile | ok | stantia | sospetto | vivo | CO-10; «10 dimensioni» (CO-23) |
| trgfn_commesse_guard_transizione | forma: C1 C2-scopo-rev C3 data | **falsa** | **difetto** | vivo | messaggio falso (CO-4); pagina CO-21; CO-15 |
| trgfn_commesse_sorgenti_guard_emittente | forma: C2-scopo-rev C3 C5-firma data | ok | ok | vivo | |
| vw_commesse_attivita_emittibilita | **manca** | — | ok | vivo | concetto di dominio (CO-24) |

### CO 2. Scoperte

#### CODICE

**CO-1 — L'emissione consegna al lotto righe che quel lotto non può fatturare, e dopo nessun giro le riprende.** *Verificato* (i corpi delle due funzioni, della vista e del driver a confronto; l'effetto non è stato eseguito). **Classe A.**
Fatto: `fn_emit_attivita_fatturabili_da_commessa` prende dalla commessa tutte le righe `PRONTA` (più `p_gruppi`). Non riceve e non guarda il tipo di documento del lotto, la sua competenza, né `posticipa_al`; nemmeno la vista di emittibilità guarda `posticipa_al`. Ogni riga passa a `EMESSA` e l'attività riceve `emit_batch_id` = quel lotto. `fn_select_attivita_fatturabili` poi vuole `a.emit_batch_id = <il lotto>`, `a.tipo_doc_fiscale_id = <quello del lotto>`, `a.competenza_mese <= <quella del lotto>` e `posticipa_al` raggiunto. Le righe scartate restano `EMESSA` col marchio del lotto sbagliato.
Tre casi che il modello ammette:
* **tipo di documento**: una commessa con righe di tipo X e Y. Il driver fa un lotto per X e uno per Y. Il lotto X emette anche le righe Y; il lotto Y non trova più la commessa (le righe sono `EMESSA`) e la sua selezione cerca il proprio marchio: zero righe;
* **competenza futura**: una commessa con righe di marzo e di aprile. Il lotto di marzo emette anche quelle di aprile;
* **posticipo**: la riga con `posticipa_al` nel futuro viene emessa subito, e quando la data arriva nessun lotto la cerca.

Perché: la guida promette il contrario. `fatturazione.md`, «Un documento può produrre più fatture»: «un gruppo con righe di tipo diverso finisce in lotti diversi … È corretto e voluto». La pagina di `attivita_fatturabili`: `posticipa_al` «rimanda l'eleggibilità al prelievo a una data futura». Che una riga così non torni da sola lo scrive anche l'intestazione di `test-af-emessa-non-lockata-reset-e-riporto-v1.sql`: «Nessun giro le avrebbe mai riprese: il pull le vede EMESSE, la select di un lotto nuovo non trova il suo marchio».
Come si vede oggi: il cruscotto la mostra fra le `EMESSA_NON_FATTURATA`, prima «giro in corso» e poi «residuo». La via d'uscita è «Riporta da emettere» a mano; per posticipo e competenza futura il giro dopo la riprende e la perde di nuovo. `dbops.vw_af_senza_giro` non la elenca, perché il marchio c'è.
Già noto / deciso: niente trovato. Il marchio nasce il 2026-09-04 (brief-residuo-fatturabili-e-bandiere-esito-parziale, D1+D2); prima la selezione prendeva tutto ciò che era libero, e il lotto Y recuperava le righe emesse dal lotto X. Il brief non tratta gli altri tre assi.
Proposta: l'emissione deve prendere solo ciò che il suo lotto potrà selezionare: tipo di documento, competenza fino a quella del lotto, posticipo raggiunto. Il lotto lo conosce già (`fn_lotto_da_emit_batch`), quindi la firma può restare com'è. Tre controesempi in pgTAP. Va insieme a CO-2.

**CO-2 — La scoperta delle commesse cerca il mese uguale, la corsia e la selezione «fino a quel mese»: gli arretrati restano fuori.** *Verificato* (corpi e chiamata del backend). **Classe A.**
Fatto: `fn_list_commesse_emittibili` filtra `e.competenza_mese = v_competenza_mese`. `fn_list_emittibili_lane` usa `<=` e restituisce il mese più alto della corsia, con cui il driver crea il lotto. Il pull passa quel mese alla scoperta (`pipeline_step_executor.py`, `competenza_mese=context.competenza_mese`). Una commessa che ha solo righe di un mese precedente, nella stessa corsia di una commessa con righe più recenti, non viene visitata.
Perché: finché nella corsia nasce lavoro nuovo, il mese più alto avanza e l'arretrato non viene mai raggiunto. Nessun errore: la corsia lo conta in `total_candidate`, il lotto non lo prende. La guida promette «cumulativo su competenza ≤ M» (`fatturazione.md`, «Fattura adesso»). Il COMMENT dice «coerente con pipeline AF», ed è falso.
Già noto / deciso: la differenza è scritta, non decisa. Il corpo: «L'asimmetria e' PREESISTENTE e non si tocca qui». brief-db-il-trattenuto-passa-lo-stesso §6.2: «Non è materia di questo cantiere». brief-db-emittibili-lane-tipo-doc-fiscale §2.3 (2026-06-19) chiama lo stesso difetto «fatturato arretrato perso in silenzio», ma lo corregge solo nella corsia. Nel registro dei residui non c'è.
Proposta: `<=` anche qui, con CO-1 nello stesso giro: la sola correzione di CO-2 allargherebbe ciò che l'emissione prende senza un tetto.

**CO-3 — L'emissione non rilegge la riga di commessa prima di marcarla: può fatturare una riga appena annullata.** *Sospetto* (corpi verificati; la corsa non è stata eseguita). **Classe A.**
Fatto: il ciclo di `fn_emit_attivita_fatturabili_da_commessa` legge le righe da una fotografia e non le blocca. Alla fine fa `UPDATE … SET stato_emissione = 'EMESSA' WHERE ca.id = v_row.id`, senza chiedere che la riga sia ancora `NON_EMESSA`. Nessun guard della tabella giudica i passaggi di `stato_emissione` (letti tutti i trigger montati).
Perché: se `fn_annulla_commessa_attivita` o `fn_ritira_commessa_attivita_da_sorgente` chiudono la transazione fra la fotografia e quell'`UPDATE`, la riga passa da `ANNULLATA` a `EMESSA`. L'attività nasce e va in fattura, mentre il registro dice «annullata». Stessa finestra con un nuovo invio: l'attività nasce col prezzo vecchio. Il verso opposto è protetto, perché l'annullo blocca la riga e la rilegge.
Già noto / deciso: la pagina dell'annullo ragiona sulla corsa e la dà per chiusa dal proprio blocco. Niente sul lato dell'emissione.
Proposta: bloccare la riga dentro il ciclo e rileggerne lo stato, oppure `AND ca.stato_emissione = 'NON_EMESSA'` nell'`UPDATE` con errore se non tocca niente.

**CO-4 — Il passaggio di stato rifiutato dice «da 4711 a BOZZA».** *Verificato* (`SELECT messaggio FROM script.fn_messaggio_errore_composto('E_COMMESSA_STATO_TRANSIZIONE_INVALIDA', ARRAY['4711','BOZZA','CHIUSA'])` → «Transizione di stato della commessa non ammessa: da 4711 a BOZZA.»). **Classe B.**
Fatto: `trgfn_commesse_guard_transizione` passa tre valori (id, stato di partenza, stato di arrivo); il messaggio ha due segnaposto. L'id prende il posto dello stato di partenza, e lo stato chiesto non compare. Un valore in più non fa scattare `W_MESSAGGIO_ARITA`, che vede solo quelli che mancano.
Perché: l'operatore legge una frase falsa. Il pgTAP confronta i primi venti caratteri del messaggio, quindi resta verde.
Già noto / deciso: niente trovato.
Proposta: due valori, oppure tre segnaposto col codice della commessa. Un controllo generale «più valori che segnaposto» varrebbe per tutti i codici.

**CO-5 — Il cliente che non esiste risponde «Billing account 999 senza utility associata».** *Verificato* (corpo; semantica di `SELECT … INTO`). **Classe B.**
Fatto: `fn_get_or_create_commessa` fa `SELECT ba.utility_id, TRUE INTO v_ba_utility, v_ba_found` e poi `IF NOT v_ba_found`. Senza righe le due variabili diventano `NULL`: il valore iniziale `FALSE` si perde, `NOT NULL` non è vero e il ramo non scatta mai. Scatta il controllo dopo, `E_BILLING_ACCOUNT_UTILITY_NULL`.
Perché: il caso comprende il cliente fuori perimetro, perché `billing_account` ha la RLS e la funzione è `INVOKER`. Chi legge va a correggere l'utility di un cliente che non vede.
Già noto / deciso: niente trovato.
Proposta: `IF NOT FOUND`, e un codice «non trovato» al posto di `E_VALORE_MANCANTE` (vedi CO-6).

**CO-6 — La commessa che non si vede risponde «Indicare un valore per commessa_id 12. Dato obbligatorio.»** *Verificato* (corpi e messaggio). **Classe B.**
Fatto: `fn_get_commessa_stato`, `fn_list_commessa_attivita`, `fn_link_commessa_sorgente` e `fn_emit_attivita_fatturabili_da_commessa` sollevano `E_VALORE_MANCANTE` (classe `DATO_ERRATO`). Le gemelle dell'area (`fn_cambia_stato_commessa`, `fn_annulla_commessa`, `fn_approva_commessa_attivita`, `fn_upsert_commessa_attivita`) usano `E_COMMESSA_NON_TROVATA` (classe `NON_TROVATO`). `fn_annulla_commessa_attivita` fa lo stesso sulla riga assente.
Perché: è la stessa regola di LF-4 e LO-3, copiata qui.
Già noto / deciso: niente nei brief; da trattare con LF-4 e LO-3.
Proposta: `E_COMMESSA_NON_TROVATA` nelle quattro; per la riga un codice suo. Prima cercare chi intercetta `E_VALORE_MANCANTE` nel backend.

**CO-7 — Una commessa con i soli oneri non si può emettere, e il rifiuto non si capisce.** *Sospetto* (corpi verificati; l'effetto non è stato eseguito). **Classe B.**
Fatto: l'emissione pretende una sorgente `ROOT` (`commesse_sorgenti`) e senza solleva `E_VALORE_MANCANTE` con «ROOT source mancante per commessa N», dentro la frase «Indicare un valore per …». L'id letto (`v_root_id`) non serve a nient'altro.
Perché: `ROOT` nasce solo con una riga che viene da un documento. L'onere manuale è senza documento, e la porta degli oneri accetta una commessa vuota. Quella commessa si può portare a `PRONTA_FATTURAZIONE` (il controllo chiede solo una riga approvata), la corsia la offre, e poi il lotto fallisce. La commessa vuota e aperta è un caso vero: registro dei residui, «La commessa vuota lasciata dal push batch».
Già noto / deciso: la regola è dichiarata nella pagina e nella guida («ROOT source obbligatoria»), senza il motivo. Per questo è anche una domanda (D-CO-2).
Proposta: togliere il controllo, oppure spostarlo dove l'operatore può rimediare (la porta degli oneri o «rendi pronta»).

**CO-8 — Un consumo senza inizio o fine del periodo non entra in commessa.** *Sospetto* (corpo e nullabilità verificati). **Classe B.**
Fatto: `fn_list_consumi_da_pushare` restituisce `ac.periodo_dal` e `ac.periodo_al` come `competenza_dal` e `competenza_al`. Su `attivita_consumi` sono nullable; su `commesse_attivita` sono `NOT NULL`. Per `data_attivita` il ripiego c'è (`COALESCE(ac.periodo_dal, ac.competenza_mese)`), per la competenza no. Il backend passa i valori com'escono.
Perché: il rifiuto è la violazione grezza di `NOT NULL`, raccolta nel batch senza `codice` né `campo`. Il lister dei preventivi ha lo stesso caso e lo ha risolto coi ripieghi (brief competenza, 2026-06-10).
Già noto / deciso: la tabella è dichiarata «WIP» e la scomposizione tariffaria è rimandata (Tid, 2026-06-16); questo caso non è nominato.
Proposta: gli stessi ripieghi dei preventivi, oppure `NOT NULL` sul periodo.

**CO-9 — I lister del push confrontano il mese senza portarlo al primo giorno.** *Sospetto* (corpi verificati; i chiamanti di oggi non li ho controllati uno per uno). **Classe B.**
Fatto: consumi, ordini, bolle e preventivi confrontano una data al primo del mese con `p_competenza_mese` com'è arrivato. Con il 15 del mese il risultato è zero righe, senza errore. Nei contratti il canone normalizza il mese, le una tantum no: lo stesso parametro dà due risposte nella stessa chiamata.
Perché: le sorelle dell'area (`fn_list_commesse_emittibili`, `fn_list_emittibili_lane`, `fn_diagnostica_gruppi_fatturabili`, `fn_select_attivita_fatturabili`, `fn_list_commessa_attivita`) usano tutte `script.fn_mese_di`. Zero righe si legge «niente da mandare».
Già noto / deciso: niente trovato.
Proposta: `script.fn_mese_di(p_competenza_mese)` nei cinque.

**CO-10 — La chiave della commessa è protetta per due colonne su undici.** *Sospetto* (trigger e GRANT verificati; nessuno scrittore di oggi lo fa). **Classe A.**
Fatto: `fn_get_or_create_commessa` riusa una commessa su undici elementi. `trgfn_commesse_guard_chiave_immutabile` scatta solo su `termine_pagamento_id` e `modalita_pagamento_id`. Con le attività dentro restano modificabili `tipo_commessa`, `policy_fatturazione`, `fatturazione_immediata`, `priorita_operativa`, `competenza_dal`, `competenza_al` e `utility_id`; emittente e billing account hanno il guard di coerenza fra loro, non uno d'immutabilità. `zeroerp_app` ha `UPDATE` sulla tabella.
Perché: la ragione scritta nella pagina («spostare sotto una chiave nuova ciò che era stato raggruppato sotto quella vecchia») vale per tutti gli elementi. `fatturazione_immediata` e `utility_id` decidono la corsia; sul documento il flag è già immutabile dopo l'invio.
Già noto / deciso: la pagina dichiara il «perimetro stretto» come scelta di prudenza del giorno (misurato che nessuno scriveva quelle due colonne). Non dice perché le altre restino fuori: D-CO-3.
Proposta: estendere il guard agli altri elementi, con lo stesso criterio («ha attività»).

**CO-11 — «Rendi emittibile» con l'elenco vuoto non controlla né che la commessa esista né che sia di chi chiama.** *Sospetto* (corpi e GRANT verificati). **Classe A.**
Fatto: con `p_righe_ids` vuoto `fn_rendi_commessa_emittibile` salta l'approvazione, che è il solo passo sotto RLS, e chiama `fn_commessa_proietta_stato_emittibile`. Questa è `SECURITY DEFINER` senza filtro di perimetro ed eseguibile dall'applicazione. Una commessa di un'altra azienda, in `BOZZA` o `APERTA` con una riga approvata, passa a `PRONTA_FATTURAZIONE`. Una commessa che non esiste risponde 0, come «nessuna riga approvata».
Perché: lo stato emittibile è ciò che fa entrare il lavoro nel giro. Gli altri due verbi `DEFINER` dell'area cercano la testata con `script.fn_scope_ef_via`.
Già noto / deciso: `DEFINER` è deciso (brief-modello-documento-vendita §14, C-2, 2026-10-26) e riguarda il **permesso** del passaggio. Il COMMENT dice «senza perimetro» e lo motiva con la somiglianza alle proiezioni gemelle; il brief non discute il perimetro. D-CO-4.
Proposta: il filtro di perimetro nella proiezione, o in `fn_rendi_commessa_emittibile` prima di chiamarla; commessa assente → `E_COMMESSA_NON_TROVATA`.

**CO-12 — `fn_split_gruppo_fatturabile_key` promette di non sollevare mai, e solleva.** *Verificato* (`SELECT * FROM vendite.fn_split_gruppo_fatturabile_key('MAN:99999999999999999999')` → «fuori dall'intervallo per il tipo bigint»). **Classe C.**
Fatto: controlla che il resto siano cifre, poi fa il cast a `bigint` senza guardarne la grandezza.
Perché: pagina e COMMENT («NON SOLLEVA MAI … una chiave storta deve produrre un ripiego e non una lista rotta»). La stessa promessa la fanno `fn_get_gruppo_fatturabile_riferimento` e `fn_riferimento_gruppo_fatturabile`, che la chiamano.
Già noto / deciso: niente trovato.
Proposta: `pg_input_is_valid(v_resto, 'bigint')` al posto dell'espressione regolare.

**CO-13 — La diagnosi toglie gli spazi dalle chiavi dei gruppi, chi filtra no.** *Verificato* (corpi). **Classe C.**
Fatto: `fn_diagnostica_gruppi_fatturabili` fa `btrim` delle chiavi richieste. Corsia, scoperta, emissione e selezione confrontano `gruppo_key = ANY (p_gruppi)` com'è. Con uno spazio in coda la corsia non offre niente e la diagnosi risponde «pronta».
Perché: è la stessa forma del difetto che la vista unica ha chiuso (lo specchio che non dice ciò che la corsia fa). Il backend toglie gli spazi quando salva i gruppi sul lotto.
Già noto / deciso: la pagina della diagnosi motiva il `btrim` per sé, non per le sorelle.
Proposta: la stessa pulizia nelle quattro, oppure nessuna e una chiave malformata rifiutata.

**CO-14 — `skipped_rows` dell'emissione vale sempre zero.** *Verificato* (corpo). **Classe C.**
Fatto: la colonna si azzera all'inizio e nessun ramo la incrementa. Pagina e guide la elencano fra i contatori («righe … saltate»).
Già noto / deciso: niente trovato.
Proposta: toglierla (col backend), oppure contare le righe pronte che il giro non prende; dopo CO-1 quel numero avrebbe un senso.

**CO-15 — Lo stato emittibile lo sceglie il vocabolario, la sua condizione un letterale.** *Sospetto* (corpi e indici verificati). **Classe C.**
Fatto: `fn_commessa_proietta_stato_emittibile` cerca lo stato con `emittibile = true`. `trgfn_commesse_guard_transizione` applica le condizioni se il codice è `'PRONTA_FATTURAZIONE'`, `'CHIUSA'` o `'ANNULLATA'`. `emittibile` non ha l'indice unico che hanno `iniziale` e `is_abortito`.
Perché: un secondo stato emittibile entrerebbe senza il controllo sulle righe approvate. Il codice è bloccato dal lucchetto, quindi il caso chiede un seed nuovo.
Già noto / deciso: la guida dice che la capability sceglie i motivi «dal significato dello stato di arrivo»; il guard no.
Proposta: le tre condizioni dai flag (`emittibile`, `chiude_commessa`, `is_abortito`) e l'indice unico su `emittibile`.

Scartate, classe D: la fotografia di `fn_ritira_commessa_attivita_da_sorgente` presa dopo il blocco (può vedere righe nate nel frattempo, ma l'`UPDATE` usa lo stesso predicato); `RETURN OLD` su `DELETE` in `trgfn_attivita_fatturabili_normalize`, che non è montato sul `DELETE`; il doppio trigger `codice_maiuscolo` su `commesse` e `stati_commessa` (sono due argomenti diversi, `forma` e `giudizio`).

**Controllo chiesto: la chiave del gruppo fatturabile e i suoi lettori sono allineati.** *Verificato* (`prosrc`, `pg_get_viewdef`, `pg_depend`).
* La chiave ha due forme e un solo costruttore, `fn_build_gruppo_fatturabile_key`, chiamato da un solo oggetto, `fn_gruppo_fatturabile_key_di_attivita`.
* I lettori che la ricavano da una riga passano tutti da lì: sei funzioni (`script.fn_gruppi_di_commessa_nel_lotto`, `fn_apri_correzione_fattura`, `fn_correzione_riprendi_attivita`, `fn_esito_gruppi_giro`, `fn_list_commessa_attivita`, `fn_select_attivita_fatturabili`) e quattro viste (`script.vw_lotto_documento_righe`, `vw_commesse_attivita_emittibilita`, `vw_dash_competenza_attivita`, `vw_lotti_gruppi_serviti`). Gli altri leggono la colonna già fatta.
* Il verso inverso (`fn_split_…`) conosce le stesse due forme. Il caso di FO-2, una copia rimasta indietro, **qui non c'è**. Restano CO-12 e CO-13.
* L'unica seconda scrittura è il riferimento leggibile in `vw_dash_competenza_gruppi`, dichiarata e coperta da un pgTAP.
* La copia da tenere d'occhio è un'altra: gli **undici** elementi della chiave della **commessa**, scritti tre volte dentro `fn_get_or_create_commessa` (dichiarato) e protetti per due (CO-10).

#### DOC-FALSA

**CO-16 — `fn_riporta_attivita_da_emettere`: le tre condizioni del perimetro non sono più quelle.** *Verificato* (`script.fn_check_attivita_riportabile_da_emettere`). **Classe C.**
Fatto: la pagina dice che l'attività deve essere «ancora lucchettata» e che «non è lucchettata → `E_ATTIVITA_GIA_DA_EMETTERE`». Il controllo dà quel codice solo se la riga di commessa non è `EMESSA`. Una riga `EMESSA` senza lucchetto, col marchio di un lotto che non è più pre-fiscale, è riportabile; con un lotto vivo è `E_ATTIVITA_IN_LAVORAZIONE`. È cambiato il 2026-09-12 (`20260912-35`).
Proposta: riscrivere il paragrafo e la tabella. È la via d'uscita di CO-1: qui la pagina deve essere giusta.

**CO-17 — «`vendite.attivita_fatturabili` non ha la RLS».** *Verificato* (`relrowsecurity` = true, policy `rls_attivita_fatturabili_ef_whitelist`). **Classe C.**
Fatto: lo dicono le pagine di `fn_libera_attivita_fatturabili` e `fn_riporta_attivita_da_emettere`, il COMMENT e il corpo di `fn_list_commessa_attivita`. Le prime due ci costruiscono sopra il ragionamento («sarebbe fail-open», «lo stato spezzato»).
Già noto / deciso: la stessa frase è in LF-12 su altri due oggetti.
Proposta: toglierla ovunque nello stesso giro. In `fn_list_commessa_attivita` l'effetto descritto resta vero (chi vede la commessa vede le sue attività), cambia il perché.

**CO-18 — `trgfn_attivita_fatturabili_normalize`: «Il corpo ha un secondo ramo».** *Verificato.* **Classe C.**
Fatto: la pagina dedica un paragrafo al «ramo delle competenze» che «non gira mai». Il corpo non ha quel ramo: completa tipo di documento e valuta e basta. Il COMMENT è giusto.
Proposta: togliere il paragrafo.

**CO-19 — `fn_annulla_commessa_attivita`: tre affermazioni false.** *Verificato.* **Classe C.**
Fatto:
* «una riga `ANNULLATA` è per costruzione manuale (nessun altro percorso scrive quel valore)»: lo scrivono anche `fn_ritira_commessa_attivita_da_sorgente` e `fn_annulla_accredito_riga_reso`. Il corpo ripete la frase;
* «Non controlla lo stato della commessa … a parità con la porta oneri»: la porta degli oneri lo controlla, perché passa da `fn_upsert_commessa_attivita` (`E_COMMESSA_NON_MODIFICABILE`);
* «Anche i contatori di testata di `fn_get_commessa_stato` contano le righe annullate»: solo `total_attivita`; gli altri le escludono.

Proposta: correggere le tre frasi; la nota di concorrenza va riscritta con CO-3.

**CO-20 — `commesse_attivita_log`: «Prima e unica scrittura reale: `ONERE_AGGIUNTO`».** *Verificato* (`pg_proc.prosrc`). **Classe C.**
Fatto: gli scrittori sono sei, con sei eventi: `ONERE_AGGIUNTO`, `RIGA_MANUALE_ANNULLATA`, `RIGA_RITIRATA_DA_SORGENTE`, `RIGA_RIPORTATA_DA_EMETTERE`, `ACCREDITO_RICHIESTO`, `ACCREDITO_ANNULLATO`.
Proposta: la tabella degli eventi con chi li scrive e che cosa portano. È l'unico elenco possibile, perché `evento` non ha un vocabolario (D-CO-5).

**CO-21 — `trgfn_commesse_guard_transizione`: la pagina è ferma alla nascita.** *Verificato.* **Classe C.**
Fatto: la pagina dice che la regola sulle righe approvate «vive nel trigger» e che le regole sono due. Il corpo la delega a `script.fn_check_commessa_pronta_fatturazione` e ne applica altre due, per `CHIUSA` e `ANNULLATA`. Mancano i codici di quei controlli (`E_COMMESSA_CHIUSURA_CON_RIGHE_PENDENTI`, `E_COMMESSA_ANNULLA_CON_RIGHE_EMESSE`, `E_COMMESSA_EMITTENTE_MANCANTE`). «`fn_cambia_stato_commessa` aggiunge solo la risoluzione codice→id e il logging»: oggi controlla permesso e perimetro e passa dalla porta.
Proposta: riscriverla sul corpo.

**CO-22 — `fn_list_consumi_da_pushare`: il ventaglio di componenti che non c'è.** *Verificato* (corpo, classificatore, handler). **Classe C.**
Fatto: la pagina dice «un consumo genera N componenti fatturabili», con gli handler `gas_v1`, `energia_v1`, `idrico_v1` e il segmento `:COMP:`. Il backend manda una riga sola, perché la scomposizione è rimandata. Il COMMENT dice che il giorno che nascerà dovrà usare `#CMP:`, l'unico suffisso che il classificatore vede: la pagina insegna quello sbagliato. «Esclude consumi con segment_key già EMESSA»: esclude ogni riga non `LIBERA`.
Proposta: riscrivere Scopo, Regole e Flusso. Da passare al backend: lo stub di `HandlerConsumi` compone ancora `:COMP:`.

#### DOC-STANTIA

**CO-23 — Pagine indietro in punti singoli.** *Verificato* su corpo e catalogo. **Classe C.**

* `fn_select_attivita_fatturabili`: non dice che con `p_lock_batch_id` si prendono **solo** le attività marchiate da quel giro (`emit_batch_id`). È la regola principale dal 2026-09-04; il COMMENT la dice.
* `fn_list_emittibili_lane`: fra i criteri manca la riga trattenuta da un lotto. «Il driver deve aprire un lotto per ogni terna, altrimenti le righe … pullate ma non catturate resterebbero orfane»: oggi restano orfane anche così (CO-1).
* `fn_list_commesse_emittibili`: fra i criteri c'è ancora «almeno una riga `NON_EMESSA`»; fra i filtri mancano emittente e corsia.
* `fn_emit_attivita_fatturabili_da_commessa`: non dice che porta la descrizione e le note di riga (solo quelle del kit).
* `fn_upsert_commessa_attivita`: dice il nome del kit, non da dove viene la descrizione della riga.
* `fn_get_or_create_commessa`: «default stato `BOZZA` via `stato_commessa_id = 1`» (la colonna non ha default, lo mette `script.trgfn_doc_stato_iniziale`); non elenca gli elementi della chiave; «fallback automatico» dell'emittente, che invece è sempre derivato.
* `commesse`: «default `1 = BOZZA`», come sopra.
* `transizioni_stati_commessa`: «INSERT non vincolato … import con stati diretti consentiti» (ora `E_DOC_STATO_INIZIALE_NON_VALIDO`); «una futura `fn_available_actions_commessa`», che esiste e la pagina stessa cita più sotto; la regola di dominio è una sola su tre.
* `fn_list_ordini_da_pushare` («esclude segmenti già emessi») e `fn_list_preventivi_da_pushare` («non già EMESSE», «coerente con il NOT EXISTS»): escludono ogni riga già mandata e viva (`script.fn_get_stato_push_segment` diverso da `LIBERA`).
* `fn_list_contratti_da_pushare`: legge `fn_contratti_addebiti_maturati_con_provenienza`, non `fn_contratti_addebiti_maturati`.
* I cinque lister: nessuna pagina dice le dieci colonne della provenienza del prezzo che restituiscono; i COMMENT sì.
* `fn_ritira_commessa_attivita_da_sorgente`: «le righe sourceless — `ONERE` e `RETTIFICA`»: dal 2026-11-03 l'onere di un ordine o di una bolla ha il documento, e il ritiro lo prende. Fra i verbi che la usano manca `fn_annulla_commessa`.
* `fn_libera_attivita_fatturabili`: la chiamano `fn_svuota_fatture_by_ids`, `fn_correzione_riprendi_attivita` e `fn_riporta_attivita_da_emettere`; la pagina nomina `fn_cleanup_fatture_by_ids` e dice «due».
* `fn_build_gruppo_fatturabile_key`: l'esempio `CONTRATTO:<uid>:R:<n>:M:…`; oggi è `:D:<giorno>`.
* `trgfn_commesse_guard_chiave_immutabile`: «10 dimensioni»; sono undici.
* `trgfn_commesse_attivita_guard_tipo_doc_emittibile`: il CHECK «`NOT VALID`»; è validato.
* `trgfn_commesse_attivita_guard_prezzo_rettifica`: «fase `_a10_`»; il trigger è `_a03_`.
* `trgfn_attivita_fatturabili_guard_quantita_immutabile`: il paragrafo sull'«attività senza commessa madre … liberamente modificabile»; `commessa_attivita_id` è `NOT NULL`.
* `attivita_fatturabili`: il vincolo `chk_attivita_competenza_range` non esiste (è `chk_attivita_competenza_dal_al`) e non «include `data_attivita`»; il billing account «opzionalmente», che due righe dopo è obbligatorio.
* `attivita_consumi`: la colonna `lotto_attivita_id` non esiste.

#### DOC-MANCANTE

**CO-24 — Concetti di dominio, vogliono una pagina.** **Classe C.**
* `vw_commesse_attivita_emittibilita` — è la sede unica di «questa riga può entrare in un giro, e se no perché». La leggono quattro funzioni, e sei pagine la nominano (un link a `manual/` è morto). La più urgente.
* `fn_gruppo_fatturabile_key_di_attivita` — la porta da cui passano tutti i lettori della chiave; oggi la spiega di riflesso la pagina del costruttore.
* `fn_riga_documento_dell_attivita` — building block: dice da dove vengono descrizione, note e nome del kit.
* `trgfn_attivita_fatturabili_note_alla_riga_fattura` — è l'unica strada delle note di riga e di kit verso la fattura, `SECURITY DEFINER` con una porta propria.

**CO-25 — Dettagli interni, basta il COMMENT** (giusto per tutti e quattro).
* `fn_check_commessa_sorgente_emittente_omogeneo` e `fn_guard_commessa_sorgente_emittente`: la regola sta nella pagina di `trgfn_commesse_sorgenti_guard_emittente`.
* `fn_documento_uid_di_attivita`: una riga, spiegata nella pagina di `fn_build_gruppo_fatturabile_key`.
* `trgfn_commesse_attivita_guard_sorgente_segment`: la regola sta nella pagina di `commesse_attivita`.

#### MORTO

**CO-26 — Nessuna funzione morta.** Ogni funzione ha un chiamante nel database, nel backend o in un trigger montato (per le funzioni `BEGIN ATOMIC` verificato con `pg_depend`).

**CO-27 — `commesse_attivita.prezzo_da_riallineare` non ha nessuno che la accenda.** *Verificato* (`prosrc` di tutte le funzioni; ricerca nel backend). **Classe B.**
Fatto: la colonna nasce `false` e il backend la riporta a `FALSE`; nessuno la mette a `true`. La leggono il contatore `total_prezzo_da_riallineare`, la lista e il drawer.
Perché: la guida promette la segnalazione («Se il preventivo viene modificato dopo il push: `prezzo_da_riallineare = TRUE`», e la «dashboard prezzi da riallineare» nei listini). L'operatore legge zero e crede che i prezzi siano allineati.
Già noto / deciso: niente nel registro. D-CO-6.

#### DUPLICATO / BB

* **CO-28 — La risoluzione della sorgente attiva è scritta cinque volte** nei lister: `SELECT s.id, s.tipo_doc_fiscale_id … WHERE codice_interno = … AND attivo` più `E_CODICE`. Classe C. Candidato building block: una funzione che restituisce le due colonne o solleva. I cinque lister in sé sono una famiglia voluta (una firma comune per il backend).
* **CO-29 — Il vocabolario di `tipo_movimento` è scritto in cinque posti**: due CHECK, `fn_upsert_commessa_attivita`, `fn_list_commessa_attivita`, il whitelist dell'annullo. Classe C. Il corpo della lista lo ammette e indica la mossa («una tabella di catalogo, non una quarta copia»). Lo stesso vale per `tipo_variazione_applicata` (due CHECK e la madre): per `origine_prezzo` l'elenco unico c'è già, `fn_origine_prezzo_ammessa`.
* **CO-30 — «Il ramo senza documento» in quattro parole diverse.** `E_VALORE_MANCANTE` per la commessa assente è la copia di LF-4 e LO-3 (CO-6).
* Copie volute, da non toccare: `fn_build_…` / `fn_split_…` (pgTAP di andata e ritorno); `trgfn_…_tipo_doc_emittibile` e il suo CHECK (messaggio parlante più rete); il riferimento in `vw_dash_competenza_gruppi`; check più guard dell'emittente.

#### COMMENT

**CO-31 — COMMENT che dicono il falso o sono indietro.** **Classe C.**
* `trgfn_commesse_default_emittente`: nomina due volte `vendite.trgfn_commesse_guard_emittente_ba`, che non esiste; il guard è `script.trgfn_doc_guard_emittente_ba`.
* `fn_list_commessa_attivita`: «`attivita_fatturabili`, che non ha RLS» (CO-17).
* `fn_list_commesse_emittibili`: «Filtro competenza_mese … coerente con pipeline AF» (CO-2).
* `fn_libera_attivita_fatturabili`: «Consumata da `fn_cleanup_fatture_by_ids`» (CO-23).
* `fn_get_commessa_stato`, `fn_select_attivita_fatturabili` e i restanti: veri.
* Tabella `attivita_fatturabili`: «Registro attività/prestazioni da fatturare (HH, una tantum, manuali)»: oggi ogni riga nasce da una riga di commessa.
* Tabella `commesse_sorgenti`: «Link sorgente ROOT della commessa»: ci sono anche le `COLLEGATO`.
* Nei corpi: `fn_list_consumi_da_pushare` parla di `'CONS:<uid>'`; `fn_list_ordini_da_pushare` dice esclusi «FATTURATO (cintura)» e «NOT EXISTS … EMESSA»; `fn_list_preventivi_da_pushare` dice `E_CODICE` per lo stato di accettazione (è `E_CONFIG_MANCANTE`).

**CO-32 — COMMENT con marche** (`rev`, date, brief): diciotto. **Classe C.** `fn_aggiungi_onere_commessa`, `fn_annulla_commessa_attivita`, `fn_commessa_proietta_stato_emittibile`, `fn_diagnostica_gruppi_fatturabili`, `fn_get_commessa_stato`, `fn_libera_attivita_fatturabili`, `fn_list_commesse_emittibili`, `fn_list_emittibili_lane`, `fn_riporta_attivita_da_emettere`, `fn_split_gruppo_fatturabile_key`, `fn_start_commessa_push_run`, `trgfn_attivita_fatturabili_guard_ba_coerenza`, `trgfn_attivita_guard_contratto`, `trgfn_attivita_guard_listino_riga`, `trgfn_commesse_attivita_guard_prezzo_rettifica`, `trgfn_commesse_attivita_guard_tipo_doc_emittibile`, `trgfn_commesse_default_emittente`, `trgfn_commesse_guard_transizione`. Fra le tabelle: `commesse_push_log`, `transizioni_stati_commessa`. Quattro sono storie lunghe più di una pagina (`fn_annulla_commessa_attivita`, `fn_diagnostica_gruppi_fatturabili`, `fn_list_emittibili_lane`, `fn_riporta_attivita_da_emettere`): la storia va in «Note di migrazione».

### CO 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `gestione-commesse.md`, ciclo di vita, annullo, emittente, testata | **coerente** |
| `gestione-commesse.md`, «Lifecycle prezzo», punti 2 e 3 | **contraddetta**. «`prezzo_bloccato` = TRUE se override manuale, FALSE se da resolver»: l'ordine lo mette sempre `TRUE`, la bolla `TRUE` se un prezzo c'è, il preventivo uguale a `fatturazione_immediata`. «`prezzo_da_riallineare = TRUE`» dopo una modifica: non lo fa nessuno (CO-27). D-CO-6 |
| `gestione-commesse.md`, «API — Funzioni DB» | **guida indietro**. `p_prezzo_snapshot` «Negativi ammessi» (il CHECK vuole `>= 0`); `p_competenza_mese` «no» (è obbligatoria); l'esempio di `fn_upsert_commessa_attivita` non gira, mancano otto parametri senza default; «l'id di ORDINE_VENDITA» 3 (oggi è 6); ritorna anche `is_new`; la lista dice `sorgente_codice`, ritirato; `fn_get_commessa_stato` senza codice e cliente |
| `gestione-commesse.md`, `fn_emit_…` e «Flusso tipo — pull» | **guida indietro**. «la firma è `(p_commessa_id, p_only_approved, p_dry_run)`»: sono cinque parametri. L'esempio non passa `p_emit_batch_id`, che la stessa guida dice obbligatorio per il pull |
| `gestione-commesse.md`, «Error handling» | **guida indietro**. «Ambito `COMMESSE`», «Severity `C`»: l'area passata è `vendite` o `database`. «sorgente COMMESSA non attiva» su `emit`: il controllo non c'è più |
| `fatturazione.md`, «Un documento può produrre più fatture» e «Fattura adesso» | **contraddetta** da CO-1 e CO-2 |
| `fatturazione.md`, Fasi 1-3 e snapshot del prezzo | **guida indietro** in tre punti. «`prezzo_bloccato` … da override manuale», come sopra; «Regole emissione» non nomina il marchio del giro né i gruppi; Fase 1 non nomina i cinque lister né `fn_rendi_commessa_emittibile` |
| `fatturazione.md`, correlation_id | **guida indietro**. «Il push commesse non popola il correlation_id»: l'orchestratore lo genera e lo passa a `fn_start_commessa_push_run` |
| `righe-del-documento.md` | **coerente** (righe che nominano gli oggetti) |
| `gestione-listini.md` §7 | **contraddetta** al §7.1 e §7.5 su `prezzo_da_riallineare` (CO-27); il resto coerente |
| `audit-e-tracciabilita.md` | **coerente** (`commesse_push_log`, 750 giorni, trigger montato) |
| `gestione-contratti.md`, `gestione-ddt.md`, `gestione-ordini.md` | **coerente** sui lister |
| `numerazione-documenti-e-codici.md` | **coerente** sulla commessa |
| `risorse-umane-e-accessi.md`, `uso-di-obsoleto.md` | **coerente** |

### CO 4. Domande per Tid

* **D-CO-1 — L'emissione si ferma al perimetro del suo lotto?** CO-1 e CO-2 si chiudono insieme. La proposta: l'emissione prende solo tipo di documento del lotto, competenza fino a quella del lotto e posticipo raggiunto; la scoperta passa a «fino a». La decisione di giugno (brief-db-emittibili-lane-tipo-doc-fiscale §4) ha già scelto il cumulativo per la corsia e ha lasciato la scoperta «resta com'è».
* **D-CO-2 — Una commessa con i soli oneri è fatturabile?** Oggi la regola «ROOT obbligatoria» dice di no, ma solo all'emissione (CO-7).
* **D-CO-3 — Gli altri elementi della chiave della commessa diventano immutabili quando ha attività?** Il guard ne copre due su undici (CO-10).
* **D-CO-4 — Il ponte della push deve restare senza perimetro?** C-2 (2026-10-26) ha deciso il permesso, non l'azienda (CO-11). Vale anche per le proiezioni gemelle di preventivo e offerta, fuori da quest'area.
* **D-CO-5 — `commesse_attivita_log.evento` vuole un vocabolario?** Sei eventi, sei scrittori, nessun CHECK. I corpi lo dicono come comodità («nessun seed da estendere»).
* **D-CO-6 — `prezzo_da_riallineare`: si costruisce chi la accende o si ritira?** Oggi è una promessa in due guide, un contatore e un'icona (CO-27).


## Rapporto FA — fatture: testata, righe, IVA, scadenze, SDI (schema `vendite`)

* Area: la fattura e i suoi satelliti: testata, righe, riepiloghi IVA, rate, indirizzi, tentativi SDI, legami, guard di stato e di congelamento, viste di lista.
* Oggetti: 49 (24 funzioni, 9 trigger function, 12 tabelle di cui una partizione, 4 viste).
* Data: 2027-01-02. Sola lettura. Fonti: `fascicoli/FA-corpi.sql` (letto per intero), le 43 pagine `docs/it/dbzero/vendite/manual/` dell'area (lette tutte), catalogo via `q.sh` (colonne, vincoli, trigger, GRANT, lucchetti di colonna, messaggi d'errore), brief in `work-done/2026` e `work-in-progress`, `registro-residui-aperti.md`, chiamanti nel backend (solo lettura).
* Guide principali: `fatturazione.md`, `iva-risolutore-di-riga.md`, `termini-di-pagamento.md`, `legami-della-fattura.md`.
* Limiti dichiarati: nessun difetto è stato **eseguito** (sola lettura): «verificato» vuol dire letto sul corpo e sul catalogo. Delle guide secondarie ho letto solo i paragrafi che nominano gli oggetti, non il testo intero. `architettura-multi-face-auth.md` e `integrazione-ai.md` non controllate (nominano solo `vendite.fatture`).

### FA 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_annotazioni_fattura | forma: C2-scopo0 C3 data | ok | ok | vivo | COMMENT con marche (FA-33) |
| fn_build_fattura_key | forma: C2-scopo-rev C3 C6:sql | stantia | ok | vivo | FA-17; codice d'errore vecchio (FA-10) |
| fn_dichiara_fatture_inviate | **manca** | — | ok | vivo | FA-29; nato col brief area clienti |
| fn_esigibilita_iva_fattura | forma: C2-scopo0 C3 data | ok | ok | vivo | COMMENT con marche (FA-33) |
| fn_fattura_incoerenze | **manca** | — | sospetto | vivo | FA-4, FA-29 |
| fn_fattura_inviata_sdi | ok | ok | ok | vivo | non nomina «dichiara inviate» (del brief aperto) |
| fn_fattura_origini | ok | ok | ok | vivo | |
| fn_fattura_partita_sdi | ok | ok | ok | vivo | |
| fn_fattura_proietta_stato | forma: C2-scopo0 C3 data | **falsa** | ok | vivo | FA-16 |
| fn_fatture_cliente_da_risolvere | **manca** | — | ok | vivo | FA-29 |
| fn_fatture_legami | ok | ok | ok | vivo | 41 tipi, 41 rami |
| fn_genera_scadenze_fattura | forma: C2-scopo-rev C3 data | **falsa** | **difetto** | vivo | FA-3, FA-11 |
| fn_get_or_create_fattura_header | forma: C2-scopo-rev C3 C6:diff+sql data | **falsa** | ok | vivo | FA-15 (anche il COMMENT) |
| fn_get_valuta_id | forma: C2-scopo-rev C3 data | stantia | ok | vivo | FA-18; VOLATILE ma solo legge (FA-9) |
| fn_prepare_sdi_payload | forma: C6:sql data | ok | sospetto | vivo | FA-6, FA-31 |
| fn_regime_fiscale_fattura | forma: C2-scopo0 C3 data | ok | ok | vivo | |
| fn_resolve_iva_riga | forma: C2-scopo-rev C3 C6:sql data | stantia | ok | vivo | FA-28 (lieve) |
| fn_resolve_iva_riga_it | forma: C2-scopo-rev C3 C6:sql data | ok | ok | vivo | |
| fn_resolve_termini_pagamento | ok | ok | ok | vivo | |
| fn_ricalcola_fattura | forma: C6:sql data | ok | ok | vivo | pagina scarna; eredita FA-1 |
| fn_ricalcola_riepilogo_iva_fattura | forma: C2-scopo-rev C3 C6:sql data | ok | ok | vivo | strascico noto sul codice d'errore (FA-10) |
| fn_ricalcola_totali_fattura | forma: C3 C6:sql | stantia | **difetto** | vivo | FA-1, FA-19 |
| fn_snapshot_indirizzi_fattura | ok | ok | ok | vivo | |
| fn_snapshot_intestazione_fattura | forma: C2-scopo-rev C3 data | ok | ok | vivo | |
| area_geografica_fatturazione | forma: C2-scopo-rev C3 C6:sql data | ok | ok | vivo | pagina scarna |
| area_geografica_fatturazione_comuni | forma: C2-scopo-rev C3 C6:sql data | ok | ok | **senza consumatore** | FA-30 |
| articolo_regole_fatturazione | forma: C5-firma | stantia | ok | vivo | FA-23 |
| fatture | ok | stantia | ok | vivo | FA-24 |
| fatture_indirizzi | forma: C5-firma C6:sql data | stantia | ok | vivo | FA-25 |
| fatture_riepiloghi_iva | forma: C5-firma C6:sql | **falsa** | sospetto | vivo | FA-13; senza guard di congelamento (D-FA-1) |
| fatture_righe | ok | **falsa** | ok | vivo | FA-12 |
| fatture_scadenze | ok | stantia | ok | vivo | FA-28 (lieve) |
| fatture_sdi | ok | ok | ok | vivo | |
| fatture_sdi_eventi | forma: C2-scopo-rev C3 data | stantia | ok | **senza consumatore** | FA-26; nessuno scrittore (già noto) |
| tipi_legami_fattura | ok | ok | ok | vivo | |
| note_fatture | forma: C5-firma data | ok | ok | vivo | |
| trgfn_fattura_satellite_guard_congelamento | forma: C3 | stantia | sospetto | vivo | FA-5, FA-20 |
| trgfn_fatture_guard_stato | forma: C2-scopo-rev C3 C5-link data | stantia | ok | vivo | FA-21 |
| trgfn_fatture_guard_uscita_draft | forma: C2-scopo-rev C3 data | **falsa** | ok | vivo | FA-14 |
| trgfn_fatture_righe_guard_normalize | forma: C3 data vedi-anche | ok | **difetto** | vivo | FA-7; COMMENT a strati (FA-33) |
| trgfn_fatture_righe_guard_riga_capofila | **manca** | — | ok | vivo | FA-29 (interno); nessun pgTAP |
| trgfn_fatture_righe_importo | forma: C5-firma C6:senza-lingua | stantia | ok | vivo | FA-22 |
| trgfn_fatture_sdi_guard_partito_non_torna | ok | ok | ok | vivo | |
| trgfn_guard_fatturazione_immediata_immutabile | ok | ok | ok | vivo | |
| trgfn_note_fatture_guard_riga_dalla_generazione | **manca** | — | ok | vivo | FA-29 (interno) |
| vw_fattura_righe_esposte | forma: C3 C5-firma | stantia | ok | vivo | FA-28 (lieve); non espone `aliquota_iva` (FA-2) |
| vw_fattura_righe_lista | forma: C2-scopo-rev C3 | stantia | **difetto** | vivo | FA-2, FA-8, FA-28 |
| vw_fatture_lista | **manca** | — | ok | vivo | FA-29 |
| vw_fatture_scadenze_lista | forma: C2-scopo-rev C3 data | ok | ok | vivo | |

### FA 2. Scoperte

#### CODICE

**FA-1 — `fn_ricalcola_totali_fattura` riscrive i totali senza soglia di congelamento e senza «non trovata».** *Verificato* sul corpo e sul catalogo (l'effetto non è stato eseguito). **Classe A.**
Fatto: la funzione blocca la testata (`FOR NO KEY UPDATE`) e riscrive `imponibile_tot`, `imposta_tot`, `totale_doc`, gli arrotondamenti, `totale_a_pagare`, `minimo` e il saldo dell'ambito. Non guarda `config.stati_doc_fiscale.congela_fiscale`. Le due gemelle (`fn_ricalcola_riepilogo_iva_fattura`, `fn_genera_scadenze_fattura`) la guardano. Sulla testata il guard di congelamento è montato solo su `UPDATE OF emittente_snapshot, cliente_snapshot`. In `dbops.automation_lock_columns` per `vendite.fatture` è attivo solo `natura_doc_id`. EXECUTE è dato anche a PUBLIC. `vendite.fn_riallinea_figlia_fondo` la chiama e poi rigenera le rate **solo se** `termine_pagamento_id IS NOT NULL` (colonna nullable): con termine vuoto nessuno ferma il ricalcolo su una fattura emessa. Seconda metà: manca il `NOT FOUND`; una fattura inesistente o fuori perimetro esce con `E_CONFIG_MANCANTE` «utility mancante o sconosciuta» (messaggio falso, classe B).
Perché: i totali di una fattura numerata possono cambiare senza errore. È la stessa regola che il modello applica a riepiloghi e rate.
Già noto / deciso: niente nei brief né nel registro. La decisione del 2026-07-30 (`piano-db-satelliti-fattura.md`, 1.2) riguarda i riepiloghi, non i totali.
Proposta: la stessa soglia delle gemelle in testa al corpo, e `IF NOT FOUND` con `E_VALORE_MANCANTE`. Prima, la risposta a D-FA-2.

**FA-2 — `vw_fattura_righe_lista.iva_aliquota` è l'aliquota del catalogo di oggi, non quella congelata sulla riga.** *Verificato* sulla definizione della vista. **Classe A.**
Fatto: la vista legge `config.iva.aliquota_iva` col join su `iva_id`. La riga ha la sua `fatture_righe.aliquota_iva`, scritta dal trigger di normalizzazione (con l'eccezione di stato da `iva_stati`). La vista madre `vw_fattura_righe_esposte` non espone `aliquota_iva`. Il backend stampa quel campo (`fattura_document_context_builder.py`, `_shape_riga`, `iva_aliquota`) e lo mostra nel drawer. Anche `list_fattura_riepilogo_iva` in `vendite_repository.py` legge `iva.aliquota_iva` del catalogo, pur avendo `fatture_riepiloghi_iva.aliquota_iva` (richiesta BE, fuori area).
Perché: dopo un cambio di aliquota nel catalogo, o con un'eccezione di stato, la stampa e la lista mostrano una percentuale diversa da quella applicata. Nessun errore. La pagina di `fatture_riepiloghi_iva` condanna proprio questo per il riepilogo («quella è la percentuale di OGGI»).
Già noto / deciso: niente nei brief né nel registro.
Proposta: la vista madre espone `aliquota_iva` della riga; la lista la passa come `iva_aliquota`. Richiesta al BE per il riepilogo.

**FA-3 — `fn_genera_scadenze_fattura`: il ramo «fattura non trovata» non scatta mai.** *Verificato* sul corpo (semantica plpgsql). **Classe B.**
Fatto: `SELECT TRUE, … INTO v_trovata, …` senza righe lascia `v_trovata` a NULL. `IF NOT v_trovata` con NULL non entra. La funzione prosegue e solleva `E_SCADENZE_TERMINE_MANCANTE`. Le gemelle usano `NOT FOUND` o `NOT COALESCE(v_trovata, false)`. Nel pgTAP `test-genera-scadenze-fattura-v1.sql` non c'è un caso sulla fattura inesistente.
Perché: fattura inesistente o fuori perimetro: l'operatore legge «manca il termine di pagamento» invece di «fattura non trovata».
Già noto / deciso: niente.
Proposta: `IF NOT FOUND`, e il caso nel pgTAP.

**FA-4 — `fn_fattura_incoerenze` risponde «coerente» su una fattura che non vede.** *Verificato* sul corpo; l'effetto sui chiamanti è *sospetto*. **Classe A.**
Fatto: nessun `NOT FOUND`. Senza riga tutte le variabili sono NULL, i confronti danno NULL e l'elenco dei motivi resta vuoto. La funzione è INVOKER e STABLE.
Perché: i chiamanti (`fn_assign_numero_fattura`, `fn_chiudi_correzione_fattura`) leggono «nessuna incoerenza» e numerano. Con ogni probabilità hanno già la fattura in mano: non l'ho verificato, sono di un'altra area.
Già noto / deciso: niente.
Proposta: sollevare `E_VALORE_MANCANTE` se la fattura non si trova. Da incrociare col rapporto dell'area della numerazione.

**FA-5 — Il guard di congelamento dei satelliti, in UPDATE, guarda solo la fattura nuova.** *Sospetto.* **Classe A.**
Fatto: `trgfn_fattura_satellite_guard_congelamento` usa `to_jsonb(NEW)` in UPDATE. Un `UPDATE … SET fattura_id = <bozza>` su una riga, una rata o un indirizzo di una fattura congelata legge lo stato della bozza e passa. Su `fatture_righe`, `fatture_scadenze`, `fatture_indirizzi` non c'è lucchetto di colonna su `fattura_id` (c'è su `fatture_sdi` e su `shop.fatture_mail_richieste`). I due pgTAP del guard non provano lo spostamento. Non ho verificato se un altro guard (ambito dell'emittente, posizione) lo ferma.
Perché: una riga esce da una fattura emessa senza errore.
Già noto / deciso: niente.
Proposta: lucchetto di colonna su `fattura_id` dei satelliti, oppure il guard controlla anche OLD. Vedi D-FA-6.

**FA-6 — `fn_prepare_sdi_payload` accetta qualunque stato SDI di partenza.** *Sospetto.* **Classe A (permessi).**
Fatto: `p_stato_sdi_codice_interno` è libero; EXECUTE anche a PUBLIC; INVOKER. Un chiamante può aprire il tentativo già in `INVIATA`, e la fattura risulta inviata senza il permesso che `fn_dichiara_fatture_inviate` chiede. Da controllare col guard `trgfn_fatture_sdi_guard_fattura_numerata` (altra area). In più l'`ON CONFLICT … DO UPDATE` è di fatto irraggiungibile: il numero del tentativo è `MAX + 1`.
Perché: due strade per lo stesso fatto, una sola col permesso.
Già noto / deciso: il registro (r. 437, «Persistenza esito SDI») dice che l'integrazione SDI non è costruita; non parla dello stato libero.
Proposta: vedi D-FA-5.

**FA-7 — Togliendo `iva_id` da una riga, natura e aliquota restano quelle vecchie.** *Verificato* sul corpo di `trgfn_fatture_righe_guard_normalize`. **Classe B.**
Fatto: con `iva_id` NULL «entrambi gli snapshot restano com'erano». Il riepilogo raggruppa la riga sotto la natura vecchia. L'emissione è fermata da `E_FATTURA_RIGA_IVA_MANCANTE`, quindi il danno resta in bozza. Il blocco 3 del trigger rilegge `config.iva → iva_natura` ed è dichiarato ridondante nel corpo.
Perché: in bozza la riga senza codice IVA mostra un'aliquota che non ha più.
Proposta: con `iva_id` NULL azzerare `iva_natura` e `aliquota_iva`; togliere il blocco ridondante.

**FA-8 — `vw_fattura_righe_lista.tipo_movimento` prende una sola attività fra quelle aggregate.** *Verificato* sulla vista. **Classe C.**
Fatto: `ORDER BY af.id LIMIT 1` su una riga che aggrega più attività. Il COMMENT dice «dalle attività», senza dire quale.
Proposta: dirlo nel COMMENT, o esporre il valore solo se è unico.

**FA-9 — Minori.** *Verificato.* **Classe D**, si scartano: `fn_get_valuta_id` è VOLATILE ma solo legge, e il suo `ORDER BY g.id LIMIT 1` è inutile (`uq_gestori_singleton`); `LEFT JOIN config.iva` non usato in `fn_ricalcola_riepilogo_iva_fattura`; `fn_resolve_iva_riga` deriva `v_paese_cli` e `v_cessione_beni` e non li usa (voluto, dichiarato); il lookup di `fn_get_or_create_fattura_header` non guarda lo stato, lo copre il congelamento.

**FA-10 — Due codici per lo stesso errore di parametro.** *Verificato.* **Classe C.**
Fatto: `E_PARAMETRO_INVALIDO` in `fn_build_fattura_key`, `fn_genera_scadenze_fattura`, `fn_prepare_sdi_payload`, `fn_ricalcola_*`, `fn_snapshot_*`, `fn_resolve_termini_pagamento`; `E_VENDITE_CHIAMATA_NON_VALIDA` nelle funzioni più recenti. `fn_ricalcola_riepilogo_iva_fattura` usa `E_PARAMETRO_INVALIDO` anche per «documento congelato».
Già noto: l'ultimo caso è lo «Strascico noto» dichiarato nel COMMENT della funzione.
Proposta: un solo codice per la famiglia; il cambio è anche del BE se il codice è mappato.

#### DOC-FALSA

**FA-11 — `fn_genera_scadenze_fattura.md`: totale negativo.** *Verificato.* **Classe B.** La pagina: «`< 0` | zero rate, log NON critico», «Il `CHECK (importo >= 0)` aveva già deciso che un documento a credito non si rateizza», «violerebbe `chk_fatture_scadenze_importo_pos`». Il corpo scrive **una rata col segno**; il vincolo non esiste (resta `chk_fatture_scadenze_importo_finito`). Mancano `E_SCADENZE_RATE_IMPEGNATE`, `W_SCADENZE_TOTALE_NEGATIVO`, `E_CONFIG_MANCANTE`; «oltre DRAFT/EMESSA» è oggi `congela_fiscale`. La guida `termini-di-pagamento.md` dice il vero.

**FA-12 — `fatture_righe.md`: esigibilità scelta a mano.** *Verificato.* **Classe B.** La pagina: «su `esigibilita` no — lì una `'D'` scelta di proposito sopravvive», «Permettere override di IVA e attributi fiscali (esigibilità, split payment) a livello riga». Il trigger riscrive sempre la coppia. Anche «guard `a10`» (è `a03`) e «esigibilità e split dal soggetto cliente» (oggi conta anche il regime dell'emittente).

**FA-13 — `fatture_riepiloghi_iva.md`: il calcolo dell'imposta.** *Verificato.* **Classe B.** La pagina: «`imposta = Σ imposta_riga`», pseudocodice con `SUM(r.imposta_riga)` e `0 AS arrotondamento`. La colonna `imposta_riga` non esiste. Il corpo calcola `ROUND(ROUND(imponibile, 2) * aliquota / 100, 2)`, scrive l'arrotondamento come differenza e valorizza `aliquota_iva`.

**FA-14 — `trgfn_fatture_guard_uscita_draft.md`: la matrice degli indirizzi.** *Verificato* su `prosrc` di `script.fn_indirizzi_obbligatori_mancanti`. **Classe C.** La pagina: «Gli indirizzi obbligatori si leggono dalla matrice `config.tipi_ruolo_tipi_indirizzo`». Il blocco legge `config.tipi_indirizzi_allowed`.

**FA-15 — `fn_get_or_create_fattura_header.md` e il suo COMMENT: chi scrive la data.** *Verificato.* **Classe C.** «Questa è l'unica riga in tutto il repo che scrive `vendite.fatture.data`»: la scrive anche `vendite.fn_imposta_data_documento_lotto` (`fatture.md` lo dice giusto). In testa la chiave è a 7 elementi: sono 11.

**FA-16 — `fn_fattura_proietta_stato.md`: chi scrive lo stato.** *Verificato.* **Classe C.** «Lo stato di una fattura si scrive solo da qui»: lo scrivono anche `fn_apri_correzione_fattura`, `fn_chiudi_correzione_fattura`, `fn_riporta_fatture_in_bozza`, tutte via `script.fn_doc_scrivi_stato`. Anche `modello-documento-di-vendita.md` (r. 332) dice «la fattura cambia stato dal suo verbo… che chiama solo la pipeline».

#### DOC-STANTIA

* **FA-17 — `fn_build_fattura_key.md`** (C): «Regole principali» a 7 elementi; «L'utility è risolta dal billing_account», «Il registro è risolto dal tipo documento fiscale». Non nomina `fn_resolve_registro_documento`, né termini e modalità. La revisione in coda dice 11.
* **FA-18 — `fn_get_valuta_id.md`** (C): parla di «BA/utility» e rimanda a `config.utilities`. Il corpo va da billing account a emittente a gestore.
* **FA-19 — `fn_ricalcola_totali_fattura.md`** (C): «È previsto un vincolo "entrambe o nessuna"»: `chk_emittenti_fiscali_utilities_soglie_coppia` esiste. Non dice che manca la soglia di congelamento (FA-1).
* **FA-20 — `trgfn_fattura_satellite_guard_congelamento.md`** (C): la tabella dei montaggi non ha `fatture_atti` e `note_fatture`; non descrive il terzo argomento (condizione `in_stampa`). Il commento interno elenca i «riepiloghi» fra i satelliti: non sono montati.
* **FA-21 — `trgfn_fatture_guard_stato.md`** (C): «Lotto GIORNALIERO: vietata retrocessione di stato», link morto a `fn_set_fatturazione_lotto_stato`; mancano la regola `applica_fattura` e `solo_lotto = false`.
* **FA-22 — `trgfn_fatture_righe_importo.md`** (C): ordine dei trigger con «a10 guard_congelamento» (è `a03`); cita `fn_generate_fatture_righe`, ritirata.
* **FA-23 — `articolo_regole_fatturazione.md`** (C): «Campi chiave: `visibilita_componenti`»: la colonna non esiste più. La regola è `esposizione_in_fattura` della distinta.
* **FA-24 — `fatture.md`** (C): trigger `trg_fatture_a10_upd_protect_num` e `trg_fatture_a11_upd_numerata_non_annulabile` (i nomi veri: `trg_fatture_a03_guard_numero_fiscale_upd_dlt`, `trg_fatture_a11_numerata_non_annulabile_upd`); colonne `giorni_pagamento` e `fine_mese` inesistenti; stati «registrata, inviata»; sezione «Osservazioni & possibili migliorie» superata.
* **FA-25 — `fatture_indirizzi.md`** (C): descrive una raccolta all'emissione e un upsert diretto. Li scrive solo `fn_snapshot_indirizzi_fattura` allo step DRAFT. Mancano `origine_*`, il guard e gli obbligatori.
* **FA-26 — `fatture_sdi_eventi.md`** (C): «append-only», eventi SDI. Nessuno scrittore esiste. Già noto: registro, «Persistenza esito SDI».
* **FA-27 — `modello-documento-di-vendita.md` r. 332** (C): vedi FA-16.
* **FA-28 — Lievi** (C): `fatture_scadenze.md` senza `E_SCADENZE_RATE_IMPEGNATE`; `vw_fattura_righe_lista.md` «lega sulle stesse quattro colonne» (sono sei col periodo); `vw_fattura_righe_esposte.md` raggruppamento senza periodo e articolo padre; `fn_resolve_iva_riga.md` «guarda il paese delle due parti» (smista solo sull'emittente).

#### DOC-MANCANTE

**FA-29.** Sei pagine.

Concetti di dominio, vogliono una pagina:
* `fn_dichiara_fatture_inviate` — il verbo. Già noto: il brief aperto `brief-area-clienti-fatture-e-saldi.md` (r. 1061) scrive che le pagine delle funzioni nuove «non sono scritte».
* `fn_fattura_incoerenze` — le otto condizioni; la guida `fatturazione` la collega.
* `fn_fatture_cliente_da_risolvere` — la regola; collegata dalla guida.
* `vw_fatture_lista` — la vista che legge il backend.

Dettagli interni, basta il COMMENT (già buono):
* `trgfn_fatture_righe_guard_riga_capofila` — il significato sta in `fatture_righe.md`. Non ha pgTAP.
* `trgfn_note_fatture_guard_riga_dalla_generazione` — il significato sta in `note_fatture.md`.

#### MORTO

**FA-30 — `area_geografica_fatturazione_comuni` non ha lettori.** *Verificato* (nessuna funzione, nessuna vista, zero nel backend e nel frontend). **Classe C.** Vedi D-FA-4. `fatture_sdi_eventi` non ha scrittori: già noto (FA-26). Nessuna funzione morta nell'area.

#### DUPLICATO / BB

* **FA-31 —** `fn_prepare_sdi_payload` compone `codice_documento` come `anno || serie || numero` senza separatore; esiste `vendite.fn_numero_documento_fattura(numero, serie)`. *Verificato.* Classe C.
* **FA-32 —** Il percorso «stato dell'emittente» (fattura → ruolo → soggetto → `stato_id`) è copiato in `trgfn_fatture_righe_guard_normalize` e `fn_ricalcola_riepilogo_iva_fattura`, e rifatto via `emittenti_fiscali` in `fn_resolve_iva_riga` e `_it`. Il COMMENT dice che devono restare identici: candidato a blocco comune. *Verificato.* Classe C.
* Famiglie volute, non duplicati: `fn_fattura_inviata_sdi` / `fn_fattura_partita_sdi`; guscio e implementazione IVA; `fn_snapshot_indirizzi_fattura` / `fn_snapshot_intestazione_fattura`.

#### COMMENT

**FA-33.** Classe C.
* Con marche (revisioni, nomi di brief, changeSet, date) e molto lunghi: `fn_build_fattura_key`, `fn_get_or_create_fattura_header` (anche falso, FA-15), `fn_resolve_iva_riga`, `fn_resolve_iva_riga_it`, `fn_ricalcola_riepilogo_iva_fattura`, `vw_fattura_righe_lista`, `fn_annotazioni_fattura`, `fn_esigibilita_iva_fattura`, `fn_regime_fiscale_fattura`, `fn_snapshot_intestazione_fattura`, `trgfn_fatture_righe_guard_riga_capofila`.
* A strati, con regole superate accanto a quella nuova: `trgfn_fatture_righe_guard_normalize` («erano NULL su TUTTE le righe», «la domanda è del CLIENTE»).
* Scarni: `fn_get_valuta_id`, `fn_ricalcola_fattura`, le tabelle `area_geografica_*`, `fatture_scadenze`, `fatture_sdi_eventi`, `note_fatture`, `fatture_riepiloghi_iva`.
* Promemoria nel COMMENT: `fatture_indirizzi` («Includere nello snapshot la mail.»).

### FA 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `fatturazione.md` | **coerente** nei paragrafi letti (task DRAFT/EMESSA, importo e riporto, congelamento, «Dichiarare inviata una fattura», otto condizioni). **Guida indietro**, lieve: §«I task dello step DRAFT» dice ambito `FATTURE`; il codice usa `'FATTURA'`. Non dice che i totali si ricalcolano senza soglia (FA-1). |
| `termini-di-pagamento.md` | **coerente** (rata unica di credito, `E_SCADENZE_RATE_IMPEGNATE`). |
| `iva-risolutore-di-riga.md` | **coerente**. Imprecisione a r. 334: «guarda il paese delle due parti»; lo smistamento è sul solo emittente. Non dice quale aliquota mostra la lista (FA-2). |
| `legami-della-fattura.md` | **coerente**. |
| `modello-documento-di-vendita.md` | **guida indietro** a r. 332: lo stato della fattura lo scrivono anche correzione e ritorno in bozza (FA-16). |
| `righe-del-documento.md`, `gestione-dei-pagamenti.md`, `architettura-permessi-e-autorizzazioni.md`, `gestione-commesse.md`, `sorgente-polimorfa.md` | **coerenti** nei punti che nominano gli oggetti (non lette per intero). |
| `architettura-multi-face-auth.md`, `integrazione-ai.md` | non controllate. |

### FA 4. Domande per Tid

* **D-FA-1 — I riepiloghi IVA restano fuori dal guard di congelamento?** La decisione è del 2026-07-30 (`piano-db-satelliti-fattura.md`, 1.2: «resta fuori perimetro: la sua riscrittura passa da `fn_ricalcola_riepilogo_iva_fattura`, che la soglia ce l'ha già»). Oggi `zeroerp_app` ha INSERT, UPDATE e DELETE diretti sulla tabella, e il ricalcolo dei totali li rilegge senza soglia.
* **D-FA-2 — `fn_ricalcola_totali_fattura` deve rifiutare la fattura congelata**, come le due gemelle, o il ricalcolo su una congelata è voluto per i fondi?
* **D-FA-3 — L'aliquota in lista e in stampa dev'essere quella congelata sulla riga?**
* **D-FA-4 — `area_geografica_fatturazione_comuni` si ritira o aspetta un consumatore?**
* **D-FA-5 — `fn_prepare_sdi_payload` deve accettare uno stato diverso da `DA_INVIARE`?**
* **D-FA-6 — Lo spostamento di un satellite da una fattura all'altra (`fattura_id`) va fermato con un lucchetto di colonna?**


## Rapporto FO — Fondi fattura, atti e rettifiche (schema `vendite`)

* Area: l'atto di fondo fattura (`fatture_fondi_fattura_source`), il fondo applicato (`fatture_fondi_fattura`), i tipi di fondo, i guard dell'atto, la generazione e l'applicazione per fattura e per lotto, la cancellazione, il reset, il riallineo della figlia, il saldo della sorgente, la sincronizzazione con le distinte; in più gli atti della fattura (`fatture_atti`) e l'indice delle rettifiche (`fatture_rettifiche`).
* Oggetti: 23 (13 funzioni, 3 trigger function, 5 tabelle, 1 vista).
* Data: 2027-01-02. Sola lettura. Fonti: `FO-corpi.sql` letto per intero (2092 righe); catalogo di dbdev con `q.sh` (colonne, vincoli, indici, trigger con `pg_get_triggerdef`, policy, GRANT, `config.messaggi_errore`, vocabolari di `pagamenti`); corpi vivi dei vicini (`pagamenti.fn_get_saldo_fattura`, `fn_get_righe_in_lavorazione`, `fn_conferma_sistemazione`, `fn_annulla_sistemazione`, `trgfn_vendite_contabili_righe_marca_fondo_eseguito`, `vendite.fn_svuota_fatture_by_ids`, `fn_cleanup_fatture_by_ids`, `fn_get_scope_fatture_lotto`, `fn_get_or_create_fattura_header`, `fn_fatture_legami`, `script.fn_check_fatture_recuperabili`, `fn_check_fattura_correggibile`, `fn_check_fatture_legami_fermano_pulizia`, `fn_check_importo_in_capienza`); le 21 pagine `manual/`; i brief `brief-db-fondo-fattura-ricalcolo-e-governo`, `brief-db-porte-aperte-dalla-sola-guc`, `brief-db-fatture-atti-riferimenti-contratto`, `sviluppo-rettifiche`, il `registro-residui-aperti`; il backend solo per i chiamanti (`pipeline_repository.py`, `vendite_repository.py`).
* Guide principali: `gestione-dei-pagamenti.md` (§«Il fondo fattura visto dagli incassi»), `fatturazione.md` (§«Rollback di step», §fondi di minimo), `architettura-permessi-e-autorizzazioni.md`, `legami-della-fattura.md`.
* Non eseguito: nessuna funzione è stata chiamata. Dove l'effetto non è stato provato è scritto «sospetto».

### FO 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_applica_cancellazione_fondo_fattura | ok | **falsa** | ok | vivo | la pagina nega la FK e la colonna `fondo_source_id` che il corpo usa (FO-10); COMMENT indietro sul chiamante (FO-29) |
| fn_applica_fondi_fattura | forma: C2-scopo-rev C3 C6 data | stantia | **difetto** | vivo | nessun controllo sullo stato della figlia (FO-1); chiave a nove su undici (FO-2); esito muto (FO-9); pagina FO-15 |
| fn_applica_fondi_lotto | forma: C2-scopo-rev C3 C6 data | ok | sospetto | vivo | eredita FO-1; ricerca del tipo copiata (FO-26); COMMENT con marche (FO-30) |
| fn_cancella_fondo_fattura | ok | stantia | ok | vivo | la pagina non dice il riallineo della figlia né `E_SCADENZE_RATE_IMPEGNATE` (FO-16) |
| fn_check_fondo_cancellabile | ok | ok | sospetto | vivo | letterale `POSTATA` dove il vocabolario ha `ha_movimento` (FO-6) |
| fn_fondo_fattura_proponibile | forma: C3 C6 | ok | ok | vivo | corrispondenza «segno + valore assoluto» riscritta: esiste già in `script` (FO-27) |
| fn_genera_fondi_fattura_lotto | forma: C2-scopo-rev C3 C6 data | ok | ok | vivo | tipo di fondo libero, ma il resto della catena conosce un tipo solo (FO-3); COMMENT con marche (FO-30) |
| fn_genera_fondi_fattura_source | forma: C2-scopo-rev C3 C6 data | ok | ok | vivo | COMMENT stantio: «la madre per lotto richiede il backend» (FO-30) |
| fn_get_totale_fondi_fattura | forma: C6 data | ok | ok | vivo | somma tutti i tipi (vedi FO-3); `VOLATILE` su una sola lettura: classe D, scartato |
| fn_popola_fatture_rettifiche | forma: C2-scopo-rev C3 C6 data | stantia | ok | vivo | manca il secondo chiamante `fn_chiudi_correzione_fattura` (FO-22); COMMENT con marche (FO-30) |
| fn_reset_fondi_fattura | ok | **falsa** | **difetto** | vivo | chiamante e contesto sbagliati (FO-12); diario che non sopravvive (FO-5); tipo letterale (FO-3); pulizia (FO-4) |
| fn_riallinea_figlia_fondo | **manca** | — | ok | vivo | dettaglio interno: basta il COMMENT, che è giusto (FO-24) |
| fn_saldo_sorgente_fondo | forma: C3 C6 | ok | ok | vivo | la pagina elenca tre chiamanti: la vista è il quarto lettore, rispetta la condizione |
| fn_sync_contabili_fondo_fattura | ok | stantia | sospetto | vivo | la pagina non dice che il fondo cade intero né le due eccezioni (FO-17); tipo letterale (FO-3); `COALESCE` sul saldo (FO-7) |
| fatture_atti | forma: C3 C5-firma data | **falsa** | ok | senza consumatore | ha RLS e due policy, pagina e COMMENT lo negano (FO-11); nessuno la scrive (FO-13, FO-25) |
| fatture_fondi_fattura | forma: C2-scopo-rev C3 data | stantia | sospetto | vivo | pagina del 10-02-2026, senza `fondo_source_id` (FO-18); nessun guard di congelamento (FO-1) |
| fatture_fondi_fattura_source | forma: C2-scopo-rev C3 | stantia | sospetto | vivo | nome di trigger che non esiste, frasi superate (FO-19); stato e figlia non legati da un vincolo (FO-8); COMMENT povero (FO-31) |
| fatture_rettifiche | ok | ok | ok | vivo | — |
| tipi_fondi_fattura | forma: C2-scopo-rev C3 data | stantia | sospetto | vivo | `codice_interno` nullable e non unico (FO-8, FO-26); pagina che non dice il tipo cablato (FO-20) |
| trgfn_fondi_source_guard_importo | forma: C2-scopo-rev C3 data | stantia | ok | vivo | «il posting non esiste ancora» (FO-23); stessa regola di `script.fn_check_importo_in_capienza` (FO-27) |
| trgfn_fondi_source_guard_motivo | **manca** | — | ok | vivo | dettaglio interno: basta il COMMENT, che è giusto (FO-24) |
| trgfn_fondi_source_guard_transizione | forma: C2-scopo-rev C3 data | stantia | ok | vivo | «montato BEFORE UPDATE» e `lock_atto_upd` superati (FO-21); `ASSEGNATO → DISPONIBILE` senza scrittori (FO-25) |
| vw_fondi_fattura_da_decidere | forma: C2-scopo-rev C3 C6 data | **falsa** | sospetto | vivo | «rami disgiunti per costruzione» non regge sul modello (FO-8, FO-14); tipo letterale (FO-3) |

### FO 2. Scoperte

#### CODICE

**FO-1 — Il fondo si applica anche a una fattura figlia congelata: nessun guard guarda lo stato della figlia.** *Verificato* (corpo e catalogo; effetto non eseguito). **Classe A.**
Fatto: `fn_applica_fondi_fattura` legge la figlia solo per la chiave e per il numero (`JOIN vendite.fatture g ON g.id = p_fattura_figlia_id`): non legge `stato_doc_fiscale_id` né `congela_fiscale`. `vendite.fatture_fondi_fattura` non monta `trgfn_fattura_satellite_guard_congelamento` (trigger letti con `pg_get_triggerdef`: padri esistenti, padre attivo, audit, tx_id). La funzione e la sorella per lotto sono `INVOKER` con `EXECUTE` a `zeroerp_app`.
Perché: i gemelli hanno la soglia. La cancellazione rifiuta con `FIGLIA_CONGELATA`, il sync non fa cadere il fondo di una figlia congelata. L'applicazione no: l'atto va ad `ASSEGNATO`, nasce la riga applicata su un documento definitivo, e da lì non si cancella più (`E_FONDO_FIGLIA_CONGELATA`). Il totale della figlia non cambia (il ricalcolo è fermo), quindi il credito risulta speso senza esserlo.
Già noto / deciso: in parte. Il brief `brief-db-fondo-fattura-ricalcolo-e-governo` (§9, G-3, «il fondo è l'unico satellite non congelato») ha messo la soglia sulla cancellazione, non sull'applicazione. Il backend lo sa e lo evita a mano: commento in `backend/apps/vendite/db/pipeline_repository.py` sopra `applica_fondi_fattura` («dopo la numerazione scriverebbero fondi su documenti congelati»). Nel registro dei residui niente trovato.
Proposta: la soglia `congela_fiscale` nella `WHERE` di `fn_applica_fondi_fattura` (il fondo resta `DISPONIBILE`), con l'eccezione della fattura in correzione già prevista dal terzo presidio; oppure il guard dei satelliti su `fatture_fondi_fattura`. Decide Tid (D-FO-1).

**FO-2 — La «stessa chiave» fra sorgente e figlia confronta nove elementi, la chiave di generazione ne ha undici.** *Verificato* (i due corpi a confronto). **Classe A.**
Fatto: `fn_applica_fondi_fattura` confronta billing account, tipo documento, valuta, emittente, registro, reseller, utility, termine e modalità. `fn_get_or_create_fattura_header` oggi cerca la testata anche per `f.natura_doc_id = v_natura_id` e `f.serie IS NOT DISTINCT FROM v_serie`.
Perché: il COMMENT promette «due documenti che la chiave tiene separati … non si passano un fondo» e dice la forma «copiata da `fn_get_or_create_fattura_header` per non creare una seconda definizione». La copia è rimasta alla chiave di agosto. Due fatture di serie diverse sullo stesso registro si passano il fondo. Per la natura (nota di credito verso fattura) il passaggio può essere voluto: è il capo a credito della banda.
Già noto / deciso: D-4 del brief fondo (2026-08-15) fissa i nove elementi; `natura_doc_id` e `serie` sono entrati nella chiave dopo. Niente trovato che dica se il fondo li deve seguire.
Proposta: decidere elemento per elemento (D-FO-2), poi correggere la `WHERE` oppure il COMMENT e la pagina.

**FO-3 — Generazione e applicazione accettano qualunque tipo di fondo; sync, reset e vista conoscono solo `F_F_ADD_ACC`.** *Verificato* (corpi, vocabolario, GRANT). **Classe A.**
Fatto: `fn_genera_fondi_fattura_lotto` e `fn_applica_fondi_lotto` risolvono il tipo dal codice passato; `fn_applica_fondi_fattura` senza tipo applica tutti i tipi. `fn_sync_contabili_fondo_fattura` e `fn_reset_fondi_fattura` filtrano `t.codice_interno = 'F_F_ADD_ACC'`; la vista ha il letterale nella CTE `tipo`. `fn_get_totale_fondi_fattura` somma tutti i tipi.
Perché: il vocabolario ammette altri tipi (c'è il seed `RAI`, la tabella è fra le gestibili, l'app ha `INSERT`). Un fondo di un altro tipo entra nel totale a pagare della figlia, ma non nasce la sua riga contabile: la sorgente non risulta mai saldata per trasferimento e l'atto non diventa mai `ESEGUITO`. Il reset non lo vede, e la cancellazione della fattura si ferma sulla chiave esterna. L'elenco «da decidere» non lo mostra.
Già noto / deciso: il brief fondo dice solo che il ripiego `F_F_ADD_ACC` lo risolve il chiamante. La scheda della sorgente dichiara ritirato il «reset per tipologie non standard». Niente trovato sul parametro rimasto libero.
Proposta: o il tipo è uno solo (e il parametro esce dalle due madri e dal task), o il vocabolario porta una colonna che dice «genera trasferimento» e i tre lettori la leggono. Decide Tid (D-FO-3).

**FO-4 — Nella pulizia del lotto un fondo non resettabile non ferma prima: la cancellazione cade su un errore nudo di chiave esterna.** *Sospetto* (ragionamento su corpi e catalogo, non eseguito). **Classe B.**
Fatto: recupero e correzione hanno un motivo loro (`E_RECUPERO_FONDO_CONTABILIZZATO`, `E_CORREZIONE_FONDO_CONTABILIZZATO`). La pulizia no: `fn_fatture_legami` calcola `ferma_pulizia` come `chi_disfa = 'NESSUNO'` o controparte fuori gruppo, e `FONDO_APPLICATO`, `FONDO_ATTO_RICEVUTO`, `DISTINTA_RIGA_DI_FONDO` hanno `chi_disfa = 'PULIZIA'`. Il reset salta l'atto eseguito, registrato o in distinta chiusa; poi `fn_cleanup_fatture_by_ids` fa `DELETE FROM vendite.fatture`, e `fk_fatture_fondi_fattura_fattura` e `fk_fondi_source_fattura_figlia` sono `NO ACTION`.
Perché: la descrizione del vocabolario (`tipi_legami_fattura`, `FONDO_APPLICATO`) dice «non si resetta, e ferma», ma chi ferma è la chiave esterna, con un 23503 senza frase. La riga di diario scritta dal reset cade col rollback.
Già noto / deciso: la guida `legami-della-fattura.md` (§«Due limiti di lettura») dichiara che il giudizio sul record resta al suo controllo e che «la tiene la chiave esterna». È un limite scritto, non un rifiuto leggibile.
Proposta: il motivo del fondo contabilizzato anche nel criterio della pulizia, come nei due fratelli. Da confermare con l'area del lotto.

**FO-5 — Le segnalazioni del reset non restano in nessun caso; il ramo «distinta chiusa» annulla l'atto ma lascia la riga applicata.** *Verificato* (ordine dei passi in `fn_svuota_fatture_by_ids`). **Classe C.**
Fatto: `fn_svuota_fatture_by_ids` chiama `fn_reset_fondi_fattura`, che scrive gli avvisi `W_…` in `vendite.fatture_log` della fattura; più sotto lo stesso nucleo fa `DELETE FROM vendite.fatture_log WHERE fattura_id = ANY(p_fatture_ids)`. Con la regola PULIZIA la fattura poi si cancella; se la cancellazione fallisce (FO-4) il rollback porta via anche il diario. Nel ramo `CONTABILE_CHIUSA` il reset fa `UPDATE … SET stato = 'ANNULLATO'` e non tocca `fatture_fondi_fattura` né la riga contabile: è lo stato che il sync evita di proposito («la figlia terrebbe un importo senza provenienza»).
Perché: COMMENT, pagina e guida promettono «segnala e prosegue», «il diario ne dice la ragione», «il log va letto». Nessuna delle tre regole lascia una riga da leggere. Con recupero e correzione i rami bloccati non si raggiungono (il criterio d'ingresso ferma prima); con la pulizia il ramo dell'annullo non arriva mai al commit.
Già noto / deciso: niente trovato. Il brief `porte-aperte` (giro 1-7) ha spostato i permessi, non il diario.
Proposta: o gli avvisi vanno dove sopravvivono (il diario del lotto), o i rami di sola segnalazione si dichiarano rete e si toglie la promessa dai testi. Il ramo dell'annullo va allineato al sync o tolto.

**FO-6 — «Riga registrata» è il letterale `POSTATA`, ma il vocabolario dice il movimento con `ha_movimento`, vero anche per `DA_ATTRIBUIRE`.** *Sospetto* (vocabolario e matrice letti; percorso non eseguito). **Classe A.**
Fatto: `fn_check_fondo_cancellabile` cerca lo stato con `codice_interno = 'POSTATA'`. In `pagamenti.vendite_contabili_righe_stati` `ha_movimento` è vero per `POSTATA` e `DA_ATTRIBUIRE`; la matrice ammette `ABBINATA → SOSPESA → DA_ATTRIBUIRE`. Anche il trigger che porta l'atto a `ESEGUITO` guarda solo `POSTATA` (fuori area).
Perché: una riga di fondo in `DA_ATTRIBUIRE` ha un movimento, l'atto resta `ASSEGNATO` e il criterio risponde «cancellabile» se la distinta non è chiusa. La pagina del sync nomina già il caso («registrata: `POSTATA`, `DA_ATTRIBUIRE`»). Lo stesso per `CHIUSA` contro la colonna `is_registrata`: oggi coincidono, la regola sta nel letterale.
Già noto / deciso: niente trovato. Da verificare con l'area pagamenti se una riga generata dal fondo può essere sospesa.
Proposta: leggere `ha_movimento` e `is_registrata` invece dei due codici.

**FO-7 — Nel sync un saldo nullo vale «sorgente coperta» e fa cadere il fondo.** *Sospetto* (non ho letto `pagamenti.fn_get_saldi_fatture`). **Classe A.**
Fatto: `IF COALESCE(v_saldo_effettivo, 0) = 0 AND NOT r.da_sistemazione AND NOT … THEN` cancella riga contabile e riga applicata e porta l'atto ad `ANNULLATO`.
Perché: `fn_applica_fondi_fattura` e la vista trattano il saldo mancante come «non decidibile» (`COALESCE(check, false)`); qui il `COALESCE` lo trasforma in una decisione che muove denaro. `fn_get_saldo_fattura` solleva se la fattura non c'è, quindi il caso nasce solo se il nucleo dei saldi sa restituire `NULL`.
Già noto / deciso: niente trovato.
Proposta: verificare il nucleo dei saldi; se il `NULL` è possibile, il ramo diventa `v_saldo_effettivo = 0` e il caso nullo si logga.

**FO-8 — Il modello ammette doppioni nell'elenco «da decidere» e atti incoerenti fra stato e figlia.** *Verificato* (viewdef, vincoli, indici). **Classe C.**
Fatto: (a) il ramo `NON_PIU_CAPIENTE` della vista non filtra il tipo né `fattura_figlia_id IS NULL`, i rami «senza atto» guardano solo il tipo `F_F_ADD_ACC`: una sorgente con un atto `DISPONIBILE` di un altro tipo compare in due rami. (b) La CTE `tipo` non ha `LIMIT`, e `tipi_fondi_fattura.codice_interno` è nullable e senza vincolo di unicità (unico è solo `codice`): due tipi attivi con lo stesso codice interno raddoppiano le righe. (c) Sulla sorgente nessun `CHECK` lega `stato` e `fattura_figlia_id`: `ASSEGNATO` senza figlia e `DISPONIBILE` con figlia sono scrivibili, e l'app ha `INSERT/UPDATE` sotto la sola RLS.
Perché: la pagina della vista dice «i quattro rami sono disgiunti per costruzione». Un atto `ASSEGNATO` senza figlia non lo vede nessuno: non l'applicazione, non il sync, non il reset.
Già noto / deciso: niente trovato. (Fatto datato 2027-01-02: nessuna riga in questi stati.)
Proposta: unicità su `codice_interno` (come negli altri vocabolari), `CHECK` stato/figlia, filtro del tipo nel ramo dell'atto.

**FO-9 — Il «sanity check» dei cinque parametri non solleva: se non combaciano con la figlia la funzione restituisce zero.** *Verificato* (corpo). **Classe C.**
Fatto: i cinque confronti `g.… = p_…` stanno nella `WHERE`. Figlia inesistente, invisibile o con scope diverso: nessuna riga, `RETURN 0`.
Perché: il COMMENT dice «qui si verifica che sia così». Zero è anche la risposta di «nessun fondo disponibile»: chi chiama con i parametri sbagliati non lo sa. I due chiamanti di oggi passano le colonne della figlia stessa, quindi il controllo è tautologico (lo dice la pagina della sorella per lotto).
Già noto / deciso: la pagina di `fn_applica_fondi_lotto` («toglierli è un'altra modifica»).
Proposta: togliere i cinque parametri (basta `p_fattura_figlia_id`) oppure sollevare. È una rottura di firma verso il backend: va nel brief come richiesta.

Scartati (classe D): `fn_get_totale_fondi_fattura` è `VOLATILE` e legge soltanto; `E_TIPO_FONDO_NOT_FOUND` riceve il codice ma il messaggio non ha segnaposto («Tipo fondo non trovato.»); `E_PARAMETRO_INVALIDO` è un debito dichiarato nei corpi stessi.

#### DOC-FALSA

**FO-10 — `manual/fn_applica_cancellazione_fondo_fattura.md` nega la chiave esterna che il corpo usa.** *Verificato.* **Classe C.**
Pagina: «Il legame verso `vendite.fatture_fondi_fattura` non è una chiave esterna: quella tabella non ha l'id dell'atto. La riga si ritrova dalla terna (figlia, sorgente, tipo)». Corpo: `DELETE FROM vendite.fatture_fondi_fattura ff WHERE ff.fondo_source_id = p_source_id`; nel catalogo `fk_fatture_fondi_fattura_fondo_source` e `uq_fatture_fondi_fattura_fondo_source`. La pagina non dice nemmeno che la primitiva non ricalcola la figlia (lo dice il COMMENT).

**FO-11 — `manual/fatture_atti.md` e il COMMENT della tabella dicono che non c'è RLS.** *Verificato* (`pg_policies`, `relrowsecurity`). **Classe C.**
Pagina: «Questa tabella non ha regole di visibilità proprie: il filtro è sulla fattura». COMMENT: «Nessuna policy RLS: il cancello è la TESTATA». Catalogo: RLS accesa, policy `rls_fatture_atti_ef_whitelist` (ALL, operatore) e `rls_fatture_atti_ba_ownership` (SELECT, cliente). Il COMMENT nomina anche `trg_fatture_atti_a10_guard_congelamento_ins_upd_dlt`: il trigger montato si chiama `…_a03_…`.

**FO-12 — `manual/fn_reset_fondi_fattura.md` (e il COMMENT) sbagliano chiamante e contesto.** *Verificato* (`prosrc`). **Classe C.**
Pagina: «La chiama solo `vendite.fn_cleanup_fatture_by_ids`» e «la figlia è la fattura che la pulizia del lotto sta cancellando». Fatto: la chiama `vendite.fn_svuota_fatture_by_ids`, con tre regole; con RECUPERO e CORREZIONE la testata resta e gli importi tornano vuoti. Pagina: «il diario dice perché»: vedi FO-5. Nel corpo resta un commento superato («l'unico chiamante … imposta la GUC … che spegne la sola quarta condizione»): dal 2026-11-25 nessuna GUC la spegne, lo dice il COMMENT stesso.

**FO-13 — `manual/fatture_atti.md` descrive al presente uno scrittore che non esiste.** *Verificato* (nessuna funzione in `pg_proc` nomina `fattura_atto_id`; nel backend la tabella compare solo in un commento di `types.py`). **Classe C.**
Pagina: «il backend, mentre costruisce le righe, … scrive una riga qui per ognuno» e «ogni riga di fattura che nasce da un contratto punta al proprio blocco». Nessuno scrive né la tabella né `fatture_righe.fattura_atto_id`. «La predisposizione [dello storico] c'è, spenta»: la colonna `storicizza` è stata tolta dalle madri (`20261129-14`), da rileggere.

**FO-14 — `manual/vw_fondi_fattura_da_decidere.md`: «la stessa sorgente può comparire una sola volta, perché i quattro rami sono disgiunti per costruzione».** *Verificato* (viewdef). **Classe C.** Vedi FO-8.

#### DOC-STANTIA

* **FO-15 — `fn_applica_fondi_fattura.md`.** Classe C. «È l'unica funzione del fondo che muove denaro»: scrive `fatture_fondi_fattura` anche `pagamenti.fn_conferma_sistemazione` (riporto). Il titolo dice «i due presidi», il COMMENT ne conta tre. «Nove elementi» va riletto dopo FO-2. Non dice il filtro `attivo`.
* **FO-16 — `fn_cancella_fondo_fattura.md`.** Classe C. Ferma al 25-11-2026. Manca: la lettura e il blocco della figlia prima dell'atto, il riallineo di totali e rate con `fn_riallinea_figlia_fondo`, il rifiuto `E_SCADENZE_RATE_IMPEGNATE`. COMMENT e guida dei pagamenti lo dicono già.
* **FO-17 — `fn_sync_contabili_fondo_fattura.md`.** Classe C. «porta il fondo ad `ANNULLATO`»: il corpo lo fa cadere intero (cancella riga contabile e riga applicata) e non tocca il fondo di un riporto né quello di una figlia congelata. Manca `pagamenti.fn_prendi_lucchetti_fatture`. «Toglierlo prima che i pagamenti abbiano un processo di rimborso»: le sistemazioni esistono.
* **FO-18 — `fatture_fondi_fattura.md`.** Classe C. Revisione del 10-02-2026: mancano `fondo_source_id` e la sua unicità, chi scrive e chi toglie, la RLS. Il COMMENT della tabella è più aggiornato della pagina.
* **FO-19 — `fatture_fondi_fattura_source.md`.** Classe C. Nomina `trg_..._a10_lock_atto_upd`: il trigger è `…_a03_lock_columns_upd`. «L'applicazione avviene solo per record `DISPONIBILE`»: il riporto nasce `ASSEGNATO`. «Si toglie quando `pagamenti` avrà il processo rimborsi»: c'è. «Il reset lo segnala nel diario»: FO-5.
* **FO-20 — `tipi_fondi_fattura.md`.** Classe C. Revisione del 10-02-2026: non dice che `F_F_ADD_ACC` è cablato in tre lettori, che `codice_interno` è bloccato dopo la nascita, che il tipo serve anche agli atti.
* **FO-21 — `trgfn_fondi_source_guard_transizione.md`.** Classe C. In «Regole principali»: «Montato `BEFORE UPDATE OF stato`»; il trigger è `BEFORE INSERT OR UPDATE OF stato` (lo dice la testa della stessa pagina). Due volte `lock_atto_upd`, nome che non esiste.
* **FO-22 — `fn_popola_fatture_rettifiche.md`.** Classe C. Dice «task di pipeline»: la chiama anche `vendite.fn_chiudi_correzione_fattura`. Il resto regge, compreso il ramo dello storno di canone.
* **FO-23 — `trgfn_fondi_source_guard_importo.md` e il suo COMMENT.** Classe C, sospetto. «Il posting non esiste ancora», «la slice 2 del cantiere incassi oggi non esiste»: il brief del posting e la revisione pagamenti sono chiusi. Da rileggere con chi conosce lo stato degli incassi.

#### DOC-MANCANTE

Concetti di dominio, vogliono una pagina: nessuno.

Dettagli interni, basta il COMMENT (**FO-24**):

* `fn_riallinea_figlia_fondo` — primitiva riservata al proprietario, chiamata da tre verbi. Il COMMENT è completo e vero. Le guide la collegano alla scheda auto-generata: basta.
* `trgfn_fondi_source_guard_motivo` — guard della tabella; la regola sta nella pagina della sorgente. COMMENT giusto. Nota: i due guard fratelli hanno una pagina; se si vuole simmetria è una riga nella pagina della tabella, non una pagina nuova.

#### MORTO

**FO-25.** Classe C.

* `fatture_atti`: **senza consumatore**. Tabella, FK composita dalla riga, guard e policy costruiti il 2026-08-31 (`brief-db-fatture-atti-riferimenti-contratto`); nessuno scrittore nel DB né nel backend, nessun lettore. Non è un ritiro: è una domanda (D-FO-4).
* Transizione `ASSEGNATO → DISPONIBILE` della matrice: ammessa, nessuno scrittore. Già noto: la pagina del guard la chiama «candidato dichiarato alla rimozione».
* Rami di `fn_reset_fondi_fattura` per `RIGA_REGISTRATA`, `CONTABILE_CHIUSA`, `FIGLIA_CONGELATA`, `SISTEMAZIONE_ATTIVA`: non lasciano effetti che sopravvivono (FO-5).
* Nessuna funzione dell'area è morta: tutte hanno un chiamante nel DB o nel backend. `fn_check_fondo_cancellabile` nel backend e nel frontend compare solo nei commenti: i chiamanti veri sono quattro funzioni del DB.

#### DUPLICATO / BB

* **FO-26 — La ricerca del tipo di fondo per codice interno («attivo, il primo per id») è in cinque posti.** Classe C. `fn_applica_fondi_lotto`, `fn_genera_fondi_fattura_lotto`, `pagamenti.fn_conferma_sistemazione`, la CTE della vista (senza `LIMIT`), e in Python `pipeline_repository.applica_fondi_fattura`. Il commento nel corpo della madre per lotto fissa la soglia: «Se diventano tre, si estrae». Candidato: una funzione `STABLE` che rende l'id o solleva `E_TIPO_FONDO_NOT_FOUND`. La metà Python è una richiesta al backend.
* **FO-27 — La corrispondenza «stesso segno e valore assoluto non superiore» è scritta tre volte.** Classe C. `script.fn_check_importo_in_capienza(importo, residuo)` è già il building block; `fn_fondo_fattura_proponibile` (passo 4) e `trgfn_fondi_source_guard_importo` riscrivono la stessa formula contro `totale_a_pagare`. Le pagine lo dichiarano («è la stessa regola … qui risposta, lì rifiuto»): la reazione è diversa, il predicato è uno. Candidato: i due chiamano il building block.
* **FO-28 — La chiave sorgente/figlia è una copia della chiave di generazione, ed è rimasta indietro** (FO-2). Classe A per l'effetto. Candidato: un predicato unico «stessa chiave di fattura» fra due testate.
* Voluti, non proposti: il pre-filtro `DEFINITIVA + minimo` nella vista (dichiarato nel COMMENT e nella pagina); le due madri per lotto, una per chiave e una per fattura; il verbo `fn_cancella_fondo_fattura` separato dalla primitiva; le due reazioni opposte sullo stesso criterio (reset e gesto).

#### COMMENT

* **FO-29 — Falsi o indietro.** Classe C. `fatture_atti`: niente RLS, nome di trigger sbagliato, «storicizza spento di default» (FO-11). `fn_reset_fondi_fattura`: «l'unico chiamante, `fn_cleanup_fatture_by_ids`» (FO-12). `fn_applica_cancellazione_fondo_fattura`: «il reset del lotto la chiama su una fattura che sta per cancellare», vero solo con la regola PULIZIA. `fn_genera_fondi_fattura_source`: «la madre DB per lotto richiede il backend, ed è scritta come richiesta nel brief»: la madre esiste. `fn_applica_fondi_fattura`: «nove elementi … nella forma di `fn_get_or_create_fattura_header`» (FO-2). `trgfn_fondi_source_guard_importo`: «il posting non esiste ancora» (FO-23).
* **FO-30 — Con marche (brief, changeSet, date, `rev`).** Classe C. `fn_applica_fondi_lotto`, `fn_genera_fondi_fattura_lotto`, `fn_genera_fondi_fattura_source`, `fn_popola_fatture_rettifiche`, `trgfn_fondi_source_guard_importo`, `trgfn_fondi_source_guard_transizione`, `fatture_atti`. Quelli delle due madri per lotto e della generazione raccontano la storia («il backend passa da venti righe di SQL…», «dal 2026-08-15 sera») invece del comportamento. `fn_popola_fatture_rettifiche` non dice il ramo dello storno di canone, che il corpo ha.
* **FO-31 — Poveri.** Classe C. `fatture_fondi_fattura_source`: «Sorgente fondi fattura da fatture precedenti.» Non dice l'atto, i quattro stati, le due origini, il riporto. `fn_get_totale_fondi_fattura`, `tipi_fondi_fattura`, `fatture_rettifiche`: brevi ma veri.
* Giusti e senza marche: `fn_cancella_fondo_fattura`, `fn_check_fondo_cancellabile`, `fn_fondo_fattura_proponibile`, `fn_riallinea_figlia_fondo`, `fn_saldo_sorgente_fondo`, `fn_sync_contabili_fondo_fattura`, `trgfn_fondi_source_guard_motivo`, `fatture_fondi_fattura`, la vista.

### FO 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `gestione-dei-pagamenti.md`, §«Il fondo fattura visto dagli incassi» e §«Sistemazioni» | **coerente**. Dice il fondo che cade intero, le due eccezioni, il riallineo dopo gesto e annullo, la primitiva riservata. È più avanti delle pagine manuali (FO-16, FO-17). |
| `fatturazione.md`, §«Rollback di step», riquadro sul ripristino dei fondi | **guida indietro**. «Restano fuori quattro casi, tutti segnalati nel diario della fattura … e nessuno bloccante: il reset riesce comunque, quindi il log va letto»: il punto 3 dello stesso elenco cancella il log e le fatture, e un fondo saltato lascia la chiave esterna a fermare la cancellazione (FO-4, FO-5). «I due messaggi … quello del secondo avvisa "già postato"»: dal 21-08-2026 il testo è «la distinta contabile è chiusa». |
| `fatturazione.md`, §fondi di minimo e §porte del reset («Il criterio dei fondi non ha porte») | **coerente**. |
| `architettura-permessi-e-autorizzazioni.md`, «Vedi anche» e §sul sync senza guard | **coerente** per i tre oggetti che nomina. Non parla di generazione e applicazione, eseguibili dall'app senza un permesso (D-FO-5). |
| `legami-della-fattura.md`, tabella «chi disfa» e §«Due limiti di lettura» | **coerente** col codice: dichiara che il fondo contabilizzato è una condizione di recupero e correzione e che altrove tiene la chiave esterna. È la stessa materia di FO-4. |

### FO 4. Domande per Tid

* **D-FO-1 — Il fondo si applica a una figlia congelata?** Oggi la soglia `congela_fiscale` vale per togliere il fondo (G-3 del brief fondo) e non per metterlo; il backend lo evita a mano. La regola va nel database? E con quale eccezione per la fattura in correzione, che è numerata e riceve fondi di proposito?
* **D-FO-2 — `natura_doc_id` e `serie` fanno parte della chiave del fondo?** D-4 (2026-08-15) diceva «la stessa chiave della generazione», che allora aveva nove elementi e oggi undici. Una nota di credito di minimo che porta il credito sulla fattura successiva sembra voluta; due serie diverse no.
* **D-FO-3 — Il tipo di fondo è uno solo?** Se sì, il parametro delle due madri per lotto e il tipo `RAI` del seed non hanno un uso. Se no, sync, reset ed elenco devono smettere di leggere `F_F_ADD_ACC`.
* **D-FO-4 — `fatture_atti` resta in attesa dello scrittore, o va dichiarata non iniziata nella pagina?** Il database è pronto dal 2026-08-31; la metà backend non c'è.
* **D-FO-5 — Generazione e applicazione dei fondi senza permesso.** `fn_genera_fondi_fattura_*` e `fn_applica_fondi_*` sono `INVOKER` eseguibili dall'app, senza `fn_guard_azione`; l'app ha anche `INSERT/UPDATE/DELETE` sulle due tabelle sotto la sola RLS, quindi un atto `DISPONIBILE` si cancella senza `governa_fondo_fattura` e senza il criterio. Il giro `porte-aperte` ha chiuso cancellazione e reset: il resto è una scelta (passi di pipeline dentro il permesso del lotto) o un residuo da scrivere nel registro?
* **D-FO-6 — Il diario del reset.** Gli avvisi `W_FONDO_…` devono sopravvivere (e allora dove), o il reset può tacere perché i criteri d'ingresso parlano prima? Nel secondo caso la pulizia ha bisogno dello stesso motivo che hanno recupero e correzione (FO-4).


## Rapporto NU — numerazione, registri, recupero dei numeri e correzioni (schema `vendite`)

* Area: registri di numerazione e contatori, provisioning dei registri, assegnazione e composizione del numero, pavimenti di data, recupero dei numeri di fattura, correzione di una fattura numerata con le sue porte, guard del numero fiscale e della data.
* Oggetti: 58 (37 funzioni, 13 trigger function, 7 tabelle, 1 vista).
* Data: 2027-01-02. Sola lettura. Fonti: `NU-corpi.sql` letto per intero (4930 righe); catalogo di dbdev con `q.sh` (colonne, vincoli, indici unici, trigger montati, `config.messaggi_errore`, `config.codici_errore`, `vendite.famiglie_documento`); brief chiusi `brief-db-contatori-non-arretrano.md` e `brief-db-be-residui-fattura-numerata.md`; `registro-residui-aperti.md`.
* Guide principali: `numerazione-documenti-e-codici.md` (§2.2, §6.2, §6.3, §6.7, §8-bis), `fatturazione.md` («Recuperare i numeri», «Correggere una fattura numerata», «Non si numera un documento incoerente»), `emittenti-fiscali.md`.
* Le 37 pagine manuali dell'area sono lette **per intero** contro il corpo vivo (le ultime 28 in un secondo giro, 2027-01-02).
* Tutti i 37 codici d'errore sollevati dai corpi dell'area sono in `config.messaggi_errore` (verificato). `W_FATTURA_CLIENTE_DA_RISOLVERE` non è un messaggio: è un avviso letto da `fatture_log.meta`, ed è in `config.codici_errore`.

### NU 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_apri_correzione_fattura | **manca** | — | ok | vivo (BE) | verbo di dominio: vuole la pagina (NU-20); copie del preambolo e dei blocchi (NU-23, NU-24) |
| fn_assegna_numero_documento | forma: C2-scopo-rev C3 data | stantia | ok | vivo | la pagina non conosce `anno_nel_numero` e dà ancora `<sigla>-<anno>-` come corpo della commessa (NU-16); COMMENT falso sul corpo (NU-26) |
| fn_assign_numero_fattura | forma: C2-scopo-rev C3 C6 data | **falsa** | **difetto** | vivo | settima condizione su `totale_a_pagare` (NU-10); `E_VALORE_MANCANTE` per la fattura che non si trova (NU-4) |
| fn_blocca_sequenza_progressivo | **manca** | — | ok | vivo | dettaglio interno, COMMENT giusto (NU-21) |
| fn_calcola_data_documento | forma: C3 C6 data | stantia | ok | vivo | la pagina cita `date_trunc`, il corpo usa il building block del calendario (NU-38); COMMENT con marche (NU-27) |
| fn_chiave_lucchetto_coppia_registro | ok | ok | ok | vivo | — |
| fn_chiudi_correzione_fattura | **manca** | — | ok | vivo (BE) | verbo di dominio: vuole la pagina (NU-20); preambolo copiato (NU-23) |
| fn_codice_registro_provisionato | **manca** | — | ok | vivo | dettaglio interno; COMMENT che si contraddice da solo (NU-26) |
| fn_componi_numero_documento | forma: C2-scopo-rev C3 C6 data | ok | ok | vivo | COMMENT con marche (NU-27) |
| fn_correzione_riprendi_attivita | **manca** | — | ok | vivo (BE) | verbo di dominio: vuole la pagina (NU-20); preambolo copiato (NU-23) |
| fn_fattura_precede | **manca** | — | ok | vivo | regola di dominio («che cosa vuol dire successiva»): vuole una pagina breve (NU-20) |
| fn_get_anno_registro | forma: C2-scopo-rev C3 data | stantia | **difetto** | vivo | `VOLATILE` plpgsql per un calcolo puro (NU-7); la pagina conta quattro chiamanti, sono cinque (NU-17); COMMENT fuorviante (NU-26) |
| fn_get_documento_progressivo | ok | ok | ok | vivo | — |
| fn_get_limite_emissione_default | forma: C3 C6 | **falsa** | ok | vivo | il valore vuoto non entra nella frase (NU-31); COMMENT con marche (NU-27) e con una cascata che non è quella viva (NU-26) |
| fn_get_next_progressivo | forma: C2-scopo-rev C3 data | stantia | **difetto** | vivo | il secchio che esiste già non si risemina (NU-1); la pagina non ha `p_famiglia_documento` né il codice gemello (NU-12); COMMENT falso sull'«unico chiamante» (NU-26); serie `NULL` = vuota, deciso (NU-8) |
| fn_get_pavimento_data_documento | forma: C3 C6 data | **falsa** | ok | vivo | la nascita del documento non passa di qui (NU-30); «il limite c'è sempre» non vale fuori dalla fattura (NU-18); COMMENT falso (NU-26) |
| fn_get_pavimento_emissione | forma: C3 C6 data | stantia | ok | vivo | la cascata dei parametri nominata non è quella viva (NU-38); COMMENT con marche (NU-27) |
| fn_get_pavimento_sequenza | forma: C3 C6 data | stantia | ok | vivo | «un registro numera in ordine di data» vale solo per chi presidia la data (NU-37); copia della risoluzione della serie (NU-22) |
| fn_get_registro_documento | forma: C2-scopo-rev C3 C5-firma data | ok | ok | vivo | coppia lettore/involucro voluta |
| fn_get_registro_id | forma: C2-scopo-rev C3 data | **falsa** | ok | vivo | la «Regola applicata» ha quattro livelli, il corpo ne ha due; la tabella dei parametri non ha la natura (NU-13) |
| fn_get_tipo_doc_fiscale_id | ok | ok | **difetto** | vivo (1 chiamante) | `E_CODICE` dice «codice non trovato» anche quando la sorgente c'è e non ha il tipo (NU-5) |
| fn_lookup_registro_documento | forma: C2-scopo-rev C3 C5-firma data | ok | ok | vivo | filtra `attivo`, il gemello delle fatture no (D-NU-4) |
| fn_lookup_registro_id | forma: C3 C5-firma C6 data | **falsa** | ok | vivo | la pagina descrive quattro livelli, il corpo ne ha due (NU-9) |
| fn_numera_fattura_opz_emessa | forma: C2-scopo-rev C3 C6 data | **falsa** | **difetto** | vivo (BE) | lo stato EMESSA non lo imposta mai: il ramo è morto (NU-29, NU-19); `E_PARAMETRO_INVALIDO` col nome della variabile nella frase (NU-6) |
| fn_numero_documento_fattura | forma: data | stantia | ok | vivo | «Chi la usa» nomina una vista sola (NU-36) |
| fn_porta_correzione_fattura_aperta | **manca** | — | ok | vivo (clausola `WHEN` di un trigger) | dettaglio interno (NU-21); il fascicolo la dà senza chiamanti, ma la legge `trg_soggetti_titoli_iva_movimenti_a03_append_only_dlt`; gemella dell'altra porta (NU-25) |
| fn_porta_recupero_numeri_aperta | **manca** | — | ok | vivo | dettaglio interno (NU-21); COMMENT nomina una funzione che non esiste (NU-26) |
| fn_provision_registri | forma: C3 C5-firma data | **falsa** | **difetto** | vivo | il ramo delle famiglie non filtra gli emittenti spenti (NU-2); pagina e COMMENT col codice vecchio (NU-11, NU-26); «non è concessa all'applicazione» è falso (NU-32) |
| fn_provision_registri_emittente | forma: C2-scopo-rev C3 C5-firma data | stantia | ok | vivo | lo Scopo dice ancora «non fiscale» (NU-34); COMMENT indietro (NU-26) |
| fn_provision_registri_famiglia | forma: C3 C5-firma data | stantia | ok (eredita NU-2) | vivo | «nessun trigger la chiama»: due trigger la chiamano (NU-35); COMMENT falso (NU-26) |
| fn_recupera_numeri_fatture | forma: C5-firma | ok | ok | vivo (BE) | blocchi in comune con la correzione (NU-24) |
| fn_recupero_fatture_contatore | ok | ok | ok | vivo | — |
| fn_recupero_fatture_insieme | ok | ok | ok | vivo | — |
| fn_recupero_fatture_punti_di_partenza | ok | ok | ok | vivo (BE) | — |
| fn_registro_che_copre_coppia | **manca** | — | ok | vivo | dettaglio interno, COMMENT giusto ma con marche (NU-21, NU-27) |
| fn_resolve_registro_documento | forma: C3 C5-firma C6 data | stantia | ok | vivo | pagina, COMMENT e commenti del corpo parlano ancora di quattro livelli e del registro «di nessuno» (NU-13, NU-26) |
| fn_seme_secchio_progressivo | **manca** | — | ok | vivo | concetto di dominio (il «seme»): vuole una pagina breve (NU-20) |
| correzioni_fatture | **manca** | — | ok | vivo | tabella di dominio: vuole la pagina (NU-20) |
| correzioni_fatture_attivita | **manca** | — | ok | vivo | tabella di dominio: vuole la pagina, anche dentro quella della madre (NU-20) |
| recuperi_numeri | forma: C5-firma | ok | ok | vivo | — |
| recuperi_numeri_fatture | forma: C5-firma | ok | ok | vivo | — |
| registri_fatturazione | forma: C2-scopo-rev C3 C6 | **falsa** | **difetto** | vivo | codici delle famiglie, slot unico e serie da spostare a mano non sono più veri (NU-39); mancano `anno_nel_numero` e il guard della coppia (NU-15); `reset_policy` si cambia avanti e indietro senza presidio (NU-1) |
| registri_fatturazione_progressivi | forma: C2-scopo-rev C3 C6 data | stantia | ok | vivo | «un contatore va solo avanti» senza la porta del recupero; «nasce con `last_numero = 0`» (NU-14); COMMENT indietro (NU-26) |
| tipi_doc_fiscale_registri | forma: C2-scopo-rev C3 data | ok | ok | vivo | COMMENT falso: «fallback a quattro livelli su utility ed emittente» (NU-26) |
| trgfn_coppie_fattura_provision_registri | **manca** | — | ok | vivo (2 trigger) | dettaglio interno (NU-21); COMMENT con marche (NU-27) |
| trgfn_emittenti_fiscali_provision_registri | **manca** | — | ok | vivo (1 trigger) | dettaglio interno (NU-21); COMMENT indietro: «famiglie non fiscali» (NU-26) |
| trgfn_fatture_guard_data_numerata | forma: C3 data | ok | ok | vivo | COMMENT con marche (NU-27) |
| trgfn_fatture_guard_numero_fiscale | **manca** | — | ok | vivo | regola fiscale con una porta: vuole la pagina (NU-20) |
| trgfn_fatture_guard_registro_emittente | forma: C2-scopo-rev C3 C5-firma data | ok | ok | vivo | COMMENT stantio: la colonna è `NOT NULL` da agosto (NU-26) |
| trgfn_fatture_numerata_non_annulabile | forma: data vedi-anche | ok | **difetto** | vivo | l'id della fattura nel posto del numero (NU-3); nessun COMMENT (NU-28); serve ancora? (D-NU-5) |
| trgfn_fatture_sdi_guard_fattura_numerata | ok | ok | ok | vivo | — |
| trgfn_registri_fatturazione_guard_coppia_unica | **manca** | — | ok | vivo | dettaglio interno: la regola va nella pagina di `tipi_doc_fiscale_registri` (NU-21) |
| trgfn_registri_fatturazione_guard_forma_numero | **manca** | — | ok | vivo | dettaglio interno: la regola è di `script.fn_check_registro_forma_modificabile` (NU-21) |
| trgfn_registri_fatturazione_guard_serie_ammessa | **manca** | — | ok | vivo | dettaglio interno; nessun pgTAP la nomina (NU-21); COMMENT con marche (NU-27) |
| trgfn_registri_fatturazione_progressivi_guard_non_arretra | **manca** | — | ok | vivo | dettaglio interno, ma la pagina della tabella deve dire le due porte (NU-14, NU-21) |
| trgfn_registri_fatturazione_set_anno_nel_numero | **manca** | — | ok | vivo | dettaglio interno (guida §8-ter); nessun pgTAP la nomina (NU-21); COMMENT con marche (NU-27) |
| trgfn_tipi_doc_fiscale_registri_guard_coppia_unica | **manca** | — | ok | vivo | dettaglio interno, come il gemello (NU-21) |
| vw_recuperi_numeri | forma: C5-firma | **falsa** | ok | vivo (BE, FE, lista) | `fatture_liberate` conta solo le fatture che avevano un numero (NU-33) |

### NU 2. Scoperte

#### CODICE

**NU-1 — Un registro che torna alla politica di prima riprende un secchio vecchio, e ridà numeri già consegnati.** *Verificato per lettura* (catena intera: motore, seme, guard, vincoli, grant, pgTAP; il giro non è stato eseguito). **Classe A.**
Fatto: il seme lo chiede solo chi **crea** il secchio. In `fn_get_next_progressivo`: `IF v_last IS NULL THEN v_seme := vendite.fn_seme_secchio_progressivo(p_registro_id, v_anno, v_serie); INSERT …`, poi `v_next := v_last + 1`. La chiave del secchio è quella della politica di adesso: `0` sotto `NESSUNA`, l'anno solare sotto `ANNUALE`. Se la politica torna indietro, la chiave è di un secchio che **esiste già**: `v_last` non è `NULL`, il seme non si legge, e il numero riparte da dove quel secchio era rimasto.
Chi potrebbe fermarlo, e non lo fa: il `CHECK` su `reset_policy` ammette i due valori; nessuno dei trigger di `registri_fatturazione` ha `reset_policy` nella sua clausola o la giudica; il guard dei contatori legge il seme in `INSERT` e sotto la porta del recupero, mentre un `UPDATE` che sale passa (`v_campo IS NULL → RETURN NEW`); il pavimento è di date, non di numeri.
I due casi:
* `ANNUALE → NESSUNA → ANNUALE` **nello stesso anno**: secchio dell'anno a 2, il continuo nasce a 2 e consegna 3 e 4, al ritorno il secchio dell'anno consegna di nuovo 3. L'unicità di fatture, DDT, ordini e resi (`registro_id, anno, serie, numero`, senza serie per i resi) e quella sul codice per le commesse lo rifiutano; il rollback riporta giù il contatore e il numeratore resta piantato (classe B).
* `NESSUNA → ANNUALE → NESSUNA` **col ritorno in un anno dopo**: il continuo è fermo a 100, il secchio dell'anno è nato da 100 ed è arrivato a 150, al ritorno il continuo consegna 101. L'anno del documento è diverso, l'unicità passa: due documenti con la stessa stringa dove il numero non porta l'anno, senza errore (classe A).
Chi può arrivarci: la schermata no, `reset_policy` si sceglie solo alla nascita (`_CAMPI_UPDATE` non la contiene). Ci arriva un `UPDATE` scritto a mano, che il modello ammette e che la decisione qui sotto dichiara legittimo; `zeroerp_app` ha il diritto di `UPDATE` sulla colonna.
Già noto / deciso: il ritorno non è scritto da nessuna parte. Il **primo** cambio sì: `brief-db-registri-numerazione-chiave-del-contatore.md` §11.7, decisione di Tid del 2026-09-08, «si ripara il MECCANISMO, non si vieta il cambio». Il pgTAP `test-secchio-nuovo-seme-v1` fa `ANNUALE → NESSUNA → ANNUALE` (casi 1-3), ma il ritorno cade nel 2127, un anno che non ha ancora un secchio: il seme si applica e il test è verde. Il caso del secchio ritrovato non lo costruisce nessuno.
Proposta, nel verso già deciso: il motore rialza anche il secchio ritrovato, `v_last := GREATEST(v_last, seme)`. L'azzeramento annuale regge, perché il seme di un secchio d'anno guarda solo il continuo. Prova che serve: lo stesso pgTAP con il ritorno nel 2126 (atteso 5, oggi per lettura 3) e il giro inverso a cavallo d'anno.

**NU-2 — Creare una famiglia di documento fallisce se esiste un emittente spento.** *Verificato per lettura* (corpi di `fn_provision_registri`, `fn_crea_famiglia_documento`, `dbops.trgfn_child_requires_active_parent`, `dbops.fn_trigger_padre_stato`, `dbops.fn_padre_trovato`; l'effetto non è stato eseguito). **Classe B.**
Fatto: in `fn_provision_registri` il ramo (a), le famiglie a registro unico, legge `FROM anagrafiche.emittenti_fiscali ef CROSS JOIN vendite.famiglie_documento fd` con il solo `fd.attivo IS TRUE`: manca `ef.attivo IS TRUE`. Il ramo (b), la fattura, ce l'ha dentro `fn_coppie_fattura_scoperte`. Il registro nasce `attivo = TRUE`.
Il trigger fa ciò che il nome dice: `trg_registri_fatturazione_a10_emittenti_fiscali_require_2df33b` è acceso, differito, montato su `AFTER INSERT OR UPDATE OF attivo, emittente_soggetto_ruolo_id`. Esce se la figlia è spenta; altrimenti legge `emittenti_fiscali.attivo` fuori dalla row security e, se non è vero, solleva `E_ATTIVO_PADRE_NON_ATTIVO`.
Perché: un emittente può nascere spento (`attivo` non ha vincoli oltre al `NOT NULL`, il backend lo accetta fra i campi, e il trigger del provisioning prevede il caso: `IF NEW.attivo IS NOT TRUE THEN RETURN NULL`). Con uno solo di loro, `fn_crea_famiglia_documento` → `fn_provision_registri_famiglia` gli inserisce un registro acceso, e al commit cade **tutta** la creazione della famiglia, anche per gli emittenti accesi. La frase è «La riga a cui si collega non è attiva: non vi si può collegare una riga attiva», a chi stava creando una famiglia. Cade allo stesso modo la chiamata senza filtri, che la pagina chiama «riallinea tutto». Nessun dato sbagliato resta scritto.
Già noto / deciso: niente trovato. Nessuno dei pgTAP che nominano il provisioning o la creazione di una famiglia costruisce un emittente spento.
Proposta: `ef.attivo IS TRUE` nel ramo (a). Alla riaccensione ci pensa già il trigger dell'emittente. Prova: un pgTAP che crea una famiglia con un emittente spento, con `SET CONSTRAINTS ALL IMMEDIATE` dopo la chiamata (il trigger è differito: senza, il test in `ROLLBACK` resta verde).

**NU-3 — `trgfn_fatture_numerata_non_annulabile` mette l'id della fattura dove il messaggio dice il numero.** *Verificato* (corpo vivo e `config.messaggi_errore`). **Classe B.**
Fatto: `PERFORM script.fn_log_and_raise_error('database', TG_NAME, 'E_FATTURA_NON_ANNULLABILE', …, NULL::uuid, OLD.id::text)`. Il messaggio è «Fattura %s gia' numerata: l'annullamento non e' ammesso.».
Perché: l'operatore legge un id al posto del numero che sta sul documento. I due fratelli passano `OLD.numero::text` e lo scrivono nel commento («Nel messaggio il NUMERO, non l'id»). Nel contesto manca il `bersaglio`, che i fratelli portano. In più: variabili nude (`boolean`, `bigint`) dove le colonne esistono, lo stato confrontato col letterale `'ANNULLATA'`, nessun COMMENT (NU-28).
Già noto / deciso: niente trovato.
Proposta: passare `v_numero::text`, aggiungere il bersaglio, allineare la forma ai due fratelli. Prima, rispondere a D-NU-5.

**NU-4 — `fn_assign_numero_fattura` risponde «Indicare un valore per fattura_id N» quando la fattura non c'è o non si vede.** *Verificato* (corpo vivo e messaggio). **Classe B.**
Fatto: dopo la `SELECT … FROM vendite.fatture f JOIN vendite.registri_fatturazione r … FOR UPDATE OF f`, `IF v_registro_id IS NULL THEN … 'E_VALORE_MANCANTE' … concat('fattura_id ', p_fattura_id)`. Il messaggio è «Indicare un valore per %s. Dato obbligatorio.».
Perché: `fatture.registro_id` è obbligatorio, quindi `v_registro_id` è `NULL` solo quando la riga non esiste o la RLS la nasconde. La frase dice un'altra cosa. Ci si arriva solo chiamando la funzione direttamente: `fn_numera_fattura_opz_emessa` ha già risposto `E_FATTURA_NON_TROVATA` un passo prima.
Già noto / deciso: niente trovato.
Proposta: `E_FATTURA_NON_TROVATA`, come la madre.

**NU-5 — `fn_get_tipo_doc_fiscale_id` dice «codice non trovato nella tabella» anche quando la sorgente c'è.** *Verificato* (corpo vivo e messaggio). **Classe B.**
Fatto: `SELECT s.tipo_doc_fiscale_id INTO v_tipo_doc_id FROM config.sorgenti s WHERE s.id = p_sorgente_tipo_id; IF v_tipo_doc_id IS NULL THEN … 'E_CODICE' …, p_sorgente_tipo_id::text, 'config.sorgenti'`. Il messaggio è «Il codice %s non è stato trovato nella tabella %s».
Perché: due casi in uno. La sorgente che non esiste, e la sorgente che esiste ma non dichiara un tipo di documento fiscale. Nel secondo la frase manda a cercare una riga che c'è. Il primo guard usa ancora `E_PARAMETRO_INVALIDO` con `p_sorgente_tipo_id obbligatorio` nella frase.
Già noto / deciso: niente trovato.
Proposta: distinguere i due casi (`FOUND`), e per il secondo una frase che dica che cosa manca alla sorgente.

**NU-6 — `fn_numera_fattura_opz_emessa` solleva ancora `E_PARAMETRO_INVALIDO` col nome della variabile nella frase.** *Verificato* (corpo vivo). **Classe C.**
Fatto: `… 'E_PARAMETRO_INVALIDO', …, 'p_fattura_id obbligatorio e > 0'` e `'p_codice_interno_emessa obbligatorio se p_set_emessa=true'`.
Perché: la gemella `fn_assign_numero_fattura` è passata a `E_VENDITE_CHIAMATA_NON_VALIDA` il 2026-08-26 proprio per questo motivo, scritto nel suo corpo: «un nome di variabile PL/pgSQL nella frase che legge una persona». La madre è rimasta indietro.
Già noto / deciso: la decisione del 2026-08-26 (Tid) è sulla gemella; qui non è stata portata.
Proposta: stesso codice tecnico della gemella.

**NU-7 — `fn_get_anno_registro` è `VOLATILE` in plpgsql per un calcolo puro, e l'area ha variabili nude dove la colonna esiste.** *Verificato* (testata del corpo vivo). **Classe C.**
Fatto: `LANGUAGE plpgsql`, volatilità `v`, corpo `EXTRACT(YEAR FROM p_data)::smallint`, con `RETURN NULL` su data nulla. Variabili nude: `v_anno smallint` qui; `v_serie TEXT` in `fn_get_next_progressivo`; `v_attese bigint[]`, `v_id bigint`, `v_fuori integer` in `fn_recupera_numeri_fatture` (il secondo è un id); le tre di `trgfn_fatture_numerata_non_annulabile`.
Perché: le linee guida chiedono `%TYPE` dove la colonna c'è. Una funzione pura dichiarata `VOLATILE` non si inlinea e non si pota. Il `NULL` su data nulla non è un buco: il motore rifiuta la data nulla e `fatture.data` è obbligatoria.
Già noto / deciso: la guida §8-bis dice che la funzione «non è stata toccata» per non toccare i chiamanti: vale per la firma, non per la volatilità.
Proposta: `LANGUAGE sql IMMUTABLE` a firma invariata, e i `%TYPE` quando un giro riapre le funzioni.

**NU-8 — Nel motore una serie `NULL` vale la serie vuota, non la serie predefinita del registro.** *Verificato* (corpo: `v_serie TEXT := COALESCE(p_serie, '')`). **Classe D: scartata.**
Motivo: è dichiarato nella pagina manuale («`p_serie` arriva già risolta. Qui `NULL` vale la serie vuota») e i due chiamanti di dominio la risolvono prima. Resta un fatto da sapere: il parametro ha `DEFAULT NULL`, e l'aiuto di test `dbops.fn_pgtap_fattura_inviata` numera con la serie `''` fisse e `anno = EXTRACT(YEAR …)`, cioè su un secchio diverso da quello che userebbe `fn_assign_numero_fattura` su un registro con serie predefinita. È fuori area (schema `dbops`): lo segnalo a chi censisce gli aiuti di test. Vedi NU-22.

**NU-29 — In `fn_numera_fattura_opz_emessa` il ramo che mette lo stato EMESSA non scatta mai.** *Verificato* (corpo vivo e catalogo). **Classe C.**
Fatto: `IF v_stato_emessa_id IS NOT NULL AND EXISTS (SELECT 1 FROM vendite.fatture f WHERE f.id = p_fattura_id AND f.stato_doc_fiscale_id IS NULL)`. La colonna `vendite.fatture.stato_doc_fiscale_id` è `NOT NULL`, con vincolo convalidato: la condizione è sempre falsa.
Perché: `p_set_emessa` (vero se non si passa) e `p_codice_interno_emessa` non hanno effetto, e la funzione non lo dice. Un codice di stato inesistente passa in silenzio per la stessa strada. Nello step del lotto non si vede: il backend porta la fattura in EMESSA prima di numerare. Resta da guardare l'altro chiamante, `numera_fattura_backstop` (il lavoratore della stampa): se ci arriva una fattura in bozza, esce numerata e ancora in bozza (*sospetto*, la strada del backend non è stata seguita).
Già noto / deciso: `brief-modello-documento-vendita.md` ha deciso sia il `NOT NULL` (P-2, 2026-10-24) sia il verbo che scrive lo stato, «solo su una fattura ancora senza stato, come prima». Che le due cose insieme spengano il ramo non l'ho trovato scritto.
Proposta: togliere il ramo e i due parametri (è un cambio di firma: `DROP` e `CREATE`), oppure, se la numerazione deve davvero portare la bozza in EMESSA, cambiare la condizione. Decide Tid (D-NU-7).

#### DOC-FALSA

**NU-9 — La pagina di `fn_lookup_registro_id` descrive una gerarchia a quattro livelli che il corpo non ha.** *Verificato*. **Classe C.**
Fatto: la pagina, «La regola di ricerca»: «una gerarchia di specificità a quattro livelli: 1 utility e emittente; 2 la sola utility; 3 il solo emittente; 4 né l'una né l'altro». Il corpo: `AND (r.utility_id IS NULL OR r.utility_id = p_utility_id) AND r.emittente_soggetto_ruolo_id = p_emittente_soggetto_ruolo_id`, con un `ORDER BY` a due casi. L'emittente è un `=` puro dal C1-5 (2026-08-30): non è un raffinamento «opzionale», come dice lo Scopo, perché senza non si trova niente.
Perché: il livello 2 della pagina («la sola utility») darebbe il registro di un'altra azienda. Il corpo non lo fa, e il COMMENT della funzione lo dice bene.
Proposta: riscrivere il paragrafo su due livelli (la mia utility, poi quella per tutte), emittente sempre esatto.

**NU-10 — La pagina di `fn_assign_numero_fattura` dice che la settima condizione guarda il totale a pagare.** *Verificato* (corpo vivo di `vendite.fn_fattura_incoerenze`). **Classe C.**
Fatto: la pagina, «rev 2026-08-18»: `natura = NOTA_CREDITO ⟺ totale_a_pagare ≤ 0`. Il corpo: `IF v_tot_doc IS NOT NULL AND v_natura_cod = 'NOTA_CREDITO' AND v_tot_doc > 0`, col commento «Si guarda totale_doc e non totale_a_pagare: il secondo somma i fondi».
Perché: è la differenza che il COMMENT della funzione spiega («un credito riportato più grande della fattura lo porta sotto zero, e il documento resta una fattura»). La pagina non dice nemmeno che le condizioni stanno in `vendite.fn_fattura_incoerenze`, né che la lettura del cliente sta dentro la fila della sequenza.
Proposta: correggere la condizione, nominare la sede delle otto condizioni e il lock preso prima di leggere le fatture da risolvere.

**NU-11 — La pagina di `fn_provision_registri` dà il codice vecchio del registro.** *Verificato* (`SELECT vendite.fn_codice_registro_provisionato('FATTURA', 123)` → `FATTURA-123`; `codice` è `varchar(80)`). **Classe C.**
Fatto: la pagina: «le prime tre lettere della famiglia + l'id dell'emittente … dentro i 16 caratteri della colonna» e «codice `FAT-<emittente>`». Il corpo dal 2026-10-20: `p_famiglia_documento || '-' || p_emittente_soggetto_ruolo_id::text`.
Nello stesso paragrafo: la sigla «è `varchar(32)` contro i 16 del codice» (la colonna è di 80), e lo Scopo dice «famiglia non fiscale».
Perché: chi cerca il registro standard delle fatture per codice cerca `FAT-…` e non lo trova. Lo stesso errore è nei due COMMENT (NU-26).
Proposta: `<codice della famiglia>-<id dell'emittente>`, senza il limite dei 16 caratteri.

**NU-30 — La pagina di `fn_get_pavimento_data_documento` dice che la nascita del documento passa di lì.** *Verificato* (chiamanti nei corpi vivi: solo `fn_get_next_progressivo` e `fn_get_pavimento_lotto`). **Classe C.**
Fatto: la pagina: «Il pavimento effettivo serve in tre posti: la nascita del documento — `fn_calcola_data_documento`…» e «Si condivide la funzione, non una copia della sua logica». `fn_calcola_data_documento` chiama le due primitive per conto suo e le compone in un altro modo: sotto il limite di emissione riparte da oggi, sotto la sequenza usa `GREATEST`.
Perché: la composizione diversa è voluta (la spiega la pagina di `fn_calcola_data_documento`). È falso che la sede sia unica, e chi aggiunge una regola qui crede di averla data anche alla nascita. I due perimetri del 2026-08-31 per esempio lì non ci sono: non si nota perché la chiamano solo la creazione della fattura e la data prevista della dashboard, che di fatture parla. Lo stesso errore è nel COMMENT (NU-26).
Proposta: due consumatori (targa e cancello), e una riga sul perché la nascita compone da sé.

**NU-31 — La pagina di `fn_get_limite_emissione_default` dice che l'errore nomina anche il valore vuoto.** *Verificato*. **Classe C.**
Fatto: la pagina: «la frase, che nel secondo e terzo caso nomina anche il valore». Nel corpo il parametro assente e quello vuoto stanno nello stesso ramo, che passa alla frase il solo `p_code`. Il valore lo nomina solo il caso non numerico.
Proposta: «nel terzo caso».

**NU-32 — La pagina di `fn_provision_registri` dice che l'applicazione non la può chiamare.** *Verificato* (`has_function_privilege('zeroerp_app', …, 'EXECUTE')` è vero, e il diritto è scritto per nome nei grant della funzione). **Classe C.**
Fatto: la pagina: «Non è concessa all'applicazione: si passa dagli involucri».
Perché: è una primitiva `SECURITY DEFINER` senza controllo del perimetro. Chi legge la pagina la crede chiusa. Il danno possibile è piccolo: crea solo registri mancanti.
Proposta: o si corregge la frase, o si toglie il diritto come per i nuclei del recupero (il provisioning dai trigger passa dagli involucri, che sono `DEFINER`).

**NU-33 — La pagina di `vw_recuperi_numeri` dice che `fatture_liberate` conta le fatture tornate in bozza.** *Verificato* (corpo della vista e del verbo). **Classe C.**
Fatto: la pagina: «quante fatture e quanti lotti sono tornati in bozza». La vista conta `vendite.recuperi_numeri_fatture`, dove il verbo scrive solo le fatture con `f.numero IS NOT NULL`. Le fatture dello stesso lotto rimaste senza numero tornano in bozza anche loro, e non sono contate.
Proposta: «quante fatture hanno perso il numero».

**NU-39 — La pagina di `registri_fatturazione` afferma cose superate.** *Verificato* (catalogo e indici). **Classe C.**
* «`famiglia_documento` dice `FATTURA`, `DDT`, `ORDINE`, `COMMESSA`, `RESO`», e il titolo dice cinque famiglie. I codici vivi sono `FATTURA`, `DDT_VENDITA`, `ORDINE_VENDITA`, `COMMESSA`, `RESO_VENDITA`, `DISTINTA_INCASSO`.
* «Per la stessa combinazione di famiglia, azienda e utility non se ne ritira uno per crearne un altro». L'indice unico ha `WHERE famiglia_documento <> 'FATTURA'`: le fatture hanno più registri per azienda. Vale solo per le altre famiglie anche «il lettore del registro pretende `attivo IS TRUE`» (D-NU-4).
* Cambiando `serie_default` le righe del contatore «vanno spostate a mano»: la chiave del contatore non si cambia più (`E_CONTATORE_CHIAVE_IMMUTABILE`), e la serie nuova riparte da 1 per scelta.
* `fn_get_next_progressivo` «unica funzione che legge `progressivi.anno`»: lo leggono anche il seme e il recupero.
Proposta: correggere nello stesso giro di NU-15.

#### DOC-STANTIA

**NU-12 — La pagina di `fn_get_next_progressivo` è ferma alla firma a cinque parametri.** *Verificato*. **Classe C.**
Fatto: la tabella dei parametri non ha `p_famiglia_documento` (nella pagina la parola «famiglia» non compare). Manca il codice `E_DOCUMENTO_DATA_ANTERIORE_ULTIMO_NUMERO` delle altre famiglie, e che il secondo bersaglio esiste solo per la fattura. Lo Scopo dice «con lock della riga progressivi per evitare doppioni»: non nomina il cancello delle date, che è metà della funzione. La pagina non dice che il motore non guarda `attivo` (lo chiedeva `brief-db-contatori-non-arretrano.md` §3.4: è finito nella pagina della tabella, non qui).
Proposta: riscrivere Scopo e parametri; le sezioni «rev» per sostituzione.

**NU-13 — Le pagine di `fn_get_registro_id` (falsa) e `fn_resolve_registro_documento` (stantia) parlano ancora del fallback a quattro livelli.** *Verificato*. **Classe C.**
Fatto: `fn_get_registro_id.md`, «Regola applicata»: «2. tipo_doc + utility … 4. tipo_doc (generico)», due passi che il corpo non ha; l'emittente è dato per «opzionale», ma senza emittente non si trova nessun registro; la tabella dei parametri non ha `p_natura_doc_id`. Più sotto: «Il fallback a quattro livelli (utility+emittente → utility → emittente → nessuno dei due) … resta identico». `fn_resolve_registro_documento.md`: «la gerarchia a quattro livelli ripiegherebbe sul registro "di chiunque"». I livelli sono due (NU-9), e il registro senza emittente non può esistere: la colonna è `NOT NULL` (verificato a catalogo).
Proposta: allineare alle due righe del lookup.

**NU-14 — La pagina di `registri_fatturazione_progressivi` dice che un contatore va solo avanti, senza la porta del recupero.** *Verificato*. **Classe C.**
Fatto: la sezione «Un contatore va solo avanti (rev 2026-12-22)» elenca chi ferma ogni scrittura e nomina la sola porta di manutenzione. Dal giro del recupero il guard ha una seconda porta (`vendite.fn_porta_recupero_numeri_aperta`): su un registro di fatture `last_numero` e `ultima_data` scendono, mai sotto il seme. Nella sezione «rev 2026-08-25» resta «`fn_get_next_progressivo` la crea con `last_numero = 0`», superata dal seme (la pagina del motore l'ha già corretta).
Perché: la guida §6.7 dice l'eccezione; la pagina della tabella, che è la sede della regola, no.
Proposta: una riga in tabella per la porta del recupero; correggere la frase sulla nascita.

**NU-15 — La pagina di `registri_fatturazione` non conosce ciò che è arrivato da settembre.** *Verificato* (ricerca nella pagina: zero occorrenze di `anno_nel_numero`; «coppia» compare solo per prefisso+suffisso). **Classe C.**
Fatto: mancano la colonna `anno_nel_numero` con il suo risolutore, il guard «una coppia (tipo documento, natura) su un registro solo» sullo spostamento del registro, e il legame con il recupero (da qui parte il gesto «Recupera numeri»).
Proposta: tre paragrafi brevi, con il rimando alla guida §8-ter.

**NU-16 — La pagina di `fn_assegna_numero_documento` dà ancora `<sigla>-<anno>-` come corpo della commessa.** *Verificato* (chiamata viva in `fn_get_or_create_commessa`: «IL CORPO PORTA SOLO LA SIGLA, dal 2026-09-08»). **Classe C.**
Fatto: il passo 5 dice «legge la forma dal registro: prefisso, suffisso, quante cifre» e non nomina `anno_nel_numero`; il paragrafo sul corpo dice che la commessa passa sigla e anno. Oggi l'anno lo aggiunge questa funzione in coda al corpo, quando il registro lo dichiara.
Proposta: aggiungere il quarto elemento della forma e correggere il corpo della commessa.

**NU-17 — La pagina di `fn_get_anno_registro` conta quattro chiamanti.** *Verificato* (fascicolo: cinque funzioni la nominano). **Classe C.**
Fatto: manca `pagamenti.trgfn_vendite_contabili_guard_anno`. Lo Scopo parte da «per la numerazione dei registri con `reset_policy = ANNUALE`» e poi si corregge due righe sotto.
Proposta: Scopo in una frase («l'anno solare della data del documento»), senza elencare i chiamanti.

**NU-18 — La pagina di `fn_get_pavimento_data_documento` non dice i due perimetri.** *Verificato* (nella pagina non compaiono «famiglia» né «presidia»). **Classe C.**
Fatto: dal 2026-08-31 il limite di emissione vale solo sulla famiglia `FATTURA`, e il pavimento di sequenza solo sulle famiglie con `presidia_data_documento`. Sono le due regole che il COMMENT mette in testa. Ne discende una frase falsa: «Se fossero `NULL` entrambi… Oggi non capita: il limite di emissione c'è sempre». Per ogni famiglia diversa dalla fattura è il caso normale.
Proposta: un paragrafo «Su chi vale».

**NU-19 — La pagina di `fn_numera_fattura_opz_emessa` promette uno stato che la funzione non scrive (falsa).** *Verificato*. **Classe C.**
Fatto: dal 2026-10-27 lo stato EMESSA lo scrive il verbo `vendite.fn_fattura_proietta_stato`, e solo su una fattura ancora senza stato. La pagina dice «Se `p_set_emessa = true`, imposta lo stato documento `EMESSA`»: quel ramo non scatta mai (NU-29). Inoltre «la chiave del contatore porta `mese = 0` fisso» è al presente, e la colonna `mese` non c'è più.
Proposta: si corregge dopo la scelta su NU-29.

**NU-34 — La pagina di `fn_provision_registri_emittente` dice nello Scopo che provvede ai soli documenti non fiscali.** *Verificato*. **Classe C.**
Fatto: «uno per ogni tipo di documento non fiscale: documento di trasporto, ordine, commessa, reso». Dal 2026-10-18 nasce anche il registro standard delle fatture, e fra le famiglie c'è la distinta d'incasso. La pagina lo corregge più sotto con una riga barrata: lo Scopo è rimasto.
Proposta: «un registro per ogni famiglia di documento attiva, fattura compresa», senza elenco.

**NU-35 — La pagina di `fn_provision_registri_famiglia` non conosce i due trigger che la chiamano.** *Verificato* (trigger montati su `config.tipi_doc_fiscale` e `config.nature_doc_fiscale`, corpo di `trgfn_coppie_fattura_provision_registri`). **Classe C.**
Fatto: «Chi la chiama» nomina la sola madre del CRUD, e il testo dice «nessun trigger la chiama a tappeto». Dal 2026-10-18 la chiamano due trigger, con `'FATTURA'`. Per la fattura non vale nemmeno la tabella sullo zero: zero registri creati può voler dire che lo standard c'è già e sono nati solo i collegamenti, che non si contano.
Proposta: aggiungere il secondo chiamante e il caso della fattura.

**NU-36 — La pagina di `fn_numero_documento_fattura` nomina un solo consumatore.** *Verificato* (`pg_depend` e corpi). **Classe C.**
Fatto: «Chi la usa: `vw_documento_lineage_nodi`». Quella vista oggi legge `fn_documento_lineage_nodi`, ed è quest'ultima a chiamarla. La usano anche `vw_fatture_lista`, `vw_fatture_scadenze_lista`, `vw_fattura_righe_lista`, `pagamenti.vw_rate_fuori_capienza` e due funzioni di `shop`.
Proposta: togliere l'elenco, lasciare «ogni lista che mostra il numero di una fattura».

**NU-37 — La pagina di `fn_get_pavimento_sequenza` presenta l'ordine di data come regola di ogni registro.** *Verificato*. **Classe C.**
Fatto: «Un registro numera in ordine di data: non si può emettere il documento n. 15 con una data anteriore al n. 14». Dal 2026-08-31 vale per le famiglie con `presidia_data_documento`; per le altre `fn_get_pavimento_data_documento` non chiama questa funzione. La pagina conta tre posti che risolvono la serie allo stesso modo: sono cinque (NU-22).
Proposta: una frase sul perimetro, e il rimando alla composizione.

**NU-38 — Due pagine citano un dettaglio del corpo che non è più quello.** *Verificato*. **Classe C.**
* `fn_calcola_data_documento`: «`date_trunc('month', ...)` sulla competenza». Il corpo usa `script.fn_fine_mese_di`.
* `fn_get_pavimento_emissione`: la cascata di `script.fn_get_parameter_full` è «utente / gruppo / sessione / emittente». Quella viva è utente, categoria cliente, gruppo, emittente, funzione, default: la sessione non c'è. La pagina di `fn_get_limite_emissione_default` la dice giusta.
Proposta: togliere i due dettagli.

#### DOC-MANCANTE

**NU-20 — Concetti di dominio, vogliono una pagina** (8). **Classe C.**

* `fn_apri_correzione_fattura`, `fn_chiudi_correzione_fattura`, `fn_correzione_riprendi_attivita`: i tre verbi della correzione, chiamati dal backend. Hanno COMMENT lunghi e giusti, che sono già mezza pagina.
* `correzioni_fatture` e `correzioni_fatture_attivita`: la traccia e la riserva. Basta una pagina sulla madre che descriva anche la figlia.
* `fn_fattura_precede`: la regola «successiva» (data, poi numero dentro la stessa serie; «non so» vale no). La leggono la correzione e i fondi.
* `trgfn_fatture_guard_numero_fiscale`: la regola fiscale «un numero non si cancella e non si cambia», con la sola porta del recupero. I due fratelli hanno la pagina.
* `fn_seme_secchio_progressivo`: il «seme», che la guida nomina in tre paragrafi e quattro oggetti leggono.

**NU-21 — Dettagli interni, basta il COMMENT** (13). **Classe C/D.**

* `fn_blocca_sequenza_progressivo`, `fn_codice_registro_provisionato`, `fn_porta_correzione_fattura_aperta`, `fn_porta_recupero_numeri_aperta`, `fn_registro_che_copre_coppia`: aiuti. COMMENT da correggere dove NU-26 lo dice.
* `trgfn_coppie_fattura_provision_registri`, `trgfn_emittenti_fiscali_provision_registri`: solo il «quando»; la regola è in `fn_provision_registri` e nella guida degli emittenti.
* `trgfn_registri_fatturazione_guard_coppia_unica`, `trgfn_tipi_doc_fiscale_registri_guard_coppia_unica`: la regola va detta nella pagina di `tipi_doc_fiscale_registri`, che la nomina già.
* `trgfn_registri_fatturazione_guard_forma_numero`, `trgfn_registri_fatturazione_guard_serie_ammessa`: il predicato è nelle due `script.fn_check_registro_*`, che hanno la pagina.
* `trgfn_registri_fatturazione_progressivi_guard_non_arretra`: la regola sta nella pagina della tabella (da aggiornare, NU-14).
* `trgfn_registri_fatturazione_set_anno_nel_numero`: guida §8-ter. ⚠️ Questo e `guard_serie_ammessa` non sono nominati da nessun pgTAP (fascicolo): il COMMENT del secondo dice «lo stato finale lo verifica il pgTAP», ma il test non cita la funzione.

#### MORTO

Nessuno. `fn_porta_correzione_fattura_aperta` risulta senza chiamanti nel fascicolo perché sta nella clausola `WHEN` di `anagrafiche.trg_soggetti_titoli_iva_movimenti_a03_append_only_dlt` (verificato con `pg_get_triggerdef`). `fn_get_tipo_doc_fiscale_id` ha un chiamante solo, `trgfn_attivita_fatturabili_normalize`.

#### DUPLICATO / BB

**NU-22 — La «serie effettiva» di una fattura è scritta in cinque posti.** *Verificato*. **Classe C** (ma il danno, se divergono, è di classe A: lo dicono i commenti stessi).
Fatto: `COALESCE(f.serie, r.serie_default, '')` sta in `fn_assign_numero_fattura`, `fn_get_pavimento_sequenza`, nel ramo d'errore di `fn_get_next_progressivo`, in `fn_apri_correzione_fattura` (con la variante per la numerata) e in `fn_correzione_riprendi_attivita` (con `NULLIF` in più). La pagina di `fn_assign_numero_fattura` avverte: «dev'essere identica in tutti e tre i posti… Se una delle tre diverge, cerca una riga di contatore che non esiste e risponde "nessun vincolo"». I posti sono diventati cinque.
Già noto / deciso: il rischio è scritto; la sede unica no.
Proposta: un building block puro `vendite.fn_serie_effettiva(p_serie, p_serie_default)` (o sul registro), chiamato dai cinque.

**NU-23 — I tre verbi della correzione hanno lo stesso preambolo, copiato.** *Verificato*. **Classe C.**
Fatto: utente di sessione, quattro `set_config` che spengono le GUC, `fn_guard_azione`, guard del parametro, perimetro con `E_FATTURA_NON_TROVATA`, lucchetto sul lotto, lucchetto sulla fattura, e per due di loro la lettura della correzione aperta con `E_CORREZIONE_NON_APERTA`. Circa cinquanta righe uguali tre volte; il recupero ne ha una quarta variante (tre GUC invece di quattro: non spegne `zeroerp.correzione_fattura`).
Perché: una GUC nuova da spegnere va aggiunta in quattro posti. La differenza fra i tre e il recupero è già un esempio: non ho trovato se è voluta (D-NU-3).
Proposta: un aiuto `vendite.fn_correzione_ingresso(p_fattura_id, p_chiamante)` che ritorna utente, fattura e correzione; e una sede sola per «spegni le porte all'ingresso di un verbo DEFINER».

**NU-24 — Tre blocchi uguali fra recupero e apertura della correzione.** *Verificato*. **Classe C.**
Fatto: (1) l'evento `SUPERATO` sui documenti generati della fattura, stesso `INSERT` con `recupero_id` o `correzione_id` nel dettaglio; (2) la cancellazione dei movimenti di plafond «uno per volta e dal più negativo», stesso ciclo; (3) la cancellazione dei tentativi SDI coi loro eventi, con una differenza voluta (la correzione tiene lo scartato).
Proposta: due aiuti interni (segna superati i PDF di un insieme di fatture; cancella i movimenti di plafond di un insieme di fatture), revocati all'applicazione come i nuclei del recupero.

**NU-25 — Le due porte sono la stessa funzione con una GUC diversa.** *Verificato*. **Classe C.**
Fatto: `fn_porta_correzione_fattura_aperta` e `fn_porta_recupero_numeri_aperta` hanno lo stesso corpo, cambia il nome della GUC. In `script` esiste già `fn_porta_manutenzione_aperta(guc, tabella, operazione, id)`.
Proposta: una porta di verbo parametrica in `script`, oppure dichiarare la coppia come famiglia voluta (una porta per verbo) nella guida.

Famiglie volute, non proposte: le coppie lettore/involucro (`fn_lookup_registro_id` / `fn_get_registro_id`, `fn_lookup_registro_documento` / `fn_get_registro_documento`); i tre guard della fattura numerata (numero, data, annullamento); i due guard gemelli della coppia unica; i due involucri del provisioning.

#### COMMENT

**NU-26 — COMMENT che dicono il falso o sono indietro.** *Verificato* (ognuno contro il corpo o il catalogo). **Classe C.**

* `tipi_doc_fiscale_registri` (tabella): «Risolto da `vendite.fn_get_registro_id`, che applica un fallback a quattro livelli su utility ed emittente». I livelli sono due, solo sull'utility.
* `fn_codice_registro_provisionato`: apre con «prime tre lettere della famiglia… (es. DDT-123, FAT-123)… dentro i 16 caratteri della colonna» e chiude con la revisione che lo smentisce. Vero è solo il fondo.
* `fn_provision_registri`: «nasce UN registro delle fatture STANDARD (codice FAT-<emittente>…)». Il codice è `FATTURA-<id>`.
* `fn_provision_registri_emittente` e `trgfn_emittenti_fiscali_provision_registri`: «i registri delle famiglie non fiscali». Dal 2026-10-18 passa di qui anche il registro standard delle fatture (la guida degli emittenti lo dice giusto).
* `fn_assegna_numero_documento`: «la commessa passa sigla e anno come corpo». Passa la sola sigla dal 2026-09-08.
* `fn_get_pavimento_data_documento`: «La COMMESSA si numera anch'essa all'INSERT ma presidia lo stesso». In `vendite.famiglie_documento` la commessa ha `presidia_data_documento = false`; presidia solo `FATTURA` (seed letto il 2027-01-02).
* `fn_get_next_progressivo`: «l'unico chiamante — `vendite.fn_assign_numero_fattura`». La chiamano anche `fn_assegna_numero_documento` e `dbops.fn_pgtap_fattura_inviata`. Nel corpo: «Registro inesistente… a dirlo sarà la FK del contatore»: prima della FK risponde `fn_get_pavimento_sequenza` con `E_CONFIG_MANCANTE`.
* `trgfn_fatture_guard_registro_emittente`: metà del testo ragiona su una colonna «nullable» e su «un quarto livello di fallback». La colonna è `NOT NULL` dal 2026-08-30; il ramo «registro generico» del corpo è ormai solo il caso «registro non ancora esistente».
* `fn_resolve_registro_documento`: COMMENT e commenti del corpo sulla «gerarchia a quattro livelli» e sul registro «di nessuno».
* `fn_porta_recupero_numeri_aperta`: nomina `anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_append_only`, che non esiste (`to_regprocedure` → `NULL`). Il terzo lettore è la clausola `WHEN` del trigger `trg_soggetti_titoli_iva_movimenti_a03_append_only_dlt`, che monta `script.trgfn_prevent_modification_generic`.
* `registri_fatturazione_progressivi` (tabella): «`last_numero` e `ultima_data` non scendono», senza la porta del recupero.
* `fn_get_pavimento_data_documento`, ancora: «la usano la nascita del documento (`fn_calcola_data_documento`)…». Non la chiama (NU-30).
* `fn_provision_registri_famiglia`: «nessun trigger la chiama a tappeto». La chiamano due trigger (NU-35).
* `fn_get_limite_emissione_default`: la cascata «utente/gruppo/sessione/emittente» non è quella viva (NU-38).
* `fn_numera_fattura_opz_emessa`: «opzionalmente imposta stato EMESSA (solo su una fattura ancora senza stato)». Una fattura senza stato non può esistere (NU-29).
* `fn_get_anno_registro`: «Calcola anno di registro per reset ANNUALE». È l'anno del documento, sotto qualunque politica.

**NU-27 — COMMENT con marche (rev, nome di brief, id di changeSet, data, «decisione di Tid»).** *Verificato* (fascicolo). **Classe C.**
Sono la regola, non l'eccezione, per tutto ciò che è nato prima di dicembre: `fn_calcola_data_documento`, `fn_codice_registro_provisionato`, `fn_componi_numero_documento`, `fn_get_limite_emissione_default`, `fn_get_next_progressivo`, `fn_get_pavimento_data_documento`, `fn_get_pavimento_emissione`, `fn_get_pavimento_sequenza`, `fn_get_registro_documento`, `fn_get_registro_id`, `fn_lookup_registro_documento`, `fn_lookup_registro_id`, `fn_numera_fattura_opz_emessa`, `fn_numero_documento_fattura`, `fn_provision_registri` e i due involucri, `fn_registro_che_copre_coppia`, `fn_resolve_registro_documento`, `trgfn_coppie_fattura_provision_registri`, `trgfn_emittenti_fiscali_provision_registri`, `trgfn_fatture_guard_data_numerata`, `trgfn_fatture_guard_registro_emittente`, `trgfn_registri_fatturazione_guard_serie_ammessa`, `trgfn_registri_fatturazione_set_anno_nel_numero`, e le tabelle `registri_fatturazione` e `tipi_doc_fiscale_registri`. Diversi sono anche diari di cantiere lunghi una pagina (il COMMENT del motore racconta tre revisioni). ⚠️ Ricrearli fa scattare il cancello sulle marche ereditate: conviene riscriverli per intero quando un giro riapre la funzione. I COMMENT del recupero e della correzione (dicembre) sono puliti e fanno da modello.

**NU-28 — `trgfn_fatture_numerata_non_annulabile` non ha COMMENT.** *Verificato*. **Classe C.** Vedi NU-3.

### NU 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `numerazione-documenti-e-codici.md` §2.2, §6.2, §6.3, §6.7 | **coerente**. Il §6.3 («solo per le fatture») regge sul catalogo: in `vendite.famiglie_documento` presidia la data la sola `FATTURA`. Il §6.7 dice l'eccezione del recupero e il residuo dei due registri senza prefisso. |
| `numerazione-documenti-e-codici.md` §8-bis, «E cambiare politica su un registro che ha già numerato» | **contraddetta** (NU-1, per lettura): «ne nasce uno nuovo… quindi la numerazione prosegue e il cambio è un'operazione sicura, nei due versi». È vero finché il secchio nasce. Se la politica torna a quella di prima il secchio c'è già, e il motore non lo porta al seme. La regola della guida è quella giusta: si corregge il codice. |
| `fatturazione.md` «Recuperare i numeri di fatture non inviate» e «Il gesto» | **coerente** con `fn_recupera_numeri_fatture`, la domanda e le porte, punto per punto (sei passi, dichiarazione sulla copia, insieme cambiato, permesso suo). |
| `fatturazione.md` «Correggere una fattura numerata» | **coerente**. L'attività annullata o rifiutata resta fuori: verificato sul `CHECK` di `commesse_attivita` (`ANNULLATA` è uno stato di emissione, `RIFIUTATA` di approvazione) contro il conteggio di `fn_correzione_riprendi_attivita`. La guida elenca meno cambi di testata del corpo (mancano valuta, reseller e serie): è un riassunto, non un errore. |
| `fatturazione.md` «Non si numera un documento incoerente» | **guida indietro**, lieve: «Rifiuta in tre casi» e la tabella ne ha tre, ma il paragrafo dopo dice ancora «gli altri due guardano il documento in sé». Il terzo (`E_FATTURA_CLIENTE_DA_RISOLVERE`) guarda le altre fatture del cliente, non il documento. |
| `emittenti-fiscali.md` (`trgfn_emittenti_fiscali_provision_registri`) | **coerente**: dice «quello standard delle fatture compreso». Indietro sono i due COMMENT (NU-26). |
| `automazione-db.md` (porte di manutenzione, eccezioni di `attivo` per le tracce) | **coerente** nei punti che nominano `maintenance_progressivi`, `recuperi_numeri` e `correzioni_fatture`. |
| `audit-e-tracciabilita.md` | **coerente**: le tre tracce sono descritte come sola aggiunta. |
| `gestione-dei-pagamenti.md` | **coerente**: rimanda a `fn_assegna_numero_documento` per il codice della distinta. |
| Note di dominio | nessuna nomina gli oggetti dell'area. |

### NU 4. Domande per Tid

* **D-NU-1 — Il ritorno alla politica di azzeramento di prima.** La decisione del 2026-09-08 (si ripara il meccanismo, senza vietare il cambio: `brief-db-registri-numerazione-chiave-del-contatore.md` §11.7) vale anche per il ritorno? Se sì, il motore porta al seme anche il secchio che ritrova (NU-1), e la guida §8-bis torna vera senza toccarla.
* **D-NU-2 — La politica di nascita di un registro.** `fn_provision_registri` fa nascere ogni registro `ANNUALE`, per tutte le famiglie. Il COMMENT lo chiama «CONTRATTO». Fatto datato (2027-01-02): i registri di DDT, ordini e resi dei due emittenti più vecchi sono `NESSUNA`, quelli provisionati `ANNUALE`. La politica di nascita è una proprietà della famiglia (un default in `vendite.famiglie_documento`, come prefisso e cifre) o davvero una costante?
* **D-NU-3 — Le GUC spente all'ingresso.** I tre verbi della correzione spengono quattro GUC, il recupero tre: non spegne `zeroerp.correzione_fattura`. Il recupero non apre quella porta, ma gira `DEFINER` e cancella movimenti di plafond dalla sua. È voluto, o è la copia rimasta indietro (NU-23)?
* **D-NU-4 — Il registro spento e la fattura.** `fn_lookup_registro_documento` sceglie solo registri attivi; `fn_lookup_registro_id` non guarda `attivo`, e il COMMENT di `fn_registro_che_copre_coppia` lo dà per noto («il lookup non guarda attivo»). È un'asimmetria voluta (un registro con collegamenti non si spegne) o la fattura deve chiedere il registro acceso come le altre famiglie?
* **D-NU-5 — `trgfn_fatture_numerata_non_annulabile` serve ancora?** È il più vecchio dei tre guard, con un nome sbagliato («annulabile»), scatta a ogni `UPDATE` e confronta un letterale. Dopo il modello del documento di vendita il passaggio di stato lo scrive un verbo solo: se la matrice delle transizioni vieta già l'annullamento di una numerata, questo guard è una seconda sede della stessa regola. Non l'ho verificato: la matrice è fuori dalla mia area.
* **D-NU-6 — La famiglia di un registro che ha numerato.** Su `registri_fatturazione` non c'è un lucchetto su `famiglia_documento` (nessun trigger `lock_columns` nell'elenco; il guard della serie scatta sul cambio di famiglia ma giudica solo la serie). Cambiarla sposta il registro da una risoluzione all'altra e cambia i pavimenti che valgono. Il cambio di `serie_default` è dichiarato voluto («apre una serie nuova»); quello della famiglia non l'ho trovato deciso da nessuna parte.
* **D-NU-7 — Chi porta la fattura in EMESSA.** `fn_numera_fattura_opz_emessa` non lo fa più, da quando lo stato è obbligatorio (NU-29). Il ramo e i due parametri si tolgono, o la numerazione deve tornare a farlo per chi la chiama fuori dal lotto?


## Rapporto LO — Lotto di fatturazione: stato, task run e pipeline (schema `vendite`)

* Area: il lotto (creazione, stato fiscale, stato del job, stato operativo, annullo, riapertura, «dichiara inviato», chiusura giornaliera), le corse dei task, la pipeline e la sua policy, la natura dal segno, la data del documento del lotto, i guard di stato.
* Oggetti: 43 (32 funzioni, 4 trigger function, 4 tabelle, 3 viste).
* Data: 2027-01-02. Sola lettura. Fonti: `LO-corpi.sql` letto per intero (3284 righe); catalogo di dbdev con `q.sh` (colonne, vincoli, indici, GRANT, trigger, policy, `config.messaggi_errore`, matrici, righe di pipeline e policy); le 38 pagine `manual/` dell'area lette per intero; backend e frontend solo per i chiamanti; brief `brief-db-porte-aperte-dalla-sola-guc`, `brief-modello-documento-vendita`, `brief-db-be-correzione-fattura-numerata`, `piano-db-satelliti-fattura`, `correzione-e-generico`; `registro-residui-aperti.md`.
* Guide principali: `guide/fatturazione.md` (§«Funzioni chiave pipeline lotti», §«Rollback di step», §«Gli stati del lotto e delle sue corse», §«Dal lotto»), `guide/modello-documento-di-vendita.md` (righe 255-261, 325-342, 474), `guide/analisi-tracciamento-processi-e-job.md` (§ delle due tabelle runtime), `guide/architettura-permessi-e-autorizzazioni.md` (riga 1414, la porta del reset).

### LO 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_annulla_lotto_da_draft | ok | ok | ok | vivo | Copia del blocco «chiudi le corse attive» (LO-26). Spegne due GUC, la sorella tre: domanda D-LO-3 |
| fn_cambia_stato_lotto | ok | **falsa** | sospetto | vivo | Non spegne la GUC del reset (LO-1). Pagina e COMMENT dicono che la chiama anche il ritorno in bozza: non più (LO-7, LO-29) |
| fn_cancel_lotto_task_run | forma: data vedi-anche | ok (scarna) | ok | vivo | COMMENT falso sui chiamanti (LO-28). Famiglia voluta coi due gemelli |
| fn_check_rollback_step_automatico | **manca** | — | ok | vivo | Regola di dominio letta dal runner: vuole una pagina (LO-20). COMMENT buono |
| fn_close_giornaliero_lotto | forma: C5-link C6 | stantia | **difetto** | **morto** | Nessun servizio chiama il wrapper del repository (LO-23). Lotto non trovato → `E_VALORE_MANCANTE` (LO-3). Pagina: LO-15 |
| fn_complete_lotto_task_run | forma: data vedi-anche | ok (scarna) | ok | vivo | COMMENT con marca `rev` (LO-31) |
| fn_create_fatturazione_lotto | forma: C2-scopo-rev C3 data | stantia | ok | vivo | Seconda regola dell'emittente, raggiunta solo dalla fixture pgTAP (LO-24). La pagina tace emittente ed errori (LO-19) |
| fn_dichiara_lotto_inviato | **manca** | — | ok | senza consumatore | Verbo di dominio, consumatore BE/FE in arrivo: vuole una pagina (LO-20). Nota sulla GUC del reset in LO-1 |
| fn_fail_lotto_task_run | forma: data vedi-anche | ok (scarna) | ok | vivo | COMMENT con marca `rev` (LO-31) |
| fn_genera_scadenze_lotto | forma: C2-scopo-rev C3 data | ok | ok | vivo | `p_batch_size` non cambia niente (LO-27). COMMENT lunghissimo con marche (LO-31) |
| fn_get_data_minima_numerabile_lotto | forma: C3 C6 data | stantia | ok | vivo | Pagina a strati che si contraddicono (LO-17) |
| fn_get_lotto_task_last_run | forma: data vedi-anche | ok | ok | **morto** | Solo un pgTAP la chiama (LO-21) |
| fn_get_or_create_lotto | forma: C2-scopo-rev C3 data | **falsa** | **difetto** | vivo | `E_VALORE_MANCANTE` al posto di lotto non trovato (LO-3); confronti che tacciono sul NULL (LO-4); pagina (LO-10); blocco copiato due volte (LO-25) |
| fn_get_pavimento_lotto | forma: C3 C6 data | ok | ok | vivo | COMMENT con marche (LO-31) |
| fn_get_pipeline_task_policy | forma: data vedi-anche | ok | ok | **morto** | Il backend legge la tabella con una `EXISTS` sua (LO-22) |
| fn_guard_passaggio_lotto | ok | stantia | ok | vivo | «Lo fa `fn_guard_passaggio` dentro `fn_cambia_stato_lotto`»: sul ritorno in bozza non passa più di lì (LO-7) |
| fn_imposta_data_documento_lotto | forma: C3 C6 data | stantia | ok | vivo | Pagina a strati (LO-17). Nessun lucchetto sul lotto e nessun guard di stato: domanda D-LO-4 |
| fn_list_fatturazione_pipeline_steps | forma: C2-scopo-rev C3 C6 data | ok | ok | vivo | COMMENT di una riga (LO-31) |
| fn_list_lotto_task_runs | forma: data vedi-anche | **falsa** | ok | vivo | La pagina descrive la funzione di prima del 2026-08-21 (LO-9). COMMENT che si contraddice (LO-30) |
| fn_lotto_da_emit_batch | forma: C2-scopo-rev C3 C6 data | stantia | ok | vivo | Pagina e COMMENT: «due lettori», sono tre (LO-18) |
| fn_lotto_natura_dal_segno | forma: C2-scopo0 C3 | stantia | ok | vivo | Pagina e COMMENT: «la chiama il backend, una volta per lotto»; la chiama anche `fn_correzione_riprendi_attivita` (LO-18) |
| fn_lotto_proietta_stato_step | forma: C2-scopo0 C3 data | ok | sospetto | vivo | Non spegne la GUC del reset (LO-1) |
| fn_lotto_riapri_in_bozza | forma: C5-firma | ok | ok | vivo | Riservata al proprietario: verificato su `proacl`. Copia del blocco «chiudi le corse attive» (LO-26) |
| fn_porta_reset_lotto_aperta | ok | stantia | ok | vivo | «Sette funzioni», «una sola accende la GUC»: sono otto e due (LO-16). La regola «per l'app è sempre chiusa» ha un varco: LO-1 |
| fn_resolve_fatturazione_pipeline_step | forma: C2-scopo-rev C3 C6 data | ok | ok | vivo | `LIMIT 1` retto dai quattro indici unici parziali: verificato. COMMENT di una riga (LO-31) |
| fn_resolve_lotto_task_execution_mode | forma: C3 data vedi-anche | ok | ok | vivo | Il ramo `E_CONFIG_MANCANTE` non è raggiunto dal backend (nota in LO-22) |
| fn_resolve_lotto_utility_emittente | forma: C2-scopo-rev C3 data vedi-anche | stantia | **difetto** | vivo | Segnaposto sbagliato (LO-2); `p_scope` mai letto (LO-6); pagina (LO-14); doppia regola dell'emittente (LO-24) |
| fn_resolve_stato_esecuzione | forma: C2-scopo-rev C3 data vedi-anche | **falsa** | ok | vivo | La pagina descrive il ramo `esclusa`, tolto il 2026-08-04 (LO-12) |
| fn_ricalcola_riepiloghi_iva_lotto | forma: C2-scopo-rev C3 C6 data | ok | sospetto | vivo | Nessun salto dei congelati, nessun isolamento per fattura (LO-5). `p_batch_size` non cambia niente (LO-27) |
| fn_riporta_lotto_a_draft | ok | **falsa** | ok | vivo | «Lo stato che il verbo scrive dopo, con `fn_cambia_stato_lotto`»: non la chiama (LO-7) |
| fn_set_runtime_task_run_esito | forma: data vedi-anche | **falsa** | ok | vivo | Pagina con `p_scope`, due domini e tre wrapper che non esistono (LO-11). `E_GENERICO` e variabili senza `%TYPE`: LO-8 |
| fn_start_lotto_task_run | forma: data vedi-anche | ok | ok | vivo | COMMENT con marche (LO-31) |
| fatturazione_lotti | forma: C2-scopo-rev C3 | stantia | ok | vivo | La pagina non nomina i tre guard di stato né la porta «solo dal verbo» (LO-13). Colonne scrivibili dall'app senza guard: D-LO-2 |
| fatturazione_lotti_task_runs | forma: data | stantia | ok | vivo | Mancano `correlation_id`, `cleanup_at`, `attivo`, la policy (LO-13) |
| fatturazione_pipeline | forma: C2-scopo-rev C3 C6 data | stantia | ok | vivo | Esempi con stati e task che non esistono (LO-13) |
| fatturazione_pipeline_task_policy | forma: C3 data | ok | ok | vivo | — |
| trgfn_fatturazione_lotti_gen_codice | forma: data vedi-anche | ok | ok | vivo | Generata da `config.sistema_codici` |
| trgfn_fatturazione_lotti_guard_completato | **manca** | — | ok | vivo | Dettaglio interno: basta il COMMENT, ma la pagina della tabella deve nominarlo (LO-20, LO-13). COMMENT con marche (LO-31) |
| trgfn_fatturazione_lotti_guard_stato | forma: C3 C5-link | stantia | **difetto** | vivo | Segnaposto sbagliato nei due rifiuti (LO-2). La porta si apre anche dentro i due verbi di stato (LO-1). Pagina: LO-7 |
| trgfn_fatturazione_lotti_guard_stato_job | forma: C2-scopo0 C3 data | ok | ok | vivo | COMMENT con marche (LO-31) |
| vw_documenti_trattenuti_da_lotto | **manca** | — | ok | vivo | Sede unica di una domanda di dominio: vuole una pagina (LO-20). `security_invoker` presente |
| vw_lotti_congelati_con_gruppi_in_errore | **manca** | — | ok | vivo | Presidio letto da `dbops`: basta il COMMENT (LO-20) |
| vw_lotti_fase | forma: C3 C5-firma data | stantia | ok | vivo | Pagina e COMMENT con l'elenco dei lettori indietro (LO-18) |

### LO 2. Scoperte

#### CODICE

**LO-1 — I due verbi `SECURITY DEFINER` che scrivono lo stato fiscale del lotto non spengono la GUC del reset: con la GUC accesa da chi chiama, il guard di transizione tace.** *Sospetto* (i tre fatti sono letti sui corpi vivi e sul catalogo; l'effetto non è stato eseguito, perché scrive). **Classe A.**
Fatto: `trgfn_fatturazione_lotti_guard_stato` comincia con `IF vendite.fn_porta_reset_lotto_aperta(TG_RELID) THEN RETURN NEW;`. La porta è vera con la GUC `zeroerp.maintenance_reset_lotto_draft` accesa e `current_user` proprietario della tabella. `fn_cambia_stato_lotto` e `fn_lotto_proietta_stato_step` sono `SECURITY DEFINER` (quindi dentro di loro `current_user` è il proprietario), hanno `EXECUTE` a `zeroerp_app` e non contengono nessun `set_config('zeroerp.maintenance_reset_lotto_draft', '', true)`: verificato con `prosrc ~ 'maintenance_reset_lotto_draft'`, che trova `fn_annulla_lotto_da_draft` e `fn_riporta_lotto_a_draft` ma non questi due.
Perché: chi accende la GUC nella propria sessione e poi chiama uno dei due verbi attraversa il guard senza i suoi tre controlli: lo stato che si applica al lotto, la matrice dei passaggi, «un lotto fermo non diventa definitivo». Restano in piedi il controllo «è uno step della pipeline del tipo» (`fn_lotto_proietta_stato_step`), `script.fn_guard_passaggio` (`fn_cambia_stato_lotto`) e il guard differito lotto ↔ fatture. La pagina `fn_porta_reset_lotto_aperta` promette «Per l'applicazione la porta è sempre chiusa», e la guida dei permessi (riga 1414) «Le sole scritture che la porta vede sono quelle della pulizia».
Già noto / deciso: `brief-db-porte-aperte-dalla-sola-guc` fissa la regola «ogni verbo spegne all'ingresso la GUC del reset» (riga 2746) e la applica ai verbi del reset; a riga 2811 nomina `fn_cambia_stato_lotto` solo come esempio di verbo DEFINER. Niente trovato che dica che i due verbi di stato sono stati esclusi apposta. Niente nel registro.
Proposta: le due funzioni spengono la GUC all'ingresso, come le sorelle. Stessa domanda, fuori area, per `fn_dichiara_lotto_inviato` → `fn_dichiara_fatture_inviate` (DEFINER, scrive su tabelle della fattura che hanno la stessa porta): la porta del recupero la spegne, quella del reset no.

**LO-2 — `E_LOTTO_PARAMETRO_NON_COERENTE` riceve nel segnaposto «lotto_id» un valore che non è il lotto.** *Verificato* (messaggio in `config.messaggi_errore`, argomenti letti sui corpi). **Classe B.**
Fatto: il messaggio è «Parametro non coerente con lotto esistente: %s (lotto_id %s)». `trgfn_fatturazione_lotti_guard_stato` passa `('stato non applicabile a lotto', NEW.stato_doc_fiscale_id::text)` nel primo rifiuto e `(concat('transizione ', …), v_tipo_lotto)` nel secondo. `fn_resolve_lotto_utility_emittente` passa `('emittente_soggetto_ruolo_id', 'BA')`.
Perché: l'operatore legge «(lotto_id 8)» dove 8 è l'id dello stato, «(lotto_id MASSIVO)», «(lotto_id BA)». Il guard ha `NEW.id` in mano e non lo passa. Gli altri chiamanti del codice (`fn_get_or_create_lotto`, `fn_lotto_proietta_stato_step`, `trgfn_fatturazione_lotti_guard_stato_job`) passano il lotto.
Già noto / deciso: niente trovato.
Proposta: nel guard il secondo argomento è `NEW.id::text`; nel risolutore, dove un lotto non c'è ancora, un codice suo oppure il secondo segnaposto vuoto.

**LO-3 — Un lotto che non c'è (o che la RLS nasconde) risponde «Indicare un valore per lotto_id 12. Dato obbligatorio.»** *Verificato* (corpi e messaggio). **Classe B.**
Fatto: `fn_get_or_create_lotto` (caso 1: `IF v_competenza IS NULL`) e `fn_close_giornaliero_lotto` (`IF v_tipo_lotto IS NULL`) sollevano `E_VALORE_MANCANTE` con l'argomento `concat('lotto_id ', p_lotto_id)`. Il messaggio del codice è «Indicare un valore per %s. Dato obbligatorio.».
Perché: le due colonne sono `NOT NULL`, quindi il ramo vuol dire solo «riga non letta». Il codice giusto esiste, `E_LOTTO_NON_TROVATO` (classe NON_TROVATO), ed è quello che usano tutti gli altri verbi dell'area. Sono funzioni `SECURITY INVOKER`: il ramo si prende anche sul lotto fuori perimetro.
Già noto / deciso: `correzione-e-generico.md` ha sostituito `E_GENERICO` in queste funzioni; del codice scelto niente trovato.
Proposta: `E_LOTTO_NON_TROVATO` con `FOUND`, nei due punti.

**LO-4 — I confronti di coerenza di `fn_get_or_create_lotto` tacciono quando il lotto ha la dimensione a NULL.** *Sospetto* (letto sul corpo e sul catalogo; non ho seguito che cosa fa il backend del parametro dopo la chiamata). **Classe A.**
Fatto: `IF p_billing_account_id IS NOT NULL AND p_billing_account_id <> v_billing_account_id` e `IF v_resolved_utility_id IS NOT NULL AND v_resolved_utility_id <> v_utility_id`, nei due blocchi (per id e per `lock_batch_id`).
Perché: `fatturazione_lotti.billing_account_id` e `utility_id` sono nullable. Su un lotto senza billing account, chi chiama con un billing account ottiene l'id del lotto e nessun errore: il confronto dà NULL. La pagina promette che la funzione «valida la coerenza di … `billing_account_id`», il COMMENT «validazione coerenza dimensionale completa». Chi ha chiesto un giro su un solo billing account si ritrova sul lotto di tutti.
Già noto / deciso: la revisione del 2026-10-22 (nel COMMENT) ha deciso il caso dell'emittente: si confronta solo ciò che il chiamante ha indicato. Sul billing account niente trovato.
Proposta: `IS DISTINCT FROM` dove il chiamante ha indicato il valore, oppure la regola scritta («un lotto senza billing account accetta qualunque billing account») se è voluta.

**LO-5 — `fn_ricalcola_riepiloghi_iva_lotto` non salta le fatture congelate e non isola il fallimento di una fattura, al contrario della sorella dello stesso step.** *Sospetto*. **Classe B.**
Fatto: il ciclo chiama `fn_ricalcola_riepilogo_iva_fattura` su ogni fattura del lotto, senza filtro e senza sotto-blocco. Quella funzione rifiuta la fattura congelata (`COALESCE(v_congela_fiscale, true)`). `fn_genera_scadenze_lotto`, che gira subito dopo nello step EMESSA, salta le congelate (`skipped_rows`) e cattura l'errore per fattura.
Perché: se il lotto ha una fattura congelata, il task muore su quella e il salto della sorella non viene mai raggiunto.
Già noto / deciso: `piano-db-satelliti-fattura.md`, D-F (riga 791): il wrapper delle scadenze filtra, e lo scenario «non è raggiungibile dal giro automatico». Sul wrapper dell'IVA niente.
Proposta: è una domanda più che un difetto: o i due wrapper dello step trattano le congelate allo stesso modo, o il salto della sorella è codice che non gira.

**LO-6 — `fn_resolve_lotto_utility_emittente` ha un parametro che non legge.** *Verificato* (il corpo non nomina `p_scope`). **Classe C.**
Fatto: `p_scope text DEFAULT 'LOTTO'` è nella firma; `fn_get_or_create_lotto` lo passa due volte (`p_scope => 'LOTTO'`).
Perché: resto del dominio «attività pipeline», droppato il 2026-02-27. Un parametro che nessun ramo legge dice una cosa falsa nella firma (stessa frase del corpo di `fn_resolve_stato_esecuzione` sul suo parametro tolto).
Già noto / deciso: niente trovato.
Proposta: toglierlo (firma nuova, `DROP` della vecchia).

**LO-8 — `fn_set_runtime_task_run_esito`: tre `E_GENERICO` e due variabili senza `%TYPE`.** *Verificato*. **Classe C.**
Fatto: i tre rifiuti (id mancante, stato non valido, corsa non trovata) sollevano `E_GENERICO`; `v_task_stato text` e `v_error_code text` hanno le colonne `task_stato` ed `error_code` a cui ancorarsi.
Già noto / deciso: già noto, dichiarato nel corpo («I tre `E_GENERICO` qui sotto sono debito NOTO e non di questo cantiere», rev 2026-08-24). Non è nel `registro-residui-aperti.md`.
Proposta: la voce nel registro; i codici quando si tocca la funzione.

Scartate, classe D: le funzioni di sola lettura dichiarate `VOLATILE` (`fn_get_lotto_task_last_run`, `fn_get_pipeline_task_policy`, `fn_list_*`, `fn_resolve_*`) mentre `fn_get_pavimento_lotto` è `STABLE` con la stessa forma: nessun effetto su chi le usa. L'`advisory lock` di `fn_riporta_lotto_a_draft` preso dopo il `FOR UPDATE` sul lotto: ridondante, innocuo. L'unicità di `(lotto, stato, task, tentativo)` che non vale con lo stato a NULL: il runner passa sempre lo stato. I passaggi della corsa di un task senza matrice: dichiarato in guida (`fatturazione.md`, «non hanno una matrice … nessun guard rifiuta»).

#### DOC-FALSA

**LO-7 — Quattro pagine dicono che il ritorno in bozza scrive lo stato con `fn_cambia_stato_lotto`.** *Verificato* (`prosrc ~ 'fn_cambia_stato_lotto\('`: la chiamano solo `fn_annulla_lotto_da_draft` e la fixture `dbops.fn_pgtap_porta_a_stato`). **Classe C.**
Fatto: dal 24 dicembre 2026 `fn_riporta_lotto_a_draft` delega a `fn_lotto_riapri_in_bozza`, che scrive con `script.fn_doc_scrivi_stato`. Citazioni: `fn_riporta_lotto_a_draft.md` «Lo stato che il verbo scrive dopo, con `vendite.fn_cambia_stato_lotto`»; `fn_cambia_stato_lotto.md` «Chi la chiama: `fn_riporta_lotto_a_draft` e `fn_annulla_lotto_da_draft`»; `trgfn_fatturazione_lotti_guard_stato.md` «L'annullo e il ritorno in bozza scrivono lo stato … con `vendite.fn_cambia_stato_lotto`»; `fn_guard_passaggio_lotto.md` «Lo fanno `script.fn_guard_passaggio`, dentro `vendite.fn_cambia_stato_lotto`».
Perché: sul ritorno in bozza `script.fn_guard_passaggio` non gira più; la matrice la giudica il solo guard di transizione. La guida del modello (riga 329) è già corretta: «chiamato dall'annullo dopo la sua pulizia».
Proposta: le quattro pagine si allineano alla guida. Il verbo «dei pulsanti del lotto» ha oggi un solo pulsante: lo dica.

**LO-9 — `fn_list_lotto_task_runs.md` descrive la funzione di prima della paginazione.** *Verificato*. **Classe C.**
Fatto: la pagina dice «ordinamento cronologico (`started_at`, `id`)» e conosce tre parametri. Il corpo ha dieci parametri, ordine predefinito discendente, lista chiusa dei nomi ordinabili con errore fuori lista, filtro `p_solo_attivi` acceso di default, `giro_corrente`, `total_count`, `esclusi_count`.
Proposta: riscrivere dal COMMENT, che è completo.

**LO-10 — `fn_get_or_create_lotto.md`: la regola del riuso non è quella del corpo.** *Verificato*. **Classe C.**
Fatto: pagina «blocca il riuso solo se il lotto è in `IN_ESECUZIONE` e `stato_operativo <> APERTO`»; corpo `v_stato_lotto = 'IN_ESECUZIONE' AND v_stato_operativo = 'CHIUSO'`. Il `CHECK` ammette anche `ERRORE`, che la pagina blocca e il corpo no. La pagina dice l'helper «riusato anche dal dominio `attivita_fatturabili`»: lo chiama solo questa funzione.
Proposta: la pagina segue il corpo; vedi D-LO-5 sul valore `ERRORE`.

**LO-11 — `fn_set_runtime_task_run_esito.md` descrive due domini e un parametro che non ci sono più.** *Verificato* (firma viva; `pg_proc` non ha `fn_*_attivita_lotto_task_run`; `to_regclass('vendite.attivita_fatturabili_lotti_task_runs')` è NULL). **Classe C.**
Fatto: pagina «nei domini `LOTTO` e `ATTIVITA_FATTURABILI`», «`p_scope` obbligatorio», sei wrapper di cui tre inesistenti. Il COMMENT racconta il ritiro del 2026-08-04.
Proposta: riscrivere.

**LO-12 — `fn_resolve_stato_esecuzione.md` descrive il ramo `esclusa`.** *Verificato*. **Classe C.**
Fatto: pagina «`esclusa=true` → mantiene lo stato corrente»; la firma ha quattro parametri e nessun `p_esclusa` (tolto il 2026-08-04, dice il COMMENT).
Proposta: togliere la riga e i due flussi nominati (`attivita_fatturabili`).

#### DOC-STANTIA

**LO-13 — Le tre pagine di tabella sono indietro.** **Classe C.**
* `fatturazione_lotti.md`: non nomina i tre guard (`guard_stato`, `guard_stato_job`, `guard_completato`) né la porta «solo dal verbo»; per `stato_operativo` elenca `ERRORE`, che nessuna funzione scrive (`prosrc`, zero risultati) e il backend nemmeno; dice che `data_documento` arriva anche «alla creazione del lotto (BE-1 / FE-1)», ma né `fn_create_fatturazione_lotto` né `fn_get_or_create_lotto` hanno il parametro, e il backend la scrive solo con `fn_imposta_data_documento_lotto` (sospetto: non ho seguito il flusso di creazione nel servizio).
* `fatturazione_lotti_task_runs.md`: mancano `correlation_id`, `cleanup_at` (col suo trigger), il senso di `attivo` e la policy RLS.
* `fatturazione_pipeline.md`: esempi su stati «CALCOLO» e «BOZZA» e su task `validate_attivita`, `generate_righe`, `apply_note`, `unlock_attivita`, con un parametro `fn` di override; nessuno esiste nel vocabolario o nel seed di oggi. Il «Vedi anche» punta a `backend.fn_execute_pipeline_step`.

**LO-14 — `fn_resolve_lotto_utility_emittente.md`.** **Classe C.** Nomina il flusso `attivita_fatturabili_lotti` (tabella inesistente); dice «se `billing_account_id` presente … risolve emittente», ma il corpo chiama `anagrafiche.fn_get_emittente_fiscale_id` sempre, e senza billing account ne esce l'emittente predefinito; non dice i codici errore.

**LO-15 — `fn_close_giornaliero_lotto.md`.** **Classe C.** Il «Vedi anche» porta a `fn_set_fatturazione_lotto_stato`, ritirata; la pagina non dice chi la chiama (nessuno: LO-23).

**LO-16 — `fn_porta_reset_lotto_aperta.md` e il suo COMMENT: «sette funzioni», «una funzione sola accende la GUC».** *Verificato*. **Classe C.** Le funzioni di trigger che leggono la porta sono otto: manca `trgfn_note_fatture_guard_riga_dalla_generazione`. La GUC la accendono due primitive, `fn_cleanup_fatture_by_ids` e `fn_svuota_fatture_by_ids` (tutte e due riservate al proprietario: `proacl`).

**LO-17 — Due pagine a strati che si contraddicono.** **Classe C.** `fn_get_data_minima_numerabile_lotto.md`: le «Note operative» dicono «un `JOIN` sul contatore» e «sorella per lotto di `fn_get_pavimento_sequenza`», la sezione «rev 2026-08-26» in fondo dice che non è più un `max(ultima_data)`. `fn_imposta_data_documento_lotto.md`: «Solleva lo stesso codice del cancello» e, più sotto, i due codici. Vale la sezione in fondo; il resto va riscritto al presente.

**LO-18 — Elenchi di chiamanti indietro, in pagina e nel COMMENT.** *Verificato* (`prosrc`). **Classe C.**
* `fn_lotto_da_emit_batch`: «la leggono due funzioni»; la legge anche `script.fn_check_attivita_riportabile_da_emettere`.
* `fn_lotto_natura_dal_segno`: «la chiama il backend … una volta per lotto»; la chiama anche `vendite.fn_correzione_riprendi_attivita`.
* `vw_lotti_fase`: la pagina parla di «quattro `fn_check_*`» (sono cinque); il COMMENT non elenca `vw_dash_competenza_gruppi`, `vw_lotti_congelati_con_gruppi_in_errore`, `dbops.vw_lotti_fermi_da_guardare`.

**LO-19 — `fn_create_fatturazione_lotto.md` tace metà della funzione.** **Classe C.** Non nomina la risoluzione dell'emittente (tre passi nel corpo) né i sei codici errore che il COMMENT elenca.

#### DOC-MANCANTE

**LO-20.** **Classe C.**

Concetti di dominio, vogliono una pagina:

* `fn_dichiara_lotto_inviato` — verbo dell'operatore; la guida (`fatturazione.md`, «Dal lotto») lo nomina già.
* `fn_check_rollback_step_automatico` — la regola «il rollback può partire da solo?», letta dal runner e citata dalla guida e dalla pagina della pipeline.
* `vw_documenti_trattenuti_da_lotto` — sede unica di «questo documento è trattenuto da un lotto in gioco?», con quattro consumatori dichiarati.

Dettagli interni, basta il COMMENT:

* `trgfn_fatturazione_lotti_guard_completato` — il COMMENT dice la regola; va nominato nella pagina di `fatturazione_lotti` (LO-13) e ripulito dalle marche (LO-31).
* `vw_lotti_congelati_con_gruppi_in_errore` — presidio letto da `dbops.vw_lotti_congelati_con_errori_da_guardare`; il COMMENT è completo.

#### MORTO

**LO-21 — `fn_get_lotto_task_last_run`.** *Verificato*: nessun chiamante nel DB, nel backend, nel frontend, nei seed; resta `test-fatturazione-pipeline-task-runtime.sql`. **Classe C.** La stessa lettura («ultima corsa per lotto, stato, task») sta dentro `fn_resolve_lotto_task_execution_mode`. Proposta: ritiro.

**LO-22 — `fn_get_pipeline_task_policy`.** *Verificato*: solo il pgTAP. Il backend chiede «c'è la policy?» con una `EXISTS` propria sulla tabella (`pipeline_repository.task_policy_exists`) e, se manca, esegue il task senza corsa. **Classe C.** Per lo stesso motivo il ramo `E_CONFIG_MANCANTE` di `fn_resolve_lotto_task_execution_mode` non è raggiunto dal backend. `brief-db-be-fe-business-pronto.md` (riga 337) attribuisce a questa funzione un fermo del lotto che oggi non può dare. Proposta: ritiro, oppure il backend la usa al posto della sua `EXISTS` (richiesta BE).

**LO-23 — `fn_close_giornaliero_lotto` non ha un chiamante vivo.** *Verificato*: `pipeline_repository.close_giornaliero_lotto` esiste, ma nessun servizio lo chiama (`grep` su `backend/`: la sola definizione e un doppio nei test). **Classe C.** La funzione è stata aggiornata tre volte negli ultimi mesi (`20261027-13`, `20261223-83`, `20261226-40`) ed è la seconda regola di chiusura del lotto accanto a `chiude_lotto`: vedi D-LO-1.

#### DUPLICATO / BB

**LO-24 — L'emittente di un lotto nuovo senza billing account ha due regole.** *Verificato*. **Classe C.** `fn_resolve_lotto_utility_emittente` ripiega sull'emittente predefinito (`emittenti_fiscali_billing_account.is_default`, via `anagrafiche.fn_get_emittente_fiscale_id`); `fn_create_fatturazione_lotto` ripiega su «l'unico emittente attivo» e poi rifà il controllo «attivo». Dal percorso di produzione (`fn_get_or_create_lotto`) vince sempre il risolutore, perché passa l'emittente già deciso: il blocco di `fn_create_fatturazione_lotto` lo raggiunge solo `dbops.fn_pgtap_crea_lotto`. Proposta: una regola sola, nel risolutore; la creazione riceve l'emittente e non lo decide.

**LO-25 — Il blocco dei sei confronti di coerenza è scritto due volte in `fn_get_or_create_lotto`.** **Classe C.** Caso 1 e caso 2 sono lo stesso testo, con il solo id del lotto diverso (il commento lo dichiara: «Stessi guard coerenza del caso 1»). LO-4 e LO-10 vanno corretti in due punti. Proposta: risolvere prima il lotto (per id o per `lock_batch_id`), poi un blocco solo.

**LO-26 — «Chiudi ad ANNULLATO tutte le corse attive del lotto» è scritto due volte.** **Classe C.** La stessa CTE `da_annullare` / `annullati` sta in `fn_annulla_lotto_da_draft` e in `fn_lotto_riapri_in_bozza`, con il solo motivo diverso. Il nucleo comune del 24 dicembre ha tolto la copia da `fn_riporta_lotto_a_draft`, non questa. Candidato building block: `fn_lotto_annulla_corse(p_lotto_id, p_motivo)`, che rende il conteggio.

**LO-27 — Il ciclo «a batch» dei due wrapper di lotto non fa niente.** **Classe C.** `fn_genera_scadenze_lotto` e `fn_ricalcola_riepiloghi_iva_lotto` tagliano l'array in fette da `p_batch_size` e le percorrono una fattura alla volta nella stessa transazione: il risultato è identico con qualunque valore. La pagina dell'IVA promette «a batch per ridurre impatti su carichi grandi». Proposta: un solo ciclo, e il parametro via (ricaduta BE: lo passa il task `ricalcola_iva_lotto` dal JSON della pipeline).

Famiglie volute, non proposte: i tre wrapper `fn_complete` / `fn_fail` / `fn_cancel_lotto_task_run` sull'helper comune; le sorelle `fn_annulla_lotto_da_draft` e `fn_riporta_lotto_a_draft`, con lo stesso ingresso (perimetro su lotto e fatture, lucchetto, permesso, motivi).

#### COMMENT

**LO-28 — `fn_cancel_lotto_task_run`: COMMENT falso.** **Classe C.** «Chiamata da `vendite.fn_riporta_lotto_a_draft` (RD-6) per riportare i task_run del lotto riaperto a RUN». La chiamano `fn_annulla_lotto_da_draft` e `fn_lotto_riapri_in_bozza`; e la funzione scrive ANNULLATO, non «RUN».

**LO-29 — `fn_cambia_stato_lotto`: COMMENT falso sui chiamanti.** **Classe C.** «chiamato in fondo dalle madri `fn_riporta_lotto_a_draft` e `fn_annulla_lotto_da_draft`» e «riporta in bozza (EMESSA → DRAFT)»: vedi LO-7.

**LO-30 — `fn_list_lotto_task_runs`: COMMENT che si contraddice.** **Classe C.** Dice che `p_stato_doc_fiscale_id` «è ancorato a `config.stati_doc_fiscale.id`» e, in fondo, che «resta bigint e NON è ancorato». Porta anche una misura («misurato sul 6260: 1 riga su 90») e due marche `rev`.

**LO-31 — COMMENT con marche (`rev`, nome di brief, id di changeSet, data) o di una riga sola.** **Classe C.**
* Con marche: `fn_cancel_lotto_task_run`, `fn_complete_lotto_task_run`, `fn_fail_lotto_task_run`, `fn_genera_scadenze_lotto`, `fn_get_data_minima_numerabile_lotto`, `fn_get_or_create_lotto`, `fn_get_pavimento_lotto`, `fn_imposta_data_documento_lotto`, `fn_lotto_da_emit_batch`, `fn_lotto_natura_dal_segno`, `fn_resolve_lotto_task_execution_mode`, `fn_resolve_stato_esecuzione`, `fn_set_runtime_task_run_esito`, `fn_start_lotto_task_run`, `trgfn_fatturazione_lotti_guard_completato`, `trgfn_fatturazione_lotti_guard_stato_job`.
* Di una riga, senza la regola: `fn_get_lotto_task_last_run`, `fn_get_pipeline_task_policy`, `fn_list_fatturazione_pipeline_steps`, `fn_resolve_fatturazione_pipeline_step`, `fn_resolve_lotto_utility_emittente`, `fn_ricalcola_riepiloghi_iva_lotto`, e le quattro tabelle.
* Indietro: `fn_porta_reset_lotto_aperta` (LO-16), `fn_lotto_da_emit_batch`, `fn_lotto_natura_dal_segno`, `vw_lotti_fase` (LO-18).

### LO 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `guide/fatturazione.md` | **Guida indietro**, in un punto. §«Gli stati del lotto e delle sue corse», «Lo stato operativo»: «`CHIUSO` … e, sul giornaliero, anche all'arrivo in INVIATA». Quel ramo è `fn_close_giornaliero_lotto`, che nessun servizio chiama (LO-23). Il resto è coerente: step e precedenza, rollback automatico, annullo e ritorno in bozza, decisione sull'ultima corsa, «Dichiara inviate» dal lotto. I link a `fn_dichiara_lotto_inviato` e `fn_check_rollback_step_automatico` portano alla scheda auto-generata: la pagina manuale manca (LO-20). |
| `guide/modello-documento-di-vendita.md` | **Coerente.** Righe 325-342: `fn_cambia_stato_lotto` «chiamato dall'annullo», il ritorno in bozza con sede unica `fn_lotto_riapri_in_bozza`. È più avanti delle pagine manuali (LO-7). |
| `guide/analisi-tracciamento-processi-e-job.md` | **Guida indietro.** La tabella delle colonne di `fatturazione_lotti_task_runs` non ha `correlation_id`, `attivo`, `cleanup_at`. La policy è descritta bene. |
| `guide/architettura-permessi-e-autorizzazioni.md` | **Contraddetta**, se LO-1 regge. Riga 1414: «Le sole scritture che la porta vede sono quelle della pulizia». I due verbi di stato, chiamati con la GUC accesa, scrivono attraverso la porta. |
| `guide/audit-e-tracciabilita.md` | Coerente (conservazione dei task run, 750 giorni su `started_at`; la colonna `cleanup_at` e il suo trigger ci sono). |
| `guide/gestione-dei-pagamenti.md` | Coerente (solo un rimando al lotto). |
| `guide/gestione-pratiche.md` | Coerente (riga 1041, una menzione). |
| `guide/integrazione-ai.md` | Coerente (RLS sui lotti: la policy c'è). |
| `guide/pgtap-come-si-scrive-un-test.md` | Coerente (lo stato del lotto si cambia dal verbo, con la fixture). |
| `guide/tipo-di-business-utility.md` | Coerente (rimando alla pipeline). |

### LO 4. Domande per Tid

* **D-LO-1 — La chiusura giornaliera serve ancora?** `fn_close_giornaliero_lotto` chiude il lotto all'arrivo in INVIATA con una regola sua (tipo GIORNALIERO), accanto a `config.stati_doc_fiscale.chiude_lotto`, che la nota di progetto dichiara unico meccanismo di chiusura e che il runner applica con `close_lotto_operativo`. Nessun servizio la chiama. Si ritira con il suo wrapper, o c'è un consumatore da costruire? Decisione esistente: `brief-db-be-correzione-fattura-numerata` §7.10 l'ha trattata come lettore vivo il 2026-12-26.
* **D-LO-2 — Quali colonne del lotto può cambiare l'applicazione con un `UPDATE` diretto?** `zeroerp_app` ha `UPDATE` sulla tabella. Lo stato fiscale passa dalla porta e lo stato del job dalla matrice; `stato_operativo`, `tipo_lotto`, `competenza_mese`, `utility_id`, `tipo_doc_fiscale_id`, `riaperto_il` non hanno un guard (solo i `CHECK` e il perimetro dell'emittente). Il backend scrive `stato_operativo` e `riaperto_il` così. La guida dice che lo stato operativo lo decidono «i verbi che lo chiudono o lo riaprono». I parametri del lotto sono immutabili dopo la nascita?
* **D-LO-3 — L'annullo deve spegnere anche la GUC del recupero dei numeri?** `fn_riporta_lotto_a_draft` spegne tre GUC all'ingresso, con la ragione scritta («l'app non deve poterla portare accesa dentro un verbo del proprietario»); `fn_annulla_lotto_da_draft` ne spegne due.
* **D-LO-4 — La data del documento si può dichiarare su qualunque lotto?** `fn_imposta_data_documento_lotto` non prende il lucchetto sul lotto e non guarda il suo stato: scrive `data_documento` anche su un lotto annullato o chiuso (le fatture congelate non le tocca). È voluto?
* **D-LO-5 — `stato_operativo = 'ERRORE'`.** Il `CHECK` lo ammette, nessuno lo scrive, la pagina lo elenca e la regola del riuso del lotto lo tratta in due modi (LO-10). Si toglie dal `CHECK` o ha un uso previsto?
* **D-LO-6 — I due wrapper dello step EMESSA davanti a una fattura congelata** (LO-5): stessa regola per tutti e due, o il caso è dichiarato impossibile e il salto delle scadenze si toglie? Decisione esistente: D-F di `piano-db-satelliti-fattura.md`.


## Rapporto LF — le fatture dentro il lotto: esiti, gruppi, log, arrotondamenti, stampa, pulizia (schema `vendite`)

* Area: il legame lotto–fatture, i gruppi e i loro esiti, i due log (lotto e fattura) coi trigger di sincronizzazione e il divieto di cancellazione, segnalazioni e riepiloghi, pulizia e svuotamento delle fatture, uscita e sgancio dal lotto, «escludi dal giro», arrotondamento per ambito, coda di stampa, coppie fattura scoperte, viste dei lotti incoerenti e dei gruppi.
* Oggetti: 45 (26 funzioni, 7 trigger function, 7 tabelle, 5 viste). Tutti letti: corpo vivo, COMMENT, pagina `manual/` (dove c'è).
* Data: 2027-01-02. Sola lettura. Fonti: `LF-oggetti.tsv`, `LF-corpi.sql`, `LF-guide.txt`; catalogo di dbdev con `q.sh` (colonne, vincoli, `pg_get_triggerdef`, `pg_proc.prosrc`, `config.codici_errore`, `config.messaggi_errore`, `config.storico_set_storicizza`, `dbops.presidi`, GRANT); pagine `docs/it/dbzero/vendite/manual/`; backend letto solo per i chiamanti; `registro-residui-aperti.md`; brief chiusi `brief-db-be-residui-fattura-numerata`, `brief-db-liste-drawer-lotto`.
* Guide principali: `fatturazione.md`, `Messaggi-di-Errore-e-Generazione-Log.md`, `audit-e-tracciabilita.md`, `documenti-e-stampe.md`, `legami-della-fattura.md`.
* Nota di metodo: per leggere le pagine ho creato e poi cancellato una cartella di appoggio nello scratchpad (`lf_tmp`). Nessun file del repository e nessun dato del database è stato toccato.

### LF 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_accoda_stampe_lotto | ok | **falsa** | sospetto | vivo | la pagina dice «tutte le fatture, senza filtri», il corpo salta quelle in correzione (LF-9); lotto inesistente risponde 0 (LF-8) |
| fn_classe_emittibilita_per_giro | forma: C2-scopo-rev C3 C5-link C6 data | ok | sospetto | vivo | elenco vuoto dei lotti che trattengono diventa `PRONTA` (LF-7); COMMENT con marche (LF-36) |
| fn_cleanup_fatture_by_ids | forma: C3 | stantia | ok | vivo | «i tre chiamanti» non chiamano più: il chiamante è uno (LF-17) |
| fn_cleanup_fatture_conservando | ok | ok | ok | vivo | — |
| fn_contributo_arrotondamento | ok | ok | ok | vivo | — |
| fn_coppie_fattura_scoperte | forma: C2-scopo-rev C3 data | ok | ok | vivo | COMMENT con marche (LF-36) |
| fn_elimina_fattura_da_lotto | ok | ok | ok | vivo | COMMENT falso sullo storico del ponte (LF-33) |
| fn_escludi_documento_da_giro | ok | ok | ok | vivo | — |
| fn_esito_gruppi_giro | forma: C2-scopo-rev C3 C5-firma data | **falsa** | ok | vivo | pagina, COMMENT e commenti del corpo dicono «senza RLS» di tabelle che la RLS ce l'hanno (LF-12) |
| fn_fatture_da_conservare | ok | ok | ok | vivo | — |
| fn_get_arrotondamento_scope | forma: C6 | **falsa** | sospetto | vivo | «parametri obbligatori» ma tre non sono guardati; il motivo scritto nel COMMENT è superato (LF-5, LF-15) |
| fn_get_lotto_segnalazioni_summary | forma: C2-scopo-rev C3 C6 data | stantia | ok | vivo | due «finché il backend non…» già avvenuti (LF-19) |
| fn_get_scope_fatture_lotto | forma: C2-scopo-rev C3 C6 data | stantia | ok | vivo | `valuta_id` non è più nullable: un controllo che non può scattare (LF-22) |
| fn_guard_lotto_fatture_stato_coerente | forma: C1 C2-scopo-rev C3 data | **falsa** | ok | vivo | «colonna nullable, lotto mai verificato»: la colonna è NOT NULL (LF-14) |
| fn_list_lotto_segnalazioni | **manca** | — | **difetto** | vivo | concetto di dominio, vuole la pagina (LF-26); lotto non visibile: frase falsa (LF-4) |
| fn_log_lotto_esito_fatture | forma: C2-scopo-rev C3 data | stantia | **difetto** | vivo | scrive una critica «del giro» che solo il backend sa ritirare (LF-6, LF-21) |
| fn_log_pipeline_fase | forma: C2-scopo-rev C3 C6 | stantia | **difetto** | vivo | la pagina tace la regola sul documento uscito (LF-20); frase falsa sul lotto non visibile (LF-4); COMMENT indietro (LF-33) |
| fn_lotto_sgancia_fatture | ok | ok | ok | vivo | — |
| fn_riporta_fatture_in_bozza | ok | ok | ok | vivo | — |
| fn_segna_esito_gruppo_lotto | forma: C2-scopo-rev C3 C6 data | **falsa** | **difetto** | vivo | promette «non solleva mai», ma non valida `p_stato` (LF-2); pagina ferma al ritorno scalare (LF-13); COMMENT assente (LF-34) |
| fn_set_arrotondamento_scope | forma: C6 | **falsa** | sospetto | vivo | nessun guard, `p_saldo` NULL diventa 0 (LF-5, LF-15) |
| fn_snapshot_fattura_lotto | forma: C2-scopo-rev C3 data | ok | ok | vivo | — |
| fn_svuota_fatture_by_ids | forma: C5-firma | ok | ok | vivo | chiave d'ambito riscritta qui (LF-30) |
| fn_sync_fattura_critical | forma: C2-scopo-rev C3 data | stantia | ok | **morto** | nessun chiamante; la regola vive nei trigger (LF-28) |
| fn_sync_fatture_log_critical_lotto | forma: C2-scopo-rev C3 data | **falsa** | sospetto | vivo | la pagina dice `OK` e `esclusa`, che non esistono (LF-10); lotto in `ERRORE` marca `ERRORE` anche la fattura sana (LF-3) |
| fn_sync_lotto_fatture_stato | forma: C2-scopo-rev C3 C5-link C6 data | stantia | ok | vivo | pagina di gennaio: non dice critiche, correzioni, verbo della fattura (LF-23) |
| fatturazione_lotti_esiti | **manca** | — | ok | vivo | concetto di dominio, vuole la pagina (LF-25) |
| fatturazione_lotti_fatture | forma: C2-scopo-rev C3 | **falsa** | ok | vivo | colonna `esclusa` e valore `OK` inesistenti; COMMENT «con esclusione» (LF-11) |
| fatturazione_lotti_gruppi | forma: C3 data | stantia | ok | vivo | lieve: «Versione 2026-07-27», non nomina gli esiti (LF-24) |
| fatturazione_lotti_log | ok | stantia | ok | vivo | regola del DELETE indietro (LF-18); COMMENT povero (LF-34) |
| fatture_arrotondamenti_scope | forma: C5-link | ok | ok | vivo | «solo da get/set» non è più vero alla lettera (LF-30) |
| fatture_log | forma: C2-scopo-rev C3 data | **falsa** | ok | vivo | `OK` inesistente, regola del DELETE indietro (LF-10, LF-18); COMMENT povero (LF-34) |
| fatture_stampa_coda | ok | ok | ok | vivo | già noto: `documento_id` senza FK (registro, V-7) |
| trgfn_fatturazione_lotti_esiti_uscita | forma: C2-scopo-rev C3 data | **falsa** | **difetto** | vivo | «timbro immutabile»: il trigger non scatta se non si nomina lo stato (LF-1) |
| trgfn_fatture_log_a10_orario_reale | **manca** | — | ok | vivo | dettaglio interno, basta il COMMENT (LF-27); COMMENT con marche (LF-36) |
| trgfn_fatture_log_sync_ad_stmt | forma: data vedi-anche | ok | ok | vivo | famiglia voluta (LF-31) |
| trgfn_fatture_log_sync_ai_stmt | forma: data vedi-anche | ok | ok | vivo | famiglia voluta (LF-31) |
| trgfn_fatture_log_sync_au_stmt | forma: data vedi-anche | ok | ok | vivo | famiglia voluta (LF-31) |
| trgfn_logs_guard_delete | forma: C2-scopo-rev C3 | stantia | ok | vivo | «la GUC la accende solo la pulizia»: la accende anche il nucleo (LF-18) |
| trgfn_lotto_fatture_guard_stato_coerente | forma: C1 C2-scopo-rev C3 data | **falsa** | ok | vivo | «cicla su tutti i lotti, il ponte ammette 1:N»: il ponte è 1:1 per vincolo (LF-14) |
| vw_lotti_fatture_incoerenti | forma: C1 C2-scopo-rev C3 data | stantia | ok | vivo | lieve: parla di `critical` e stato nulli, colonne NOT NULL (LF-14) |
| vw_lotti_gruppi_azioni | forma: C2-scopo0 C3 data | ok | ok | vivo | COMMENT con marche (LF-36) |
| vw_lotti_gruppi_serviti | ok | **falsa** | ok | vivo | «senza RLS» (LF-12); COMMENT nomina la funzione della chiave sbagliata (LF-33) |
| vw_lotti_segnalazioni_summary | forma: C2-scopo-rev C3 C6 | ok | ok | vivo | COMMENT con marche (LF-36) |
| vw_segnalazioni_con_documento_ignoto | forma: C2-scopo-rev C3 C6 data | stantia | **difetto** | senza consumatore | presidio che nessuno legge (LF-29); «nessuno valorizza ancora la chiave» superato (LF-19) |

### LF 2. Scoperte

#### CODICE

**LF-1 — Il timbro d'uscita di un documento si può scrivere a mano.** *Verificato* (`pg_get_triggerdef`). **Classe A.**
Fatto: il trigger è `BEFORE INSERT OR UPDATE OF stato_esecuzione ON vendite.fatturazione_lotti_esiti`. Un `UPDATE` che tocca solo `uscita_quando`, `uscita_da` o `uscita_motivo` non nomina lo stato: la funzione non gira e i valori passano. Vale anche su una riga non esclusa, dove il ramo `ELSE` che azzera il timbro non viene raggiunto.
Perché: la pagina dice «il timbro è immutabile: chi passasse con una data propria non la vedrebbe attecchire»; il COMMENT dice «le DERIVA questa funzione, mai il chiamante». `zeroerp_app` ha `UPDATE` sulla tabella. I due CHECK non guardano il timbro (`uscita_parlante` chiede solo il motivo sugli esclusi). Oggi nessuna funzione lo fa: l'unico scrittore noto nomina sempre lo stato.
Già noto / deciso: niente trovato (brief-db-uscita-documento-dal-giro descrive il timbro, non questo caso).
Proposta: montare il trigger anche su `UPDATE OF uscita_quando, uscita_da, uscita_motivo` (il corpo regge già: ripristina `OLD` sugli esclusi, azzera sugli altri). Un pgTAP col controesempio.

**LF-2 — `fn_segna_esito_gruppo_lotto` promette di non sollevare mai, ma non valida lo stato.** *Verificato* (corpo e vincoli; l'effetto non è stato eseguito). **Classe B.**
Fatto: `p_stato` è controllato solo contro NULL, poi va dritto nell'`INSERT … ON CONFLICT`. Un valore fuori da `chk_fatturazione_lotti_esiti_stato` (cinque valori) solleva la violazione grezza; `'ESCLUSO'` solleva `chk_fatturazione_lotti_esiti_uscita_parlante`. Un lotto che non esiste passa il guard d'ingresso e cade sul trigger `a09_padri_esistenti` o sulla FK; un lotto fuori perimetro cade sulla policy (la funzione è `INVOKER`).
Perché: corpo («⛔ Nessun RAISE: la chiama un gestore d'eccezione») e pagina («Non solleva mai») promettono il contrario. Un errore qui copre quello vero e ferma il rilancio: è il danno che il corpo stesso descrive per il caso `ESCLUSO`.
Già noto / deciso: brief-db-il-marcatore-scrive-su-un-documento-uscito ha chiuso il solo caso del documento uscito. Niente sugli altri.
Proposta: whitelist di `p_stato` (`PENDING`, `RUNNING`, `COMPLETED`, `ERRORE`) con `WARNING` e tre zeri, come gli altri rifiuti; lotto letto prima, con lo stesso trattamento.

**LF-3 — Con il lotto in `ERRORE` la sincronizzazione marca `ERRORE` anche la fattura senza critiche.** *Sospetto* (ramo dell'helper verificato con `SELECT vendite.fn_resolve_stato_esecuzione('ERRORE', false, false, 'COMPLETED')` → `ERRORE`; la scrittura sul ponte non è stata eseguita). **Classe B.**
Fatto: `fn_sync_fatture_log_critical_lotto` passa `p_stato_source => l.stato_lotto` e lavora sui lotti con `stato_lotto = 'IN_ESECUZIONE' OR stato_operativo = 'APERTO'`. Un lotto col job in `ERRORE` e ancora `APERTO` entra; l'helper lascia passare `ERRORE` com'è. Ogni `INSERT`, `UPDATE` o `DELETE` su `fatture_log` di una sua fattura (un avviso, il ritiro di una critica, la retention) scrive `stato_esecuzione = 'ERRORE'` sul ponte anche se la fattura non ha critiche vive.
Perché: il corpo dichiara «has_critical=true → ERRORE; lotto IN_ESECUZIONE → RUNNING; altri casi attivi → COMPLETED». La vista del verdetto conta le righe di ponte in `ERRORE`: il lotto legge «FATTURE_IN_ERRORE» per una fattura a posto. Il rilancio del backend rimette `COMPLETED` su tutte le righe in `ERRORE` del lotto, quindi il guasto dura fino al rilancio.
Già noto / deciso: niente trovato.
Proposta: la sorgente passata all'helper non deve essere lo stato del job quando vale `ERRORE`; oppure l'helper non fa passare `ERRORE` dalla sorgente. Decide chi possiede l'helper (area LO).

**LF-4 — Il lotto che non si vede risponde «Indicare un valore per lotto_id N».** *Verificato* (corpi e `config.messaggi_errore`). **Classe B.**
Fatto: `fn_list_lotto_segnalazioni` e `fn_log_pipeline_fase` sollevano `E_VALORE_MANCANTE` con `concat('lotto_id ', p_lotto_id)`. La frase del codice è «Indicare un valore per %s. Dato obbligatorio.», classe `DATO_ERRATO`. Le gemelle dell'area (`fn_esito_gruppi_giro`, `fn_get_scope_fatture_lotto`, `fn_elimina_fattura_da_lotto`, `fn_escludi_documento_da_giro`, `fn_sync_lotto_fatture_stato`) usano `E_LOTTO_NON_TROVATO`, classe `NON_TROVATO`. Una terza forma: `fn_get_lotto_segnalazioni_summary` risponde zeri, `fn_accoda_stampe_lotto` risponde 0 (LF-8).
Perché: la frase dice all'operatore di compilare un campo; il fatto è che il lotto non esiste o non è suo.
Già noto / deciso: brief-db-liste-drawer-lotto, riga 778: «`E_VALORE_MANCANTE` sul lotto non visibile», senza motivo scritto. Il COMMENT della lista lo ripete. Per questo è anche una domanda (D-LF-1).
Proposta: `E_LOTTO_NON_TROVATO` nelle due funzioni. Il backend che oggi intercetta il codice va cercato prima (richiesta BE nel brief).

**LF-5 — Le due funzioni del saldo d'ambito non guardano ciò che la pagina chiama obbligatorio.** *Sospetto* (corpi e catalogo letti; nessun chiamante di oggi passa quei valori). **Classe A.**
Fatto: `fn_set_arrotondamento_scope` non ha nessun guard e scrive `COALESCE(p_saldo, 0)`: un saldo nullo azzera l'ambito senza errore. `fn_get_arrotondamento_scope` guarda due parametri su cinque; per `p_utility_id`, `p_tipo_doc_fiscale_id` e `p_valuta_id` nulli il confronto `=` non trova mai la riga e torna 0.
Perché: sulla tabella `utility_id`, `tipo_doc_fiscale_id` e `valuta_id` sono NOT NULL, quindi un NULL lì non è mai un ambito vero: lo zero che torna è proprio lo «zero plausibile» che il corpo del get dichiara pericoloso. Le due funzioni sono eseguibili dall'applicazione. L'unico chiamante, `fn_ricalcola_totali_fattura`, ferma l'utility nulla con `E_CONFIG_MANCANTE` e non passa mai un saldo nullo.
Fuori area, da passare a chi ha il ricalcolo: `vendite.fatture.tipo_doc_fiscale_id` è nullable; con quel valore nullo il ricalcolo arriva all'`INSERT` sulla tabella d'ambito e cade con la violazione grezza di NOT NULL (classe B, sospetto).
Già noto / deciso: il corpo del get dice «resta aperta una questione… va decisa, non corretta di sfuggita» (18-08-2026). brief-db-be-residui-fattura-numerata §4.4 e §4.7 hanno rifatto il calcolo, non i guard.
Proposta: guard sui cinque id nel get e nel set, `p_saldo` NULL sollevato. La questione del 18-08 è chiusa dal catalogo: la tabella non ammette NULL su quelle tre colonne.

**LF-6 — La critica «Esito fatture lotto» ferma il giro e la ritira solo il backend.** *Verificato* (corpo, vista del verdetto, `pipeline_repository.py` righe 2468-2480). **Classe B.**
Fatto: `fn_log_lotto_esito_fatture` scrive su `fatturazione_lotti_log` una riga `C` con `gruppo_key` NULL quando una fattura ha una critica viva. Per la vista è una «critica del giro»: conta in `lotto_critical_count` e in `critiche_giro_count`, e non ha un documento da togliere. La riga è una fotografia: quando la critica della fattura si ritira, resta. La ritira il backend all'inizio del rilancio, riconoscendola da `meta->>'source' = 'fatture_log'`.
Perché: la regola «chi alza la bandiera la abbassa» è spezzata fra due livelli, e il legame è un letterale dentro `meta`. La stessa critica conta due volte nel verdetto (canale fattura e canale lotto). Chi chiama la funzione fuori dal runner lascia un lotto fermo che a video non si scioglie.
Già noto / deciso: il commento del backend lo dichiara come rimedio. Niente nei brief sul lato DB.
Proposta: D-LF-2. O la funzione ritira le proprie righe precedenti prima di scrivere, o non scrive più `C`/`W` (il verdetto legge già il log delle fatture) e lascia la sola riga `I`.

**LF-7 — `fn_classe_emittibilita_per_giro` promuove a `PRONTA` la riga trattenuta da un elenco vuoto.** *Sospetto* (ramo verificato: `SELECT vendite.fn_classe_emittibilita_per_giro('TRATTENUTA', '{}', 5)` → `PRONTA`). **Classe A.**
Fatto: `p_trattenuta_da_lotti <@ ARRAY[p_lotto_corrente]` è vero anche per l'array vuoto. Con NULL torna `TRATTENUTA`.
Perché: «si libera solo se TUTTI i lotti che la tengono sono il mio» non dice che cosa fare se non la tiene nessuno. Che la vista non produca mai `TRATTENUTA` con elenco vuoto è una proprietà di un altro oggetto (area emittibilità), non di questa funzione.
Già noto / deciso: la pagina dichiara la dipendenza dall'ordine del `CASE` della vista, non questo caso.
Proposta: aggiungere `cardinality(p_trattenuta_da_lotti) > 0` al ramo, oppure un'asserzione pgTAP sulla vista.

**LF-8 — `fn_accoda_stampe_lotto` su un lotto che non esiste risponde 0.** *Verificato* (corpo). **Classe C.**
Fatto: dopo i guard sui parametri non legge il lotto: l'`INSERT … SELECT` su zero righe torna 0, lo stesso valore di «già accodato».
Perché: la pagina dice «uno zero qui non è un errore» per il secondo giro; il lotto sbagliato si legge uguale.
Già noto / deciso: niente trovato.
Proposta: leggere il lotto e sollevare `E_LOTTO_NON_TROVATO`, come le gemelle (va con LF-4).

Scartate, classe D (nessun effetto): il ramo `v_target IS NULL` di `fn_sync_lotto_fatture_stato` e il ramo «stato del lotto NULL» di `fn_guard_lotto_fatture_stato_coerente` non possono scattare (`fatturazione_lotti.stato_doc_fiscale_id` è NOT NULL); le due CTE identiche dentro `fn_sync_fatture_log_critical_lotto`.

#### DOC-FALSA

**LF-9 — `fn_accoda_stampe_lotto`: «ogni fattura del lotto, senza filtri».** *Verificato.* **Classe C.**
Fatto: il corpo esclude le fatture con una correzione aperta (`NOT EXISTS … correzioni_fatture … chiusa_il IS NULL`). Il COMMENT lo dice, la pagina (8 novembre) dice «La funzione accoda **tutte** le fatture del lotto».
Proposta: correggere il paragrafo e aggiungere la nota di migrazione della correzione.

**LF-10 — `fn_sync_fatture_log_critical_lotto` e `fatture_log`: il valore `OK` e le righe `esclusa`.** *Verificato.* **Classe C.**
Fatto: la pagina della funzione dice «`critical = false` → `stato_esecuzione = 'OK'`» e «Le righe `esclusa = true` non vengono modificate». Il CHECK del ponte ammette `PENDING`, `RUNNING`, `COMPLETED`, `ERRORE`; la colonna `esclusa` non esiste. La pagina di `fatture_log` ripete «(`ERRORE`/`OK`)».
Proposta: riscrivere le due regole sui quattro valori veri.

**LF-11 — `fatturazione_lotti_fatture`: la pagina descrive una tabella che non c'è più.** *Verificato* (`information_schema.columns`, CHECK). **Classe C.**
Fatto: «gestire eventuali esclusioni (`esclusa = true`)», «`stato_esecuzione` (`OK` | `ERRORE`)», «`esclusa = true` ammesso solo se la fattura è in DRAFT». Nessuna colonna `esclusa`, nessun valore `OK`. Il COMMENT della tabella dice ancora «con esclusione e stato SDI». La pagina non nomina `uq_fatturazione_lotti_fatture_fattura` (una fattura sta in un lotto solo), che è la regola portante.
Proposta: pagina da rifare sul catalogo; COMMENT in LF-33.

**LF-12 — `fn_esito_gruppi_giro` e `vw_lotti_gruppi_serviti`: «senza RLS».** *Verificato* (`pg_class.relrowsecurity` = true su `fatturazione_lotti_fatture`, `fatturazione_lotti_gruppi`, `attivita_fatturabili`; policy `…_ef_whitelist`). **Classe C.**
Fatto: la pagina della funzione ha la tabella «con RLS / senza RLS» e dice «Il perimetro richiesto è leggibile da chiunque»; la pagina della vista dice «`fatturazione_lotti_fatture` e `attivita_fatturabili` non hanno RLS». Lo ripetono i due COMMENT e quattro commenti nel corpo della funzione.
Perché: il cancello scritto nella funzione resta giusto, ma il motivo dichiarato è falso e chi legge impara un perimetro che non c'è.
Proposta: pagine e COMMENT al presente; i commenti del corpo al prossimo changeSet che tocca la funzione.

**LF-13 — `fn_segna_esito_gruppo_lotto`: la pagina è ferma al ritorno a un numero.** *Verificato.* **Classe C.**
Fatto: «Ogni rifiuto esce come `RAISE WARNING` + `RETURN 0`», «Torna quante righe ha scritto», esempi con `SELECT vendite.fn_segna_esito_gruppo_lotto(…)` scalare. La funzione è `RETURNS TABLE(marcati, usciti, fuori_perimetro)`; il backend avverte che la chiamata scalare dà «un valore plausibile e sbagliato». Mancano la regola «un documento uscito non si marca» e i tre zeri. «Non solleva mai» è falso (LF-2).
Proposta: pagina da riscrivere; data di revisione.

**LF-14 — Le tre pagine dell'invariante lotto–fatture descrivono colonne nullable e un ponte 1:N.** *Verificato* (catalogo). **Classe C.**
Fatto: `fn_guard_lotto_fatture_stato_coerente`: «`stato_doc_fiscale_id` è una colonna **nullable**, quindi un lotto senza stato non viene mai verificato» (è NOT NULL). `trgfn_lotto_fatture_guard_stato_coerente`: «cicla su **tutti** i lotti che la contengono… Lo schema del ponte ammette 1:N» (il corpo fa una `SELECT … INTO` sola, e `uq_fatturazione_lotti_fatture_fattura` rende il ponte 1:1; il COMMENT lo dice giusto); la tabella dei trigger dà al ponte «AFTER INSERT OR UPDATE OR DELETE», il vero è `UPDATE OF lotto_id, fattura_id`. `vw_lotti_fatture_incoerenti`: parla di `critical` nulla e di stato nullo, due colonne NOT NULL.
Proposta: correggere le tre pagine insieme.

**LF-15 — Le pagine di `fn_get_arrotondamento_scope` e `fn_set_arrotondamento_scope`: «Parametri obbligatori (ID > 0)», «`p_saldo` obbligatorio».** *Verificato.* **Classe C.**
Fatto: vedi LF-5. Il COMMENT del get dice «sono nullable su vendite.fatture»: `valuta_id` non lo è più, e la tabella d'ambito non ammette NULL su nessuna delle tre.
Proposta: allineare pagine e COMMENT dopo la decisione di LF-5.

**LF-16 — `trgfn_fatturazione_lotti_esiti_uscita`: «il timbro è immutabile».** *Verificato.* **Classe C.** Vedi LF-1: la frase diventa vera con la correzione del trigger, altrimenti va tolta.

#### DOC-STANTIA

**LF-17 — `fn_cleanup_fatture_by_ids`: i tre chiamanti.** *Verificato* (`pg_proc.prosrc`). **Classe C.** Pagina (sezione «I tre chiamanti», «La chiamano solo i tre verbi») e COMMENT («I chiamanti sono tre») nominano `fn_annulla_lotto_da_draft`, `fn_elimina_fattura_da_lotto`, `fn_riporta_lotto_a_draft`. Dal 25 dicembre la chiama la sola `fn_cleanup_fatture_conservando`; i tre verbi chiamano quella.

**LF-18 — La porta del reset «la accende solo la pulizia».** *Verificato* (`prosrc`: la accendono `fn_cleanup_fatture_by_ids` e `fn_svuota_fatture_by_ids`). **Classe C.** Lo dicono la pagina e il COMMENT di `trgfn_logs_guard_delete`, le pagine di `fatture_log` e `fatturazione_lotti_log`, e la guida. Il nucleo la accende anche per `RECUPERO` e `CORREZIONE`, cioè nel recupero dei numeri e nell'apertura di una correzione. Le due pagine delle tabelle dicono anche «consentito solo con GUC `zeroerp.maintenance_allow_delete_logs = on`»: mancano la riga scaduta e il fatto che la GUC apre solo al migratore.

**LF-19 — Tre «finché» già avvenuti.** *Verificato* (backend: `_SUMMARY_CHIAVI_BOOL = {"fermo"}`, `p_gruppo_key => %s` nominato). **Classe C.** `fn_get_lotto_segnalazioni_summary`: «Finché il backend non legge l'undicesima colonna» e «Finché chi scrive le segnalazioni non dichiara a quale documento appartengono, questa regola non sblocca niente». `vw_segnalazioni_con_documento_ignoto` (pagina e COMMENT): «Oggi è vuota perché nessuno valorizza ancora il proprietario».

**LF-20 — `fn_log_pipeline_fase`: la pagina non dice che `W` e `C` su un documento uscito non si scrivono.** *Verificato.* **Classe C.** La regola è nel corpo dal 2026-09-09 (ritorno silenzioso con `NOTICE`). Manca anche `E_VALORE_MANCANTE` sul lotto assente. La pagina dice «un log non fallisce»: vale per codice e documento, non per stato e lotto.

**LF-21 — `fn_log_lotto_esito_fatture`: pagina del 29-01-2026.** **Classe C.** Non dice che la riga `C` è una critica del giro, né chi la ritira (LF-6).

**LF-22 — `fn_get_scope_fatture_lotto`: «le tre colonne nullable».** *Verificato.* **Classe C.** `vendite.fatture.valuta_id` è NOT NULL. Pagina, COMMENT e corpo controllano e dichiarano anche la valuta; la pagina stessa scrive che «una riga che non può scattare insegna a chi legge una cosa falsa sul modello».

**LF-23 — `fn_sync_lotto_fatture_stato`: pagina del 30-01-2026.** **Classe C.** Tre righe di regole. Mancano: le fatture critiche e quelle in correzione restano ferme, il passaggio dal verbo `fn_fattura_proietta_stato`, la riscrittura del ponte. Il COMMENT è aggiornato e dice tutto: la pagina va rifatta da lì.

**LF-24 — `fatturazione_lotti_gruppi` e `fatturazione_lotti_log`: lievi.** **Classe C.** La prima porta «Versione: 2026-07-27» e non nomina `fatturazione_lotti_esiti`, che dal 2026-09-07 ne ha preso metà del compito (il COMMENT lo dice). La seconda dice «`disabilitato` (TRUE se ignorato dall'operatore)»: lo ritira anche il runner.

#### DOC-MANCANTE

Concetti di dominio, vogliono una pagina:

* **LF-25 — `vendite.fatturazione_lotti_esiti`** (tabella). Il vocabolario dei cinque stati, `ESCLUSO` terminale, il timbro, i due CHECK «parlanti», chi scrive (`fn_segna_esito_gruppo_lotto`, `fn_escludi_documento_da_giro`), chi legge (verdetto, azioni di riga). Quattro pagine la linkano. **Classe C.**
* **LF-26 — `vendite.fn_list_lotto_segnalazioni`** (330 righe, letta da backend e frontend). L'unione dei due registri, l'àncora dell'ultima corsa, la whitelist dell'ordinamento, le righe senza riferimento in testa, `target`. **Classe C.**

Dettagli interni, basta il COMMENT:

* **LF-27 — `vendite.trgfn_fatture_log_a10_orario_reale`.** Il COMMENT spiega tutto (va ripulito dalle marche, LF-36). La regola merita una riga nella pagina di `fatture_log`, che oggi non la nomina.

#### MORTO

**LF-28 — `vendite.fn_sync_fattura_critical` non ha chiamanti.** *Verificato* (`prosrc` di tutte le funzioni, backend, frontend, seed: zero; resta il pgTAP `test-fattura-utils-critical-termini`). **Classe C.** Fa la prima metà di `fn_sync_fatture_log_critical_lotto`, che i tre trigger di statement chiamano a ogni scrittura del log. `fatturazione-attivita-progetto.md` riga 841 la descrive come la via di allora («chiamate esplicite… non un automatismo unico»): l'automatismo ora c'è. Proposta: ritiro, col test.

**LF-29 — `vendite.vw_segnalazioni_con_documento_ignoto` è un presidio che nessuno legge.** *Verificato* (`dbops.presidi`: assente; nessuna funzione, vista, backend o seed la nomina; resta un pgTAP). **Classe B.**
Fatto: il COMMENT dice «PRESIDIO… deve restare VUOTA… resta a bloccare il lotto per sempre». `script.fn_check_documento_escludibile_da_giro` rifiuta proprio quel caso con `E_LOTTO_DOC_SENZA_ESITO`: l'operatore non ha uscita, e nessun digest glielo dice.
Perché: il caso ora è raggiungibile (il backend dichiara la chiave; `fn_segna_esito_gruppo_lotto` scarta il documento fuori perimetro e conta `fuori_perimetro`, ma la segnalazione col suo `gruppo_key` si scrive lo stesso).
Nota: la vista prende tutti i livelli; bloccano solo le `C`. Da decidere prima di registrarla.
Proposta: riga in `dbops/presidi.csv` (col filtro sul livello), oppure ritiro dichiarato. D-LF-3.

Fuori area, da passare: `storico.fatturazione_lotti_fatture` esiste (460 righe, fatto datato 2027-01-02) ma la tabella viva non è in `config.storico_set_storicizza` e non ha trigger di storico. Stessa domanda per `storico.fatturazione_lotti_esiti` e `storico.fatturazione_lotti_gruppi`.

#### DUPLICATO / BB

**LF-30 — La chiave dell'ambito d'arrotondamento è scritta in quattro punti.** *Verificato.* **Classe C.** Il predicato a sette colonne (cinque `=`, due `IS NOT DISTINCT FROM`) sta in `fn_get_arrotondamento_scope`, nel lucchetto di `fn_ricalcola_totali_fattura`, nello storno di `fn_svuota_fatture_by_ids`; l'elenco delle colonne sta nell'`ON CONFLICT` di `fn_set_arrotondamento_scope` e in un secondo `INSERT … ON CONFLICT DO NOTHING` dentro il ricalcolo. La pagina della tabella dice «tramite funzioni dedicate (get/set), evitando aggiornamenti manuali»: due scritture su tre non passano dal set. Candidato building block: una funzione «blocca e leggi l'ambito di questa fattura» e una «aggiungi questa quota all'ambito». Già deciso: brief-db-be-residui-fattura-numerata §4.7 ha messo in sede unica il contributo (`fn_contributo_arrotondamento`), non la chiave.

**LF-31 — Famiglie volute, non si propongono.** Le tre `trgfn_fatture_log_sync_{ai,au,ad}_stmt` (una per evento: le tabelle di transizione cambiano). La catena `fn_cleanup_fatture_conservando` → `fn_riporta_fatture_in_bozza` / `fn_cleanup_fatture_by_ids` → `fn_svuota_fatture_by_ids` (un nucleo, tre regole). Le due righe che spengono le GUC all'ingresso di `fn_elimina_fattura_da_lotto` e `fn_escludi_documento_da_giro` sono uguali: due copie, sotto soglia.

**LF-32 — Il letterale `'ESCLUSO'`.** Già noto: i corpi di `fn_segna_esito_gruppo_lotto` («il quinto punto») e di `fn_log_pipeline_fase` («il sesto») lo dichiarano e rimandano a un cantiere proprio (un flag «fuori dal giro» sul vocabolario). Oggi lo scrivono anche la vista del verdetto, il trigger dell'uscita e `fn_escludi_documento_da_giro`. Non riproposto.

#### COMMENT

**LF-33 — COMMENT che dicono il falso.** **Classe C.**
* `fn_elimina_fattura_da_lotto`: «del contenuto non resta traccia, resta storicizzata la riga del ponte». Il ponte non è nel registro dello storico e non ha il trigger; `vendite.fatture` invece è nel registro (classe `E`). La pagina dice il contrario del COMMENT, ed è la pagina ad avere ragione sul catalogo.
* `fn_esito_gruppi_giro`, `vw_lotti_gruppi_serviti`: «non hanno RLS» (LF-12). Il secondo dice anche «la chiave arriva da `fn_build_gruppo_fatturabile_key`»: la vista chiama `fn_gruppo_fatturabile_key_di_attivita`.
* `fn_cleanup_fatture_by_ids`: «I chiamanti sono tre» (LF-17).
* `trgfn_logs_guard_delete`: «aperta solo durante la pulizia di `fn_cleanup_fatture_by_ids`» (LF-18).
* `fatturazione_lotti_fatture`: «con esclusione» (LF-11).
* `fn_get_arrotondamento_scope`: «sono nullable su vendite.fatture» (LF-15).
* `fn_log_pipeline_fase`: «le quattro funzioni DB chiamanti e la chiamata posizionale a sei argomenti del backend»: le funzioni sono cinque, il backend chiama per nome.
* `vw_segnalazioni_con_documento_ignoto`: «nessuno valorizza ancora gruppo_key» (LF-19).

**LF-34 — COMMENT assente o troppo povero.** **Classe C.** Assente: `fn_segna_esito_gruppo_lotto` (220 righe, chiamata dal backend). Poveri: `fn_log_lotto_esito_fatture`, `fn_sync_fattura_critical`, `fatture_log` («Log anomalie fattura…»), `fatturazione_lotti_log` («warning/critical», ma porta anche le `I`, la chiave del documento e la commessa).

**LF-35 — `fn_sync_fatture_log_critical_lotto`.** **Classe C.** Il COMMENT è solo storia («rev 2026-08-04 (D-M): via il predicato…»): non dice la regola.

**LF-36 — COMMENT con marche** (rev, data, nome di brief, id di changeSet). **Classe C.** `fn_classe_emittibilita_per_giro`, `fn_coppie_fattura_scoperte`, `fn_esito_gruppi_giro`, `fn_get_arrotondamento_scope`, `fn_set_arrotondamento_scope`, `fn_get_lotto_segnalazioni_summary`, `fn_get_scope_fatture_lotto`, `fn_guard_lotto_fatture_stato_coerente`, `fn_log_pipeline_fase`, `fn_sync_fatture_log_critical_lotto`, `trgfn_fatturazione_lotti_esiti_uscita`, `trgfn_fatture_log_a10_orario_reale`, `vw_lotti_gruppi_azioni`, `vw_lotti_gruppi_serviti`, `vw_lotti_segnalazioni_summary`, `vw_segnalazioni_con_documento_ignoto`, `fatturazione_lotti_esiti`, `fatturazione_lotti_gruppi`. Diciotto su quarantacinque.

### LF 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `fatturazione.md`, «Rollback di step», punto su `fn_elimina_fattura_da_lotto` | **guida indietro**: «resta solo la registrazione storica del suo passaggio nel lotto». Il ponte non ha storico; resta la versione della fattura in `storico.fatture` (LF-33) |
| `fatturazione.md`, «Chi può uscire da un lotto, e la porta del reset» | **guida indietro**: «La porta si apre **solo dentro la pulizia**» (`fn_cleanup_fatture_by_ids`). La accende anche il nucleo nel recupero e nella correzione (LF-18). In più: «Le quattro uscite» e la tabella ne ha cinque |
| `fatturazione.md`, «Tabelle core del modello lotti» e «Regole operative» | **guida indietro**: non nomina `fatturazione_lotti_esiti`, `fatturazione_lotti_gruppi`, `fatturazione_lotti_log`, né lo stato `ESCLUSO`; «escludi dal giro» c'è solo come riga di tabella e come link in testa |
| `fatturazione.md`, «Stato documentale della fattura», «Il riporto dell'arrotondamento», «Fatturare un documento preciso», punto 6 delle regole operative | coerente |
| `Messaggi-di-Errore-e-Generazione-Log.md`, «Routing attuale», «Funzioni di dominio», tabella «a quale registro chiedo» | coerente. Lacuna: di `fn_log_lotto_esito_fatture` non dice che la riga `C` ferma il giro (LF-6) |
| `analisi-tracciamento-processi-e-job.md`, diagramma della pipeline e tabella dei registri | coerente |
| `audit-e-tracciabilita.md`, retention dei registri e guard del `DELETE` | coerente |
| `legami-della-fattura.md` | coerente (nomina i due oggetti solo nel «Vedi anche») |
| `documenti-e-stampe.md`, §7 «La coda di stampa delle fatture» | coerente. Lacuna: non dice che la fattura in correzione non si accoda (LF-9) |
| `automazione-db.md`, esenzione di `fatture_stampa_coda.tipo_documento_output_id` | coerente |
| `sorgente-polimorfa.md`, esenzione di `fatture_stampa_coda` dal guard unico | coerente |
| `emittenti-fiscali.md`, rimando a `fn_coppie_fattura_scoperte` | coerente |

Nessuna guida è contraddetta.

### LF 4. Domande per Tid

* **D-LF-1 — Il lotto che non si vede: un codice solo?** Oggi le risposte sono tre: `E_LOTTO_NON_TROVATO` (cinque funzioni), `E_VALORE_MANCANTE` (lista segnalazioni e log di fase; deciso in brief-db-liste-drawer-lotto, riga 778, senza motivo), zeri o 0 (riepilogo e accodamento). La frase di `E_VALORE_MANCANTE` è falsa per questo caso (LF-4).
* **D-LF-2 — La riga «Esito fatture lotto» deve ancora fermare il giro?** Il verdetto legge già il log delle fatture. La riga `C` derivata conta due volte e la ritira solo il backend (LF-6). Scelte: la ritira la funzione; non si scrive più `C`/`W`; resta com'è e si scrive nella pagina.
* **D-LF-3 — `vw_segnalazioni_con_documento_ignoto`: presidio vero o ritiro?** Non è in `dbops.presidi` (LF-29). Se resta, va deciso se guarda solo le `C`.
* **D-LF-4 — Il ponte lotto–fattura ha uno storico?** Il COMMENT di `fn_elimina_fattura_da_lotto` e la guida dicono di sì, il registro e i trigger dicono di no, e la tabella `storico.fatturazione_lotti_fatture` esiste con righe vecchie (LF-33). Quale delle due è la regola.
* **D-LF-5 — `fn_sync_fattura_critical` si ritira?** Nessun chiamante, la regola vive nei trigger (LF-28).


## Rapporto TR — Le parti trasversali del documento di vendita (schema `vendite`)

* Area: le famiglie di documento coi loro guard; le note; il registro degli eventi; il lineage e i legami fra documenti; fornitura e indirizzi del documento; i blocchi comuni montati su testate e righe; anteprime e scambio delle righe; le viste dei cruscotti; le classificazioni degli articoli.
* Oggetti: 68 (23 funzioni, 17 trigger function, 7 tabelle, 21 viste). Coperti tutti.
* Data: 2027-01-02. Sola lettura. Fonti: `TR-oggetti.tsv`, `TR-corpi.sql` (letto per intero), `TR-guide.txt`; le 53 pagine `manual/` dell'area (lette per intero); catalogo di dbdev con `q.sh` (montaggi e argomenti dei trigger, vincoli, policy, GRANT, messaggi d'errore, vocabolari degli stati, corpi delle funzioni di contorno); brief in `work-done/2026` e `registro-residui-aperti.md` (cercati per parola); backend e frontend solo per i chiamanti.
* Guide principali: `modello-documento-di-vendita.md` e `legami-della-fattura.md` (per intero); `righe-del-documento.md` (per intero, salvo l'elenco dei link in testa); `cruscotti-fatturazione.md` (§1-§8.3).
* **Non letto per intero**: `cruscotti-fatturazione.md` dopo §8.3; `audit-e-tracciabilita.md`, `fatturazione.md`, `gestione-*.md`, `numerazione-documenti-e-codici.md`, `automazione-db.md`, `documenti-e-stampe.md`, `iva-risolutore-di-riga.md`, `Messaggi-di-Errore-…` e le note di dominio: solo i paragrafi che nominano gli oggetti dell'area. Schede auto-generate e pgTAP non letti: i fatti vengono dal catalogo.

### TR 1. Tabella per oggetto

| oggetto | pagina | contenuto | codice | uso | note brevi |
| --- | --- | --- | --- | --- | --- |
| fn_articolo_erogazioni | **manca** | — | ok | vivo | concetto di dominio senza pagina (TR-17); COMMENT con marche (TR-26) |
| fn_crea_famiglia_documento | forma: C3 C5-firma data | **falsa** | ok | vivo | «i sei campi obbligatori»: sono tre (TR-5); COMMENT che si contraddice (TR-25) |
| fn_doc_fornitura_da_anagrafica | **manca** | — | ok | vivo | la regola «la scheda si rifà» non ha pagina (TR-17); COMMENT con marche (TR-26) |
| fn_doc_fornitura_sede | **manca** | — | ok | vivo | dettaglio interno (TR-18); mappa scritta a mano (TR-23); COMMENT con marche (TR-26) |
| fn_doc_indirizzo_default | ok | ok | ok | vivo | COMMENT falso sul DDT d'acquisto (TR-25) |
| fn_doc_porta_ritiro_ammette | **manca** | — | ok | vivo | dettaglio interno (TR-18); COMMENT con marche (TR-26) |
| fn_documento_legami | ok | ok | ok | vivo | DEFINER senza perimetro: dichiarato nella pagina |
| fn_documento_lineage | ok | ok | ok | vivo | — |
| fn_documento_lineage_archi | ok | ok | ok | vivo | — |
| fn_documento_lineage_legami | forma: C2-scopo-rev data | stantia | ok | vivo | la chiave delle righe di commessa non è più l'uid (TR-12) |
| fn_documento_lineage_nodi | ok | ok | ok | vivo | — |
| fn_documento_lineage_sintesi | forma: C2-scopo-rev C3 | ok | ok | vivo | COMMENT con marche (TR-26) |
| fn_documento_riga_erogazioni | **manca** | — | ok | vivo | dettaglio interno del form (TR-18); COMMENT con marche (TR-26) |
| fn_documento_riga_scambia | **manca** | — | ok | vivo | verbo di dominio senza pagina (TR-17) |
| fn_documento_righe_eccezione | forma: C2-scopo-rev data | stantia | ok | vivo | selettore `OFFERTA` ritirato (TR-12) |
| fn_documento_righe_preview | forma: C2-scopo-rev | stantia | sospetto | vivo | un'eccezione su un articolo uscito dal listino non esce (TR-4); `OFFERTA` (TR-12) |
| fn_documento_ritira_legami | **manca** | — | ok | vivo | verbo di processo senza pagina (TR-17); COMMENT «EXECUTE a nessuno» falso (TR-25) |
| fn_get_fornitura_da_anagrafica | **manca** | — | ok | vivo | dettaglio interno (TR-18) |
| fn_get_sorgente_documento_ref | ok | ok | ok | vivo | — |
| fn_get_tipo_utenza_fornitura | forma: C2-scopo-rev C3 C6:sql data | ok | ok | vivo | — |
| fn_log_event | forma: C6:sql data | **falsa** | ok | vivo | l'esempio passa tre parametri che non esistono (TR-6); COMMENT con marche (TR-26) |
| fn_note_da_stampare | forma: C2-scopo0 data | ok | ok | vivo | — |
| fn_riga_documento_emittente | **manca** | — | ok | vivo | copia di `script.fn_resolve_emittente_sr_id` (TR-21); dettaglio interno (TR-18) |
| articoli_descrizioni_aggiuntive | forma: C2-scopo-rev C3 C5-firma data | **falsa** | — | vivo | «da usare nei documenti di vendita»: il COMMENT dice il contrario (TR-10) |
| articoli_gruppi | forma: C2-scopo-rev C3 C5-firma C5-link:/dbzero/vendite/tabelle/articoli data | **falsa** | — | vivo | `vendite.articoli` non esiste (TR-10) |
| articoli_spesa | forma: C2-scopo-rev C3 C5-firma data | **falsa** | — | vivo | `vendite.articoli`; `descrizione_fattura` non la legge nessuno (TR-10, TR-20) |
| articoli_tipologie | forma: C2-scopo-rev C3 C5-firma data | **falsa** | — | vivo | `vendite.articoli` non esiste (TR-10) |
| event_log | forma: C6:sql data vedi-anche | **falsa** | — | vivo | tre colonne ritirate, DELETE, `TASK_RUN` (TR-6) |
| famiglie_documento | ok | ok | — | vivo | COMMENT indietro (TR-25) |
| note | forma: C5-firma data | stantia | — | vivo | colonne e trigger coi nomi di prima, una partizione senza regole (TR-13); COMMENT senza il reso (TR-25) |
| trgfn_doc_fornitura_guard_coppia | **manca** | — | ok | vivo | dettaglio interno (TR-18); COMMENT col codice ritirato (TR-25) |
| trgfn_doc_fornitura_segue_cliente | **manca** | — | ok | vivo | dettaglio interno (TR-18); COMMENT col codice ritirato (TR-25) |
| trgfn_doc_guard_annullo_con_legami | forma: C2-scopo-rev C3 data | stantia | ok | vivo | manca l'offerta, codici corti (TR-11); blocco ricopiato (TR-22); sul reso non è montato ed è voluto |
| trgfn_doc_guard_chiusura_sorgente | ok | ok | ok | vivo | COMMENT falso sulla chiave (TR-25); blocco ricopiato (TR-22) |
| trgfn_doc_guard_delete_solo_bozza | forma: C5-firma | stantia | ok | vivo | manca un codice d'errore, una frase orfana (TR-14) |
| trgfn_doc_indirizzi_guard_cliente | **manca** | — | ok | vivo | dettaglio interno (TR-18); COMMENT coi codici ritirati (TR-25) |
| trgfn_doc_indirizzi_seguono_cliente | **manca** | — | ok | vivo | dettaglio interno (TR-18); sull'ordine non è montato ed è voluto |
| trgfn_doc_righe_lock_fuori_bozza | forma: C3 C5-firma C6:sql | **falsa** | ok | vivo | argomenti ed esempio coi codici ritirati, 16 montaggi fuori dalla tabella (TR-7) |
| trgfn_doc_snapshot_da_stato | ok | ok | ok | vivo | COMMENT con marche (TR-26) |
| trgfn_doc_testata_lock_fuori_bozza | forma: C3 | ok | **difetto** | vivo | sul reso manca il destinatario (TR-2); sull'ordine tre colonne doppie e stati inesistenti (TR-3) |
| trgfn_event_log_append_only | ok | ok | ok | vivo | — |
| trgfn_event_log_deriva_scope | **manca** | — | ok | vivo | dettaglio interno: la regola va nella pagina di `event_log` (TR-18) |
| trgfn_famiglie_documento_default_codice | **manca** | — | ok | vivo | dettaglio interno: la regola sta già in `famiglie_documento.md` (TR-18) |
| trgfn_famiglie_documento_guard_disattivazione | forma: C3 C5-firma | ok | ok | vivo | COMMENT con marche (TR-26) |
| trgfn_famiglie_documento_guard_riferimenti | forma: C2-scopo-rev C3 C5-firma data | stantia | ok | vivo | la tabella viene dalla sorgente; manca «una famiglia per tabella» (TR-15) |
| trgfn_famiglie_documento_guard_struttura | forma: C3 C5-firma data | **falsa** | ok | vivo | «cinque colonne»: sono tre (TR-5); COMMENT uguale (TR-25) |
| trgfn_tipi_indirizzi_only_allowed | forma: C2-scopo-rev C3 data | **falsa** | ok | vivo | sette ambiti su sette ritirati (TR-8); COMMENT senza scopo (TR-25) |
| vw_dash_aperto_documenti | forma: C2-scopo-rev C3 C6:sql | **falsa** | ok | vivo | «4 aree»: sono cinque; «giudizio sospeso» dei contratti (TR-9); COMMENT falso (TR-25) |
| vw_dash_aperto_riepilogo | forma: C2-scopo-rev C3 C6:sql data | ok | ok | vivo | — |
| vw_dash_backlog_documenti | forma: C6:sql | **falsa** | ok | vivo | `CURRENT_DATE`; «nessuna azione è possibile» sul reso fatturato (TR-9) |
| vw_dash_backlog_riepilogo | forma: C2-scopo-rev C3 C6:sql data | ok | ok | vivo | — |
| vw_dash_commesse_respinte | forma: C2-scopo-rev C3 C5-firma C6:python+sql data | stantia | ok | vivo | nomina una vista ritirata (TR-16); COMMENT assente (TR-25) |
| vw_dash_competenza_attivita | ok | ok | ok | vivo | «annullata» per codice e non per colonna (TR-24) |
| vw_dash_competenza_errori | forma: C2-scopo-rev C3 C6:json+sql data | ok | ok | vivo | COMMENT con marche (TR-26) |
| vw_dash_competenza_gruppi | ok | ok | ok | vivo | — |
| vw_dash_competenza_mensile | forma: C2-scopo-rev C3 C6:sql data | **falsa** | ok | vivo | conteggio e valore non contano le trattenute, due colonne mancano (TR-9) |
| vw_dash_fatturazione_commesse | forma: C1 C2-scopo-rev C3 C6:sql | **falsa** | ok | vivo | «fuori RLS», «emittente NULL», «senza fase» (TR-9); stato per codice (TR-24) |
| vw_dash_fatturazione_contratti | forma: C1 C3 C6:sql | ok | ok | vivo | COMMENT con marche (TR-26) |
| vw_dash_fatturazione_ddt | forma: C1 C2-scopo-rev C3 C6:sql | stantia | ok | vivo | valore netto dello sconto, la commessa no (TR-1); link a un brief spostato (TR-16) |
| vw_dash_fatturazione_documenti | forma: C3 C6:sql | **falsa** | ok | vivo | offerta «non rigenerabile», due motivi mancanti, emittente (TR-9); COMMENT con marche (TR-26) |
| vw_dash_fatturazione_offerte | ok | ok | ok | vivo | — |
| vw_dash_fatturazione_ordini | forma: C1 C2-scopo-rev C3 C6:sql | **falsa** | ok | vivo | chiave `ORD:`, «EVASO solo a push completo» (TR-9); valore netto dello sconto (TR-1) |
| vw_dash_fatturazione_preventivi | forma: C1 C2-scopo-rev C3 C6:sql | ok | ok | vivo | valore netto dello sconto, la commessa no (TR-1) |
| vw_documento_lineage_archi | ok | ok | ok | senza consumatore | la leggono solo i pgTAP (TR-19) |
| vw_documento_lineage_nodi | ok | ok | ok | vivo | — |
| vw_documento_lineage_sintesi_colonne | forma: C2-scopo-rev C3 data | ok | ok | vivo | COMMENT falso sui lettori (TR-25) |
| vw_famiglie_documento_lista | forma: C3 C5-firma data | ok | ok | vivo | COMMENT con marche (TR-26) |
| vw_note | ok | stantia | ok | vivo | policy del «cliente dello shop» (TR-16) |

### TR 2. Scoperte

#### CODICE

**TR-1 — Lo sconto di riga del documento non arriva in fattura: la commessa prende il prezzo pieno, mentre il cruscotto mostra il valore scontato.** *Verificato* sui corpi e sul generatore del backend; nessun caso eseguito. **Classe A.**
Fatto: `preventivi_righe`, `ordini_righe` e `ddt_righe` hanno `sconto_percentuale`, che l'operatore compila nel form. Nessuna `fn_list_*_da_pushare` lo nomina: l'ordine manda `or_r.prezzo_unitario`, il preventivo `pr.prezzo_unitario AS prezzo_snapshot`, la bolla `COALESCE(x.dr_prezzo, x.src_prezzo_unitario)`. `commesse_attivita` non ha una colonna di sconto. Il generatore delle righe di fattura (`fatture_righe_service.py`) scrive lo sconto solo sulle rettifiche: `_to_decimal_str(row.rett_sconto_percentuale) if e_rettifica else None`.
Perché: i resolver dell'area (`vw_dash_fatturazione_ordini`, `_ddt`, `_preventivi`) calcolano `script.fn_imponibile_riga(quantita, prezzo, sconto)`, e così fanno i totali del documento. Una riga da 100 con sconto 10 vale 90 sull'ordine e nel serbatoio, 100 in `vw_dash_fatturazione_commesse` e in fattura. Nessun errore lo segnala.
Già noto / deciso: il buco è descritto in `brief-design-note-credito-resi.md` («"Copia esatta, compresi gli sconti" — e la catena non ha dove metterlo», 2026-08-18). Lì è detto innocuo perché «la pipeline non lo scrive mai»; si guardava la nota di credito, non lo sconto scritto sul documento. Nel registro dei residui: niente trovato.
Proposta: decidere dove passa lo sconto (D-TR-1). Il rimedio sta nelle aree di preventivi, ordini, bolle e commesse: qui si vede perché due viste della stessa famiglia danno due valori.

**TR-2 — Il blocco di testata del reso non nomina il destinatario: su un reso confermato senza cliente la controparte si cambia.** *Verificato* sul catalogo (montaggio, trigger, vincoli); l'UPDATE non è stato eseguito. **Classe A.**
Fatto: il montaggio su `vendite.resi` ferma data, valuta, anno, registro, magazzino, emittente e sorgente, non `destinatario_soggetto_ruolo_id`. Quello della bolla lo ferma (`E_DDT_CLIENTE_IMMUTABILE`). Nessun altro trigger lo guarda sull'UPDATE: `trgfn_resi_guard_cliente_ddt` confronta il solo billing account, `trgfn_resi_normalize` lo copia solo all'INSERT, e non è nel lucchetto di colonna.
Perché: col billing account la FK `fk_resi_ba_cliente` lega i tre campi. Ma `billing_account_id` è nullable, e con `NULL` la FK non scatta: il destinatario resta libero in ogni stato.
Già noto / deciso: per la bolla Tid ha deciso il contrario (`brief-db-esecutivi-ba-coppia`, domanda 1, 2026-10-10: «bloccato»), e `brief-db-testata-dopo-emissione` D-2 dice «Reso: come la bolla». Lo stesso brief annota che il reso non ha un lock del billing account, perché c'è il guard; del destinatario non parla.
Proposta: aggiungere `destinatario_soggetto_ruolo_id` (e `utility_id`) al montaggio del reso. Da valutare se in bozza il destinatario debba restare quello della bolla.

**TR-3 — Il montaggio dell'ordine porta tre colonne che stanno già nel lucchetto, e tre stati che non esistono.** *Verificato* (`tgargs`, `dbops.automation_lock_columns`, `config.stati_doc_ordini`). **Classe C.**
Fatto: `anno`, `serie` e `registro_id` sono nel lucchetto di colonna (attive, dal 2026-12-25) e anche nel montaggio, con `E_DOC_IDENTITA_FUORI_BOZZA`. Per `meta` gli stati aperti sono `CONFERMATO,PARZIALMENTE_EVASO,ALLOCATO,SPEDITO,CONSEGNATO,EVASO`: il vocabolario non ha più `ALLOCATO`, `SPEDITO` e `CONSEGNATO` dal 2026-11-14.
Perché: la guida del modello (§7) dice «una colonna non sta in tutti e due». Il lucchetto parla prima (`a03`), quindi il ramo del montaggio non si raggiunge: nessun effetto oggi, ma i due registri dicono due cose.
Già noto / deciso: D-PN-8 di `brief-db-progressivo-numerico-sui-documenti` motiva il lucchetto, non parla di togliere le colonne dal montaggio. Il ritiro degli stati è S-8 di `brief-db-stati-documento-dal-vocabolario`. Sul resto: niente trovato.
Proposta: rimontare il trigger senza le tre colonne e senza i tre stati. `fn_doc_lock_regola` potrebbe rifiutare uno stato che il vocabolario non ha, come già rifiuta una colonna che la riga non ha.

**TR-4 — Un'eccezione il cui articolo non è più nella versione di listino in uso non compare nell'anteprima delle righe.** *Sospetto* (letto sul corpo; non eseguito). **Classe B.**
Fatto: in `fn_documento_righe_preview` la parte 1 parte da `fn_espandi_listino_versione` e aggancia le eccezioni in `LEFT JOIN`; la parte 2 prende solo le `AGGIUNTA`. Un `OVERRIDE`, un'`ESCLUSIONE` o un'`ADESIONE` su un articolo fuori dalla versione non esce da nessuna delle due.
Perché: un contratto che segue il listino cambia versione senza toccare le righe. La guida dei contratti prevede il caso («l'articolo di un'ADESIONE non è più nel listino: … si ferma e lo dice»), e il Backlog manda l'operatore a «Rivedi il contratto»: lì la riga che ferma il canone non si vede.
Già noto / deciso: `brief-db-liste-righe-documento` §8.13.2 tratta l'articolo disattivato (smentito dal modello) e l'eccezione su due unità di misura (registrata). Questo caso: niente trovato. L'ingresso è presidiato (`fn_check_articolo_riga`), il cambio di versione dopo no.
Proposta: una terza parte con le eccezioni senza riga di listino, con un'origine che lo dica (D-TR-2).

Scartate, classe D: `fn_documento_lineage_legami`, `fn_documento_legami` e `fn_riga_documento_emittente` sono DEFINER e rispondono anche fuori perimetro (dichiarato, solo id e booleani); `E_ERRORE_PARAMETRI` riceve una frase dove il messaggio dice «Parametri obbligatori»; il ripiego `FATTURA` di `trgfn_tipi_indirizzi_only_allowed` senza argomento (ogni montaggio lo passa); `vw_dash_competenza_errori` sceglie l'ultimo log senza spareggio. Messaggi dell'area: i valori passati coincidono coi segnaposto.

**I montaggi dei blocchi comuni, tabella per tabella.** Assenze volute o coperte: annullo con legami sul reso (modello §10: `fn_check_reso_annullabile` vieta, niente da confermare); chiusura della sorgente su preventivo (pagina) e offerta (ha la sua check); cambio del cliente sull'ordine (cliente immutabile); note della fattura (`E_FATTURA_NOTA_CONGELATA`); accrediti e rinunce del reso, che nascono dopo la conferma. Assenza non dichiarata: solo TR-2.

#### DOC-FALSA

**TR-5 — Le pagine delle famiglie di documento contano colonne ritirate.** *Verificato.* **Classe C.**
* `fn_crea_famiglia_documento.md`: «I sei campi obbligatori … `schema_tabella`, `nome_tabella`», poi «scendono da sei a cinque». Il corpo ne controlla tre: codice, descrizione, colonna del numero.
* `trgfn_famiglie_documento_guard_struttura.md`: «`schema_tabella`, `nome_tabella`, `colonna_numero`, …», «quelle cinque colonne». Sono tre; le prime due sono ritirate dal 2026-10-20.

**TR-6 — `event_log.md` e `fn_log_event.md` descrivono il registro di prima del 2026-08-22.** *Verificato.* **Classe C.**
* `event_log.md` elenca `domain`, `actor` e `source`: non esistono. I tre esempi le leggono e falliscono. Mancano `emittente_soggetto_ruolo_id`, `auth_user_id`, `tx_id`, `cleanup_at`.
* «`DELETE` non consentito»: una riga scaduta si cancella (retention), e c'è la porta di manutenzione.
* `entity_type` «`TASK_RUN`»: nel catalogo non ha un modo di risoluzione, e il trigger lo rifiuta con `E_EVENT_LOG_ENTITY_TYPE_IGNOTO`.
* `fn_log_event.md`: l'esempio passa `p_domain`, `p_actor`, `p_source`. La firma ha sei parametri e nessuno dei tre: l'esempio non gira.

**TR-7 — `trgfn_doc_righe_lock_fuori_bozza.md` insegna un montaggio che oggi è un errore.** *Verificato* (`script.fn_doc_lock_regola('RIGHE', array['DDT','ddt_id'])` risponde «il tipo documento DDT non porta a uno stato iniziale»). **Classe C.**
* Argomento `[0]` «`DDT`, `ORDINE`, `CONTRATTO`, `OFFERTA`, `RESO`, `PREVENTIVO`» e l'esempio SQL con `'DDT'`: valgono i codici di `config.sorgenti`.
* «due argomenti obbligatori e quattro facoltativi»: i facoltativi sono sei. Il codice è detto solo in una revisione in coda; la colonna della condizione (`in_stampa`) non è detta mai.
* La tabella degli adottanti ha 12 righe, i montaggi sono 28: mancano `resi_righe`, `ordini_righe_fulfillment`, `resi_righe_riconsegne`, le sei famiglie di note e i sette satelliti (questi nominati solo in coda).
* Manca la porta del ritiro dei legami.
Proposta: riscriverla sul presente; l'elenco dei montaggi lo dà già la scheda auto-generata.

**TR-8 — `trgfn_tipi_indirizzi_only_allowed.md`: sette ambiti su sette sono ritirati.** *Verificato.* **Classe C.**
«`PREVENTIVI`, `ORDINI`, `FATTURE`, `DDT`, `OFFERTE`, `CONTRATTI`, `ACQUISTI_DDT`»: `config.tipi_indirizzi_allowed.ambito` e i montaggi hanno i codici delle sorgenti.

**TR-9 — Sei pagine dei cruscotti affermano cose che la vista non fa.** *Verificato* (corpi, `config.motivi_fermo`, vocabolari). **Classe C.**
* `vw_dash_aperto_documenti.md`: «4 aree documento». Il filtro toglie solo `COMMESSA`: la bolla c'è, e la guida la elenca. «Contratti: giudizio sospeso … compaiono DRAFT + ATTIVO»: dal 2026-10-31 un contratto attivo con tutto in commessa esce.
* `vw_dash_backlog_documenti.md`: «`CURRENT_DATE - data_riferimento`»: il corpo usa `script.fn_data_operativa()`. «`MERCE_RESA_GIA_FATTURATA` … il filtro di classe lo esclude, perché nessuna azione è possibile»: la classe è `RECUPERABILE`, con l'azione «Emetti la nota di credito».
* `vw_dash_competenza_mensile.md`: «`n_attivita`, `valore_tot`: conteggio e somma del gruppo». Il corpo esclude le trattenute (`FILTER (WHERE NOT emissione_trattenuta)`) e le porta in `n_attivita_trattenute` e `valore_trattenuto`, che la pagina non nomina.
* `vw_dash_fatturazione_commesse.md`: «commesse fuori RLS» (la RLS c'è, e la stessa pagina lo dice più sotto); «Commessa con emittente NULL» (la colonna è `NOT NULL`); «non hanno la proiezione fase» (`vendite.stati_commessa` ha `fase` e `is_abortito`).
* `vw_dash_fatturazione_documenti.md`: `FIGLIO_ABORTITO` «la XOR permanente impedisce di rigenerarlo — serve una revisione»: l'offerta si sblocca generando un nuovo documento, come dice la pagina gemella delle offerte. «I sei resolver portano tutti `emittente_soggetto_ruolo_id`»: cinque su sei la scrivono `NULL`, come dice il COMMENT. «COMMESSE è fuori RLS by design»: no. Nel vocabolario mancano `IN_ATTESA_DDT` e `IN_TRANSITO`.
* `vw_dash_fatturazione_ordini.md`: «`segment_key = 'ORD:<uid>:R:<riga_id>'`»: il prefisso è `ORDINE_VENDITA`. «`EVASO` scatta solo a push completo»: `EVASO` lo dicono le bolle, il push non tocca lo stato.

**TR-10 — Le quattro pagine delle classificazioni degli articoli.** *Verificato.* **Classe C.**
* `articoli_gruppi`, `articoli_spesa`, `articoli_tipologie`: «utilizzata come riferimento in `vendite.articoli`». La tabella è `catalogo.articoli`.
* `articoli_gruppi` e `articoli_tipologie` non dicono che delimitano l'ambito di un titolo IVA (`soggetti_titoli_iva_ambiti`), oggi il loro uso con un effetto.
* `articoli_spesa`: «`descrizione_fattura` … è il testo mostrato nei documenti»: nessuna funzione, vista o stampa la legge (TR-20).
* `articoli_descrizioni_aggiuntive`: «da utilizzare in … documenti di vendita». Il COMMENT dice: «Non vanno sulla riga di un documento». Manca il negozio, che è chi le mostra.

#### DOC-STANTIA

**TR-11 — `trgfn_doc_guard_annullo_con_legami.md` non conosce l'offerta.** *Verificato.* **Classe C.**
Montaggio e verbi elencano cinque documenti coi codici corti (`DDT`, `ORDINE`): sono sei, c'è `OFFERTA_COMMERCIALE` con `fn_annulla_offerta`.

**TR-12 — Selettori e chiavi di prima in tre pagine.** *Verificato.* **Classe C.**
* `fn_documento_righe_eccezione.md`, `fn_documento_righe_preview.md`: «(`CONTRATTO`, `OFFERTA`)»: `OFFERTA` è rifiutato, vale `OFFERTA_COMMERCIALE`.
* `fn_documento_lineage_legami.md`: «Le righe di commessa portano l'`uid` della testata»: dal 2026-11-06 si cercano per `sorgente_id` o `sorgente_uid`.

**TR-13 — `note.md` ha i nomi di prima.** *Verificato.* **Classe C.**
`stile` e `lingua` sono `id_stile` e `id_lingua`; i trigger si chiamano `trg_note_*_validate_ins_upd`; fra le regole per partizione manca `note_offerte_commerciali`; la «miglioria» 2 (note ferme dopo l'emissione) è fatta.

**TR-14 — `trgfn_doc_guard_delete_solo_bozza.md`.** *Verificato.* **Classe C.**
Nei codici manca `E_DELETE_EMAIL_CON_TENTATIVI`; la regola sui tentativi di invio non c'è («per lei vale solo la regola di stato»). In fondo alla nota sull'indice resta una frase di un altro punto: «Se è appena stato emesso per sbaglio…».

**TR-15 — `trgfn_famiglie_documento_guard_riferimenti.md`.** *Verificato.* **Classe C.**
Dice che la famiglia nomina la tabella: la dà la sorgente (`config.fn_sorgente_tabella`). Manca la regola «una famiglia accesa per tabella» con `E_FAMIGLIA_DOCUMENTO_TABELLA_GIA_NUMERATA`.

**TR-16 — Rimandi morti e policy ritirate.** *Verificato.* **Classe C.**
* `vw_dash_commesse_respinte.md`: `vw_dash_competenza_gruppi_riepilogo` non esiste.
* `vw_dash_fatturazione_ddt.md`, `vw_dash_fatturazione_documenti.md`: il «brief autorevole» è indicato in `work-in-progress`; sta in `work-done/2026`.
* `vw_note.md`: «una policy per veste (operatore, cliente del portale, cliente dello shop)»: le policy sono due, operatore e cliente.

#### DOC-MANCANTE

**TR-17 — Concetti di dominio, vogliono una pagina** (classe C):
* `fn_documento_riga_scambia` — il verbo delle frecce: la guida delle righe rimanda alla sua scheda.
* `fn_documento_ritira_legami` — conferma e ritiro dell'annullo: la citano sei pagine.
* `fn_articolo_erogazioni` — come si può erogare un articolo: la regola (tipologia, natura, kit, durata) sta solo nel COMMENT.
* `fn_doc_fornitura_da_anagrafica` — la scheda di fornitura si rifà quando cambia la fornitura.

**TR-18 — Dettagli interni, basta il COMMENT** (classe D):
* `fn_doc_fornitura_sede`, `fn_get_fornitura_da_anagrafica`, `trgfn_doc_fornitura_guard_coppia`, `trgfn_doc_fornitura_segue_cliente` — stanno nella pagina di `fn_doc_fornitura_da_anagrafica`.
* `fn_doc_porta_ritiro_ammette` — sta in quella di `fn_documento_ritira_legami`.
* `fn_documento_riga_erogazioni` — la lettura del form, in quella di `fn_articolo_erogazioni`.
* `fn_riga_documento_emittente` — lettore di un solo guard (TR-21).
* `trgfn_doc_indirizzi_guard_cliente`, `trgfn_doc_indirizzi_seguono_cliente` — la regola va nella guida degli indirizzi.
* `trgfn_event_log_deriva_scope` — la regola va in `event_log.md` (TR-6).
* `trgfn_famiglie_documento_default_codice` — la regola è già in `famiglie_documento.md`.

#### MORTO

**TR-19 — `vw_documento_lineage_archi`: nessun lettore fuori dai pgTAP.** *Verificato* (viste, funzioni, backend, frontend). **Classe C.**
Il backend usa le funzioni col seme e la vista dei nodi. La pagina la dice «base della sintesi e del traversal», ma tutti e due chiamano la funzione. Non è un ritiro ovvio: i pgTAP la usano come vocabolario delle lettere e confronto dei due modi. Da dichiarare, oppure portare i test sulla funzione (D-TR-3).

**TR-20 — `articoli_spesa.descrizione_fattura`: si scrive e non la legge nessuno.** *Verificato* (corpi, viste, backend, stampe). **Classe C.** La tabella è viva come classificazione dell'articolo; il testo per la fattura non arriva su nessuna fattura (D-TR-4).

#### DUPLICATO / BB

**TR-21 — `fn_riga_documento_emittente` rifà ciò che `script.fn_resolve_emittente_sr_id` già dà.** *Verificato* (corpi; stessa risposta su `ordini_righe` / `ordine`). **Classe C.**
Dieci rami scritti a mano per cinque testate e cinque tabelle di righe. Il risolutore, generato dal registro `dbops.emittente_modi`, ha gli stessi dieci percorsi (`preventivo`, `preventivo_riga`, `ordine`, `ordine_riga`, `contratto`, `contratto_riga`, `ddt`, `ddt_riga`, `offerta`, `offerta_eccezione`), anche lui DEFINER.
Già noto / deciso: `brief-db-provenienza-prezzo-segue-il-prezzo` la elenca senza dire perché non usa il risolutore.
Proposta: il guard passa il modo al risolutore (un argomento del montaggio, o la mappa da tabella a modo) e la funzione si ritira.

**TR-22 — «Entra in uno stato di annullo» è scritto in tre trigger function.** *Verificato.* **Classe C.**
La stessa query dinamica con due `bool_or(s.is_abortito)` è in `trgfn_doc_guard_annullo_con_legami`, `trgfn_doc_guard_chiusura_sorgente` e `trgfn_ordini_guard_transizione`. Proposta: un lettore in `script`, accanto a `fn_stato_abortito_id`.

**TR-23 — Mappe «documento → tabelle» scritte a mano.** *Verificato.* **Classe C.**
`fn_doc_fornitura_sede`, `fn_documento_riga_scambia`, `fn_doc_porta_ritiro_ammette` e `script.fn_doc_indirizzi_sede` tengono ognuna il suo elenco, mentre `config.sorgenti` ha già testata, righe, etichetta e colonna del numero. Un elenco chiuso è giusto dove decide chi è ammesso; i nomi delle tabelle si possono leggere dal catalogo. I rami di `trgfn_doc_guard_delete_solo_bozza` sono dichiarati voluti nella pagina.

**TR-24 — «Commessa annullata» per codice in tre viste.** *Verificato.* **Classe C** (diventa A se nasce un secondo stato abortito).
`vw_dash_fatturazione_commesse`, `vw_dash_competenza_attivita` e `vw_commesse_attivita_emittibilita` confrontano `codice_interno` con `'ANNULLATA'`; `vendite.stati_commessa.is_abortito` c'è, e la leggono lineage e guard. Il modello (§8) dice di non usare il nome.

#### COMMENT

**TR-25 — COMMENT che dicono il falso, o non dicono a che cosa serve l'oggetto.** *Verificato.* **Classe C.**
* `fn_documento_ritira_legami`: «EXECUTE a nessuno». L'ACL è `zeroerp_app=X`: il REVOKE toglie `PUBLIC`, i privilegi di default danno l'applicazione. Le primitive che chiama sono comunque eseguibili dall'applicazione. O si revoca, o si corregge la frase.
* `fn_doc_indirizzo_default`: «FATTURA e DDT_ACQUISTO … tornano false». Con `DDT_ACQUISTO` solleva `E_DOC_TIPO_NON_GESTITO`: `script.fn_doc_indirizzi_sede` non lo ha.
* `trgfn_doc_guard_chiusura_sorgente`: «La CHIAVE passata alla check è NEW.uid::text … verificata sul corpo». Il corpo passa id e uid.
* `trgfn_doc_indirizzi_guard_cliente`, `trgfn_doc_fornitura_guard_coppia`, `trgfn_doc_fornitura_segue_cliente`: selettori `DDT`, `ORDINE`, `OFFERTA`, rifiutati dal 2026-10-19.
* `vw_dash_aperto_documenti`: «4 aree (PREVENTIVI/ORDINI/OFFERTE/CONTRATTI)»: manca la bolla.
* `vw_documento_lineage_sintesi_colonne`: «La leggono … il motore delle liste e l'export»: la legge solo `dbops.vw_liste_colonne_campo_orfano`, coi pgTAP.
* `note`: elenca sette tipi, manca `RESO_VENDITA`.
* `famiglie_documento`: «il billing account … è NULLABLE su ddt, ordini e resi»: sugli ordini è `NOT NULL`.
* `fn_crea_famiglia_documento` («CINQUE campi» e poi «sono TRE») e `trgfn_famiglie_documento_guard_struttura` («cinque colonne»): la correzione è in coda, la frase sbagliata in testa.
* `trgfn_tipi_indirizzi_only_allowed`: solo una revisione, nessuno scopo. `vw_dash_commesse_respinte`: nessun COMMENT.

**TR-26 — COMMENT con marche (`rev`, data, brief, id di changeSet, sigle).** **Classe C.**
Funzioni: `fn_articolo_erogazioni`, `fn_crea_famiglia_documento`, `fn_doc_fornitura_da_anagrafica`, `fn_doc_fornitura_sede`, `fn_doc_porta_ritiro_ammette`, `fn_documento_lineage_sintesi`, `fn_documento_riga_erogazioni`, `fn_documento_righe_eccezione`, `fn_get_fornitura_da_anagrafica`, `fn_log_event`.
Trigger function: `trgfn_doc_fornitura_guard_coppia`, `trgfn_doc_fornitura_segue_cliente`, `trgfn_doc_guard_annullo_con_legami`, `trgfn_doc_guard_chiusura_sorgente`, `trgfn_doc_indirizzi_guard_cliente`, `trgfn_doc_indirizzi_seguono_cliente`, `trgfn_doc_snapshot_da_stato`, i quattro `trgfn_famiglie_documento_*`, `trgfn_tipi_indirizzi_only_allowed`.
Viste e tabelle: `vw_dash_aperto_documenti`, `vw_dash_aperto_riepilogo` (sigle), `vw_dash_competenza_errori`, `vw_dash_fatturazione_commesse`, `_contratti`, `_documenti`, `vw_documento_lineage_sintesi_colonne`, `vw_famiglie_documento_lista`, `famiglie_documento`, `note`.
Gli altri sono senza marche.

### TR 3. Guide

| Guida / nota | Esito |
| --- | --- |
| `modello-documento-di-vendita.md` | **contraddetta** in un punto, §7: «una colonna non sta in tutti e due» (lucchetto e montaggio): sull'ordine ce ne sono tre (TR-3). Il resto è coerente coi corpi |
| `legami-della-fattura.md` | coerente |
| `righe-del-documento.md` | coerente |
| `cruscotti-fatturazione.md` | **guida indietro**, §3.1: «Ci convivono quattro situazioni», con «lavoro che aspetta il suo lotto … il prossimo giro lo prende da sé». Il valore è ritirato dal 2026-09-12: una riga emessa nessun giro la riprende. I casi sono tre. È il punto che conta di più, perché dice all'operatore di aspettare. Lo stesso conto di quattro torna più sotto («Il database distingue le quattro situazioni»). §2.1, §4, §5 coerenti |
| `fatturazione.md` | **guida indietro**, «vendite.event_log — timeline unificata»: domini come attributo, entità `TASK_RUN`, «UPDATE/DELETE bloccati» senza la retention; l'esempio in fondo seleziona `domain`, che non esiste, e fallisce |
| `Messaggi-di-Errore-e-Generazione-Log.md` | **guida indietro**, lieve: «Timeline append-only per dominio ed entità» (il dominio è una proprietà del codice evento) |
| `gestione-preventivi.md` | **guida indietro**, in coda al §9: due versioni dello stesso paragrafo una dopo l'altra, che si contraddicono («una pratica che la collega» impedisce la cancellazione / «una pratica collegata non impedisce più»); la seconda comincia a metà frase. Sopra: «l'annullamento manuale è disponibile solo da DRAFT»: la matrice ha `EMESSO → ANNULLATO` e `ACCETTATO → ANNULLATO`, attivi e manuali |
| `audit-e-tracciabilita.md` | coerente (retention di `event_log`) |
| `gestione-commesse.md`, `gestione-contratti.md`, `gestione-offerte-commerciali.md`, `gestione-ddt.md` | coerenti nei punti sui legami, sulla cancellazione e sui blocchi |
| `automazione-db.md`, `documenti-e-stampe.md`, `numerazione-documenti-e-codici.md`, `iva-risolutore-di-riga.md` | coerenti nei punti che nominano gli oggetti |
| `_emittente-del-billing-account.md`, `_identificativo-fiscale.md`, `_soggetto-da-verificare.md`, `_note-partizioni.md` (catalogo e magazzino) | coerenti nei punti che nominano gli oggetti |

### TR 4. Domande per Tid

* **D-TR-1 — Lo sconto di riga deve arrivare in fattura, e come?** Oggi si perde alla push (TR-1). Le strade: la push manda il prezzo già scontato; oppure una colonna di sconto su attività di commessa e attività fatturabile, che entra nella chiave di raggruppamento. Nel 2026-08-18 la seconda fu scartata guardando la sola nota di credito. Terza: lo sconto di riga non si usa, e allora si toglie dai form.
* **D-TR-2 — Un'eccezione uscita dal listino si deve vedere?** E con quali azioni, visto che a contratto attivo le righe sono ferme (TR-4).
* **D-TR-3 — `vw_documento_lineage_archi` resta come presidio?** (TR-19)
* **D-TR-4 — Le voci di spesa servono ancora?** La tabella nasce per i riepiloghi di bolletta, e nessuno li fa (TR-20).


